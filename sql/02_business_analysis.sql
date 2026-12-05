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
  check each result before the next step.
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

-- @step 9: RFM base and cut-offs
-- =============================================================================
-- 9. Recency, frequency and monetary value for customers with a purchase in
--    the RFM window (RFM window and RFM scores rules), and the quintile
--    cut-offs for R and M.
--    recency_days : reference date - last purchase, from the full history
--    frequency    : purchases (customer-days) in the RFM window
--    monetary     : net customer revenue in the RFM window
--    QUANTILE_CONT interpolates between values; scores are then given by
--    comparing each value with the cut-offs, so equal values always share a score.
-- =============================================================================
CREATE OR REPLACE TABLE rfm_base AS
SELECT r.customer_id,
       date_diff('day', c.last_purchase, d.reference_date)  AS recency_days,
       r.purchases                                          AS frequency,
       r.net_revenue                                        AS monetary
FROM customer_window_revenue r
JOIN customers c USING (customer_id)
CROSS JOIN analysis_dates d
WHERE r.time_window = 'RFM window';

CREATE OR REPLACE TABLE rfm_cutoffs AS
SELECT 'recency_days' AS measure,
       quantile_cont(recency_days, 0.2) AS q20, quantile_cont(recency_days, 0.4) AS q40,
       quantile_cont(recency_days, 0.6) AS q60, quantile_cont(recency_days, 0.8) AS q80
FROM rfm_base
UNION ALL
SELECT 'monetary',
       quantile_cont(monetary, 0.2), quantile_cont(monetary, 0.4),
       quantile_cont(monetary, 0.6), quantile_cont(monetary, 0.8)
FROM rfm_base;

-- @step 10: RFM scores and segments
-- =============================================================================
-- 10. One row per customer in the customer table.
--     r_score : 5 when recency <= 20th percentile cut-off ... 1 above the 80th
--     m_score : 1 when monetary <= 20th percentile cut-off ... 5 above the 80th
--     f_score : bands 1, 2, 3-4, 5-9, 10+ purchases -> 1 to 5
--     fm_score: (F + M) / 2 rounded with halves up = (F + M + 1) // 2 in integers
--     segment : RFM segment map in PROJECT_INFO.md, fixed before scoring;
--               customers with no purchase in the RFM window are Lapsed
--     A value equal to a cut-off takes the score below it for M and above it
--     for R (the "<=" in each CASE), applied the same way to every customer.
-- =============================================================================
CREATE OR REPLACE TABLE customer_rfm AS
WITH rc AS (SELECT q20, q40, q60, q80 FROM rfm_cutoffs WHERE measure = 'recency_days'),
     mc AS (SELECT q20, q40, q60, q80 FROM rfm_cutoffs WHERE measure = 'monetary'),
scored AS (
    SELECT b.customer_id, b.frequency, b.monetary,
           CASE WHEN b.recency_days <= rc.q20 THEN 5
                WHEN b.recency_days <= rc.q40 THEN 4
                WHEN b.recency_days <= rc.q60 THEN 3
                WHEN b.recency_days <= rc.q80 THEN 2
                ELSE 1 END                                  AS r_score,
           CASE WHEN b.frequency >= 10 THEN 5
                WHEN b.frequency >= 5  THEN 4
                WHEN b.frequency >= 3  THEN 3
                WHEN b.frequency = 2   THEN 2
                ELSE 1 END                                  AS f_score,
           CASE WHEN b.monetary <= mc.q20 THEN 1
                WHEN b.monetary <= mc.q40 THEN 2
                WHEN b.monetary <= mc.q60 THEN 3
                WHEN b.monetary <= mc.q80 THEN 4
                ELSE 5 END                                  AS m_score
    FROM rfm_base b CROSS JOIN rc CROSS JOIN mc
),
with_fm AS (
    SELECT *, (f_score + m_score + 1) // 2 AS fm_score FROM scored
)
SELECT c.customer_id,
       date_diff('day', c.last_purchase, d.reference_date)  AS recency_days,   -- every customer, for later steps
       s.frequency, s.monetary, s.r_score, s.f_score, s.m_score, s.fm_score,
       CASE WHEN s.customer_id IS NULL                  THEN 'Lapsed'
            WHEN s.r_score >= 4 AND s.fm_score >= 4     THEN 'Champions'
            WHEN s.r_score = 3  AND s.fm_score >= 4     THEN 'Loyal'
            WHEN s.r_score >= 4 AND s.fm_score >= 2     THEN 'Potential loyalists'
            WHEN s.r_score >= 4                         THEN 'Recent, low value'
            WHEN s.r_score = 3                          THEN 'Need attention'
            WHEN s.fm_score >= 4                        THEN 'At risk (high value)'
            ELSE                                             'Hibernating' END AS segment
FROM customers c
LEFT JOIN with_fm s USING (customer_id)
CROSS JOIN analysis_dates d;

-- @step 11: RFM segment summary
-- =============================================================================
-- 11. Customers and revenue per segment, in the order of the segment map.
--     rfm_net_revenue  : net customer revenue in the RFM window (0 for Lapsed)
--     full_net_revenue : net customer revenue over the full period
--     largest_customers: customers flagged in Phase 1 (Largest customers rule)
--     Shares and the minimum-size flag are added in the notebook.
-- =============================================================================
SELECT r.segment,
       CASE r.segment WHEN 'Champions' THEN 1 WHEN 'Loyal' THEN 2 WHEN 'Potential loyalists' THEN 3
                      WHEN 'Recent, low value' THEN 4 WHEN 'Need attention' THEN 5
                      WHEN 'At risk (high value)' THEN 6 WHEN 'Hibernating' THEN 7 ELSE 8 END AS segment_order,
       COUNT(*)                                                     AS customers,
       COUNT(*) FILTER (WHERE c.largest_customer)                   AS largest_customers,
       ROUND(SUM(COALESCE(r.monetary, 0)), 2)                       AS rfm_net_revenue,
       ROUND(SUM(c.net_revenue_full), 2)                            AS full_net_revenue,
       quantile_cont(r.recency_days, 0.5)                           AS median_recency_days,
       quantile_cont(r.frequency, 0.5)                              AS median_frequency
FROM customer_rfm r
JOIN customers c USING (customer_id)
GROUP BY r.segment
ORDER BY segment_order;

-- @step 12: customers per score
-- =============================================================================
-- 12. Customers per R, F, M and FM score (scored customers only). Ties sharing
--     a score make the R and M groups unequal in size.
-- =============================================================================
SELECT 'R' AS score_type, r_score AS score, COUNT(*) AS customers FROM customer_rfm WHERE r_score IS NOT NULL GROUP BY ALL
UNION ALL
SELECT 'F', f_score, COUNT(*) FROM customer_rfm WHERE f_score IS NOT NULL GROUP BY ALL
UNION ALL
SELECT 'M', m_score, COUNT(*) FROM customer_rfm WHERE m_score IS NOT NULL GROUP BY ALL
UNION ALL
SELECT 'FM', fm_score, COUNT(*) FROM customer_rfm WHERE fm_score IS NOT NULL GROUP BY ALL
ORDER BY CASE score_type WHEN 'R' THEN 1 WHEN 'F' THEN 2 WHEN 'M' THEN 3 ELSE 4 END, score;

-- @step 13: R by FM grid
-- =============================================================================
-- 13. Customers in each R x FM cell (scored customers only), the grid the
--     segment map is drawn on.
-- =============================================================================
SELECT r_score, fm_score, COUNT(*) AS customers
FROM customer_rfm
WHERE r_score IS NOT NULL
GROUP BY ALL
ORDER BY r_score DESC, fm_score;

-- @step 14: cohort cells
-- =============================================================================
-- 14. Month-N retention cells (Cohort, Month-N retention, Partial months rules).
--     cohort          : calendar month of first purchase ('YYYY-MM'); customers
--                       whose first purchase is from December 2009 to February
--                       2010 form one 'Warm-up' group (customers active at data
--                       start), with N counted from each customer's own first month
--     months_since    : N, calendar months from the cohort month to the month
--                       of a purchase
--     months_observed : the largest N every member of the cohort has reached by
--                       the last full month; larger N are not created, so those
--                       cells are blank rather than 0%
--     active_customers: cohort customers with a purchase in month N
--     Purchases in a partial month (December 2011) are left out, and customers
--     whose first purchase is in that month have no cells.
-- =============================================================================
CREATE OR REPLACE TABLE cohort_cells AS
WITH bounds AS (
    SELECT CAST(CASE WHEN last_day(last_date) = last_date THEN date_trunc('month', last_date)
                     ELSE date_trunc('month', last_date) - INTERVAL 1 MONTH END AS DATE) AS last_full_month
    FROM analysis_dates
),
members AS (
    SELECT customer_id,
           CAST(date_trunc('month', first_purchase) AS DATE)          AS cohort_month,
           warm_up,
           CASE WHEN warm_up THEN 'Warm-up'
                ELSE strftime(first_purchase, '%Y-%m') END            AS cohort
    FROM customers
),
cohorts AS (
    SELECT cohort,
           bool_or(warm_up)                                           AS warm_up,
           MIN(cohort_month)                                          AS first_cohort_month,
           COUNT(*)                                                   AS cohort_size,
           date_diff('month', MAX(cohort_month), (SELECT last_full_month FROM bounds)) AS months_observed
    FROM members
    GROUP BY cohort
),
activity AS (
    SELECT DISTINCT m.cohort, p.customer_id,
           date_diff('month', m.cohort_month, CAST(date_trunc('month', p.invoice_date) AS DATE)) AS months_since
    FROM purchase_days p
    JOIN members m USING (customer_id)
    WHERE p.invoice_date < (SELECT last_full_month FROM bounds) + INTERVAL 1 MONTH
),
cells AS (
    SELECT c.*, n.months_since
    FROM cohorts c
    CROSS JOIN range(0, 25) n(months_since)
    WHERE n.months_since <= c.months_observed
)
SELECT c.cohort, c.warm_up, c.first_cohort_month, c.cohort_size, c.months_observed, c.months_since,
       COUNT(a.customer_id)                                           AS active_customers
FROM cells c
LEFT JOIN activity a ON a.cohort = c.cohort AND a.months_since = c.months_since
GROUP BY ALL;

-- @step 15: cohort table
-- =============================================================================
-- 15. The cohort cells in display order; rates, Wilson intervals and the
--     minimum-size flag are added in the notebook.
-- =============================================================================
SELECT *
FROM cohort_cells
ORDER BY first_cohort_month, months_since;

-- @step 16: median gaps and the inactivity threshold
-- =============================================================================
-- 16. Inactivity threshold T (Inactivity threshold rule).
--     A gap is the days from one purchase to the customer's next purchase. Only
--     gaps that start before 10 June 2011 (the start of the purchase-model
--     holdout, Calibration and holdout rule) are used; the next purchase may
--     fall up to the last invoice date. Each repeat customer with at least one
--     such gap contributes the median of their gaps, so frequent buyers count
--     once. T is a percentile of these medians, rounded to whole days:
--     90th (main), 75th and 95th (sensitivity checks).
-- =============================================================================
CREATE OR REPLACE TABLE customer_median_gaps AS
WITH ordered AS (
    SELECT customer_id, invoice_date,
           LEAD(invoice_date) OVER (PARTITION BY customer_id ORDER BY invoice_date) AS next_purchase
    FROM purchase_days
),
gaps AS (
    SELECT customer_id, date_diff('day', invoice_date, next_purchase) AS gap_days
    FROM ordered
    WHERE next_purchase IS NOT NULL
      AND invoice_date < DATE '2011-06-10'          -- gap starts before the holdout
)
SELECT customer_id,
       COUNT(*)                          AS gaps,
       quantile_cont(gap_days, 0.5)      AS median_gap_days
FROM gaps
GROUP BY customer_id;

CREATE OR REPLACE TABLE inactivity_thresholds AS
SELECT 75 AS percentile, CAST(ROUND(quantile_cont(median_gap_days, 0.75)) AS INTEGER) AS t_days,
       COUNT(*) AS customers_with_gaps FROM customer_median_gaps
UNION ALL
SELECT 90, CAST(ROUND(quantile_cont(median_gap_days, 0.90)) AS INTEGER), COUNT(*) FROM customer_median_gaps
UNION ALL
SELECT 95, CAST(ROUND(quantile_cont(median_gap_days, 0.95)) AS INTEGER), COUNT(*) FROM customer_median_gaps;

-- @step 17: inactive customers
-- =============================================================================
-- 17. One row per customer and threshold (Inactive customer rule): inactive
--     when recency at the reference date is greater than T. T comes from
--     repeat customers and is applied to every customer, one-time buyers
--     included. The segment and cohort are attached for steps 19 and 20.
-- =============================================================================
CREATE OR REPLACE TABLE customer_inactivity AS
SELECT r.customer_id, r.recency_days, r.segment,
       CASE WHEN c.warm_up THEN 'Warm-up' ELSE strftime(c.first_purchase, '%Y-%m') END AS cohort,
       c.purchases >= 2                                 AS repeat_customer,
       t.percentile, t.t_days,
       r.recency_days > t.t_days                        AS inactive
FROM customer_rfm r
JOIN customers c USING (customer_id)
CROSS JOIN inactivity_thresholds t;

-- @step 18: inactive customer rate
-- =============================================================================
-- 18. Inactive customer rate for all customers, and for repeat and one-time
--     customers, at each threshold. The Wilson interval is added in the notebook.
-- =============================================================================
SELECT percentile, t_days, 'all customers' AS customer_group,
       COUNT(*) AS customers, COUNT(*) FILTER (WHERE inactive) AS inactive_customers
FROM customer_inactivity GROUP BY percentile, t_days
UNION ALL
SELECT percentile, t_days, CASE WHEN repeat_customer THEN 'repeat customers' ELSE 'one-time customers' END,
       COUNT(*), COUNT(*) FILTER (WHERE inactive)
FROM customer_inactivity GROUP BY ALL
ORDER BY percentile, customer_group;

-- @step 19: inactive customers by RFM segment
-- =============================================================================
-- 19. Inactive customer rate per RFM segment at each threshold. Recency drives
--     both R and the inactive flag, so these rates partly restate how the
--     segments were built.
-- =============================================================================
SELECT segment, percentile, t_days,
       COUNT(*) AS customers, COUNT(*) FILTER (WHERE inactive) AS inactive_customers
FROM customer_inactivity
GROUP BY ALL
ORDER BY segment, percentile;

-- @step 20: inactive customers by cohort
-- =============================================================================
-- 20. Inactive customer rate per cohort at each threshold.
-- =============================================================================
SELECT cohort, percentile, t_days,
       COUNT(*) AS customers, COUNT(*) FILTER (WHERE inactive) AS inactive_customers
FROM customer_inactivity
GROUP BY ALL
ORDER BY cohort, percentile;

-- =============================================================================
-- Related Documentation
-- =============================================================================
-- PROJECT_INFO.md (Analysis Rules)
-- docs/phase_02_business_analysis.md
-- docs/data_dictionary.md
-- docs/assumption_register.md
