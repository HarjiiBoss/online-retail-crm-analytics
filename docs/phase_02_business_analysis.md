# Phase 2 — Business Analysis

This document records what was done and found during Phase 2: the KPI baseline, revenue concentration, RFM segments, cohort retention and inactivity, under the Analysis Rules in [PROJECT_INFO.md](../PROJECT_INFO.md). All results are descriptive: rates carry a 95% Wilson interval and no significance test is run. Customer metrics use lines with a Customer ID; lines without one are reported as business totals.

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | In Progress |
| Started | 2026-12-05 |
| Completed | |
| Owner | Taofeek Salami |
| Branch | `phase-2-business-analysis` |

---

# Work Done

<!-- One row per analysis step, so a reviewer can find the evidence behind every number. Say which tables the queries run against and which totals were checked against Phase 1. -->

| Step | Query | Notebook | Purpose |
|------|-------|----------|---------|
| 1. Analysis dates and purchase days | `sql/02_business_analysis.sql` step 1 | `03_business_analysis.ipynb` | Reference date and RFM window from the data; one row per purchase (customer-day). Purchase rows (32,717) and their value match the Phase 1 customer table |
| 2. KPI baseline by window | Steps 2 and 3 | `03_business_analysis.ipynb` | Customers, purchases, repeat customer rate, net customer revenue and revenue per customer for the full period and the RFM window. The full-period row matches the customer table on customers, purchases and net revenue |
| 3. KPI baseline by month | Step 4 | `03_business_analysis.ipynb` | Active, new and returning customers, revenue and average purchase value per month. Monthly purchases add up to the total, and each customer is new in exactly one month |
| 4. Revenue concentration | Steps 5 and 6 | `03_business_analysis.ipynb` | Share of net customer revenue held by the top 1%, 10% and 20% of customers; a 100-point concentration curve |
| 5. Revenue with and without a Customer ID | Step 7 | `03_business_analysis.ipynb` | Business totals outside the customer metrics. Valid line counts match the Phase 1 line roles |
| 6. Customers by country | Step 8 | `03_business_analysis.ipynb` | Customers and net customer revenue by country, flagged below 100 customers |
| 7. RFM cut-offs | Step 9 | `03_business_analysis.ipynb` | Recency, frequency and monetary value for the 4,250 customers with a purchase in the RFM window; quintile cut-offs for R and M. The scored count matches the RFM window in step 2 |
| 8. RFM scores and segments | Steps 10 and 11 | `03_business_analysis.ipynb` | R, F, M, FM and a segment for every customer; customers and revenue per segment. Segments add up to 5,839 customers and their revenue to both window totals |
| 9. Customers per score and the R × FM grid | Steps 12 and 13 | `03_business_analysis.ipynb` | Score sizes and the grid the segment map is drawn on. No recency or monetary value is split across two scores |
| 10. Cohort retention table | Steps 14 and 15 | `03_business_analysis.ipynb` | Month-N retention with a Wilson interval for every cohort cell; unreached cells blank. Month 0 equals cohort size in every cohort, and the cohorts plus the 27 customers first seen in December 2011 add up to 5,839 |
| 11. Retention across comparable cohorts | Notebook only | `03_business_analysis.ipynb` | Lowest, median and highest retention at months 1, 2, 3, 6, 9, 12 and 18 across cohorts outside the warm-up with at least 100 customers |

---

# Findings

<!-- One subsection per business question from PROJECT_INFO.md. Each finding gives the figure with its numerator and denominator, read from an output (Figures in Text). Describe, do not explain causes: "lower than", not "because". Segment, trend and unexpected observations go under the question they bear on. -->

## How is revenue spread across customers, and how concentrated is it?

Sources: `outputs/kpi_by_window.csv`, `kpi_by_month.csv`, `revenue_concentration.csv`, `revenue_concentration_curve.csv`, `revenue_by_customer_link.csv`, `country_summary.csv`.

- **Baseline.** Over the full period (1 December 2009 to 9 December 2011), 5,839 customers made 32,717 purchases worth £16,359,998.82 in net customer revenue, £2,801.85 per customer. In the RFM window (10 December 2010 to 9 December 2011), 4,250 customers made 15,948 purchases worth £7,972,816.64, £1,875.96 per customer.
- **Repeat customers.** 4,172 of 5,839 customers bought on two or more days over the full period, a repeat customer rate of 71.45% (95% interval 70.28% to 72.59%). In the RFM window the rate is 63.22% (2,687 of 4,250; 61.76% to 64.66%). The windows differ in length, so the two rates are not a trend.
- **Concentration.** The top 1% of customers (59 of 5,839) hold 31.22% of full-period net customer revenue, the top 10% (584) hold 63.21% and the top 20% (1,168) hold 76.74%. In the RFM window the shares are 30.17%, 59.89% and 73.55%.
- **Monthly pattern.** Customer product revenue was highest in November in both years: £1,141,033.54 in November 2010 (1,602 active customers) and £1,123,674.89 in November 2011 (1,657). The lowest full months were February 2011 (£439,447.15) and April 2011 (£448,641.83). Average purchase value stayed between £426.87 (April 2011) and £602.49 (January 2010). December 2011 is partial and left out of the trend.
- **New customers.** Every December 2009 customer counts as new because the data starts that month (Cohort rule warm-up). From March 2010 to November 2011, new customers per month ranged from 73 (January 2011) to 441 (March 2010).
- **Revenue without a Customer ID.** Valid product lines without a Customer ID are 22.74% of valid product lines (226,761 of 997,334) and 13.49% of their revenue (£2,575,278.90 of £19,097,057.86). This revenue is outside every customer metric.
- **Other business totals.** Non-product lines (postage, fees, adjustments and similar) net to −£71,865.37 over the full period, and several months are negative. Cancellations by customers with no purchase in the window are left out of net customer revenue: 23 customers and −£1,406.13 over the full period.
- **Country.** The United Kingdom holds 5,326 customers (91.21%) and 83.51% of net customer revenue; Germany (107 customers, 2.29% of revenue) is the only other country with at least 100 customers. The other 39 countries are below the minimum reporting size and are not compared.

## Which RFM segments do customers fall into, and what share of customers and revenue does each hold?

Sources: `outputs/rfm_cutoffs.csv`, `rfm_segments.csv`, `rfm_score_counts.csv`, `rfm_grid.csv`. Customer shares are of all 5,839 customers; revenue shares are of net customer revenue in the RFM window (£7,972,816.64) unless stated.

| Segment | Customers | Share of customers | Net revenue, RFM window | Share of RFM window revenue | Median recency (days) |
|---------|----------:|-------------------:|------------------------:|----------------------------:|----------------------:|
| Champions | 993 | 17.01% | £5,386,710.49 | 67.56% | 11 |
| Loyal | 285 | 4.88% | £764,460.91 | 9.59% | 46 |
| Potential loyalists | 582 | 9.97% | £348,630.09 | 4.37% | 17 |
| Recent, low value | 132 | 2.26% | £19,076.12 | 0.24% | 19.5 |
| Need attention | 558 | 9.56% | £278,144.89 | 3.49% | 51 |
| At risk (high value) | 224 | 3.84% | £486,098.26 | 6.10% | 101 |
| Hibernating | 1,476 | 25.28% | £689,695.88 | 8.65% | 186 |
| Lapsed | 1,589 | 27.21% | £0.00 | 0.00% | 468 |

- **Cut-offs.** Recency cut-offs are 13, 32, 69.8 and 171 days; monetary cut-offs are £236.16, £463.63, £893.55 and £1,957.73 of net revenue in the RFM window. R and M groups hold 843 to 862 customers each.
- **Frequency is skewed.** 1,563 of the 4,250 scored customers (36.78%) made one purchase in the RFM window and 303 (7.13%) made ten or more, so F groups are unequal by design (fixed bands).
- **Champions** are 993 customers (17.01%) holding 67.56% of RFM-window revenue, and 51 of the 59 largest customers flagged in Phase 1.
- **At risk (high value)** are 224 customers (3.84%) with 6.10% of RFM-window revenue (£486,098.26) and a median of 101 days since their last purchase; they are the segment whose map action is a personal win-back contact.
- **Hibernating and Lapsed** together are 3,065 customers (52.49%). Hibernating customers hold 8.65% of RFM-window revenue. Lapsed customers bought nothing in the RFM window; over the full period they account for £1,182,669.45 (7.23%), and 3 of them are largest customers.
- Every segment has at least 100 customers; the smallest is Recent, low value (132).
- Segments are built from recency, frequency and monetary value, so differences between them on those measures are true by construction and are not findings.

## Of the customers who first bought in each month, what share bought again in each later month?

Sources: `outputs/cohort_retention.csv`, `cohort_retention_matrix.csv`, `cohort_retention_summary.csv`. Month N is the Nth calendar month after the cohort month; month 0 is always 100%. Cells a cohort has not reached are blank, and December 2011 is left out as a partial month.

- **Cohorts.** 22 groups hold 5,812 customers: the warm-up (1,691 customers whose first purchase is from December 2009 to February 2010) and 21 monthly cohorts from March 2010 to November 2011. The 27 customers first seen in December 2011 have no cells. Two cohorts are below 100 customers and are not compared: December 2010 (77) and January 2011 (73).
- **Reading a row.** Of the 441 customers who first bought in March 2010, 18.82% bought again in April 2010 (month 1; 95% interval 15.45% to 22.73%), 19.95% in March 2011 (month 12; 16.49% to 23.94%) and 20.86% in November 2011 (month 20; 17.33% to 24.90%).
- **Reading a column.** In month 1, retention across the 18 comparable cohorts that reached it ranged from 15.42% to 31.67%, with a median of 20.27%. The highest was the October 2011 cohort (70 of 221; 25.90% to 38.08%).
- **Across months.** The median across comparable cohorts was 20.27% in month 1, 19.46% in month 3, 15.87% in month 6, 11.06% in month 9 and 15.42% in month 12. Fewer cohorts reach the later months (13 at month 6, 9 at month 12, 3 at month 18), so later medians rest on fewer, older cohorts.
- **Calendar months.** Within a row, cells that fall in September to November are often higher than cells in the months after. The May 2010 cohort is at 25.69% in October 2010 (month 5) and 5.93% in January 2011 (month 8). This matches the November peak in the KPI baseline and is carried to Phase 3 with A-007.
- **Warm-up.** The warm-up group's rates are higher than the comparable cohorts' median at every month shown, for example 29.45% against 15.42% at month 12. The warm-up includes customers who may have bought before the data starts, so it is described but not compared with the monthly cohorts.

---

# Charts

<!-- Each kept chart, with the finding its title states. Its relationship and chart type go in docs/charts.md (Chart Selection). -->

| Chart | Finding |
|-------|---------|
| | |

---

# Initial Recommendations

<!-- What the evidence so far points to, stated as descriptive leads (which step, which data check), not as tested conclusions. -->

-

---

# Questions for Phase 3

<!-- Questions the descriptive results cannot answer, which Phase 3 chooses methods for. -->

-

---

# Limitations

<!-- Limits on how the Phase 2 results can be read: data coverage, quality issues carried from Phase 1, measurement, and anything the descriptive comparisons do not account for. -->

- 13.49% of valid product revenue has no Customer ID and is outside every customer metric, so customer totals understate business revenue.
- The data starts on 1 December 2009, so customers who bought before then appear as new in the first months; repeat rates and customer counts for those months cannot show earlier history.
- Revenue is sales value, not margin; non-product lines and cancellations by customers with no purchase in the window are reported but not assigned to customers.

---

# Related Documentation

- [PROJECT_INFO.md](../PROJECT_INFO.md): business question, metrics, analysis or decision rules
- [phase_01_data_preparation.md](phase_01_data_preparation.md): data quality and cleaning decisions
- [assumption_register.md](assumption_register.md)
- [charts.md](charts.md)

---

# Methods Explained

<!-- The reasoning behind this phase's choices, written for a reviewer such as a hiring manager or a client's analyst (Playbook Part V → Reasoning in the Project Files). One block per method, rule or definition; state each point once, plainly. This is a decision record, not a tutorial: background on how a method works belongs in analyst-knowledge-base. Delete the example block if the phase used none. -->

### Windows and denominators for the KPI baseline

- **Decision:** customer KPIs are reported for two windows, the full period and the RFM window (the 365 days ending on the last invoice date). A customer counts in a window when they have at least one purchase in it; that count is the denominator of Repeat customer rate and Revenue per customer. Net customer revenue in a window subtracts counted cancellations dated in the same window. Cancellations by customers with no purchase in the window are reported in their own columns.
- **Alternatives considered:** one window only hides either the long history or the current year; dividing by every customer in the data would let customers with no purchase in the window lower the rates.
- **How to read the result:** the two windows have different lengths, so their rates are not a trend over time. The RFM window is the population later used for RFM scores, the grid and clustering.

### Wilson interval for rates

- **Decision:** every rate is reported with a 95% Wilson score interval (Analysis Rules → Statistical tests), computed in the notebook from the numerator and denominator.
- **Alternatives considered:** the normal approximation can fall outside 0 to 100% and is too narrow for small groups or rates near the ends; an exact (Clopper-Pearson) interval is wider than needed.
- **How to read the result:** the interval shows how far the rate could move from chance alone at that group size. It is not a significance test.

### Revenue concentration

- **Decision:** customers are ranked by net customer revenue in the window, ties broken by Customer ID; the top x% is the first CEIL(customers × x ÷ 100) of them, computed in whole numbers. The total includes customers with zero or negative net revenue. A 100-point curve gives the cumulative share of revenue against the cumulative share of customers.
- **Alternatives considered:** a Gini coefficient compresses the curve into one number that a CRM manager cannot act on; shares of named groups (top 1%, 10%, 20%) say directly how many customers hold how much.
- **How to read the result:** the shares describe how revenue is spread; they do not say whether the top customers are still active, which is the inactivity and P(alive) work.

### RFM scoring and segment map

- **Decision:** customers with a purchase in the RFM window are scored. R and M get 1 to 5 by comparing each value with quintile cut-offs computed with `QUANTILE_CONT` (5 = most recent, highest net revenue); a value equal to a cut-off takes the higher R score and the lower M score. F uses fixed bands of purchases in the window (1, 2, 3–4, 5–9, 10+). FM = (F + M) ÷ 2 rounded with halves up. Segments come from the R × FM map fixed in Analysis Rules before scoring; customers with no purchase in the window are Lapsed.
- **Alternatives considered:** `NTILE(5)` gives equal-sized groups but splits customers with equal values across scores; quintiles for F would put most one-purchase customers into several scores because a third of customers share the value 1. Naming segments after seeing their sizes would let the results shape the segments.
- **How to read the result:** segments describe current buying behaviour and carry a planned CRM action; they do not measure how likely a customer is to return, which is P(alive) in Phase 4. Comparisons between segments on R, F or M restate how the segments were built.

### Cohort retention

- **Decision:** a customer's cohort is the calendar month of their first purchase; customers first seen from December 2009 to February 2010 form one warm-up group, with N counted from each customer's own first month. Month-N retention = cohort customers with a purchase in month N ÷ cohort size, each with a 95% Wilson interval. A cell exists only for an N every member of the cohort has reached by the last full month (November 2011); the warm-up group is shown to month 21. December 2011 is left out. Cohorts under 100 customers are shown and flagged.
- **Alternatives considered:** a rolling 30-day definition of a month would mix calendar months and break the link to the monthly KPIs; counting unreached cells as 0% would show customers as gone when they were never observed; keeping December 2009 as an ordinary cohort would count every earlier customer as new.
- **How to read the result:** a row follows one cohort over time; a column compares cohorts at the same age. Rates count any purchase in the month, not continuous activity, so a customer can be absent in month 2 and back in month 3.

### Monthly KPI baseline

- **Decision:** one row per calendar month with active customers (counted distinctly within the month), new customers (first purchase in the month), purchases, customer product revenue and average purchase value (customer product revenue ÷ purchases). Lines without a Customer ID and non-product lines are shown as separate business totals. December 2011 is flagged partial and left out of trend charts (Partial months rule).
- **Alternatives considered:** weekly rows are too noisy at about 1,000 purchases a month; counting active customers across months would count the same customer many times.
- **How to read the result:** the months describe when buying happened; they do not show why. A November peak in both years is carried to Phase 3 as a risk to the purchase model's steady-rate assumption (A-007).

---

# AI Assistance

<!-- Principle 9: record which parts of this phase an AI tool drafted or wrote, and how each was checked against the files or outputs. One row per part; write "None" if no AI tool was used. -->

| Part | What the AI tool did | How it was checked |
|------|----------------------|--------------------|
| `sql/02_business_analysis.sql` steps 1 to 8 and `notebooks/03_business_analysis.ipynb`, group 1 | Wrote the SQL and the notebook cells; ran them on a small made-up table before the author ran them | The author ran the notebook from a restarted kernel; the plausibility checks against the Phase 1 customer table and line roles passed; figures are quoted from the saved outputs |
| This document's group 1 sections | Wrote Work Done, the first Findings subsection, Limitations and Methods Explained from the saved outputs and charts | Every figure traced to an output file; reviewed by the author in `git diff` |
| `sql/02_business_analysis.sql` steps 9 to 13 and the group 2 notebook cells | Wrote the RFM SQL and cells; ran them on a small made-up table before the author ran them | The author ran the notebook from a restarted kernel; the checks on totals, segment counts and tie handling passed |
| This document's group 2 sections | Wrote Work Done rows 7 to 9, the RFM Findings subsection and its Methods Explained block | Every figure traced to an output file; reviewed by the author in `git diff` |
| `sql/02_business_analysis.sql` steps 14 and 15 and the group 3 notebook cells | Wrote the cohort SQL and cells, then replaced a `fillna("")` call that raised a pandas warning; ran them on a small made-up table before the author ran them | The author ran the notebook from a restarted kernel with no warnings; the month-0 and customer-total checks passed |
| This document's group 3 sections | Wrote Work Done rows 10 and 11, the cohort Findings subsection and its Methods Explained block | Every figure traced to an output file; reviewed by the author in `git diff` |

---

# Exit Checklist

Proceed only when:

- [ ] Primary business questions answered descriptively, each finding supported by an output
- [ ] Every metric used is defined in PROJECT_INFO.md with its unit of analysis, denominator and time window
- [ ] Plausibility checks passed: row counts after every filter, joins checked against what drives them, additive totals reconcile, distinct counts not summed across groups, extreme values investigated
- [ ] Each metric's name matches its definition (rate or share, lost or at risk)
- [ ] No segment defined using the outcome is described as predicting it
- [ ] Questions for Phase 3 identified, and any need for advanced methods justified
- [ ] Methods Explained filled in for every method, rule or definition used in this phase
- [ ] README updated: Progress, Reproducibility steps and Documentation table
- [ ] AI Assistance filled in: what each AI tool did and how it was checked (Principle 9)
- [ ] `python3 tools/check_phase.py 2` passes (includes every notebook run from a fresh kernel)

---

# Phase Outcome

<!-- Two to four sentences: what Phase 2 found and which questions go to Phase 3. -->
