# Data Dictionary

Reference for every column in the project tables. Updated whenever a variable is added or changed.

# Dataset Information

| Field | Value |
|--------|-------|
| Project | Online Retail CRM Analytics: Segmentation, Retention & Customer Value |
| Dataset | UCI Online Retail II, `online_retail_II.xlsx` |
| Source | [UCI Machine Learning Repository, dataset 502](https://archive.ics.uci.edu/dataset/502/online+retail+ii) |
| Owner | UCI Machine Learning Repository (CC BY 4.0) |
| Version | SHA-256 `bcbe73b35f5b7babf197fb0cb983a11f5d9ff929078d4aa53d171b1f2df2e980` |
| Extraction Date | 29 October 2026 (download) |
| Currency / Units | Pounds sterling according to the documentation (A-002); quantities in units |
| Last Updated | 2026-12-05 |

---

# Dataset Summary

Three tables in `data/processed/online_retail.duckdb`, built by `notebooks/01_data_loading.ipynb` and `notebooks/02_cleaning_eda.ipynb` with `sql/01_data_preparation.sql`:

- `raw_lines`: one row per invoice line as read from the file, every value as text, 1,067,371 rows.
- `clean_lines`: the same 1,067,371 rows, typed and flagged. Later phases read this table.
- `customers`: one row per customer with at least one valid purchase, 5,839 rows.

A supporting table, `reversed_pair_lines`, lists the two lines of each reversed pair.

Phase 2 tables, built by `notebooks/03_business_analysis.ipynb` with `sql/02_business_analysis.sql` (they hold Customer IDs and stay in the database):

- `analysis_dates`: one row; first and last invoice dates, the reference date (10 December 2011) and the RFM window start (10 December 2010).
- `purchase_days`: one row per purchase (customer-day with a valid product line) and its gross value, 32,717 rows.
- `cancellation_days`: counted cancellations per customer-day, negative values.
- `time_windows`: the full period and the RFM window, each with a start date and an exclusive end date.
- `customer_window_revenue`: one row per customer and window for customers with a purchase in the window: purchases, gross revenue, cancelled value and net revenue.
- `window_orphan_cancellations`: per window, cancellations by customers with no purchase in that window.
- `rfm_base`: one row per customer with a purchase in the RFM window: recency in days (full history), frequency and monetary value in the window, 4,250 rows.
- `rfm_cutoffs`: the 20th, 40th, 60th and 80th percentile cut-offs for recency and monetary value.
- `customer_rfm`: one row per customer (5,839): recency in days, frequency, monetary value, R, F, M and FM scores (empty for Lapsed) and segment.
- `cohort_cells`: one row per cohort and month since first purchase that the whole cohort has reached: cohort, warm-up flag, cohort size, months observed and active customers.
- `customer_median_gaps`: one row per repeat customer with a gap starting before 10 June 2011: number of such gaps and their median in days, 3,755 rows.
- `inactivity_thresholds`: T at the 75th, 90th and 95th percentiles of the median gaps, in whole days.
- `customer_inactivity`: one row per customer and threshold: recency, segment, cohort, repeat flag, T and the inactive flag.

Phase 4 tables, built by `notebooks/04_modelling.ipynb` with `sql/04_modelling.sql` (they hold Customer IDs and stay in the database):

- `model_periods`: calibration start and end (10 June 2011, the observation date), holdout end (the reference date) and holdout length (183 days).
- `model_calibration`: one row per customer first seen in the calibration period (4,935): frequency (repeat purchases), recency and T in days, holdout purchases, warm-up and largest-customer flags.
- `model_full`: one row per customer (5,839): frequency, recency and T to the reference date, segment, inactive flag at T, net revenue in the RFM window and the grid-population flag.
- `customer_model_scores`: P(alive) under MBG/NBD and BG/NBD, and expected purchases over 26 weeks, per customer.
- `customer_order_values`: repeat purchases and average repeat order value, for the calibration period and the full period.
- `customer_value`: expected order value and customer value over 26 weeks, per customer.
- `value_risk_grid`: one row per grid customer (4,247): net revenue in the RFM window, P(alive), risk, high-risk and high-value flags, revenue at risk.
- `clustering_features`: purchases, average order value, recency and tenure for the grid customers, with net revenue and segment.
- `invoice_purchases`, `invoice_model_calibration`, `invoice_model_full`: the invoice-based sensitivity check's purchases and model inputs.

---

# Variable Dictionary

| Variable | Data Type | Business Meaning | Valid Values / Units | Missingness | Cleaning Decisions | Notes |
|----------|-----------|------------------|----------------------|-------------|--------------------|------|
| `source_sheet` | VARCHAR | Sheet of the source file | Year 2009-2010, Year 2010-2011 | None | — | Added at load |
| `source_row` | BIGINT | Excel row number in its sheet | 2 onwards | None | — | Added at load; with `source_sheet`, identifies a line |
| `invoice` | VARCHAR | Invoice number (source: Invoice; UCI: InvoiceNo) | Six digits, or "C" or "A" plus six digits | None | — | — |
| `stock_code` | VARCHAR | Product code (source: StockCode) | Five digits, five digits plus letters, or a listed other code | None | Trimmed of spaces | Non-product codes listed in the cleaning log |
| `description` | VARCHAR | Product name | Text | 4,382 lines | Kept as missing | Not used in any metric |
| `quantity` | BIGINT | Units on the line | Negative on cancellations | None | Typed | — |
| `invoice_ts` | TIMESTAMP | Date and time of the invoice (source: InvoiceDate) | 2009-12-01 07:45 to 2011-12-09 12:50 | None | Parsed with an explicit format | — |
| `invoice_date` | DATE | Calendar date of `invoice_ts` | — | None | — | A purchase is a customer-day |
| `price` | DOUBLE | Price per unit (source: Price; UCI: UnitPrice) | GBP | None | Typed | Zero on 6,151 product lines |
| `customer_id` | BIGINT | Customer (source: Customer ID) | Five-digit number | 243,007 lines (22.77%) | Kept as missing | — |
| `country` | VARCHAR | Customer's country on the line | 43 values | None | — | The customer table takes the first purchase's country |

---

# Engineered Variables

| Variable | Data Type | Business Objective | Creation Logic | Interpretation | Assumptions | Limitations |
|----------|-----------|--------------------|----------------|----------------|-------------|-------------|
| `invoice_type` | VARCHAR | Separate sales from cancellations | "cancellation" if the invoice starts with C, "adjustment" if A, otherwise "sale" | — | The documented C prefix marks a cancellation | "A" is undocumented; all six are bad-debt adjustments |
| `line_revenue` | DOUBLE | Value of the line | `quantity × price` | Negative on cancellations | Prices in GBP (A-002) | Revenue, not margin |
| `missing_customer` | BOOLEAN | Mark lines that cannot be linked to a customer | `customer_id IS NULL` | — | — | — |
| `non_product` | BOOLEAN | Mark codes that are not goods | Code on the cleaning-log list, or a `gift_0001_` code | — | — | — |
| `overlap_copy` | BOOLEAN | Mark the second copy of 1 to 9 December 2010 | 2009-2010 sheet and `invoice_date` from 2010-12-01 to 2010-12-09 | — | The two copies are identical (checked) | — |
| `duplicate_copy` | BOOLEAN | Mark exact repeats within a sheet | Row number above 1 within a group of identical lines, by sheet | — | Repeats are export repeats (a judgement) | — |
| `reversed` | BOOLEAN | Mark purchases cancelled in full and their cancellations | Stack pairing per customer, code, quantity and price (to a tenth of a penny) | — | A-010 | Partial cancellations and cancellations at a different price are not paired |
| `valid_product_line` | BOOLEAN | A line that counts as goods bought | Sale, product, quantity > 0, price > 0, not a copy, not reversed | Purchases, order values and revenue use these lines | — | — |
| `counted_cancellation` | BOOLEAN | A cancellation subtracted in net customer revenue | Cancellation, product, not a copy, not reversed | — | — | — |
| `customers.first_purchase`, `last_purchase` | DATE | Customer's first and last purchase | Min and max `invoice_date` of valid product lines | — | A-005 | Before December 2009 unknown |
| `customers.purchases` | BIGINT | Buying occasions | Distinct `invoice_date` of valid product lines | Full period | A-004 | — |
| `customers.gross_revenue_full`, `cancelled_value_full`, `net_revenue_full` | DOUBLE | Customer value over the full period | Sum of valid line revenue; sum of counted cancellations (negative); their total | GBP | — | Full period; windows are applied in later phases |
| `customers.country` | VARCHAR | Customer's country | Country of the first valid product line | — | — | 13 customers have lines in two countries |
| `customers.warm_up` | BOOLEAN | Customers who may predate the data | First purchase on or before 2010-02-28 | — | A-005 | — |
| `customers.largest_customer` | BOOLEAN | Top 1% by net revenue | `net_revenue_full` at or above its 99th percentile (ties included) | 59 customers | — | — |

---

# Categorical Variables

| Variable | Categories | Notes |
|----------|------------|------|
| `invoice_type` | sale, cancellation, adjustment | adjustment = the six "A" invoices |
| `source_sheet` | Year 2009-2010, Year 2010-2011 | — |

---

# Date & Time Variables

| Variable | Format | Time Zone | Description |
|----------|--------|-----------|-------------|
| `invoice_ts` | Timestamp, parsed from `%Y-%m-%d %H:%M:%S` | Not stated in the documentation; kept as recorded | Invoice date and time |
| `invoice_date` | Date | As above | Calendar day of the invoice |

---

# Target Variable

None. The data records no outcome; inactivity and P(alive) are defined in PROJECT_INFO.md → Analysis Rules.

---

# Primary Business Metrics

Defined in [PROJECT_INFO.md](../PROJECT_INFO.md) → Planned Success Metrics.

---

# Data Quality Notes

Recorded in [cleaning_log.md](cleaning_log.md).

The two sheets overlap on 1 to 9 December 2010, exact repeats occur within each sheet, 63 stock codes fall outside the documented pattern and 22.77% of lines have no Customer ID; each is handled by a flag described in the cleaning log.

---

# Variable Relationships

- `line_revenue` is negative on cancellations; net customer revenue subtracts only counted cancellations.
- A reversed purchase and its cancellation always carry the same price; a cancellation priced differently from every matching purchase is not paired and reduces net customer revenue at its own value (A-010).

---

# External Reference Tables

None.

---

# Change Log

| Date | Change | Reason |
|------|--------|--------|
| 2026-12-04 | Dictionary created for `clean_lines` and `customers` | Phase 1 clean layer |
| 2026-12-05 | Phase 2 tables added to Dataset Summary | KPI baseline and concentration (Phase 2, group 1) |
| 2026-12-05 | RFM tables added to Dataset Summary | RFM segments (Phase 2, group 2) |
| 2026-12-05 | `cohort_cells` added to Dataset Summary | Cohort retention (Phase 2, group 3) |
| 2026-12-05 | Inactivity tables added to Dataset Summary | Inactivity (Phase 2, group 4) |
| 2026-12-05 | Phase 4 tables added to Dataset Summary | Purchase and spend models, grid, clustering and sensitivity checks (Phase 4) |
