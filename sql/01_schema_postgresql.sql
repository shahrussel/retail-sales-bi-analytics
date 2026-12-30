-- ============================================================================
-- 01_schema_postgresql.sql
-- Real-Data Star Schema for UCI Online Retail II (PostgreSQL 14+)
-- Currency: GBP (£) — per official UCI documentation
-- Grain: 1 row in fact_sales = 1 deduplicated invoice line item
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS raw_staging;
CREATE SCHEMA IF NOT EXISTS dw;

CREATE TABLE IF NOT EXISTS raw_staging.online_retail_raw (
    invoice       TEXT,
    stock_code    TEXT,
    description   TEXT,
    quantity      TEXT,
    invoice_date  TEXT,
    price         TEXT,
    customer_id   TEXT,
    country       TEXT
);

CREATE TABLE IF NOT EXISTS dw.dim_date (
    date_key       INTEGER PRIMARY KEY,         -- YYYYMMDD
    full_date      DATE NOT NULL UNIQUE,
    year           SMALLINT NOT NULL,
    quarter        SMALLINT NOT NULL,
    quarter_label  VARCHAR(7) NOT NULL,
    month          SMALLINT NOT NULL,
    month_name     VARCHAR(12) NOT NULL,
    year_month     CHAR(7) NOT NULL,
    day_of_week    SMALLINT NOT NULL,
    day_name       VARCHAR(12) NOT NULL,
    is_weekend     BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS dw.dim_customer (
    customer_key      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id       VARCHAR(20) NOT NULL UNIQUE,  -- 'GUEST' when null in source
    is_registered     BOOLEAN NOT NULL,
    primary_country   VARCHAR(60) NOT NULL,
    first_purchase_dt DATE
);

CREATE TABLE IF NOT EXISTS dw.dim_product (
    product_key     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    stock_code      VARCHAR(30) NOT NULL UNIQUE,
    description     VARCHAR(160) NOT NULL,
    is_non_product  BOOLEAN NOT NULL                -- POST, DOT, M, BANK CHARGES, etc.
);

CREATE TABLE IF NOT EXISTS dw.dim_country (
    country_key  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_name VARCHAR(60) NOT NULL UNIQUE,
    region_group VARCHAR(30) NOT NULL               -- UK, Ireland (EIRE), Europe, Other
);

CREATE TABLE IF NOT EXISTS dw.fact_sales (
    sales_key        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    invoice_no       VARCHAR(20) NOT NULL,
    invoice_ts       TIMESTAMP NOT NULL,
    date_key         INTEGER NOT NULL REFERENCES dw.dim_date(date_key),
    customer_key     INTEGER NOT NULL REFERENCES dw.dim_customer(customer_key),
    product_key      INTEGER NOT NULL REFERENCES dw.dim_product(product_key),
    country_key      INTEGER NOT NULL REFERENCES dw.dim_country(country_key),
    transaction_type VARCHAR(20) NOT NULL,          -- Sale, Cancellation, Adjustment
    quantity         INTEGER NOT NULL,
    unit_price_gbp   NUMERIC(12,4) NOT NULL,
    line_value_gbp   NUMERIC(14,2) NOT NULL         -- negative for cancellations/returns
);

CREATE INDEX IF NOT EXISTS idx_fact_sales_date     ON dw.fact_sales(date_key);
CREATE INDEX IF NOT EXISTS idx_fact_sales_customer ON dw.fact_sales(customer_key);
CREATE INDEX IF NOT EXISTS idx_fact_sales_product  ON dw.fact_sales(product_key);
CREATE INDEX IF NOT EXISTS idx_fact_sales_country  ON dw.fact_sales(country_key);
CREATE INDEX IF NOT EXISTS idx_fact_sales_invoice  ON dw.fact_sales(invoice_no);
CREATE INDEX IF NOT EXISTS idx_fact_sales_type     ON dw.fact_sales(transaction_type);
