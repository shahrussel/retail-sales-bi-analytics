# Online Retail II — Commercial BI, Cohort LTV & EIRE Market Expansion

An end-to-end **Star Schema, SQL, DAX/Power Query (M), and Commercial Analytics** showcase built on **1,067,371 retail transactions** from the [UCI Online Retail II dataset](https://archive.ics.uci.edu/dataset/502/online+retail+ii) (CC BY 4.0, Dec 2009 – Dec 2011, **GBP £**).

Rather than stopping at descriptive revenue summaries, this project models **customer whale concentration (Pareto)**, **12-month cohort LTV expansion**, and a **grounded Ireland (`EIRE`) market expansion plan** directly from the reconciled star schema.

---

## Executive Commercial Insights

1. **Whale Concentration Risk (Pareto):** Just **588 registered accounts (top 10%)** generate **£10,344,517.77 (63.27%)** of registered net revenue (Gini = **0.74**); the **top 1% (59 accounts)** alone represent **31.14%** (£5.09M). Meanwhile, **10+ order VIPs** (16.6% of buyers) drive **68.3%** of net revenue at **£11,468 avg LTV** and a low **4.37%** cancellation rate.
2. **Cohort LTV Compounding:** Across mature cohorts (`2009-12` to `2010-11`, `n = 4,336`), cumulative net LTV expands **4.81x** from **£465.49** (M+0) to **£2,238.91** (M+12), with **22.0%** active 12 months post-acquisition.
3. **Ireland (`EIRE`) Concentration & Expansion Opportunity:** EIRE is the **#1 international market (£609,953.78)**, ahead of Netherlands (£548k) and Germany (£412k), **yet 92.1% (£561,821) comes from just 2 wholesale accounts** (`14156`, `14911`), and full-year EIRE revenue declined **-26.3% YoY** (Y1 £347k → Y2 £256k). Diversifying into 12 mid-tier EIRE wholesale accounts (benchmarked to observed EIRE account `14016` at £5,690/yr), converting guest checkouts, and trimming cancellations unlocks **+£129,929/yr (+50.8%)** in the Base scenario (**£385.6k/yr**).

---

## Verified Warehouse & Commercial KPIs

| Metric | Value | Notes |
|---|---:|---|
| Raw Rows Ingested / Clean `fact_sales` | **1,067,371 → 1,033,036** | 34,335 exact duplicates removed |
| Gross Sales | **£20,476,260.43** | 1,007,913 sale lines / 40,077 invoices |
| Cancellations (`C`-prefixed) | **−£1,462,050.61** | **7.14%** of gross sales |
| Net Realized Revenue | **£19,014,209.82** | **£0.00** staging-to-fact variance |
| Average Order Value | **£474.44** | Net revenue / sale invoices |
| Registered Repeat-Buyer Rate | **72.39%** | 4,255 / 5,878 registered buyers |
| Top 10% Buyer Revenue Share | **63.27%** | £10.34M across 588 accounts (Gini 0.74) |
| Mature Cohort M+12 Cumulative LTV | **£2,238.91** | **4.81x** M+0 first-month LTV (£465.49) |
| Ireland (`EIRE`) Net Revenue | **£609,953.78** | #1 intl market; 92.1% top-2 concentration |

### Analytical Modeling Notes
- **Revenue vs. Margin:** Raw UCI Online Retail II has no unit-cost/COGS field, so KPIs report Gross Sales, Cancellations, and Net Realized Revenue directly without imputing unit costs or margins.
- **Guest Checkouts Preserved:** `243,007` rows without `Customer ID` are mapped to `GUEST` (`is_registered = 0`) so top-line revenue reconciles exactly while cohort and Pareto analyses isolate registered accounts.
- **Partial Final Month:** `2011-12` covers 1–9 December 2011 only; YoY EIRE comparisons use full 12-month windows (`2009-12..2010-11` vs. `2010-12..2011-11`).
- **Fee Codes Isolated:** `5,782` non-merchandise lines (`POST`, `DOT`, `M`, `BANK CHARGES`, `ADJUST`, etc.) are flagged `is_non_product = 1` in `dim_product`.

---

## Visuals & Deliverables

| Pareto Whale Concentration & Frequency Tiers | Cohort LTV Expansion & EIRE Scenarios |
|---|---|
| ![Pareto Whale Concentration](reports/figures/05_pareto_whale_concentration.png) | ![Cohort LTV & EIRE Expansion](reports/figures/06_eire_expansion_cohort_ltv.png) |

| Monthly Revenue & Cancellations | International Markets (EIRE #1) |
|---|---|
| ![Monthly Revenue & Cancellations](reports/figures/01_monthly_revenue_cancellations.png) | ![International Markets](reports/figures/02_international_markets_ireland.png) |

| Top 12 Products (Excl. Fees) | Registered Cohort Retention Heatmap |
|---|---|
| ![Top 12 Products](reports/figures/03_top_products_revenue.png) | ![Cohort Retention](reports/figures/04_cohort_retention_heatmap.png) |

- **Live Interactive Executive BI Dashboard:** [dashboard/index.html](dashboard/index.html) *(hosted via GitHub Pages alongside the repo)*
- **Commercial Decision Memo:** [reports/commercial_decision_memo.md](reports/commercial_decision_memo.md)
- **DQ & Reconciliation Report:** [reports/dq_reconciliation_report.md](reports/dq_reconciliation_report.md)
- **SQL Warehouse DDL & KPI Queries:** [sql/01_schema_postgresql.sql](sql/01_schema_postgresql.sql) · [sql/02_kpi_analytics_queries.sql](sql/02_kpi_analytics_queries.sql)
- **Power BI Semantic-Model Code & Build Spec (`powerbi/`):** Version-controlled **DAX measures** ([dax_measures.dax](powerbi/dax_measures.dax)), **Power Query `M` scripts** ([power_query_m_scripts.pq](powerbi/power_query_m_scripts.pq)), and a step-by-step **Power BI Desktop Build Guide** ([POWER_BI_BUILD_GUIDE.md](powerbi/POWER_BI_BUILD_GUIDE.md)) designed to load the processed star-schema CSVs directly into Power BI Desktop (no `.pbix` binary is committed to keep the repo lightweight and diffable).
- **Data Provenance & SHA-256:** [DATA_SOURCE.md](DATA_SOURCE.md)

---

## How to Reproduce

1. Place `online_retail_II.csv` in `data/raw/` (source links and SHA-256 checksum in [DATA_SOURCE.md](DATA_SOURCE.md)).
2. Run the star-schema ETL, commercial analysis, and unit test suite:
```bash
python3 scripts/build_pipeline.py
python3 scripts/commercial_analysis.py
python3 tests/test_project1.py
```
