-- ============================================================================
-- 02_kpi_analytics_queries.sql
-- Analytical SQL queries on UCI Online Retail II Star Schema
-- Uses CTEs, LAG YoY%, RANK, Rolling 3M, Cohorts & Ireland (EIRE) breakdown
-- ============================================================================

-- 1. Monthly Gross Sales, Cancellations, Net Realized Revenue & YoY Growth (GBP)
WITH monthly AS (
    SELECT
        d.year_month,
        SUM(CASE WHEN f.transaction_type = 'Sale' THEN f.line_value_gbp ELSE 0 END)         AS gross_sales_gbp,
        SUM(CASE WHEN f.transaction_type = 'Cancellation' THEN f.line_value_gbp ELSE 0 END) AS cancellations_gbp,
        SUM(f.line_value_gbp)                                                               AS net_revenue_gbp,
        COUNT(DISTINCT CASE WHEN f.transaction_type = 'Sale' THEN f.invoice_no END)         AS sale_invoices
    FROM dw.fact_sales f
    JOIN dw.dim_date d ON f.date_key = d.date_key
    WHERE f.transaction_type IN ('Sale', 'Cancellation')
    GROUP BY d.year_month
)
SELECT
    year_month,
    sale_invoices,
    ROUND(gross_sales_gbp, 2)                                          AS gross_sales_gbp,
    ROUND(cancellations_gbp, 2)                                        AS cancellations_gbp,
    ROUND(net_revenue_gbp, 2)                                          AS net_revenue_gbp,
    ROUND(100.0 * ABS(cancellations_gbp) / NULLIF(gross_sales_gbp, 0), 2) AS cancel_rate_pct,
    ROUND(
        100.0 * (net_revenue_gbp - LAG(net_revenue_gbp, 12) OVER (ORDER BY year_month))
        / NULLIF(LAG(net_revenue_gbp, 12) OVER (ORDER BY year_month), 0), 2
    )                                                                  AS yoy_net_rev_pct
FROM monthly
ORDER BY year_month;

-- 2. Top 10 Countries by Net Realized Revenue (Highlighting Ireland / EIRE)
SELECT
    c.country_name,
    c.region_group,
    COUNT(DISTINCT CASE WHEN f.transaction_type = 'Sale' THEN f.invoice_no END) AS orders,
    ROUND(SUM(f.line_value_gbp), 2)                                    AS net_revenue_gbp,
    ROUND(
        100.0 * SUM(f.line_value_gbp) / NULLIF(SUM(SUM(f.line_value_gbp)) OVER (), 0), 2
    )                                                                  AS share_of_total_pct,
    RANK() OVER (ORDER BY SUM(f.line_value_gbp) DESC)                  AS revenue_rank
FROM dw.fact_sales f
JOIN dw.dim_country c ON f.country_key = c.country_key
WHERE f.transaction_type IN ('Sale', 'Cancellation')
GROUP BY c.country_name, c.region_group
ORDER BY net_revenue_gbp DESC
LIMIT 10;

-- 3. Top 15 Products by Net Revenue (Excluding Non-Product Fee Codes)
SELECT
    p.stock_code,
    p.description,
    SUM(f.quantity)                                                    AS net_units_sold,
    ROUND(SUM(f.line_value_gbp), 2)                                    AS net_revenue_gbp
FROM dw.fact_sales f
JOIN dw.dim_product p ON f.product_key = p.product_key
WHERE p.is_non_product = FALSE
  AND f.transaction_type IN ('Sale', 'Cancellation')
GROUP BY p.stock_code, p.description
ORDER BY net_revenue_gbp DESC
LIMIT 15;

-- 4. Registered Customer Cohort Retention (Months Since First Purchase)
WITH cohorts AS (
    SELECT
        c.customer_key,
        DATE_TRUNC('month', c.first_purchase_dt) AS cohort_month,
        DATE_TRUNC('month', d.full_date)         AS order_month
    FROM dw.fact_sales f
    JOIN dw.dim_customer c ON f.customer_key = c.customer_key
    JOIN dw.dim_date d     ON f.date_key = d.date_key
    WHERE c.is_registered = TRUE
      AND f.transaction_type = 'Sale'
    GROUP BY 1, 2, 3
)
SELECT
    cohort_month,
    (EXTRACT(YEAR FROM order_month) - EXTRACT(YEAR FROM cohort_month)) * 12
    + (EXTRACT(MONTH FROM order_month) - EXTRACT(MONTH FROM cohort_month)) AS month_index,
    COUNT(DISTINCT customer_key) AS active_customers
FROM cohorts
GROUP BY 1, 2
ORDER BY 1, 2;
