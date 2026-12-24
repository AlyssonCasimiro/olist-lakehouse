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