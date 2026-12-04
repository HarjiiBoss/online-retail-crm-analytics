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
| Status | In Progress |
| Started | 2026-12-04 |
| Completed | |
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

Summary: every InvoiceDate arrived as an Excel date and parses with the explicit format `%Y-%m-%d %H:%M:%S`; no value is empty or fails (Analysis Rules → Date parsing). The first and last dates are 1 December 2009 and 9 December 2011, matching the documentation. All 31 days of the month appear, with 57.73% of lines on days 13 to 31, so dates were not read with day and month swapped. Of 45,330 all-digit invoice numbers, 6 carry a first date earlier than a lower-numbered invoice. Lines per month run from 27,707 to 84,711 in full months; December 2011 has 25,526 lines over nine days (`outputs/date_checks.csv`, `outputs/raw_lines_by_month.csv`).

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

<!-- Every difference must be explained by a logged cleaning decision (Playbook Phase 1 → Reconcile Raw and Clean). -->

| Check | Raw | Clean | Difference | Explained by |
|-------|-----|-------|------------|--------------|
| Row count | | | | |
| Distinct keys | | | | |
| Category counts | | | | |
| Numeric column totals | | | | |
| Values that failed type conversion | | | | |
| Date range (earliest – latest) | | | | |

Date format or locale set at import: <!-- for example, "English (United States), m/d/yyyy" -->

Dates checked against an ordered key (invoice or ID numbers): <!-- yes / not applicable, with the result -->

---

# Supporting Documentation Updated

Confirm supporting documentation has been maintained throughout this phase.

- [ ] Data Dictionary
- [ ] Cleaning Log
- [ ] Assumption Register
- [ ] Project Glossary

---

# Exploratory Data Analysis (EDA)

## Univariate Analysis

Summarize key distributional characteristics.

-

-

-

---

## Bivariate Analysis

Summarize important relationships identified between variables.

-

-

-

---

## Multivariate Analysis (if applicable)

Summarize higher-order relationships explored during EDA.

-

-

-

---

# Initial Observations

Record observations supported directly by the data.

These observations should describe patterns rather than explain causes.

-

-

-

---

# Initial Hypotheses

Document hypotheses generated during exploration.

These should guide later analysis and should **not** be presented as conclusions.

-

-

-

---

# Data Risks

Identify risks that may influence interpretation or later modelling.

-

-

-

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

### Raw layer as text with arrival types

- **Decision:** both sheets are read once with openpyxl in read-only mode and stored in the DuckDB table `raw_lines`, every value as text (Excel dates in ISO form), with each value's original Python type, its sheet and its Excel row number. The table is rebuilt with `CREATE OR REPLACE` on every run.
- **Alternatives considered:** `pandas.read_excel(..., dtype=str)` converts cells to text before their types can be seen, which would hide whether dates arrived as dates or as text. Parquet files would need `pyarrow` and move the clean layer out of SQL.
- **How to read the result:** the type counts are evidence about the file, not cleaning. Every InvoiceDate arrived as an Excel date, so the day/month swap that withdrew the earlier project cannot happen at load; dates are still parsed with an explicit format in `02_cleaning_eda.ipynb`.

---

# AI Assistance

<!-- Principle 9: record which parts of this phase an AI tool drafted or wrote, and how each was checked against the files or outputs. One row per part; write "None" if no AI tool was used. -->

| Part | What the AI tool did | How it was checked |
|------|----------------------|--------------------|
| `notebooks/02_cleaning_eda.ipynb`, part 1 | Wrote the date checks, profiling, prefix and stock-code queries and the personal data review; tested the queries on a small made-up table before the author ran it | The author ran it from a restarted kernel; every stop condition passed; results are quoted from the saved outputs |
| `notebooks/01_data_loading.ipynb` | Wrote the notebook | The author ran it from a restarted kernel; the row count matches the documented total, the notebook asserts that `raw_lines` holds every row read, and `check_notebooks.py` passes |
| This document's provenance, profiling and variable summary | Wrote the sections from the notebook's saved outputs | Every count is taken from the notebook output or `outputs/raw_cell_types.csv`; reviewed by the author in `git diff` |

---

# Exit Checklist

Proceed to **Phase 2 — Business Analysis** only when:

## Data Understanding

- [ ] Dataset fully profiled
- [ ] Variables understood
- [ ] Major business entities identified

---

## Data Quality

- [ ] Missing values assessed
- [ ] Duplicate records assessed
- [ ] Invalid values investigated
- [ ] Outliers reviewed
- [ ] Timestamp integrity verified
- [ ] Date format or locale set explicitly at import, and the date range matches the documented period

---

## Cleaning

- [ ] Cleaning decisions documented
- [ ] Raw data preserved
- [ ] Processed dataset created
- [ ] Raw-to-clean reconciliation recorded, with every difference explained
- [ ] Checksum recorded and checked by the loading notebook

---

## Documentation

- [ ] Data Dictionary updated
- [ ] Cleaning Log complete
- [ ] Assumption Register updated
- [ ] Phase documentation complete
- [ ] Methods Explained filled in for every method, rule or definition used in this phase
- [ ] README updated: Progress, Reproducibility steps and Documentation table
- [ ] AI Assistance filled in: what each AI tool did and how it was checked (Principle 9)
- [ ] `python3 tools/check_phase.py 1` passes (includes every notebook run from a fresh kernel)

---

# Phase Outcome

Summarize the overall condition of the dataset, the major findings from exploratory work, and confirm readiness to proceed to **Phase 2 — Business Analysis**.

---
