/*
===============================================================================
Project      : Online Retail CRM Analytics: Segmentation, Retention & Customer Value
Repository   : online-retail-crm-analytics
Author       : Taofeek Salami
Date Created : 2026-12-04
Last Updated : 2026-12-10

Phase        : Phase 0 - Scoping & Project Setup
Purpose      : Check that the DuckDB database holds the expected tables.
Status       : Final

Business Question
-----------------
Which customers should the CRM team protect, win back or leave alone, and how
much of the revenue base sits with customers who are probably no longer active?

Notes
-----
- Engine: DuckDB. There is no server and no USE statement: the database is the
  file data/processed/online_retail.duckdb, created by
  notebooks/01_data_loading.ipynb (raw_lines) and filled by
  notebooks/02_cleaning_eda.ipynb with sql/01_data_preparation.sql
  (clean_lines, reversed_pair_lines, customers).
- The file is not committed (it holds every row of the data); rebuild it by
  running the two notebooks in order.
- This script only reads. Run it from the project folder with the DuckDB
  command line (duckdb data/processed/online_retail.duckdb < sql/00_setup.sql)
  or paste the queries into a notebook cell.

===============================================================================
*/

-- =============================================================================
-- 1. Which tables does the database hold?
-- =============================================================================
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'main'
ORDER BY table_name;

-- =============================================================================
-- 2. Do the main tables hold the expected number of rows?
--    raw_lines and clean_lines: every line of the file (1,067,371 documented).
--    customers: one row per customer with at least one valid purchase.
-- =============================================================================
SELECT 'raw_lines'   AS table_name, COUNT(*) AS row_count FROM raw_lines
UNION ALL
SELECT 'clean_lines', COUNT(*) FROM clean_lines
UNION ALL
SELECT 'customers',   COUNT(*) FROM customers;
