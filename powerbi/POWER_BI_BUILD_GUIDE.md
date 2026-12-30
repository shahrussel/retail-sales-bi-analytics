# Power BI Desktop Build Guide — UCI Online Retail II (Star Schema)

1. Load `dim_date.csv`, `dim_customer.csv`, `dim_product.csv`, `dim_country.csv`, and `fact_sales.csv` from `data/processed/` (or run `powerbi/power_query_m_scripts.pq` directly against `data/raw/online_retail_II.csv`).
2. Wire 1-to-many (`1:*`) single-direction relationships into `fact_sales`:
   - `dim_date[date_key]` -> `fact_sales[date_key]` (mark `dim_date` as Date Table on `full_date`)
   - `dim_customer[customer_key]` -> `fact_sales[customer_key]`
   - `dim_product[product_key]` -> `fact_sales[product_key]`
   - `dim_country[country_key]` -> `fact_sales[country_key]`
3. Create a blank `_Measures` table and paste every measure from `powerbi/dax_measures.dax`. Format currency in **GBP (£)** (`£#,##0`) — never EUR, as UCI Online Retail II prices are in Sterling.
4. Build 3 pages:
   - **Executive Overview:** KPI cards, monthly Net Revenue & Cancellation Rate combo chart, Country slicer (`EIRE` highlighted), `transaction_type` filter.
   - **International & Product Performance:** Top 10 international markets (excluding UK), Top 12 products (filtering `is_non_product = 0`).
   - **Customer Loyalty & Data Quality:** Repeat Purchase Rate (filtering `is_registered = 1`), guest checkout share, and DQ reconciliation box quoting `reports/dq_reconciliation_report.md`.
