# Online Retail CRM Analytics: Segmentation, Retention & Customer Value

<!-- Project charter. This is the one place where the Phase 0 scoping decisions are recorded: business question, hypotheses, metrics, decision rules, scope, risks and assumptions. Other documents link here instead of repeating them. -->

---

# Project Overview

| Field | Value |
|--------|-------|
| Project Title | Online Retail CRM Analytics: Segmentation, Retention & Customer Value |
| Repository | online-retail-crm-analytics |
| Industry | E-commerce |
| Analytics Domain | CRM Analytics |
| Project Type | Portfolio Project |
| Status | Phase 0 — Scoping |
| Author | Taofeek Salami |
| Date Created | 2026-12-04 |
| Last Updated | 2026-12-04 |

---

# Business Context

<!-- The business environment: the organisation or product, the current situation and why this analysis is needed. State where any description comes from if it cannot be verified. -->

---

# Business Problem

The business is an online retailer whose customers, many of them wholesalers according to the dataset's documentation, have no contract to cancel: they stop ordering without notice. To direct retention and win-back effort, the CRM team needs to know which customers are probably no longer active, which valuable customers are at risk, and how much revenue depends on customers who may already be lost.

---

# Primary Business Question

Which customers should the CRM team protect, win back or leave alone, and how much of the revenue base sits with customers who are probably no longer active?

**Decision supported:** for each customer segment, whether to invest in retention (protect), run a win-back contact (reactivate), use low-cost contact only, or take no action, ranked by revenue at stake.

---

# Supporting Analytical Questions

- How is revenue spread across customers, and how concentrated is it?
- Which RFM segments do customers fall into, and what share of customers and revenue does each hold?
- Of the customers who first bought in each month, what share bought again in each later month?
- How long is a normal gap between purchases, and how many customers are past it?
- For each customer, how likely is it that they are still active, and what are they expected to spend over the chosen horizon?
- Do behaviour-based clusters find groups of customers that the RFM segments miss?
- How much revenue sits with customers of high value and high risk?

---

# Hypotheses

<!-- For experiments and statistical tests. State whether tests are one-sided or two-sided. Delete this section if no formal tests are planned. -->

| Metric | Type | Null Hypothesis (H₀) | Alternative Hypothesis (H₁) |
|--------|------|----------------------|-----------------------------|
| | Primary | | |

---

# Analysis Rules

<!-- For observational projects (no randomised change), in place of Decision Rules above. Set before any query or notebook returns outcome data (Playbook Part II, Phase 0 → Analysis Rules for Observational Projects). Typical rules: minimum segment size, how many comparisons are corrected and how, the size of difference worth acting on. Every rule has its reason; a judgement call is stated as one. Delete this section for experiments. -->

Set before any outcome data was examined.

| Rule | Value | Reason |
|------|-------|--------|
| Date parsing | InvoiceDate is parsed with an explicit format, never the default. Phase 1 confirms that no date fails to parse and that the earliest and latest dates match the documented range (1 December 2009 to 9 December 2011); any difference stops the analysis until it is explained in the cleaning log | The earlier project on these transactions was withdrawn because dates written month-first were read day-first, which emptied 57% of the dates and swapped the rest |
| Duplicate lines | Exact duplicate lines (every column identical) are counted in Phase 1, and the decision to keep or remove them is logged in the cleaning log with its reason | They change revenue and line counts, and whether they are real repeats or export errors cannot be decided before the data is seen |
| Customer population | A customer is a Customer ID. Rows without a Customer ID are kept in business-level totals, left out of every customer-level analysis, and their share of rows and of revenue is reported | A row without an ID cannot be linked to a customer's history; reporting its share shows how much of the business the customer analysis covers. Treating each such invoice as its own customer would invent one-time buyers |
| Customer country | The country of the customer's first purchase; customers recorded in more than one country are counted in Phase 1 | Country is descriptive only and no rule depends on it; a fixed rule avoids choosing after seeing the data |
| Valid product line | Quantity above 0, price above 0, on an invoice that is not a cancellation, with a stock code that is a product. Codes that are not products are identified in Phase 1 from the stock code and description, listed in the cleaning log and flagged | Purchases and order values describe goods bought; fees, postage and adjustments are not buying behaviour |
| Purchase | A customer-day with at least one valid product line. A cancellation invoice is never a purchase, and a day with only non-product lines is not a purchase. Sensitivity check: purchases counted as non-cancelled invoices (Phase 4) | One basket split across invoices on the same day is one buying occasion; counting invoices would inflate frequency and create gaps of 0 days between purchases |
| Net customer revenue | Valid product-line revenue minus the value of cancellation lines on product codes, both in the window the metric uses, each cancellation counted on its own date. Customers with zero or negative net revenue are flagged, not removed | Matches what finance would recognise as a customer's revenue. Phase 1 checks how many cancellations match an earlier purchase by the same customer, since some may cancel orders placed before the data starts |
| Order value | Gross valid product-line revenue in one purchase (customer-day); used only as the Gamma-Gamma input | Gamma-Gamma models positive spend per purchase; cancellations dated days later cannot be assigned to one purchase |
| Non-product revenue | Kept out of net customer revenue and order value; reported as its own line in business totals | It is not spend on goods, but leaving it out silently would understate the business totals |
| Reference date | The day after the last invoice date in the data (10 December 2011 on the documented range). Recency in days = reference date − date of last purchase, from the full history | Written as a rule so it holds if Phase 1 finds a different last day; a purchase on the last day has a recency of 1 |
| RFM window | Frequency and monetary value over the 365 days ending on the last invoice date (reference date − 365 to reference date − 1). Customers with no purchase in that window form their own group in the segment map | An annual window describes the current relationship and keeps monetary value comparable between customers; old and current behaviour are not blended |
| Partial months | A calendar month the data does not fully cover is left out of monthly trend charts and cohort cells, and kept in customer-level totals | A 9-day month reads as a drop in a trend and lowers that column's retention in a cohort table |
| RFM scores | Scored only for customers with a purchase in the RFM window. R and M: 1 to 5 by quintile cut-offs computed on the values (recency days; net customer revenue), with equal values always sharing a score; 5 is the most recent and the highest revenue. F: fixed bands of purchases in the window, 1, 2, 3–4, 5–9 and 10+, scored 1 to 5 | Ranking functions such as NTILE split customers with equal values across scores, so identical customers could get different scores. The F bands are a judgement with no business data behind them: they roughly double at each step because purchase counts are heavily skewed |
| FM score | (F + M) ÷ 2, rounded with halves up (3.5 becomes 4) | Frequency and monetary value describe how much a customer buys; recency decides the kind of action, so segments are named on R against FM |
| RFM segment map | Fixed before scoring; see the RFM segment map table below | Naming segments after seeing their sizes or revenue would let the results shape the segments |
| Cohort | A customer's cohort is the calendar month of their first purchase in the data. Cohorts December 2009 to February 2010 are a warm-up: they are reported together as "customers active at data start" and left out of comparisons between cohorts | Customers who bought before the data starts appear as new in its first months, including those who skipped December 2009. A three-month warm-up removes most of them at the cost of three of 24 cohorts. Later cohorts may still contain some, recorded as a limitation |
| Month-N retention | Cohort customers with a purchase in calendar month (cohort month + N) ÷ cohort size. Cells a cohort has not reached yet are left blank, not counted as 0%. The partial-month rule applies | The classic cohort table; a blank shows the month was not observed, while 0% would claim nobody returned |
| Minimum cohort size | 100 customers. Smaller cohorts are shown, flagged, and left out of comparisons between cohorts | At 100 customers the widest 95% interval for a retention rate is about ±9.8 percentage points; smaller cohorts move too much from chance to compare |
| Inactivity threshold (T) | For each repeat customer, the median of their gaps between consecutive purchases, using only gaps that start before 10 June 2011 (the start of the purchase-model holdout); the next purchase may fall up to the last invoice date. T is the 90th percentile of these customer medians, in whole days. Sensitivity checks: the 75th and 95th percentiles | Each customer counts once, so frequent buyers do not pull T down. Gaps starting before 10 June 2011 have at least 26 weeks to complete; longer gaps can still be cut off, so T is biased short (recorded as a limitation) |
| Inactive customer | Recency in days greater than T at the reference date. T comes from repeat customers and is applied to every customer, one-time buyers included. Called "inactive", never "churned" | Customers do not cancel, so leaving is never observed; the label states what is measured, a silence longer than 9 in 10 repeat customers' usual gap |

**RFM segment map**

| Segment | Rule | Action | Owner |
|---------|------|--------|-------|
| Champions | R 4–5, FM 4–5 | Reward and early access, ask for referrals; no discounts | CRM manager, with the commercial lead for the largest accounts |
| Loyal | R 3, FM 4–5 | Loyalty perks and cross-sell before recency slips further | CRM manager |
| Potential loyalists | R 4–5, FM 2–3 | Next-order nudge and recommendations | CRM manager |
| Recent, low value | R 4–5, FM 1 | Second-purchase onboarding sequence | CRM manager |
| Need attention | R 3, FM 1–3 | Personalised reminder | CRM manager |
| At risk (high value) | R 1–2, FM 4–5 | Personal win-back contact | Commercial lead, with the CRM manager |
| Hibernating | R 1–2, FM 1–3 | Low-cost automated reactivation | CRM manager |
| Lapsed | No purchase in the RFM window | Low-cost reactivation test, or leave out of contact | CRM manager |

The actions are standard CRM practice, not findings; Phase 2 reports each segment's size and revenue share.

**Blinding:** Partly exposed. When these rules were set ([date]), the author had not read or watched any published analysis of this dataset's results and had not opened the data file for this project; its structure was taken from the UCI documentation only. The author's earlier project, excel-customer-retention-revenue-analysis (withdrawn October 2026 after a date import error), used a Kaggle copy whose row count and column names match UCI's Online Retail dataset (1 Dec 2010 to 9 Dec 2011), a period this dataset includes. The author had therefore seen descriptive figures for those transactions (monthly revenue, revenue by country, customer counts and a retention rate), most of them distorted by the import error; none was used to set a rule here. The rules were drafted with an AI assistant, which did not look up or use published results for this dataset; its training data may include such material. Published analyses of this dataset will not be read until the Phase 4 results are written.

---

# Stakeholders

| Stakeholder | Role | Decision Supported | Needs from the Result |
|-------------|------|--------------------|-----------------------|
| CRM / retention manager | Primary: runs the retention, win-back and onboarding contact | Which segments to protect, win back, contact at low cost or leave alone, and in what order | Segment sizes and revenue shares with an action for each; which customers are probably no longer active; revenue at risk by segment |
| Commercial or finance lead | Secondary: answers for revenue and the largest accounts | How much revenue depends on customers who may be lost, and which large accounts need personal contact | Revenue at risk in GBP with its assumptions; how concentrated revenue is in the largest customers; customer value over the next 6 months |

---

# Business Objectives

-

---

# Success Criteria

-

---

# Scope

## Included

- RFM segmentation in SQL, with an action and owner for each named segment
- Cohort retention by first-purchase month, in SQL
- An inactivity (churn) definition for a non-contract business, set by a rule fixed before the data was examined
- Customer value from BG/NBD and Gamma-Gamma, including the probability each customer is still active (P(alive)), checked on a holdout period
- k-means clustering on customer behaviour, compared with the RFM segments
- Revenue at risk on a value-risk grid

## Excluded

- Campaign measurement, uplift modelling and next-best-action: the data has no campaign, contact or response records
- A churn classification model and survival analysis: BG/NBD supplies the probability that a customer is still active, which revenue at risk uses
- Margin-based customer value and retention economics: the data has no cost or margin figures, so value is reported as revenue
- Product and basket analysis: not part of the CRM question

---

# Expected Deliverables

<!-- Keep the items that apply. -->

- [ ] README
- [ ] Executive Summary
- [ ] Technical Report
- [ ] SQL Scripts
- [ ] Python Notebooks
- [ ] Dashboard
- [ ] Presentation
- [ ] Data Dictionary
- [ ] Cleaning Log
- [ ] Assumption Register
- [ ] Project Glossary

---

# Available Data

<!-- Copy source, licence, access date and integrity check from data/raw/SOURCE.txt and data/raw/SHA256SUMS.txt (Playbook Phase 1 → Dataset Library). -->

| Dataset | Source | Publisher/uploader | Refresh Frequency | Status |
|----------|--------|--------------------|-------------------|--------|
| | | | | |

---

# Planned Analytical Approach

<!-- One bullet per phase: what will be done and why. -->

- **Phase 1:**
- **Phase 2:**
- **Phase 3:**
- **Phase 4:**
- **Phase 5:**

---

# Planned Success Metrics

| Metric | Business Meaning | Notes |
|---------|------------------|-------|
| Month-N retention (secondary) | Whether customers from each first-purchase month buy again in later months | Monthly cohorts from March 2010; warm-up cohorts reported separately; unreached cells blank |
| Inactive customer rate (secondary) | How many customers have been silent longer than T, the gap that 9 in 10 repeat customers' usual gaps fall within | Rule-based; T from repeat customers' median gaps, 90th percentile; 75th and 95th as sensitivity checks |
| Net customer revenue (supporting) | What a customer spent, after cancellations | RFM monetary value, value-risk grid value, base of revenue at risk |
| Order value (supporting, model input) | The value of one purchase | Gamma-Gamma input only: each customer's mean over repeat purchases |

<!-- For each metric, add a block answering the ten questions of the Business Metric Design Framework (Playbook Principle 6). Phase 2 checks the unit, denominator and time window. -->

## Month-N retention (secondary)

| Question | Answer |
|----------|--------|
| What is measured? | The share of a monthly cohort that buys again N months after its first month |
| Why does it matter? | It shows how quickly new customers stop buying and whether newer cohorts keep customers better or worse than older ones at the same age |
| How is it calculated? | Cohort customers with a purchase in calendar month (cohort month + N) ÷ cohort size, for N = 1, 2, 3 …; month 0 is 100% by definition (Analysis Rules → Cohort, Month-N retention) |
| What is one unit? | One customer |
| What is the denominator? | Cohort size: customers whose first purchase in the data fell in the cohort month |
| Over what time window? | Cohorts from March 2010 to the last full month; the warm-up cohorts (December 2009 to February 2010) are reported separately |
| In what units or currency? | Percentage of the cohort |
| What assumptions exist? | A customer's first purchase in the data is their first purchase (A-005) |
| What are the limitations? | Some customers in early cohorts bought before the data starts. "Returned in month N" does not show whether a customer is still active. Cohorts under 100 customers are flagged. Months a cohort has not reached yet are blank, so later cohorts have fewer cells |
| How will decisions change? | A month where retention falls steeply shows when onboarding contact matters most; a column that falls across cohorts flags a worsening trend for the CRM manager |

## Inactive customer rate (secondary)

| Question | Answer |
|----------|--------|
| What is measured? | The share of customers whose silence is longer than T, the gap that 9 in 10 repeat customers' usual gaps fall within |
| Why does it matter? | It is the descriptive measure of churn for a business without contracts, and the rule-based check on BG/NBD's P(alive) |
| How is it calculated? | Customers with recency above T at the reference date ÷ customers (Analysis Rules → Inactivity threshold, Inactive customer) |
| What is one unit? | One customer |
| What is the denominator? | All customers with at least one purchase in the data; also reported within RFM segments and cohorts |
| Over what time window? | Recency at the reference date; T measured on gaps starting before 10 June 2011 |
| In what units or currency? | Percentage of customers |
| What assumptions exist? | A customer silent for longer than T has probably stopped buying (A-006) |
| What are the limitations? | A rule, not a probability: a customer just past T and one silent for two years are counted the same. T is biased short by censoring. Sensitive to the percentile chosen, so the 75th and 95th are reported |
| How will decisions change? | It sizes the win-back group and shows which segments and cohorts hold most inactive customers |

## Net customer revenue (supporting)

| Question | Answer |
|----------|--------|
| What is measured? | The revenue a customer kept: product sales minus product cancellations |
| Why does it matter? | It is the monetary value in RFM, the value in the value-risk grid, and the base of revenue at risk |
| How is it calculated? | Sum of line revenue (quantity × price) on valid product lines, minus the value of cancellation lines on product codes, both dated inside the window (Analysis Rules → Net customer revenue) |
| What is one unit? | One customer (Customer ID) |
| What is the denominator? | None; it is a total per customer. Shares of revenue divide by the total net customer revenue of all customers in the window |
| Over what time window? | The window of the analysis using it: the 365-day RFM window for monetary value; stated with each use elsewhere |
| In what units or currency? | Pounds sterling (GBP), as documented by UCI |
| What assumptions exist? | Prices are in GBP (documentation-based, A-002); a cancellation reduces revenue on the date it is recorded |
| What are the limitations? | Revenue, not margin: the data has no costs. A cancellation of an order placed before the window lowers the window's revenue. Rows without a Customer ID are not included |
| How will decisions change? | It ranks customers and segments by money at stake, which decides where retention effort goes first |

## Order value (supporting, model input)

| Question | Answer |
|----------|--------|
| What is measured? | The value of one purchase, and each customer's average over their repeat purchases |
| Why does it matter? | Gamma-Gamma uses each customer's average repeat order value to estimate spend per future purchase, which feeds customer value |
| How is it calculated? | Order value = sum of line revenue on valid product lines in one purchase (customer-day); cancellations not subtracted. Gamma-Gamma input = the mean order value of the customer's repeat purchases (every purchase after the first), in the period the model is fitted on |
| What is one unit? | One purchase (customer-day); the Gamma-Gamma input is one value per customer |
| What is the denominator? | None per purchase. A customer's average repeat order value divides by their number of repeat purchases (purchases minus one), the standard BG/NBD and Gamma-Gamma setup (Fader and Hardie), which PyMC-Marketing follows |
| Over what time window? | The calibration period (1 December 2009 to 9 June 2011) for validation, and the full period for final scores |
| In what units or currency? | Pounds sterling (GBP) |
| What assumptions exist? | Spend per order is unrelated to purchase frequency; the correlation between them is checked before Gamma-Gamma is used. The model is fitted only on customers with at least one repeat purchase, because the average is undefined without one |
| What are the limitations? | Gross of cancellations, so it can exceed what a customer finally paid; net customer revenue covers that. The first purchase does not enter the average. Not used in any reported revenue total |
| How will decisions change? | Indirectly, through customer value and revenue at risk |

---

# Known Risks

| Risk | Potential Impact | Mitigation |
|------|------------------|------------|
| | | |

---

# Constraints

<!-- Data, time, tool and resource limits, for example platform quotas or missing variables. -->

-

---

# Initial Assumptions

| Assumption | Reason | Validation Planned |
|------------|--------|--------------------|
| A-001: Rules fixed in Phase 0 were not shaped by prior knowledge of this dataset's results | Earlier withdrawn project on these transactions; widely used public dataset; AI training data | Not testable; disclosed in the blinding statement |
| A-002: Prices and revenue are in pounds sterling | Stated in the UCI documentation | Not testable; documentation-based |
| A-003: One Customer ID identifies one buying account across the whole period | Every customer-level analysis links purchases by Customer ID | Phase 1: customers in more than one country, unusual patterns |
| A-004: A customer-day is one buying occasion | Purchase definition | Phase 4: invoice-based sensitivity check |
| A-005: A customer's first purchase in the data is their first purchase with the business | Cohorts and customer age start there | Three-month warm-up; remainder not measurable |
| A-006: A customer silent for longer than T has probably stopped buying | Inactivity is inferred from silence | Phase 4: compared with P(alive) and holdout purchases |

This table is the Phase 0 snapshot. Validation results are tracked in [docs/assumption_register.md](docs/assumption_register.md).

---

# Dependencies

<!-- Anything required before analysis can begin: access, accounts, credentials, data. Tick each when it is in place. -->

- [ ]

---

# Planned Workflow

- [ ] Phase 0 — Scoping & Project Setup
- [ ] Phase 1 — Data Loading, Cleaning & Exploration
- [ ] Phase 2 — Business Analysis
- [ ] Phase 3 — Analytical Method Selection
- [ ] Phase 4 — Advanced Analytics & Modelling
- [ ] Phase 5 — Reporting, Communication & Publication

---

# Project Notes

<!-- Facts confirmed during the project, with where they were confirmed, kept separate from points that can only be taken from documentation. -->

---

# Revision History

| Date | Version | Summary |
|------|---------|---------|
| 2026-12-04 | 1.0 | Initial project charter created. |
