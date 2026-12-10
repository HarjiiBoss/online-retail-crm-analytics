/*
===============================================================================
Project      : Online Retail CRM Analytics: Segmentation, Retention & Customer Value
Repository   : online-retail-crm-analytics
Author       : Taofeek Salami
Date Created : 2026-12-05
Last Updated : 2026-12-05

Phase        : Phase 4 - Advanced Analytics & Modelling
Purpose      : Build the inputs for the purchase and spend models, the value-risk
               grid and the clustering, from the Phase 2 tables.
Status       : Final

Business Question
-----------------
Which customers should the CRM team protect, win back or leave alone, and how
much of the revenue base sits with customers who are probably no longer active?

Notes
-----
- Engine: DuckDB. The database file is data/processed/online_retail.duckdb,
  opened from notebooks/04_modelling.ipynb, so there is no USE statement.
- Reads purchase_days, customers and analysis_dates (Phases 1 and 2).
- Model inputs are in days and counted in purchases (customer-days):
    frequency = repeat purchases (purchases - 1)
    recency   = days from first to last purchase (t_x)
    T         = days from first purchase to the observation date
  The observation date is the day after a period's last date, the same
  convention as the Reference date rule.
- The script runs in steps, separated by "-- @step" lines, so the notebook
  can check each result before the next step.
- Tables created here hold Customer IDs and stay in the database; only
  aggregates are written to outputs/.

===============================================================================
*/

-- @step 1: model periods
-- =============================================================================
-- 1. Calibration and holdout periods (Calibration and holdout rule).
--    calibration_end : 10 June 2011, the observation date for the calibration
--                      fit (calibration runs 1 December 2009 to 9 June 2011)
--    holdout_end     : the reference date, 10 December 2011 (holdout runs
--                      10 June to 9 December 2011, end exclusive)
-- =============================================================================
CREATE OR REPLACE TABLE model_periods AS
SELECT d.first_date                                   AS calibration_start,
       DATE '2011-06-10'                              AS calibration_end,
       d.reference_date                               AS holdout_end,
       date_diff('day', DATE '2011-06-10', d.reference_date) AS holdout_days
FROM analysis_dates d;

-- @step 2: calibration summary
-- =============================================================================
-- 2. One row per customer whose first purchase falls in the calibration period
--    (the customers the holdout check covers), with the model inputs measured
--    on calibration purchases only, and their purchases in the holdout.
-- =============================================================================
CREATE OR REPLACE TABLE model_calibration AS
WITH calibration AS (
    SELECT p.customer_id,
           MIN(p.invoice_date)                        AS first_purchase,
           MAX(p.invoice_date)                        AS last_purchase,
           COUNT(*)                                   AS purchases
    FROM purchase_days p
    CROSS JOIN model_periods m
    WHERE p.invoice_date < m.calibration_end
    GROUP BY p.customer_id
),
holdout AS (
    SELECT p.customer_id, COUNT(*) AS holdout_purchases
    FROM purchase_days p
    CROSS JOIN model_periods m
    WHERE p.invoice_date >= m.calibration_end AND p.invoice_date < m.holdout_end
    GROUP BY p.customer_id
)
SELECT c.customer_id,
       c.purchases - 1                                         AS frequency,
       date_diff('day', c.first_purchase, c.last_purchase)     AS recency,
       date_diff('day', c.first_purchase, m.calibration_end)   AS T,
       COALESCE(h.holdout_purchases, 0)                        AS holdout_purchases,
       k.warm_up,
       k.largest_customer
FROM calibration c
CROSS JOIN model_periods m
LEFT JOIN holdout h USING (customer_id)
JOIN customers k USING (customer_id);

-- @step 3: calibration summary check
-- =============================================================================
-- 3. Totals for the notebook's reconciliation with purchase_days.
-- =============================================================================
SELECT COUNT(*)                                         AS customers,
       SUM(frequency + 1)                               AS calibration_purchases,
       SUM(holdout_purchases)                           AS holdout_purchases,
       COUNT(*) FILTER (WHERE frequency = 0)            AS one_time_in_calibration,
       MIN(T)                                           AS min_T,
       MAX(T)                                           AS max_T,
       COUNT(*) FILTER (WHERE recency > T)              AS recency_above_T
FROM model_calibration;

-- @step 4: full-period inputs
-- =============================================================================
-- 4. One row per customer (5,839) with the model inputs over the full period,
--    as of the reference date (Calibration and holdout rule: final scores
--    come from a refit on the full period). T is measured to the reference
--    date, 10 December 2011. The segment, the inactive flag at T (90th
--    percentile) and the value-risk grid fields are attached for later steps.
--    in_grid_population: a purchase in the RFM window and net customer
--    revenue above zero in it (Value-risk grid population rule)
-- =============================================================================
CREATE OR REPLACE TABLE model_full AS
SELECT c.customer_id,
       c.purchases - 1                                         AS frequency,
       date_diff('day', c.first_purchase, c.last_purchase)     AS recency,
       date_diff('day', c.first_purchase, d.reference_date)    AS T,
       c.warm_up,
       c.largest_customer,
       r.segment,
       i.inactive                                              AS inactive_t90,
       COALESCE(w.net_revenue, 0)                              AS rfm_net_revenue,
       COALESCE(w.net_revenue, 0) > 0                          AS in_grid_population
FROM customers c
CROSS JOIN analysis_dates d
JOIN customer_rfm r USING (customer_id)
JOIN customer_inactivity i ON i.customer_id = c.customer_id AND i.percentile = 90
LEFT JOIN customer_window_revenue w ON w.customer_id = c.customer_id AND w.time_window = 'RFM window';

-- @step 5: full-period inputs check
-- =============================================================================
-- 5. Totals for the notebook's reconciliation with the Phase 2 tables.
-- =============================================================================
SELECT COUNT(*)                                         AS customers,
       SUM(frequency + 1)                               AS purchases,
       COUNT(*) FILTER (WHERE frequency = 0)            AS one_time_customers,
       COUNT(*) FILTER (WHERE inactive_t90)             AS inactive_t90,
       COUNT(*) FILTER (WHERE in_grid_population)       AS grid_population,
       COUNT(*) FILTER (WHERE recency > T)              AS recency_above_T,
       MIN(T)                                           AS min_T
FROM model_full;

-- @step 6: repeat order values
-- =============================================================================
-- 6. Average repeat order value per customer (Gamma-Gamma check, Order value
--    rules). An order value is the gross value of one purchase (customer-day);
--    a repeat order is every purchase after the customer's first. Computed
--    for the calibration period (the correlation check) and the full period
--    (the Gamma-Gamma fit for customer value).
-- =============================================================================
CREATE OR REPLACE TABLE customer_order_values AS
WITH numbered AS (
    SELECT customer_id, invoice_date, purchase_value,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY invoice_date) AS purchase_number
    FROM purchase_days
)
SELECT customer_id,
       COUNT(*) FILTER (WHERE purchase_number > 1 AND invoice_date < DATE '2011-06-10')            AS calibration_repeats,
       AVG(purchase_value) FILTER (WHERE purchase_number > 1 AND invoice_date < DATE '2011-06-10') AS calibration_avg_repeat_value,
       COUNT(*) FILTER (WHERE purchase_number > 1)                                                 AS repeats,
       AVG(purchase_value) FILTER (WHERE purchase_number > 1)                                      AS avg_repeat_value
FROM numbered
GROUP BY customer_id;

-- @step 7: value-risk grid
-- =============================================================================
-- 7. One row per customer in the grid population (Value-risk grid population,
--    axes and cut-offs rules): a purchase in the RFM window and net customer
--    revenue above zero in it.
--    risk            : 1 - P(alive) at the reference date (full-period MBG/NBD)
--    high_risk       : P(alive) below 0.5
--    high_value      : the top 20% by net customer revenue in the RFM window,
--                      ranked with Customer ID as the tie-break; the first
--                      CEIL(customers * 20 / 100), computed in whole numbers
--    revenue_at_risk : (1 - P(alive)) x net customer revenue in the RFM window
--                      (Revenue at risk rule)
--    Reads customer_model_scores, written by notebooks/04_modelling.ipynb before this step.
-- =============================================================================
CREATE OR REPLACE TABLE value_risk_grid AS
WITH population AS (
    SELECT m.customer_id, m.segment, m.rfm_net_revenue, s.p_alive
    FROM model_full m
    JOIN customer_model_scores s USING (customer_id)
    WHERE m.in_grid_population
),
ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (ORDER BY rfm_net_revenue DESC, customer_id) AS value_rank,
           COUNT(*) OVER ()                                               AS customers
    FROM population
)
SELECT customer_id, segment, rfm_net_revenue, p_alive,
       1 - p_alive                                          AS risk,
       p_alive < 0.5                                        AS high_risk,
       value_rank <= (customers * 20 + 99) // 100           AS high_value,
       (1 - p_alive) * rfm_net_revenue                      AS revenue_at_risk
FROM ranked;

-- @step 8: who is in and out of the grid
-- =============================================================================
-- 8. Every customer accounted for: the grid population, Lapsed customers (no
--    purchase in the RFM window, a separate group) and customers with zero or
--    negative net revenue in the window (counted and left out).
-- =============================================================================
SELECT CASE WHEN segment = 'Lapsed'      THEN '2 Lapsed (no purchase in the RFM window)'
            WHEN in_grid_population      THEN '1 grid population'
            ELSE                              '3 zero or negative net revenue in the RFM window' END AS customer_group,
       COUNT(*)                                             AS customers,
       ROUND(SUM(rfm_net_revenue), 2)                       AS rfm_net_revenue
FROM model_full
GROUP BY 1
ORDER BY 1;

-- @step 9: clustering features
-- =============================================================================
-- 9. One row per customer in the clustering population, which is the grid
--    population (Clustering population rule), with the four features in
--    original units (Clustering features rule):
--    purchases           : purchases (customer-days) in the RFM window
--    average_order_value : mean gross order value over all purchases in the
--                          RFM window (not the repeat-only Gamma-Gamma input)
--    recency_days        : days from the last purchase to the reference date
--    tenure_days         : days from the first purchase in the data to the
--                          reference date
--    log1p and standardising are done in the notebook.
-- =============================================================================
CREATE OR REPLACE TABLE clustering_features AS
SELECT g.customer_id,
       b.frequency                                              AS purchases,
       AVG(p.purchase_value)                                    AS average_order_value,
       b.recency_days,
       date_diff('day', c.first_purchase, d.reference_date)     AS tenure_days,
       g.rfm_net_revenue,
       g.segment
FROM value_risk_grid g
JOIN rfm_base b USING (customer_id)
JOIN customers c USING (customer_id)
CROSS JOIN analysis_dates d
JOIN purchase_days p ON p.customer_id = g.customer_id
                    AND p.invoice_date >= d.rfm_start AND p.invoice_date < d.reference_date
GROUP BY g.customer_id, b.frequency, b.recency_days, c.first_purchase, d.reference_date, g.rfm_net_revenue, g.segment;

-- @step 10: invoice-based purchases
-- =============================================================================
-- 10. Sensitivity check for A-004 (Purchase rule: purchases counted as
--     non-cancelled invoices). One row per customer and sale invoice with at
--     least one valid product line, dated by the invoice's day. Several
--     invoices on one day count as several purchases, with gaps of 0 days.
-- =============================================================================
CREATE OR REPLACE TABLE invoice_purchases AS
SELECT customer_id, invoice, MIN(invoice_date) AS invoice_date
FROM clean_lines
WHERE valid_product_line AND NOT missing_customer
GROUP BY customer_id, invoice;

-- @step 11: invoice-based model inputs
-- =============================================================================
-- 11. The model inputs of steps 2 and 4, counted in invoices: calibration
--     inputs with holdout invoices, and full-period inputs to the reference
--     date. Same customers, periods and observation dates.
-- =============================================================================
CREATE OR REPLACE TABLE invoice_model_calibration AS
WITH calibration AS (
    SELECT i.customer_id, MIN(i.invoice_date) AS first_purchase, MAX(i.invoice_date) AS last_purchase,
           COUNT(*) AS purchases
    FROM invoice_purchases i CROSS JOIN model_periods m
    WHERE i.invoice_date < m.calibration_end
    GROUP BY i.customer_id
),
holdout AS (
    SELECT i.customer_id, COUNT(*) AS holdout_purchases
    FROM invoice_purchases i CROSS JOIN model_periods m
    WHERE i.invoice_date >= m.calibration_end AND i.invoice_date < m.holdout_end
    GROUP BY i.customer_id
)
SELECT c.customer_id,
       c.purchases - 1                                         AS frequency,
       date_diff('day', c.first_purchase, c.last_purchase)     AS recency,
       date_diff('day', c.first_purchase, m.calibration_end)   AS T,
       COALESCE(h.holdout_purchases, 0)                        AS holdout_purchases
FROM calibration c
CROSS JOIN model_periods m
LEFT JOIN holdout h USING (customer_id);

CREATE OR REPLACE TABLE invoice_model_full AS
SELECT i.customer_id,
       COUNT(*) - 1                                                    AS frequency,
       date_diff('day', MIN(i.invoice_date), MAX(i.invoice_date))      AS recency,
       date_diff('day', MIN(i.invoice_date), ANY_VALUE(d.reference_date)) AS T
FROM invoice_purchases i
CROSS JOIN analysis_dates d
GROUP BY i.customer_id;

-- =============================================================================
-- Related Documentation
-- =============================================================================
-- PROJECT_INFO.md (Analysis Rules)
-- docs/phase_03_method_selection.md (methods and validation plan)
-- docs/phase_04_advanced_analysis.md
-- docs/data_dictionary.md
