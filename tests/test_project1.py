#!/usr/bin/env python3
"""Unit tests for UCI Online Retail II Star Schema."""
import sqlite3
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DB = ROOT / "data" / "processed" / "online_retail_dw.sqlite"


class TestOnlineRetailStarSchema(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        assert DB.exists(), f"Missing DB: {DB}"
        cls.conn = sqlite3.connect(DB)

    @classmethod
    def tearDownClass(cls):
        cls.conn.close()

    def s(self, sql):
        return self.conn.execute(sql).fetchone()[0]

    def test_real_scale_and_hash_documented(self):
        self.assertGreater(self.s("SELECT COUNT(*) FROM fact_sales"), 1_000_000)
        ds = (ROOT / "DATA_SOURCE.md").read_text()
        self.assertIn("SHA-256", ds)
        self.assertIn("CC BY 4.0", ds)

    def test_no_orphan_foreign_keys(self):
        for sql in [
            "SELECT COUNT(*) FROM fact_sales f LEFT JOIN dim_date d ON f.date_key=d.date_key WHERE d.date_key IS NULL",
            "SELECT COUNT(*) FROM fact_sales f LEFT JOIN dim_customer c ON f.customer_key=c.customer_key WHERE c.customer_key IS NULL",
            "SELECT COUNT(*) FROM fact_sales f LEFT JOIN dim_product p ON f.product_key=p.product_key WHERE p.product_key IS NULL",
            "SELECT COUNT(*) FROM fact_sales f LEFT JOIN dim_country co ON f.country_key=co.country_key WHERE co.country_key IS NULL",
        ]:
            self.assertEqual(self.s(sql), 0)

    def test_line_value_math_exact(self):
        diff = self.s("SELECT ROUND(SUM(ABS(ROUND(quantity * unit_price_gbp, 2) - line_value_gbp)), 2) FROM fact_sales")
        self.assertAlmostEqual(diff, 0.0, places=2)

    def test_ireland_eire_present(self):
        self.assertGreater(
            self.s("SELECT COUNT(*) FROM fact_sales f JOIN dim_country c ON f.country_key=c.country_key WHERE c.country_name='EIRE'"),
            10_000,
        )

    def test_guest_checkout_preserved(self):
        self.assertEqual(self.s("SELECT COUNT(*) FROM dim_customer WHERE customer_id='GUEST' AND is_registered=0"), 1)

    def test_commercial_pareto_and_cohort_metrics(self):
        import json
        sm = json.loads((ROOT / "reports" / "summary_metrics.json").read_text(encoding="utf-8"))
        self.assertIn("commercial", sm)
        pareto = sm["commercial"]["pareto"]
        self.assertEqual(pareto["registered_buyers"], 5878)
        self.assertGreater(pareto["top_10_pct"]["revenue_share_pct"], 60.0)
        self.assertLess(pareto["top_10_pct"]["revenue_share_pct"], 70.0)
        self.assertGreater(pareto["gini_coefficient"], 0.7)
        self.assertEqual(len(pareto["lorenz_deciles"]), 11)
        self.assertEqual(pareto["lorenz_deciles"][-1]["revenue_pct"], 100.0)

        # Frequency tiers must sum to all registered buyers
        tiers = sm["commercial"]["frequency_tiers"]
        self.assertEqual(sum(t["customers"] for t in tiers), 5878)

        # Cohort cumulative LTV must expand from M+0 to M+12
        coh = sm["commercial"]["cohort_ltv"]
        self.assertGreater(coh["m12_cumulative_ltv_gbp"], coh["m0_ltv_gbp"])
        self.assertGreater(coh["ltv_expansion_multiple"], 2.0)

    def test_eire_expansion_scenarios_and_memo(self):
        import json
        sm = json.loads((ROOT / "reports" / "summary_metrics.json").read_text(encoding="utf-8"))
        eire = sm["commercial"]["eire_expansion"]
        self.assertGreater(eire["top2_concentration_pct"], 90.0)
        scens = eire["scenarios"]
        self.assertEqual([s["name"] for s in scens], ["Conservative", "Base", "Stretch"])
        self.assertLess(scens[0]["projected_annual_gbp"], scens[1]["projected_annual_gbp"])
        self.assertLess(scens[1]["projected_annual_gbp"], scens[2]["projected_annual_gbp"])
        for s in scens:
            self.assertAlmostEqual(
                s["baseline_annual_gbp"] + s["incremental_revenue_gbp"],
                s["projected_annual_gbp"],
                places=2,
            )
        memo = ROOT / "reports" / "commercial_decision_memo.md"
        self.assertTrue(memo.exists())
        self.assertIn("EIRE", memo.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main(verbosity=2)
