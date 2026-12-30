# Data Quality & Reconciliation Report — UCI Online Retail II

| Metric | Count | Handling |
|---|---:|---|
| Raw CSV rows ingested | 1,067,371 | 100% real source rows |
| Exact duplicate rows removed | 34,335 | Deduplicated across all 8 columns |
| Unparseable timestamps dropped | 0 | Validated ISO timestamps |
| Missing `Customer ID` in raw | 243,007 | Mapped to `GUEST` (revenue preserved, excluded from cohorts) |
| Missing `Description` in raw | 4,382 | Imputed as `UNKNOWN DESCRIPTION` |
| `C`-prefixed cancellation rows | 19,494 | Tagged `transaction_type = 'Cancellation'` |
| Zero/negative price or non-cancel negative qty | 6,019 | Tagged `transaction_type = 'Adjustment'` |
| Non-product fee/postage codes (`POST`, `DOT`, `M`, etc.) | 5,782 | Flagged `is_non_product = 1` in `dim_product` |
| **Clean rows loaded into `fact_sales`** | **1,033,036** | **1,007,913 Sales / 19,104 Cancels / 6,019 Adj** |

## Checksum Reconciliation
- Clean deduplicated DataFrame sum (`line_value_gbp`): **£18,855,533.68**
- SQLite Star Schema `fact_sales` sum (`line_value_gbp`): **£18,855,533.68**
- **Variance: £0.00**
