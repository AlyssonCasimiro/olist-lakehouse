# olist-lakehouse

## Project Goal 
Retail analytics platform with an AI assistant, built on Olist data

## Stack 
- Databricks Free Edition
- Unity Catalog
- Delta

## Layer Plan 
bronze → silver → gold → semantic → AI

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