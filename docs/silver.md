## Silver Tables

### silver.orders
- Grain: one row per `order_id`.
- Source: the cleaned Olist orders table from bronze.
- Data quality: issues found in bronze are flagged, not dropped. Each row carries a `dq_issues` column listing the problems found for that order (empty if none), so downstream layers can decide whether to filter.

#### Data quality results (run of 2026-12-26)

Rows are flagged in `dq_issues`, never dropped. Counts are per rule, so a row breaking two rules is counted under both.

| Rule | What it checks | Failing rows | Action |
|---|---|---:|---|
| `failed_timestamp_cast` | A date string is present but doesn't parse as `yyyy-MM-dd HH:mm:ss` | 0 | None |
| `delivered_missing_customer_date` | Status is `delivered` but `order_delivered_customer_date` is null | 8 | Kept and flagged; exclude from delivery-time metrics, keep in revenue |
| `delivery_before_purchase` | Customer delivery date is earlier than the purchase date | 0 | None |

Total rows: 99,441 · rows with at least one issue: 8

Known limitation: `failed_timestamp_cast` covers all five date columns in one flag, so it doesn't say which column failed.

#### Tests and gates
- **Test:** 6 known inputs must flag exactly the bad zip (2) and bad state (1) rows; messy `" sp "` must pass after cleaning; NULLs are not flagged.
- **Dedupe test:** for the same `customer_id`, the latest `_ingested_at` is kept.
- **Gate:** if `invalid_zip_prefix` hits 1% of rows, the run stops before writing (catches zips losing leading zeros upstream).

A zero in the DQ table only means something if the rule is proven to catch bad values. Each run checks this before writing to silver.

- **Known-bad-input test for `failed_timestamp_cast`:** before the silver write, the notebook runs the same `add_dq_columns` function on 5 test rows: one valid timestamp, an impossible date (`2017-13-45`), text (`not a date`), an empty string and a NULL. The test passes only if exactly the 3 malformed values are flagged. NULL is not flagged, because a missing date is not a failed cast. If the test fails, the notebook stops and nothing is written.
- **Failure-rate gate for `failed_timestamp_cast`:** before the silver write, the notebook computes the share of rows flagged `failed_timestamp_cast`. If it is 1% or more (`gate(df, "failed_timestamp_cast", 0.01)`), the run stops with the rate in the error message and nothing is written, so dashboards keep the last good data. Normal runs have 0% failures, so 1% leaves room for a few odd rows but still catches a format change, which would make almost every date fail. The gate checks this one rule only; other DQ rules flag rows but don't stop the run. Proven by setting the threshold to 0, which stops the run as expected.

### silver.order_items
- Grain: one row per (`order_id`, `order_item_id`).
- Source: the cleaned Olist order_items table from bronze.
- Data quality: issues found in bronze are flagged, not dropped. Each row carries a `dq_issues` column listing the problems found for that item (empty if none), so downstream layers can decide whether to filter.

#### Data quality results (run of 2026-12-30)

Rows are flagged in `dq_issues`, never dropped. Counts are per rule, so a row breaking two rules is counted under both.

| Rule | What it checks | Failing rows | Action |
|---|---|---:|---|
| `non_positive_price` | The value is zero or negative (<= 0) | 0 | None |
| `negative_freight` | If freight is negative | 0 | None |
| `orphan_order` | Items that can't match with a order | 0 | None |
| `bad_time_stamp` | A date string is present but doesn't parse as `yyyy-MM-dd HH:mm:ss` | 0 | None |

Total rows: 112,650 · rows with at least one issue: 0

Zero freight: 383 items have `freight_value = 0`. These are kept as valid (free shipping) and not flagged; `negative_freight` only catches values below 0.

### silver.products
- Grain: one row per `product_id`.
- Source: the cleaned Olist products table from bronze.
- Data quality: issues found in bronze are flagged, not dropped. Each row carries a `dq_issues` column listing the problems found for that product (empty if none), so downstream layers can decide whether to filter.

#### Data quality results (run of 2026-12-30)

Rows are flagged in `dq_issues`, never dropped. Counts are per rule, so a row breaking two rules is counted under both.

| Rule | What it checks | Failing rows | Action |
|---|---|---:|---|
| `missing_category` | Category is null | 610 | Kept and flagged |
| `category_not_translated` | Category is not translated | 13 | Kept and flagged |
| `failed_int_cast` | A value is present but doesn't cast as INT | 0 | Kept and flagged |
| `non_positive_measure` | Weight, length, height or width is 0 or below | 4 | Kept and flagged; all 4 are zero weights |
| `missing_dimensions` | Dimension value is missing in bronze | 2 | Kept and flagged |

Total rows: 32,951 · rows with at least one issue: 628

Untranslated categories (13 rows): `portateis_cozinha_e_preparadores_de_alimentos` (10) and `pc_gamer` (3) are missing from the translation file; the English name is left null and the row flagged, and adding them to the reference table later needs no reprocessing.

### silver.customers
- Grain: one row per `customer_id`.
- Source: the cleaned Olist customers table from bronze.
- Data quality: issues found in bronze are flagged, not dropped. Each row carries a `dq_issues` column listing the problems found for that customer (empty if none), so downstream layers can decide whether to filter.

#### Data quality results (run of 2027-01-02)

Rows are flagged in `dq_issues`, never dropped. Counts are per rule, so a row breaking two rules is counted under both.


| Rule | What it checks | Failing rows | Action |
|---|---|---:|---|
| `invalid_zip_prefix` | Not exactly 5 digits | 0 | None |
| `invalid_state` | Not one of the 27 Brazilian state codes | 0 | None |

Total rows: 99,441 · rows with at least one issue: 0
