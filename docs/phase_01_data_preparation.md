# Phase 1 — Data Loading, Cleaning & Exploration

<!-- This document records all activities completed during **Phase 1 — Data Loading, Cleaning & Exploration**. The objective of this phase is to understand the available evidence, evaluate data quality, prepare the dataset for analysis, and generate initial hypotheses. -->

---

# Phase Objective

Understand the dataset before attempting to answer business questions.

The purpose of exploratory work is **not** to produce business conclusions.

It is to understand the evidence available for later analysis.

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | Complete |
| Started | 2026-12-04 |
| Completed | 2026-12-04 |
| Owner | Taofeek Salami |
| Last Updated | 2026-12-04 |

---

# Data Acquisition

| Dataset | Source | Owner | Extraction Date | Refresh Frequency | Notes |
|----------|--------|-------|-----------------|-------------------|------|
| UCI Online Retail II | [UCI Machine Learning Repository, dataset 502](https://archive.ics.uci.edu/dataset/502/online+retail+ii) | UCI Machine Learning Repository; cite Chen, D. (2012), https://doi.org/10.24432/C5CG6D | 29 October 2026 (download) | Historical; no updates | One Excel file, two sheets; read once into the DuckDB table `raw_lines` by `notebooks/01_data_loading.ipynb` |

## Provenance

| File | Licence | Original Publisher | SHA-256 Checksum | Download Date | Row Count |
|------|---------|--------------------|------------------|---------------|-----------|
| `online_retail_II.xlsx` | CC BY 4.0 | UCI Machine Learning Repository | `bcbe73b35f5b7babf197fb0cb983a11f5d9ff929078d4aa53d171b1f2df2e980` | 29 October 2026 | 1,067,371 (525,461 in Year 2009-2010, 541,910 in Year 2010-2011), matching the documented total |

The loading notebook checks the checksum before reading and stops if it differs.

---

# Dataset Overview

Invoice lines from a UK-based online retailer, one line per product on an invoice, with the invoice number and date, stock code and description, quantity and unit price, Customer ID and country. Linking lines to customers by Customer ID gives each customer's purchase history, which every analysis in this project is built from.

---

# Initial Data Profiling

| Item | Value |
|------|-------|
| Row Count | 1,067,371 (Year 2009-2010: 525,461; Year 2010-2011: 541,910) |
| Column Count | 8 in the file; the raw layer adds `source_sheet`, `source_row` and one arrival-type column per field |
| Observation Unit | One invoice line: one product on one invoice |
| Time Coverage | 1 December 2009 to 9 December 2011 according to the documentation; checked against the parsed dates in `02_cleaning_eda.ipynb` |
| Target Variable | None: no outcome is recorded in the data. Inactivity and P(alive) are defined in PROJECT_INFO.md → Analysis Rules |
| Primary Identifier | No single column; `source_sheet` and `source_row` identify each line in the raw layer |

---

# Variable Summary

| Variable Group | Description |
|---------------|-------------|
| Invoice | `Invoice` (UCI: InvoiceNo): 1,047,871 values arrived as whole numbers and 19,500 as text; text values are checked for the documented "C" cancellation prefix in `02_cleaning_eda.ipynb`. `InvoiceDate`: all 1,067,371 values arrived as Excel dates, none as text |
| Product | `StockCode`: 932,385 values arrived as whole numbers and 134,986 as text. `Description`: 1,062,985 text values, 4,382 empty and 4 that arrived as numbers |
| Quantity and price | `Quantity`: all whole numbers. `Price` (UCI: UnitPrice): 1,057,347 decimals and 10,024 whole numbers |
| Customer | `Customer ID` (UCI: CustomerID): 824,364 whole numbers and 243,007 empty. `Country`: all text |
| Load lineage | Added by the loading notebook: `source_sheet`, `source_row` (Excel row number) and `<column>__type` (the Python type each value arrived as) |

Counts from `outputs/raw_cell_types.csv`.

---

# Data Quality Assessment

Assessed on the raw layer before any change (`notebooks/02_cleaning_eda.ipynb`).

## Missing Values

Summary: Customer ID is empty on 243,007 of 1,067,371 lines (22.77%) and Description on 4,382 (0.41%); every other column is filled on every line (`outputs/raw_missing_values.csv`). Under Analysis Rules → Customer population, lines without a Customer ID stay in business totals and are left out of customer analyses; their share of revenue is reported in Phase 2. The raw layer holds 53,628 distinct invoice numbers, 5,305 stock codes, 5,698 descriptions, 5,942 Customer IDs and 43 countries (`outputs/raw_distinct_counts.csv`).

---

## Duplicate Records

Summary: the two sheets overlap. The 2009-2010 sheet runs to 9 December 2010 and the 2010-2011 sheet starts on 1 December 2010, so both hold the eight trading days from 1 to 9 December 2010, with 22,523 lines each (`outputs/sheet_overlap.csv`). Comparing all eight source columns, 22,202 groups of identical lines appear in both sheets (22,844 extra copies), and a further 10,705 groups repeat within one sheet (22,196 lines, 11,491 extra copies) (`outputs/duplicate_lines.csv`). The decisions on the overlap and on duplicates within a sheet are recorded under Cleaning Decisions.

---

## Invalid Values

Summary: 19,500 invoice numbers arrived as text. All of them are a letter followed by six digits: "C" on 19,494 lines (8,292 invoices), the documented cancellation prefix, and "A" on 6 lines (6 invoices), which the documentation does not mention (`outputs/invoice_prefixes.csv`). Four descriptions arrived as numbers; each looks like a stock code and sits on a line with a price of 0 (three with a negative quantity). Negative quantities, zero and negative prices and the "A" invoices are examined in part 2 of the notebook.

---

## Outliers

Summary: on product lines, quantity runs from −80,995 to 80,995 (median 3, 99.9th percentile 500) and price from 0 to 1,157.15 (median 2.10, 99.9th percentile 35.75) (`outputs/quantity_price_percentiles.csv`). The two largest quantities, 80,995 and 74,215 units, each have a cancellation of the same quantity by the same customer and product. The next eight are orders of 10,000 to 19,152 units of items priced 0.25 or less; two of them have a price of 0. Large values are kept; the largest customers are flagged and tested as a sensitivity check (Analysis Rules → Largest customers).

---

## Inconsistent Categories

Summary: 134,986 stock codes arrived as text. Of these, 128,892 lines (1,652 codes) are five digits followed by letters, the pattern of product variants. The other 6,094 lines hold 63 codes with other patterns (`outputs/stockcodes_other_pattern.csv`), including postage and carriage, manual entries, discounts, samples, bank charges, adjustments, fees, test products and gift vouchers, as well as `DCGS…` codes whose descriptions are products. Which codes count as products is a cleaning decision recorded under Cleaning Decisions and in the cleaning log.

---

## Timestamp Integrity

Summary: every InvoiceDate arrived as an Excel date and parses with the explicit format `%Y-%m-%d %H:%M:%S`; no value is empty or fails (Analysis Rules → Date parsing). The first and last dates are 1 December 2009 and 9 December 2011, matching the documentation. All 31 days of the month appear, with 57.73% of lines on days 13 to 31, so dates were not read with day and month swapped. Of 45,330 all-digit invoice numbers, 6 carry a first date earlier than a lower-numbered invoice; each is 1 minute earlier than the invoice numbered just below it, on the same day (`outputs/invoice_order_exceptions.csv`), so they are logged with no change. Lines per month run from 27,707 to 84,711 in full months; December 2011 has 25,526 lines over nine days (`outputs/date_checks.csv`, `outputs/raw_lines_by_month.csv`).

---

## Potential Data Leakage

Summary: no column records an outcome, so the raw data holds nothing that could leak into a model. Leakage in this project would come from time: holdout purchases entering the calibration fit, or gaps that end after the cut-off shaping T. Both are prevented by the Analysis Rules (Calibration and holdout; Inactivity threshold), and the split is applied by date in Phase 4.

---

## Other Data Quality Issues

Summary:

- The six "A" invoices are all stock code B, "Adjust bad debt", with no Customer ID, quantity 1 and prices from −53,594.36 to 11,062.06. Code B is already on the non-product list, so none is a purchase.
- By sign: 1,037,021 lines are product lines with a positive quantity and price on invoices that are not cancellations. Cancellations hold 18,286 product lines and 1,208 non-product lines. A further 3,455 product lines have a negative quantity and a price of 0, and 2,696 a positive quantity and a price of 0; of these 6,151 zero-price lines, 6,089 have no Customer ID (`outputs/quantity_price_signs.csv`). Zero-price lines are not valid product lines (Analysis Rules → Valid product line).
- Of 17,934 cancellation lines with a Customer ID and a product code, 16,398 follow an earlier purchase of the same product by the same customer, and 6,516 of those match its quantity exactly (`outputs/cancellation_matching.csv`).
- 13 of 5,942 customers have lines in two countries (`outputs/customers_by_country_count.csv`); each takes the country of their first purchase (Analysis Rules → Customer country).
- Every stock code that arrived as a number has five digits. One line stores `47503J` with a trailing space, which is why it did not match the five-digits-plus-letters pattern.

---

# Cleaning Decisions

Summarize the major cleaning activities performed during this phase.

| Activity | Reason | Related Documentation |
|----------|--------|-----------------------|
| Non-product stock codes listed and flagged (postage and carriage, manual and adjustment entries, discounts, fees, commission, bank charges, samples, test products, gift vouchers); `DCGS…`, PADS, SP1002 and 47503J kept as products | Analysis Rules → Valid product line | Cleaning Log |
| The 2009-2010 sheet's lines for 1 to 9 December 2010 flagged `overlap_copy`; the 2010-2011 sheet's copy kept | The two sheets overlap on those days (Analysis Rules → Copies) | Cleaning Log |
| Exact repeats within a sheet flagged `duplicate_copy`, one copy kept | Treated as export repeats, a judgement (Analysis Rules → Copies) | Cleaning Log |
| Stock codes trimmed of leading and trailing spaces | One code stored with a trailing space | Cleaning Log |
| Fully cancelled purchase lines paired with their cancellation and flagged `reversed` | A cancelled order is not a purchase (Analysis Rules → Reversed purchases, revision 1.2) | Cleaning Log; A-010 |

---

# Raw-to-Clean Reconciliation

| Check | Raw | Clean | Difference | Explained by |
|-------|-----|-------|------------|--------------|
| Row count | 1,067,371 | 1,067,371 | 0 | Lines are flagged, never removed |
| Distinct keys | 53,628 invoices; 5,942 Customer IDs | 53,628; 5,942 | 0 | — |
| Category counts | 43 countries | 43 | 0 | — |
| Numeric column totals | Quantity × price: £19,287,250.57 | £19,287,250.57 | 0 (to the penny) | Line roles below |
| Values that failed type conversion | 0 quantity, 0 price, 0 Customer ID, 0 dates | — | — | — |
| Date range (earliest – latest) | 2009-12-01 07:45 – 2011-12-09 12:50 | same | none | — |

Source: `outputs/reconciliation.csv`. Each line has one role, in this order (`outputs/clean_line_roles.csv`):

| Line role | Lines with Customer ID | Lines without | Revenue with Customer ID | Revenue without |
|-----------|-----------------------:|--------------:|-------------------------:|----------------:|
| Overlap copy | 14,803 | 7,720 | £304,623.35 | £72,865.10 |
| Duplicate copy | 11,676 | 136 | £53,677.75 | £550.67 |
| Reversed pair (both lines) | 12,046 | 0 | £0.00 | £0.00 |
| Not a product | 3,641 | 2,160 | −£68,601.42 | −£3,263.95 |
| Valid product line | 770,573 | 226,761 | £16,521,778.96 | £2,575,278.90 |
| Counted cancellation | 11,564 | 328 | −£163,186.25 | −£6,472.54 |
| Other (zero price) | 61 | 5,902 | £0.00 | £0.00 |

Date format or locale set at import: every InvoiceDate arrived as an Excel date value; the loading notebook stored it as ISO text and the clean layer parses it with the explicit format `%Y-%m-%d %H:%M:%S`.

Dates checked against an ordered key (invoice or ID numbers): yes. Of 45,330 all-digit invoice numbers, 6 carry a first date earlier than a lower-numbered invoice, each by 1 minute on the same day; logged, no change.

---

# Supporting Documentation Updated

Confirm supporting documentation has been maintained throughout this phase.

- [x] Data Dictionary
- [x] Cleaning Log
- [x] Assumption Register
- [x] Project Glossary

---

# Exploratory Data Analysis (EDA)

Charts are in `notebooks/02_cleaning_eda.ipynb` only; none is kept. Nothing in Phase 1 computes RFM scores, retention, the inactivity threshold or a model.

## Univariate Analysis

- The customer table holds 5,839 customers with at least one valid purchase; 103 further Customer IDs have none (only cancellations, non-product or zero-price lines).
- Purchases (customer-days) per customer are right-skewed: 1,667 customers made one purchase over the full period, and a small number made more than 50.
- Net revenue per customer, on a log scale, forms a single hump centred near £1,000; 7 customers have zero or negative net revenue.
- The largest 1% of customers (59, each with net revenue of £26,626.80 or more) hold 31.22% of customers' net revenue (`outputs/customer_table_summary.csv`).
- 1,691 customers made their first purchase in the warm-up months, December 2009 to February 2010.

---

## Bivariate Analysis

- Valid product lines and customers with a purchase, per month, rise from September and peak in November in both 2010 and 2011, then fall back from December to February.

---

## Multivariate Analysis (if applicable)

Not done in Phase 1. Behaviour features are combined in the k-means clustering in Phase 4.

---

# Initial Observations

- The two sheets hold identical lines for 1 to 9 December 2010; 22,523 lines are flagged as overlap copies.
- 11,812 lines are exact repeats within a sheet and are flagged as duplicate copies.
- 6,023 purchase lines are reversed by a cancellation of the same product, quantity and price from the same customer; the pairs net to £0.00. Before the same-price condition (revision 1.3), 6,228 pairs were formed, 218 of them with different prices (169 with the cancellation priced lower, net £56,997.14; 49 higher, net −£1,414.48) (`outputs/reversed_pair_prices.csv`).
- Customer IDs are missing on 22.77% of lines; their share of revenue is reported in Phase 2 (Analysis Rules → Customer population).

---

# Initial Hypotheses

- Buying follows a yearly pattern, rising each autumn. If so, the purchase model's steady-rate assumption (A-007) is strained, and the 26-week holdout (June to December 2011) contains an autumn peak while the calibration period contains one autumn. To be checked against the Phase 2 monthly trend and the Phase 4 pass mark.
- With 1,667 one-purchase customers, P(alive) for a large group rests on MBG/NBD's drop-out after the first purchase.
- With 31.22% of net revenue in 59 customers, the largest customers may drive Gamma-Gamma and revenue at risk; the four reruns without them (Analysis Rules → Largest customers) test this.

---

# Data Risks

- Seasonality against a steady-rate purchase model (A-007).
- About one line in five has no Customer ID, so customer analyses cover part of the business only (share of revenue reported in Phase 2).
- Pairing cannot confirm which order a cancellation reverses (A-010); requiring the same quantity and price keeps only the closest matches.
- Customers active before December 2009 look newer than they are (A-005); 1,691 customers are in the warm-up group.

---

# Related Documentation

- Project Information
- Data Dictionary
- Cleaning Log
- Assumption Register
- Project Glossary

---

# Methods Explained

<!-- The reasoning behind this phase's choices, written for a reviewer such as a hiring manager or a client's analyst (Playbook Part V → Reasoning in the Project Files). One block per method, rule or definition; state each point once, plainly. This is a decision record, not a tutorial: background on how a method works belongs in analyst-knowledge-base. Delete the example block if the phase used none. -->

### Copies

- **Decision:** the 2009-2010 sheet's lines for 1 to 9 December 2010 are flagged `overlap_copy` after an `EXCEPT ALL` comparison found the two copies identical; within each sheet, every extra copy of a line repeated exactly on the eight source columns is flagged `duplicate_copy` (Analysis Rules → Copies).
- **Alternatives considered:** keeping the 2009-2010 copy gives the same result when the copies are identical; keeping exact repeats would count them as second scans, which the data cannot show.
- **How to read the result:** copies are left out of every count and total. Purchases (customer-days) do not change; revenue and order values are lower than with the repeats kept.

### Reversed purchase pairing

- **Decision:** within each customer, stock code, quantity and price (to a tenth of a penny), lines are read in time order; each cancellation reverses the most recent unpaired purchase no later than it (a stack). Only lines with a Customer ID and a product code that are not copies take part. Both lines are flagged `reversed` (Analysis Rules → Reversed purchases).
- **Alternatives considered:** pairing with the earliest purchase instead would reverse an older order than the one most likely cancelled; netting the cancellation only (the Phase 0 rule) left fully cancelled orders counting as purchases with large order values.
- **How to read the result:** 6,023 pairs, netting to £0.00. Partial cancellations and cancellations priced differently from every matching purchase are not paired and reduce net customer revenue only. Without the price condition, 218 pairs had different prices on their two lines (revision 1.3).

### Clean layer as flags and the customer table

- **Decision:** `clean_lines` keeps every raw line with types, `line_revenue` and flags, and two role columns, `valid_product_line` and `counted_cancellation`; the customer table holds customers with at least one valid purchase, with full-period purchases and net revenue, country of first purchase, the warm-up flag and the largest-customer flag (99th percentile of net revenue, ties included). All SQL is in `sql/01_data_preparation.sql`.
- **Alternatives considered:** deleting excluded lines would make the reconciliation impossible and hide what each rule removed.
- **How to read the result:** every line has one role and the roles add up to the raw total; later phases read the role columns rather than repeating the rules.

### Raw layer as text with arrival types

- **Decision:** both sheets are read once with openpyxl in read-only mode and stored in the DuckDB table `raw_lines`, every value as text (Excel dates in ISO form), with each value's original Python type, its sheet and its Excel row number. The table is rebuilt with `CREATE OR REPLACE` on every run.
- **Alternatives considered:** `pandas.read_excel(..., dtype=str)` converts cells to text before their types can be seen, which would hide whether dates arrived as dates or as text. Parquet files would need `pyarrow` and move the clean layer out of SQL.
- **How to read the result:** the type counts are evidence about the file, not cleaning. Every InvoiceDate arrived as an Excel date, so the day/month swap that withdrew the earlier project cannot happen at load; dates are still parsed with an explicit format in `02_cleaning_eda.ipynb`.

---

# AI Assistance

<!-- Principle 9: record which parts of this phase an AI tool drafted or wrote, and how each was checked against the files or outputs. One row per part; write "None" if no AI tool was used. -->

| Part | What the AI tool did | How it was checked |
|------|----------------------|--------------------|
| `notebooks/02_cleaning_eda.ipynb`, parts 2 and 3, and `sql/01_data_preparation.sql` | Wrote the quality checks, the clean-layer SQL, the pairing and the reconciliation; ran them on a small made-up table built to hit each flag before the author ran them | The author ran the notebook from a restarted kernel; the overlap check and every reconciliation check passed; figures are quoted from the saved outputs |
| Data dictionary, glossary and this document's Phase 1 sections | Wrote them from the saved outputs and charts | Every figure traced to an output file or the notebook; reviewed by the author in `git diff` |
| `notebooks/02_cleaning_eda.ipynb`, part 1 | Wrote the date checks, profiling, prefix and stock-code queries and the personal data review; tested the queries on a small made-up table before the author ran it | The author ran it from a restarted kernel; every stop condition passed; results are quoted from the saved outputs |
| `notebooks/01_data_loading.ipynb` | Wrote the notebook | The author ran it from a restarted kernel; the row count matches the documented total, the notebook asserts that `raw_lines` holds every row read, and `check_notebooks.py` passes |
| This document's provenance, profiling and variable summary | Wrote the sections from the notebook's saved outputs | Every count is taken from the notebook output or `outputs/raw_cell_types.csv`; reviewed by the author in `git diff` |

---

# Exit Checklist

Proceed to **Phase 2 — Business Analysis** only when:

## Data Understanding

- [x] Dataset fully profiled
- [x] Variables understood
- [x] Major business entities identified

---

## Data Quality

- [x] Missing values assessed
- [x] Duplicate records assessed
- [x] Invalid values investigated
- [x] Outliers reviewed
- [x] Timestamp integrity verified
- [x] Date format or locale set explicitly at import, and the date range matches the documented period

---

## Cleaning

- [x] Cleaning decisions documented
- [x] Raw data preserved
- [x] Processed dataset created
- [x] Raw-to-clean reconciliation recorded, with every difference explained
- [x] Checksum recorded and checked by the loading notebook

---

## Documentation

- [x] Data Dictionary updated
- [x] Cleaning Log complete
- [x] Assumption Register updated
- [x] Phase documentation complete
- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [x] README updated: Progress, Reproducibility steps and Documentation table
- [x] AI Assistance filled in: what each AI tool did and how it was checked (Principle 9)
- [x] `python3 tools/check_phase.py 1` passes (includes every notebook run from a fresh kernel)

---

# Phase Outcome

The file matches its checksum and documented row count, and every date parses within the documented range, so the error that withdrew the earlier project is absent. The clean layer keeps all 1,067,371 lines and flags the sheet overlap, exact repeats, non-product codes and 6,023 reversed pairs; it reconciles with the raw layer to the penny. Two Analysis Rules changes were made after the quality checks and before any outcome was computed (revisions 1.2 and 1.3). Exploration suggests a yearly autumn peak in buying, carried into Phase 3 as a risk to the purchase model's steady-rate assumption (A-007). The project is ready for Phase 2.

---
