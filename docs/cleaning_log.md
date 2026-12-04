# Cleaning Log

<!-- This document records every significant data cleaning decision made throughout the project. It should be updated continuously during **Phase 1 — Data Loading, Cleaning & Exploration** to ensure transparency, reproducibility, and analytical defensibility. -->

---

# Dataset Information

| Field | Value |
|--------|-------|
| Project | Online Retail CRM Analytics: Segmentation, Retention & Customer Value |
| Dataset | UCI Online Retail II, `online_retail_II.xlsx` (raw layer: DuckDB table `raw_lines`) |
| Source | [UCI Machine Learning Repository, dataset 502](https://archive.ics.uci.edu/dataset/502/online+retail+ii) |
| Last Updated | 2026-12-04 |

---

# Cleaning Principles

Before recording a cleaning action, answer four questions:

1. What problem was observed?
2. How common was the problem?
3. What action was taken?
4. Why was that action appropriate?

Cleaning decisions should preserve analytical evidence whenever possible.

---

# Cleaning Log

| Date | Variable(s) | Issue Observed | Extent / Frequency | Action Taken | Justification | Potential Impact |
|------|-------------|----------------|--------------------|--------------|---------------|------------------|
| 2026-12-04 | StockCode | 63 stock codes do not follow the documented five-digit pattern or its letter-suffix variant | 6,094 lines (`outputs/stockcodes_other_pattern.csv`); of these, 5,913 lines across 26 codes are not products (`outputs/non_product_codes.csv`) | Classed by code and description. Not products (flagged `non_product` in the clean layer): POST, DOT, C2, C3 (postage and carriage); M, m, ADJUST, ADJUST2, B (manual entries and adjustments); D, AMAZONFEE, CRUK, BANK CHARGES (discount, fee, commission, bank charges); S (samples); TEST001, TEST002 (test products); GIFT and every `gift_0001_` code (gift vouchers). Products: the `DCGS…` codes, PADS, SP1002 and 47503J. Line counts per code: `outputs/non_product_codes.csv` | Analysis Rules → Valid product line: purchases and order values describe goods bought. Gift vouchers are prepaid money; counting them as goods would count the same money again when the voucher is spent | Non-product lines are kept and flagged, so they stay in business totals as their own line (Analysis Rules → Non-product revenue) |
| 2026-12-04 | All columns | Both sheets hold the eight trading days 1 to 9 December 2010 | 22,523 lines in each sheet (`outputs/sheet_overlap.csv`) | The 2010-2011 sheet's lines are kept; the 2009-2010 sheet's lines dated 1 to 9 December 2010 are flagged `overlap_copy`, after the clean-layer notebook confirms the two copies match line for line. Confirmed: no line is in one copy and not the other, compared with repeats kept (`EXCEPT ALL`); 22,523 lines flagged | December 2010 belongs to the 2010-2011 sheet's year; keeping both copies would count eight days twice (Analysis Rules → Copies) | None if the copies match |
| 2026-12-04 | All columns | Lines repeated exactly (every column identical) within one sheet | 10,705 groups, 11,491 extra copies, counted before the overlap is handled (`outputs/duplicate_lines.csv`); recounted after it in the clean-layer notebook | Every extra copy is flagged `duplicate_copy` and left out of every count and total; one copy of each line stays. Recounted in the clean layer: 11,812 extra copies flagged, more than the 11,491 counted before, because groups that also appeared in the other sheet are now counted within their own sheet | A till usually records a repeated item as a higher quantity, so identical lines at the same minute look more like export repeats; the data cannot prove it, so this is a judgement (Analysis Rules → Copies). Purchases (customer-days) do not change | Revenue and order values are lower than with the copies kept; their count and value are reported in the reconciliation |
| 2026-12-04 | Invoice, InvoiceDate | Invoices dated earlier than a lower-numbered invoice | 6 of 45,330 all-digit invoices; each is 1 minute earlier than the invoice numbered just below it, on the same day (`outputs/invoice_order_exceptions.csv`) | Logged; no change | The gaps are one minute and dates are used at day level (a purchase is a customer-day), so no figure in the project changes | None |
| 2026-12-04 | StockCode | Spaces at the start or end of a stock code | 1 line (`47503J` stored with a trailing space) | Leading and trailing spaces trimmed in the clean layer | The line then matches its product and the five-digits-plus-letters pattern | One line moves to its product code |
| 2026-12-04 | Invoice, StockCode, Quantity, Customer ID | Orders cancelled in full still count as purchases and order values under the Phase 0 rules | 6,516 cancellation lines match an earlier purchase by the same customer, product and quantity (`outputs/cancellation_matching.csv`); the largest is 80,995 units | Each cancellation is paired with the most recent unpaired matching purchase; both lines are flagged `reversed` and left out of purchases, order value and net customer revenue (Analysis Rules → Reversed purchases, revision 1.2). First result: 6,228 pairs, netting to £55,582.66 because 218 pairs (169 with the cancellation priced lower, 49 higher) had different prices on their two lines. Revision 1.3 requires the same price as well: 6,023 pairs, 12,046 lines, netting to £0.00 (`outputs/reversed_pair_prices.csv`); cancellations priced differently from every matching purchase now reduce net customer revenue at their own value | A fully cancelled order is not a purchase; without the pairing it would create a buying occasion and an order value with no sale behind it | Fewer purchases and lower order values for customers who cancel whole lines; pairing counts reported in the reconciliation (A-010) |

---

# Missing Value Treatment

Document how missing values were handled.

| Variable | Missing (%) | Method Used | Justification |
|----------|-------------|-------------|---------------|
| Customer ID | 22.77% of lines (243,007) | Kept as missing; lines stay in business totals and are left out of customer analyses | No other column identifies the customer; imputing an ID would invent customers (Analysis Rules → Customer population) |
| Description | 0.41% of lines (4,382) | Kept as missing | Description is not used in any metric; stock code identifies the product |

---

# Duplicate Records

Document duplicate observations and how they were addressed.

| Dataset / Table | Duplicate Count | Action Taken | Justification |
|-----------------|-----------------|--------------|---------------|
| `raw_lines`, 2009-2010 sheet, 1 to 9 December 2010 | 22,523 lines also held in the 2010-2011 sheet | Flagged `overlap_copy` | Same days held in both sheets |
| `raw_lines`, within one sheet | 11,491 extra copies in 10,705 groups (before the overlap is handled) | Flagged `duplicate_copy` | Exact repeats treated as export repeats; a judgement |

---

# Data Type Corrections

Record variables whose data types were modified.

| Variable | Original Type | New Type | Reason |
|----------|---------------|----------|--------|
| Quantity | Text (raw layer) | BIGINT | Whole numbers on every line; 0 failed conversions |
| Price | Text (raw layer) | DOUBLE | Decimal prices; 0 failed conversions |
| Customer ID | Text (raw layer) | BIGINT | Whole numbers where present; 0 failed conversions |
| InvoiceDate | Text, ISO form of the Excel date (raw layer) | TIMESTAMP, plus a DATE column | Parsed with `%Y-%m-%d %H:%M:%S` (Analysis Rules → Date parsing); 0 failures |

---

# Category Standardization

Document category cleaning and standardization.

| Variable | Original Value(s) | Standardized Value | Reason |
|----------|-------------------|--------------------|--------|
| | | | |

---

# Outlier Treatment

Record all decisions involving extreme observations.

| Variable | Detection Method | Action Taken | Justification | Notes |
|----------|------------------|--------------|---------------|------|
| | | | | |

---

# Feature Corrections

Record corrections made to incorrect or inconsistent values.

| Variable | Issue | Action Taken | Justification |
|----------|-------|--------------|---------------|
| StockCode | One code stored with a trailing space (`47503J `) | Leading and trailing spaces trimmed | The line matches its product |

---

# Records Removed

If rows were removed, document the decision.

| Reason | Rows Removed | Percentage | Justification |
|--------|--------------|------------|---------------|
| None | 0 | 0% | Every raw line stays in `clean_lines`; copies, reversed pairs and non-product lines are flagged and left out by the rules that use them |

---

# Variables Removed

If variables were excluded from the analysis, document why.

| Variable | Reason for Removal | Impact on Analysis |
|----------|--------------------|--------------------|
| | | |

---

# Data Quality Findings

Record important observations discovered during cleaning that may represent business or operational issues rather than data errors.

- The two sheets of the source file both hold 1 to 9 December 2010, line for line.
- Six "A" invoices are bad-debt adjustments (stock code B) with no Customer ID.
- 6,023 purchase lines were cancelled in full by the same customer at the same price. Before the same-price condition, 218 further pairs had a cancellation priced differently from the purchase.

---

# Validation

Confirm that cleaning did not introduce unintended changes.

- [x] Row counts reconciled (`outputs/reconciliation.csv`)
- [x] Record counts verified (invoices, Customer IDs, countries)
- [x] Data types validated (0 failed conversions)
- [x] Business rules rechecked (line roles add up to every raw line and pound, `outputs/clean_line_roles.csv`)
- [x] Summary statistics compared before and after cleaning (revenue total to the penny, date range)
- [x] Cleaning decisions reflected in the Data Dictionary

---

# Related Documentation

- Data Dictionary
- Assumption Register
- Phase 1 Documentation
- Project Glossary

---

# Notes

Record any additional observations or decisions related to data preparation that are not captured elsewhere.

---
