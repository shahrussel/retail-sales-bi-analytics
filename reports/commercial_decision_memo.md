# Commercial Decision Memo: Whale Concentration, Cohort LTV & EIRE Market Expansion

**Data Basis:** `data/processed/online_retail_dw.sqlite` (UCI Online Retail II, Dec 2009 – Dec 2011, GBP £)

---

## Executive Decisions

1. **Protect & De-Risk the Top 10% Wholesale Core:** Just **588 registered accounts (10%)** generate **£10,344,517.77 (63.27%)** of all registered net revenue (Gini = **0.74**). Top 1% (**59 whales**) alone account for **31.14%** (£5,091,916.80). Assign dedicated account management and proactive cancellation SLAs to the 10+ order VIP cohort.
2. **Compound Retention via Second-Order Activation:** Across mature cohorts (2009-12 to 2010-11, n = 4,336), registered buyers expand cumulative LTV by **4.81x** from **£465.49** (M+0) to **£2,238.91** (M+12), with **22.0%** still active 12 months later. Moving one-time buyers into the 2–3 order tier more than doubles average LTV.
3. **De-Concentrate & Re-Accelerate Ireland (`EIRE`):** EIRE is the **#1 international market (£609,953.78)**, yet **92.1%** (£561,821.35) comes from just **2 wholesale accounts** (`14156` & `14911`), and full-year EIRE revenue slipped **-26.3% YoY** (Y1 £346,960 → Y2 £255,670). Diversifying into 12 mid-tier EIRE wholesale accounts, converting guest buyers (59 orders, £36,444), and trimming EIRE's 7.41% cancellation rate unlocks **+£129,929/yr (+50.8%)** in the Base case.

---

## 1. Whale Concentration & Order Frequency Economics

| Customer Tier | Buyers | % Buyers | Net Revenue | % Net Rev | Avg LTV | Cancel % |
|---|---:|---:|---:|---:|---:|---:|
| 1 Order (One-Time) | 1,623 | 27.6% | £517,235.88 | **3.2%** | £318.69 | 7.68% |
| 2–3 Orders (Developing) | 1,608 | 27.4% | £1,286,536.05 | **7.9%** | £800.08 | 19.59% |
| 4–9 Orders (Core Repeat) | 1,673 | 28.5% | £3,377,238.20 | **20.6%** | £2,018.67 | 4.42% |
| 10+ Orders (Wholesale VIP) | 974 | 16.6% | £11,170,030.81 | **68.3%** | £11,468.20 | 4.37% |

- **Pareto Summary:** Top 1% = **31.14%** | Top 5% = **51.17%** | Top 10% = **63.27%** | Top 20% = **76.90%**.

---

## 2. Cohort Retention & Cumulative LTV (Mature Cohorts)

- **Cohorts Analyzed:** 2009-12 to 2010-11 (`4,336` registered buyers with full 12-month observation window)
- **Weighted Retention:** M+1 = **23.1%** · M+3 = **25.5%** · M+6 = **22.6%** · M+12 = **22.0%**
- **Cumulative Net LTV:** M+0 = **£465.49** → M+12 = **£2,238.91** (**4.81x** first-month value)

---

## 3. Ireland (`EIRE`) Market Benchmark & 12-Month Growth Scenarios

### Cross-Market Benchmark (Real Star Schema)

| Market | Registered Buyers | Sale Invoices | Net Revenue | AOV | Cancel % |
|---|---:|---:|---:|---:|---:|
| United Kingdom | 5,350 | 36,535 | £16,144,736.46 | £441.90 | 7.27% |
| EIRE | 5 | 626 | £609,953.78 | £974.37 | 7.41% |
| Netherlands | 22 | 228 | £548,330.70 | £2,404.96 | 1.03% |
| Germany | 107 | 789 | £411,959.16 | £522.13 | 3.07% |
| France | 95 | 622 | £321,733.39 | £517.26 | 8.20% |

### Grounded 12-Month EIRE Expansion Model
Parameterized strictly from observed EIRE economics: Y2 full-year baseline = **£255,670.34**; mid-tier wholesale benchmark (`Customer 14016`) = **£5,689.85/yr**; Y1→Y2 anchor gap = **£91,290.06**; EIRE guest run-rate = **£18,222.01/yr**.

| Scenario | Y2 Baseline | New Mid-Tier Accts | Anchor Recovery | New Acct Rev | Cancel & Guest Lift | Projected Annual Net Rev |
|---|---:|---:|---:|---:|---:|---:|
| **Conservative** (Stabilize Whales + Trim Cancels) | £255,670 | +5 | +£22,823 | +£28,449 | +£8,692 | **£315,635 (+23.4%)** |
| **Base** (Diversify Mid-Tier Wholesale Base) | £255,670 | +12 | +£45,645 | +£68,278 | +£16,006 | **£385,600 (+50.8%)** |
| **Stretch** (EU-Parity Scale (30 Active Accounts)) | £255,670 | +25 | +£77,597 | +£142,246 | +£21,940 | **£497,454 (+94.6%)** |
