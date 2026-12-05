/*
===============================================================================
Project      : Online Retail CRM Analytics: Segmentation, Retention & Customer Value
Repository   : online-retail-crm-analytics
Author       : Taofeek Salami
Date Created : 2026-12-04
Last Updated : 2026-12-05

Phase        : Phase 2 - Business Analysis
Purpose      : Describe the customer base: KPI baseline, revenue concentration,
               RFM segments, cohort retention and inactivity.
Status       : Draft

Business Question
-----------------
Which customers should the CRM team protect, win back or leave alone, and how
much of the revenue base sits with customers who are probably no longer active?

Notes
-----
- Engine: DuckDB. The database file is data/processed/online_retail.duckdb,
  opened from notebooks/03_business_analysis.ipynb, so there is no USE statement.
- Reads clean_lines and customers, built in Phase 1 by sql/01_data_preparation.sql.
- Every rule cited below is in PROJECT_INFO.md -> Analysis Rules.
- The script runs in steps, separated by "-- @step" lines, so the notebook can
  check each result before the next step. Steps for RFM, cohorts and
  inactivity are added as each group of Phase 2 is agreed.
- Tables created here hold Customer IDs and stay in the database; only
  aggregates are written to outputs/.

===============================================================================
*/

-- @step 1: analysis dates and purchase days
-- =============================================================================
-- 1. Dates every later step uses, and one row per purchase.
--    reference_date : the day after the last invoice date (Reference date rule)
--    rfm_start      : reference_date - 365 days; the RFM window runs from
--                     rfm_start to reference_date - 1 (RFM window rule)
--    purchase_days  : one row per customer-day with a valid product line
--                     (Purchase rule), with its gross value
--    cancellation_days : counted cancellations per customer-day, each on its
--                     own date (Net customer revenue rule)
-- =============================================================================
CREATE OR REPLACE TABLE analysis_dates AS
SELECT MIN(invoice_date)                                              AS first_date,
       MAX(invoice_date)                                              AS last_date,
       CAST(MAX(invoice_date) + INTERVAL 1 DAY AS DATE)               AS reference_date,
       CAST(MAX(invoice_date) + INTERVAL 1 DAY - INTERVAL 365 DAY AS DATE) AS rfm_start
FROM clean_lines;

CREATE OR REPLACE TABLE purchase_days AS
SELECT customer_id, invoice_date, ROUND(SUM(line_revenue), 2) AS purchase_value
FROM clean_lines
WHERE valid_product_line AND NOT missing_customer
GROUP BY customer_id, invoice_date;

CREATE OR REPLACE TABLE cancellation_days AS
SELECT customer_id, invoice_date, ROUND(SUM(line_revenue), 2) AS cancelled_value   -- negative
FROM clean_lines
WHERE counted_cancellation AND NOT missing_customer
GROUP BY customer_id, invoice_date;

-- @step 2: customer revenue by window
-- =============================================================================
-- 2. One row per customer and window, for customers with at least one purchase
--    in the window (the denominator of Repeat customer rate and Revenue per
--    customer). Windows: full period, and the RFM window.
--    Cancellations by customers with no purchase in the window are kept out of
--    net customer revenue and counted in window_orphan_cancellations, so the
--    amount left out is visible.
-- =============================================================================
CREATE OR REPLACE TABLE time_windows AS
SELECT 'full period' AS time_window, first_date AS start_date, reference_date AS end_date   -- end exclusive
FROM analysis_dates
UNION ALL
SELECT 'RFM window', rfm_start, reference_date
FROM analysis_dates;

CREATE OR REPLACE TABLE customer_window_revenue AS
WITH bought AS (
    SELECT w.time_window, p.customer_id,
           COUNT(*)                          AS purchases,
           ROUND(SUM(p.purchase_value), 2)   AS gross_revenue
    FROM time_windows w
    JOIN purchase_days p ON p.invoice_date >= w.start_date AND p.invoice_date < w.end_date
    GROUP BY ALL
),
cancelled AS (
    SELECT w.time_window, c.customer_id, ROUND(SUM(c.cancelled_value), 2) AS cancelled_value
    FROM time_windows w
    JOIN cancellation_days c ON c.invoice_date >= w.start_date AND c.invoice_date < w.end_date
    GROUP BY ALL
)
SELECT b.time_window, b.customer_id, b.purchases, b.gross_revenue,
       COALESCE(c.cancelled_value, 0)                               AS cancelled_value,
       ROUND(b.gross_revenue + COALESCE(c.cancelled_value, 0), 2)   AS net_revenue
FROM bought b
LEFT JOIN cancelled c USING (time_window, customer_id);

CREATE OR REPLACE TABLE window_orphan_cancellations AS
SELECT w.time_window,
       COUNT(DISTINCT c.customer_id)        AS customers,
       ROUND(SUM(c.cancelled_value), 2)     AS cancelled_value
FROM time_windows w
JOIN cancellation_days c ON c.invoice_date >= w.start_date AND c.invoice_date < w.end_date
WHERE NOT EXISTS (SELECT 1 FROM customer_window_revenue r
                  WHERE r.time_window = w.time_window AND r.customer_id = c.customer_id)
GROUP BY w.time_window;

-- @step 3: KPI baseline by window
-- =============================================================================
-- 3. Customers, purchases, repeat customers, revenue and revenue per customer
--    for each window (Repeat customer rate, Revenue per customer rules).
--    The Wilson interval for the repeat customer rate is added in the notebook.
-- =============================================================================
SELECT r.time_window,
       COUNT(*)                                                     AS customers,
       CAST(SUM(r.purchases) AS BIGINT)                             AS purchases,
       COUNT(*) FILTER (WHERE r.purchases >= 2)                     AS repeat_customers,
       ROUND(SUM(r.gross_revenue), 2)                               AS gross_revenue,
       ROUND(SUM(r.cancelled_value), 2)                             AS cancelled_value,
       ROUND(SUM(r.net_revenue), 2)                                 AS net_customer_revenue,
       ROUND(SUM(r.net_revenue) / COUNT(*), 2)                      AS revenue_per_customer,
       COALESCE(MAX(o.customers), 0)                                AS orphan_cancellation_customers,
       COALESCE(MAX(o.cancelled_value), 0)                          AS orphan_cancelled_value
FROM customer_window_revenue r
LEFT JOIN window_orphan_cancellations o USING (time_window)
GROUP BY r.time_window
ORDER BY CASE r.time_window WHEN 'full period' THEN 1 ELSE 2 END;

-- @step 4: KPI baseline by month
-- =============================================================================
-- 4. One row per calendar month.
--    active_customers  : customers with a purchase in the month (distinct; never
--                        summed across months)
--    new_customers     : active customers whose first purchase is in the month
--    average_purchase_value : customer product revenue / purchases (Average
--                        purchase value (monthly) rule)
--    no_id_product_revenue, non_product_revenue : business totals outside the
--                        customer metrics (Customer population, Non-product
--                        revenue rules)
--    partial_month     : month not fully covered by the data (Partial months rule)
-- =============================================================================
WITH customer_months AS (
    SELECT CAST(date_trunc('month', p.invoice_date) AS DATE)       AS month,
           COUNT(DISTINCT p.customer_id)                            AS active_customers,
           COUNT(DISTINCT p.customer_id) FILTER (
               WHERE date_trunc('month', c.first_purchase) = date_trunc('month', p.invoice_date)
           )                                                        AS new_customers,
           COUNT(*)                                                 AS purchases,
           ROUND(SUM(p.purchase_value), 2)                          AS customer_product_revenue
    FROM purchase_days p
    JOIN customers c USING (customer_id)
    GROUP BY 1
),
business_months AS (
    SELECT CAST(date_trunc('month', invoice_date) AS DATE)          AS month,
           ROUND(SUM(line_revenue) FILTER (WHERE valid_product_line AND missing_customer), 2)
                                                                    AS no_id_product_revenue,
           ROUND(SUM(line_revenue) FILTER (WHERE non_product AND NOT overlap_copy
                                             AND NOT duplicate_copy AND NOT reversed), 2)
                                                                    AS non_product_revenue
    FROM clean_lines
    GROUP BY 1
)
SELECT m.month,
       m.active_customers,
       m.new_customers,
       m.active_customers - m.new_customers                         AS returning_customers,
       m.purchases,
       m.customer_product_revenue,
       ROUND(m.customer_product_revenue / m.purchases, 2)           AS average_purchase_value,
       COALESCE(b.no_id_product_revenue, 0)                         AS no_id_product_revenue,
       COALESCE(b.non_product_revenue, 0)                           AS non_product_revenue,
       m.month < d.first_date OR last_day(m.month) > d.last_date    AS partial_month
FROM customer_months m
LEFT JOIN business_months b USING (month)
CROSS JOIN analysis_dates d
ORDER BY m.month;

-- @step 5: revenue concentration
-- =============================================================================
-- 5. Share of net customer revenue held by the top 1%, 10% and 20% of
--    customers, in each window. Customers are ranked by net revenue, ties
--    broken by Customer ID so the same customers are counted every run; the
--    top x% is the first CEIL(customers * x / 100) of them, computed in whole
--    numbers so a float such as 584.0000001 cannot add a customer. The total includes
--    customers with zero or negative net revenue.
-- =============================================================================
WITH ranked AS (
    SELECT time_window, net_revenue,
           ROW_NUMBER() OVER (PARTITION BY time_window ORDER BY net_revenue DESC, customer_id) AS customer_rank,
           COUNT(*)         OVER (PARTITION BY time_window)                                    AS customers,
           SUM(net_revenue) OVER (PARTITION BY time_window)                                    AS total_net_revenue
    FROM customer_window_revenue
),
tops AS (
    SELECT * FROM (VALUES (1), (10), (20)) t(top_percent)
)
SELECT r.time_window,
       t.top_percent,
       COUNT(*)                                                     AS top_customers,
       MAX(r.customers)                                             AS customers,
       ROUND(SUM(r.net_revenue), 2)                                 AS top_net_revenue,
       ROUND(MAX(r.total_net_revenue), 2)                           AS total_net_revenue,
       SUM(r.net_revenue) / MAX(r.total_net_revenue)                AS revenue_share
FROM ranked r
JOIN tops t ON r.customer_rank <= (r.customers * t.top_percent + 99) // 100    -- integer ceiling
GROUP BY r.time_window, t.top_percent
ORDER BY CASE r.time_window WHEN 'full period' THEN 1 ELSE 2 END, t.top_percent;

-- @step 6: concentration curve
-- =============================================================================
-- 6. Cumulative share of customers against cumulative share of net customer
--    revenue (a Lorenz curve), one point per percentile of customers, full
--    period. Aggregated to 100 rows, so no customer can be identified.
-- =============================================================================
WITH ranked AS (
    SELECT net_revenue,
           ROW_NUMBER() OVER (ORDER BY net_revenue DESC, customer_id) AS customer_rank,
           COUNT(*)         OVER ()                                    AS customers,
           SUM(net_revenue) OVER ()                                    AS total_net_revenue
    FROM customer_window_revenue
    WHERE time_window = 'full period'
),
cumulative AS (
    SELECT customer_rank, customers, total_net_revenue,
           SUM(net_revenue) OVER (ORDER BY customer_rank) AS cumulative_net_revenue
    FROM ranked
)
SELECT (100 * customer_rank + customers - 1) // customers           AS customer_percentile,   -- integer ceiling
       MAX(customer_rank)                                           AS customers_to_here,
       ROUND(arg_max(cumulative_net_revenue, customer_rank), 2)     AS cumulative_net_revenue,   -- at the last customer of the percentile
       ROUND(MAX(total_net_revenue), 2)                             AS total_net_revenue
FROM cumulative
GROUP BY 1
ORDER BY 1;

-- @step 7: lines with and without a Customer ID
-- =============================================================================
-- 7. Lines and revenue by role and Customer ID, for the business totals
--    (Customer population, Non-product revenue rules). Copies and reversed
--    pairs are left out, as in every metric.
-- =============================================================================
SELECT CASE WHEN valid_product_line   THEN '1 valid product line'
            WHEN counted_cancellation THEN '2 counted cancellation'
            ELSE                           '3 not a product' END   AS line_group,
       CASE WHEN missing_customer THEN 'no Customer ID' ELSE 'with Customer ID' END AS customer,
       COUNT(*)                                                     AS lines,
       ROUND(SUM(line_revenue), 2)                                  AS revenue
FROM clean_lines
WHERE valid_product_line
   OR counted_cancellation
   OR (non_product AND NOT overlap_copy AND NOT duplicate_copy AND NOT reversed)
GROUP BY ALL
ORDER BY line_group, customer;

-- @step 8: customers by country
-- =============================================================================
-- 8. Customers and net customer revenue by country, full period (Customer
--    country rule). Descriptive only; countries under the minimum reporting
--    size (100 customers) are flagged in the notebook.
-- =============================================================================
SELECT country,
       COUNT(*)                                                     AS customers,
       ROUND(SUM(net_revenue_full), 2)                              AS net_customer_revenue
FROM customers
GROUP BY country
ORDER BY customers DESC, country;

-- =============================================================================
-- Related Documentation
-- =============================================================================
-- PROJECT_INFO.md (Analysis Rules)
-- docs/phase_02_business_analysis.md
-- docs/data_dictionary.md
-- docs/assumption_register.md
