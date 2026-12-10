/*
===============================================================================
Project      : Online Retail CRM Analytics: Segmentation, Retention & Customer Value
Repository   : online-retail-crm-analytics
Author       : Taofeek Salami
Date Created : 2026-12-04
Last Updated : 2026-12-05

Phase        : Phase 1 - Data Loading, Cleaning & Exploration
Purpose      : Build the clean layer (clean_lines) and the customer table
               (customers) from the raw layer (raw_lines).
Status       : Final

Business Question
-----------------
Which customers should the CRM team protect, win back or leave alone, and how
much of the revenue base sits with customers who are probably no longer active?

Notes
-----
- Engine: DuckDB. The database file is data/processed/online_retail.duckdb,
  opened from notebooks/02_cleaning_eda.ipynb, so there is no USE statement.
- Every rule cited below is in PROJECT_INFO.md -> Analysis Rules.
- The clean layer keeps every raw line and adds flags; nothing is deleted.
- The script runs in three steps, separated by "-- @step" lines. Between
  steps 1 and 2 the notebook pairs reversed purchases in Python and writes
  the table reversed_pair_lines (a stack per customer, product and quantity is
  simpler and clearer in Python than in SQL).
- {non_product_codes} is filled in by the notebook from NON_PRODUCT_CODES,
  so the list exists in one place only.

===============================================================================
*/

-- @step 1: typed lines with copy flags
-- =============================================================================
-- 1. Type every column and mark copies.
--    overlap_copy  : 2009-2010 sheet lines dated 1-9 December 2010 (Copies rule)
--    duplicate_copy: every extra copy of a line repeated exactly within one
--                    sheet, compared on the eight raw source columns (Copies rule)
-- =============================================================================
CREATE OR REPLACE TABLE clean_lines_step1 AS
WITH typed AS (
    SELECT
        source_sheet,
        source_row,
        invoice,
        CASE WHEN invoice LIKE 'C%' THEN 'cancellation'
             WHEN invoice LIKE 'A%' THEN 'adjustment'
             ELSE 'sale' END                                   AS invoice_type,
        trim(stockcode)                                         AS stock_code,   -- trimmed (cleaning log)
        description,
        CAST(quantity AS BIGINT)                                AS quantity,
        strptime(invoicedate, '%Y-%m-%d %H:%M:%S')              AS invoice_ts,   -- explicit format (Date parsing)
        CAST(price AS DOUBLE)                                   AS price,
        CAST(customer_id AS BIGINT)                             AS customer_id,
        country,
        -- the eight raw values, kept for the duplicate comparison
        invoice AS r_invoice, stockcode AS r_stockcode, description AS r_description,
        quantity AS r_quantity, invoicedate AS r_invoicedate, price AS r_price,
        customer_id AS r_customer_id, country AS r_country
    FROM raw_lines
),
flagged AS (
    SELECT *,
           source_sheet = 'Year 2009-2010'
             AND CAST(invoice_ts AS DATE) BETWEEN DATE '2010-12-01' AND DATE '2010-12-09'
                                                                AS overlap_copy
    FROM typed
)
SELECT
    source_sheet, source_row, invoice, invoice_type, stock_code, description,
    quantity, invoice_ts, CAST(invoice_ts AS DATE) AS invoice_date, price,
    quantity * price                                            AS line_revenue,
    customer_id, country,
    customer_id IS NULL                                         AS missing_customer,
    stock_code IN ({non_product_codes}) OR stock_code LIKE 'gift\_0001\_%' ESCAPE '\'
                                                                AS non_product,
    overlap_copy,
    -- Copies outside the overlap are numbered within each group of identical lines;
    -- the first by sheet and row number is kept, the rest are extra copies.
    NOT overlap_copy AND ROW_NUMBER() OVER (
        PARTITION BY overlap_copy, source_sheet, r_invoice, r_stockcode, r_description,
                     r_quantity, r_invoicedate, r_price, r_customer_id, r_country
        ORDER BY source_row) > 1                                AS duplicate_copy
FROM flagged;

-- @step 2: clean layer with reversed pairs and line roles
-- =============================================================================
-- 2. Join the reversed pairs written by the notebook, then set each line's role.
--    valid_product_line    : Valid product line rule
--    counted_cancellation  : cancellation line subtracted in net customer revenue
-- =============================================================================
CREATE OR REPLACE TABLE clean_lines AS
SELECT
    s.*,
    r.source_row IS NOT NULL                                    AS reversed,
    s.invoice_type = 'sale' AND NOT s.non_product
      AND s.quantity > 0 AND s.price > 0
      AND NOT s.overlap_copy AND NOT s.duplicate_copy
      AND r.source_row IS NULL                                  AS valid_product_line,
    s.invoice_type = 'cancellation' AND NOT s.non_product
      AND NOT s.overlap_copy AND NOT s.duplicate_copy
      AND r.source_row IS NULL                                  AS counted_cancellation
FROM clean_lines_step1 s
LEFT JOIN reversed_pair_lines r
       ON r.source_sheet = s.source_sheet AND r.source_row = s.source_row;

DROP TABLE clean_lines_step1;

-- @step 3: customer table
-- =============================================================================
-- 3. One row per customer with at least one valid product line.
--    purchases            : distinct customer-days with a valid product line (Purchase rule)
--    net_revenue_full     : valid product-line revenue minus counted cancellations,
--                           full period (Net customer revenue rule)
--    country              : country of the first valid product line (Customer country rule)
--    warm_up              : first purchase from 1 December 2009 to 28 February 2010 (Cohort rule)
--    largest_customer     : top 1% by net_revenue_full (Largest customers rule)
--    Money columns are rounded to the penny: summing DOUBLE values in a different
--    order can leave a near-zero remainder (e.g. 1e-13) that flips counts such as
--    "net revenue <= 0" between runs. Prices are in pennies, so rounding is exact.
-- =============================================================================
CREATE OR REPLACE TABLE customers AS
WITH valid AS (
    SELECT customer_id, invoice_date, invoice_ts, source_sheet, source_row, country, line_revenue
    FROM clean_lines
    WHERE valid_product_line AND NOT missing_customer
),
cancels AS (
    SELECT customer_id, ROUND(SUM(line_revenue), 2) AS cancelled_value     -- negative amounts
    FROM clean_lines
    WHERE counted_cancellation AND NOT missing_customer
    GROUP BY customer_id
),
summary AS (
    SELECT customer_id,
           MIN(invoice_date)                                    AS first_purchase,
           MAX(invoice_date)                                    AS last_purchase,
           COUNT(DISTINCT invoice_date)                         AS purchases,
           ROUND(SUM(line_revenue), 2)                          AS gross_revenue_full,
           arg_min(country, (invoice_ts, source_sheet, source_row)) AS country
    FROM valid GROUP BY customer_id
),
joined AS (
    SELECT s.*,
           COALESCE(c.cancelled_value, 0)                       AS cancelled_value_full,
           ROUND(s.gross_revenue_full + COALESCE(c.cancelled_value, 0), 2) AS net_revenue_full,
           s.first_purchase <= DATE '2010-02-28'                AS warm_up
    FROM summary s LEFT JOIN cancels c USING (customer_id)
)
SELECT *,
       net_revenue_full >= (SELECT quantile_cont(net_revenue_full, 0.99) FROM joined)
                                                                AS largest_customer
FROM joined;
