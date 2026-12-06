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
| Status | Phase 4 complete |
| Author | Taofeek Salami |
| Date Created | 2026-12-04 |
| Last Updated | 2026-12-06 |

---

# Business Context

UCI Online Retail II holds two years of invoice lines from a UK-based, non-store online retailer. According to the dataset's documentation, the company mainly sells all-occasion giftware, many of its customers are wholesalers, prices are in pounds sterling, invoice numbers starting with "C" are cancellations, and the data covers 1 December 2009 to 9 December 2011. These points come from the documentation and are checked against the data in Phase 1.

This is a portfolio project. The stakeholders are the roles that would normally use this analysis in a retail CRM team; no real stakeholder commissioned it. It rebuilds [excel-customer-retention-revenue-analysis](https://github.com/HarjiiBoss/excel-customer-retention-revenue-analysis), withdrawn in October 2026 after a date import error.

---

# Business Problem

The business is an online retailer. Many of the retailer's customers are wholesalers, according to the dataset's documentation. Customers have no contract to cancel, so they may stop ordering without notice. To direct retention and win-back effort, the CRM team needs to know which customers are probably no longer active, which valuable customers are at risk, and how much revenue depends on customers who may already be lost.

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

# Analysis Rules

<!-- For observational projects (no randomised change), in place of Decision Rules above. Set before any query or notebook returns outcome data (Playbook Part II, Phase 0 → Analysis Rules for Observational Projects). Typical rules: minimum segment size, how many comparisons are corrected and how, the size of difference worth acting on. Every rule has its reason; a judgement call is stated as one. Delete this section for experiments. -->

Set before any outcome data was examined.

| Rule | Value | Reason |
|------|-------|--------|
| Date parsing | InvoiceDate is parsed with an explicit format, never the default. Phase 1 confirms that no date fails to parse and that the earliest and latest dates match the documented range (1 December 2009 to 9 December 2011); any difference stops the analysis until it is explained in the cleaning log | The earlier project on these transactions was withdrawn because dates written month-first were read day-first, which emptied 57% of the dates and swapped the rest |
| Duplicate lines | Exact duplicate lines (every column identical) are counted in Phase 1, and the decision to keep or remove them is logged in the cleaning log with its reason | They change revenue and line counts, and whether they are real repeats or export errors cannot be decided before the data is seen |
| Customer population | A customer is a Customer ID. Rows without a Customer ID are kept in business-level totals, left out of every customer-level analysis, and their share of rows and of revenue is reported | A row without an ID cannot be linked to a customer's history; reporting its share shows how much of the business the customer analysis covers. Treating each such invoice as its own customer would invent one-time buyers |
| Customer country | The country of the customer's first purchase; customers recorded in more than one country are counted in Phase 1 | Country is descriptive only and no rule depends on it; a fixed rule avoids choosing after seeing the data |
| Valid product line | Quantity above 0, price above 0, on an invoice that is not a cancellation, with a stock code that is a product. Codes that are not products are identified in Phase 1 from the stock code and description, listed in the cleaning log and flagged. Lines flagged `overlap_copy`, `duplicate_copy` or `reversed` are not valid product lines (see Copies and Reversed purchases) | Purchases and order values describe goods bought; fees, postage and adjustments are not buying behaviour |
| Purchase | A customer-day with at least one valid product line. A cancellation invoice is never a purchase, and a day with only non-product lines is not a purchase. Sensitivity check: purchases counted as non-cancelled invoices (Phase 4) | One basket split across invoices on the same day is one buying occasion; counting invoices would inflate frequency and create gaps of 0 days between purchases |
| Net customer revenue | Valid product-line revenue minus the value of cancellation lines on product codes that are not flagged `overlap_copy`, `duplicate_copy` or `reversed`, both in the window the metric uses, each cancellation counted on its own date. Customers with zero or negative net revenue are flagged, not removed | Matches what finance would recognise as a customer's revenue. Phase 1 checks how many cancellations match an earlier purchase by the same customer, since some may cancel orders placed before the data starts |
| Order value | Gross valid product-line revenue in one purchase (customer-day); used only as the Gamma-Gamma input | Gamma-Gamma models positive spend per purchase; cancellations dated days later cannot be assigned to one purchase |
| Repeat customer rate | Customers with 2 or more purchases in the window ÷ customers with at least 1 purchase in the window, reported for the full period and for the RFM window, with a 95% Wilson interval | The simplest measure of whether customers come back; two windows show the whole history and the current year without blending them |
| Revenue per customer | Net customer revenue in the window ÷ customers with at least 1 purchase in the window, for the full period and the RFM window | Puts revenue on a per-customer basis so periods with different customer counts can be compared |
| Average purchase value (monthly) | Valid product-line revenue on lines with a Customer ID in the month ÷ purchases in the month. Named apart from Order value, which is the Gamma-Gamma input | A monthly spend-per-visit trend for the KPI baseline; a separate name stops it being read as the model's Order value |
| Copies | Lines flagged in the clean layer as `overlap_copy` (the 2009-2010 sheet's lines dated 1 to 9 December 2010, which the 2010-2011 sheet also holds) or `duplicate_copy` (each extra copy of a line repeated exactly, every column identical, within one sheet) are left out of every count and total | Added after the Phase 1 quality checks (cleaning log, 4 December 2026): keeping them would count the same lines twice. Whether exact repeats within a sheet are export repeats or genuine second scans cannot be shown from the data; treating them as repeats is a judgement |
| Reversed purchases | Each cancellation line is paired with the most recent unpaired purchase line from the same customer, dated no later than the cancellation, with the same stock code, the same quantity (cancelled quantity = −purchased quantity) and the same price to a tenth of a penny. Both lines are flagged `reversed` and left out of purchases, order value and net customer revenue. Cancellations without such a match are not paired and reduce net customer revenue as before | Added after the Phase 1 quality checks, before any RFM, retention, T or model figure was computed: a fully cancelled order would otherwise count as a purchase and give an order value with no sale behind it (the largest, 80,995 units, would be an order value of about £168,000). The same-price condition was added in revision 1.3: a matching price is the strongest evidence in the data that a cancellation reverses that exact line |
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
| Purchase model | MBG/NBD (modified BG/NBD) is the primary model; plain BG/NBD is fitted alongside for comparison. Time unit: days | Plain BG/NBD lets a customer drop out only after a repeat purchase, so every one-time buyer has P(alive) = 1 however long they have been silent, which would understate revenue at risk. MBG/NBD also allows drop-out after the first purchase. Days match the purchase definition (one customer-day) |
| Calibration and holdout | Calibration period 1 December 2009 to 9 June 2011; holdout 10 June to 9 December 2011 (26 weeks). The holdout check covers customers whose first purchase falls in the calibration period. Final scores come from a refit on the full period, as of the reference date | A model is checked on purchases it has not seen before it is trusted; 26 weeks is long compared with most customers' gaps between purchases and leaves 18 months to fit on |
| Warm-up customers in the model | The model is fitted on all customers; as a sensitivity check it is refitted without customers whose first purchase falls in December 2009 to February 2010 | Customers who bought before the data starts look younger than they are, which can shift P(alive); the refit shows whether results depend on them |
| Model pass mark | Both required, judged on the holdout: (i) total predicted holdout purchases within ±10% of actual; (ii) for each group of customers by repeat purchases in the calibration period (0, 1, 2 … 6, 7+) with at least 100 customers, predicted ÷ actual holdout purchases between 0.8 and 1.2, and not every group on the same side of 1. Applies to MBG/NBD | Set before any prediction is seen, so a weak fit cannot be explained away afterwards. Both thresholds are judgements with no business data behind them. Rule (ii) catches a model that is right in total but wrong for light or heavy buyers |
| Model fallback | If MBG/NBD fails the pass mark: the failure is reported, the inactive customer rule replaces P(alive) as the risk axis, revenue at risk becomes the net customer revenue in the RFM window of inactive customers in the grid population, and customer value is not reported. If T is 365 days or more, no customer in the grid population can be inactive; the fallback then reports that revenue at risk cannot be sized, rather than £0 | A failed model must not feed money figures; the fallback is fixed now so a failure changes the method in a declared way. Every grid customer bought in the last 365 days, so with T of 365 days or more a zero would come from the definitions, not the data |
| Gamma-Gamma check | Before fitting, Pearson's r between repeat purchases and average repeat order value is computed on the calibration period for customers with at least one repeat purchase; Spearman's r is reported alongside for information. Gamma-Gamma is used only if \|r\| < 0.3 | Gamma-Gamma assumes spend per order is unrelated to how often a customer buys. The 0.3 is a judgement. A few very large customers can drive Pearson's r on skewed spend, which Spearman's r shows |
| Gamma-Gamma fallback | If the check fails: the failure is reported, and each customer's historical average repeat order value replaces the Gamma-Gamma estimate; one-time buyers get the mean of the customers' average repeat order values | Keeps customer value computable without a model whose main assumption failed |
| Customer value horizon | 26 weeks (6 months) after the reference date, matching the validated holdout. No discounting | The model is only used as far ahead as it was tested. Over six months discounting changes little, and the data gives no cost of capital to set a rate |
| One-time buyers' order value | Customers with no repeat purchase get the population mean order value that Gamma-Gamma gives at zero repeat purchases | The model has no spend history of their own to use; the value block states this |
| Value-risk grid population | Customers with net customer revenue above zero in the RFM window. Lapsed customers stay a separate group; customers with zero or negative net revenue are counted and left out | Revenue at risk is about recent revenue; lapsed customers have none in the window |
| Value-risk grid axes | Risk = 1 − P(alive) at the reference date, from the final MBG/NBD fit. Value = net customer revenue in the RFM window | Predicted customer value already includes P(alive), so a high-risk customer would have low predicted value by construction and the high-value, high-risk cell would be empty for arithmetic reasons. Recent revenue is measured without the model |
| Value-risk grid cut-offs | High risk: P(alive) below 0.5. High value: the top 20% of the grid population by net customer revenue; the share of revenue that 20% holds is reported | Below 0.5 a customer is more likely gone than active. The top 20% is a judgement with no business data behind it |
| Revenue at risk | Sum over the grid population of (1 − P(alive)) × net customer revenue in the RFM window, reported in total, by grid cell and by RFM segment | An upper bound: it assumes all of a customer's recent revenue is lost if they are gone and none would be recovered |
| Clustering population | The value-risk grid population: customers with a purchase in the RFM window and net customer revenue above zero | The same customers as the RFM scoring and the grid, so the comparison with RFM is like for like; logarithms cannot take zero or negative values |
| Clustering features | Purchases in the RFM window; average order value = mean order value over all purchases in the RFM window (not the repeat-only Gamma-Gamma input); recency in days; tenure = days from the first purchase in the data to the reference date. log1p is applied to purchases and average order value, then all four are standardised to mean 0 and standard deviation 1 | Clustering adds something only with behaviour RFM does not use: order size and tenure can separate, for example, new bulk buyers from long-standing small regulars. Net revenue is left out because it is close to purchases × average order value. Tenure is shorter than real tenure for customers who bought before the data starts (A-005). Without scaling, the feature with the largest units would decide the clusters |
| Choosing k | k-means for k = 2 to 8, n_init 20, seed 42. A k is eligible if the median adjusted Rand index (ARI) of its labels across 10 seeds and 20 bootstrap samples is at least 0.8, and every cluster holds at least 5% of customers. Among eligible k, the one with the highest silhouette score is chosen | Fixed before any clustering is run, so k is not picked by eye. Stability shows the groups are structure, not noise; the size floor stops clusters that only isolate outliers. The 0.8 and the 5% are judgements |
| Clustering fallback | If no k is eligible, the project reports that no stable cluster structure was found and keeps the RFM segments as the only segmentation | An unstable clustering would give actions to groups that change with the random seed |
| Clustering against RFM | Clusters are profiled in original units, then named and given actions. They are compared with the RFM segments in a cross-tab and by the ARI between the two groupings, with a plain statement of whether clustering found a group RFM does not | Shows whether the extra features add anything beyond RFM |
| Minimum reporting size | 100 customers for RFM segments, clusters and value-risk grid cells. Smaller groups are shown, flagged and not compared | The same floor as the cohorts: at 100 customers the widest 95% interval for a rate is about ±9.8 percentage points |
| Statistical tests | No significance tests. Every rate is reported with a 95% Wilson interval; differences between groups are described with their intervals, never as "significantly different" | Decisions in this project come from rules set in advance (segment map, grid cut-offs, model pass mark), not from tests. Testing RFM segments on R, F or M would be circular, because the segments are built from them. The Wilson interval stays inside 0 to 1 and holds up for small groups and rates near 0 or 1 |
| Largest customers | The top 1% of customers by net customer revenue over the full period are flagged in Phase 1 and kept in the main results; their share of net customer revenue is reported. In Phase 4, four results are rerun without them: RFM segment revenue shares, the k-means choice and profiles, the Gamma-Gamma fit and total customer value, and total revenue at risk; each is reported as keeping or changing its direction and rough size | Many customers are documented as wholesalers. A few very large accounts can fill the top monetary score, pull cluster centres, stretch Gamma-Gamma's tail and dominate revenue at risk. They are real customers, so they stay in; the reruns show how much the results depend on them. The 1% is a judgement, set before anyone knows who they are |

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

**Blinding:** Partly exposed. When these rules were set (4 December 2026), the author had not read or watched any published analysis of this dataset's results and had not opened the data file for this project; its structure was taken from the UCI documentation only. The author's earlier project, excel-customer-retention-revenue-analysis (withdrawn October 2026 after a date import error), used a Kaggle copy whose row count and column names match UCI's Online Retail dataset (1 Dec 2010 to 9 Dec 2011), a period this dataset includes. The author had therefore seen descriptive figures for those transactions (monthly revenue, revenue by country, customer counts and a retention rate), most of them distorted by the import error; none was used to set a rule here. The rules were drafted with an AI assistant, which did not look up or use published results for this dataset; its training data may include such material. Published analyses of this dataset will not be read until the Phase 4 results are written.

---

# Stakeholders

| Stakeholder | Role | Decision Supported | Needs from the Result |
|-------------|------|--------------------|-----------------------|
| CRM / retention manager | Primary: runs the retention, win-back and onboarding contact | Which segments to protect, win back, contact at low cost or leave alone, and in what order | Segment sizes and revenue shares with an action for each; which customers are probably no longer active; revenue at risk by segment |
| Commercial or finance lead | Secondary: answers for revenue and the largest accounts | How much revenue depends on customers who may be lost, and which large accounts need personal contact | Revenue at risk in GBP with its assumptions; how concentrated revenue is in the largest customers; customer value over the next 6 months |

---

# Business Objectives

- Segment active customers with RFM and give each segment an action and an owner.
- Describe repeat buying by first-purchase cohort.
- Define inactivity for a business without contracts and size the inactive customer base.
- Estimate each customer's P(alive) and 26-week value with MBG/NBD and Gamma-Gamma, checked on a holdout period.
- Establish whether behaviour-based clusters find groups that the RFM segments miss.
- Size revenue at risk on a value-risk grid and rank where retention and win-back effort goes first.

---

# Success Criteria

- Every rate is published with its numerator, denominator, unit and time window, and a 95% Wilson interval.
- Every analysis follows the Analysis Rules as committed before the data file was opened; any later change is recorded in Revision History and reported with the findings.
- Dates parse with no failures and match the documented range, and the raw and clean layers reconcile (rows, invoices, customers, revenue and date range) before Phase 2 starts.
- The purchase model is reported against its pass mark, whether it passes or fails, and a fallback is applied as written.
- Every notebook runs from a fresh kernel, and every figure in the write-up is found in the outputs.
- P(alive), customer value and revenue at risk are stated as model estimates, and no finding uses causal language.

---

# Scope

## Included

- RFM segmentation in SQL, with an action and owner for each named segment
- Cohort retention by first-purchase month, in SQL
- An inactivity (churn) definition for a non-contract business, set by a rule fixed before the data was examined
- Customer value from MBG/NBD (with BG/NBD fitted alongside for comparison) and Gamma-Gamma, including the probability each customer is still active (P(alive)), checked on a 26-week holdout period
- k-means clustering on customer behaviour, compared with the RFM segments
- Revenue at risk on a value-risk grid

## Excluded

- Campaign measurement, uplift modelling and next-best-action: the data has no campaign, contact or response records
- A churn classification model and survival analysis: MBG/NBD supplies the probability that a customer is still active, which revenue at risk uses
- Margin-based customer value and retention economics: the data has no cost or margin figures, so value is reported as revenue
- Product and basket analysis: not part of the CRM question

---

# Expected Deliverables

- [ ] README
- [ ] Executive Summary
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

| Dataset | Source | Publisher/uploader | Refresh Frequency | Status |
|----------|--------|--------------------|-------------------|--------|
| UCI Online Retail II: one Excel file, `online_retail_II.xlsx`, with two sheets (Year 2009-2010, Year 2010-2011) | [UCI Machine Learning Repository, dataset 502](https://archive.ics.uci.edu/dataset/502/online+retail+ii) | UCI Machine Learning Repository; cite Chen, D. (2012), Online Retail II [Dataset], https://doi.org/10.24432/C5CG6D | Historical; 1 December 2009 to 9 December 2011 according to the documentation | Downloaded 29 October 2026. Licence CC BY 4.0 (sharing and adaptation allowed with credit). SHA-256 checked by `new_project.py` on 4 December 2026 against `data/raw/SHA256SUMS.txt`; the file is linked into `data/raw/` and not committed |

---

# Planned Analytical Approach

- **Phase 1:** Check the checksum, read both sheets once into a raw layer with every column as text, parse dates with an explicit format and check the range, profile the data, run the quality checks (cancellations, non-product codes, duplicate lines, overlap between the sheets, customers in more than one country, extreme values), build the clean layer with flag columns, reconcile raw and clean, and build the customer table with the largest-customer flag.
- **Phase 2:** Build the KPI baseline and revenue concentration, RFM scores and segments in SQL, cohort retention in SQL, and the inactivity threshold with the inactive customer rate.
- **Phase 3:** Confirm each Phase 4 method against a simpler alternative, write the validation plan, and choose between a MAP fit and full sampling for the purchase model.
- **Phase 4:** Fit MBG/NBD and BG/NBD on the calibration period, check them on the holdout, refit on the full period, then Gamma-Gamma and customer value, k-means against RFM, the value-risk grid and revenue at risk, and the sensitivity checks (invoice-based purchases, T at the 75th and 95th percentiles, without warm-up customers, without the largest customers).
- **Phase 5:** Write the executive summary first, then the README, Tableau dashboard, project page and presentation notes, and run the publication checks before the repository goes public.

---

# Planned Success Metrics

| Metric | Business Meaning | Notes |
|---------|------------------|-------|
| Revenue at risk (primary) | How much recent revenue sits with customers who are probably no longer active | (1 − P(alive)) × net customer revenue in the RFM window; an upper bound |
| P(alive) (secondary) | How likely each customer is to still be buying | MBG/NBD, checked on a 26-week holdout against a pass mark fixed in advance |
| Customer value, 26 weeks (secondary) | What each customer is expected to spend in the next six months | Expected purchases × expected order value; revenue, not margin; not discounted |
| Month-N retention (secondary) | Whether customers from each first-purchase month buy again in later months | Monthly cohorts from March 2010; warm-up cohorts reported separately; unreached cells blank |
| Inactive customer rate (secondary) | How many customers have been silent longer than T, the gap that 9 in 10 repeat customers' usual gaps fall within | Rule-based; T from repeat customers' median gaps, 90th percentile; 75th and 95th as sensitivity checks |
| Net customer revenue (supporting) | What a customer spent, after cancellations | RFM monetary value, value-risk grid value, base of revenue at risk |
| Order value (supporting, model input) | The value of one purchase | Gamma-Gamma input only: each customer's mean over repeat purchases |

<!-- For each metric, add a block answering the ten questions of the Business Metric Design Framework (Playbook Principle 6). Phase 2 checks the unit, denominator and time window. -->

## Revenue at risk (primary)

| Question | Answer |
|----------|--------|
| What is measured? | The recent revenue that sits with customers who are probably no longer active |
| Why does it matter? | It puts a money figure on the retention problem and ranks where win-back effort protects the most revenue |
| How is it calculated? | Sum over the grid population of (1 − P(alive)) × net customer revenue in the RFM window (Analysis Rules → Revenue at risk). If the purchase model fails its pass mark, the net customer revenue of inactive customers instead, or, if T is 365 days or more, a statement that revenue at risk cannot be sized (Analysis Rules → Model fallback) |
| What is one unit? | One customer; summed to the total, grid cells and RFM segments |
| What is the denominator? | None; it is a total. Shares divide by the grid population's total net customer revenue in the RFM window |
| Over what time window? | Revenue over the 365-day RFM window; P(alive) at the reference date |
| In what units or currency? | Pounds sterling (GBP) |
| What assumptions exist? | P(alive) from the purchase model is close to the true chance a customer is active (checked on the holdout). All recent revenue of a customer who is gone is lost (A-009) |
| What are the limitations? | An upper bound: no revenue is assumed to come back, and no contact is assumed to work. Revenue, not margin. Customers with zero or negative net revenue in the window and lapsed customers are not included |
| How will decisions change? | The grid cells and segments with the most revenue at risk are the ones the CRM manager and commercial lead act on first |

## P(alive) (secondary)

| Question | Answer |
|----------|--------|
| What is measured? | The model's probability that a customer is still buying at the reference date |
| Why does it matter? | It is the risk axis of the value-risk grid and the probability in revenue at risk |
| How is it calculated? | From MBG/NBD fitted on each customer's repeat purchases, time from first to last purchase, and time since first purchase, in days (Analysis Rules → Purchase model, Calibration and holdout). Plain BG/NBD is reported alongside for comparison |
| What is one unit? | One customer |
| What is the denominator? | None; a probability per customer |
| Over what time window? | Checked on the 26-week holdout; final values from the full-period fit at the reference date |
| In what units or currency? | Probability from 0 to 1 |
| What assumptions exist? | Each customer buys at a steady rate while active and can drop out after any purchase, including the first (A-007). Customer age starts at the first purchase in the data (A-005) |
| What are the limitations? | A model estimate, not an observed outcome. Customers who bought before the data starts look younger than they are. A seasonal buying pattern breaks the steady-rate assumption |
| How will decisions change? | Customers below 0.5 count as high risk on the grid |

## Customer value, 26 weeks (secondary)

| Question | Answer |
|----------|--------|
| What is measured? | The revenue a customer is expected to bring in over the 26 weeks after the reference date |
| Why does it matter? | It ranks active customers by what they are likely to be worth next, beside the backward-looking net customer revenue |
| How is it calculated? | Expected purchases in the next 26 weeks (MBG/NBD) × expected order value (Gamma-Gamma, or the fallback in Analysis Rules → Gamma-Gamma fallback). Not discounted |
| What is one unit? | One customer |
| What is the denominator? | None; a value per customer, summed for segments |
| Over what time window? | The 26 weeks after the reference date |
| In what units or currency? | Pounds sterling (GBP), revenue not margin |
| What assumptions exist? | The purchase model passed its pass mark. Order value is unrelated to purchase frequency (A-008). One-time buyers get the population mean order value |
| What are the limitations? | Revenue, not margin: the data has no costs. One-time buyers' values rest on the population, not their own spend. Not reported if the purchase model fails its pass mark |
| How will decisions change? | Active customers with high expected value are the ones to protect; it is not used on the value-risk grid |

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
| Why does it matter? | It is the descriptive measure of churn for a business without contracts, and the rule-based check on the purchase model's P(alive) |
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
| Dates read with day and month swapped | Most dates are lost or wrong, as in the withdrawn project | Analysis Rules → Date parsing: explicit format, no failures, range checked before anything else |
| Rows without a Customer ID hold a large share of revenue | The customer analysis covers less of the business than the totals suggest | Their share of rows and revenue is reported (Analysis Rules → Customer population) |
| Cancellations of orders placed before the data starts | Net customer revenue is understated for some customers | Phase 1 checks how many cancellations match an earlier purchase; zero or negative customers are flagged |
| Customers who bought before December 2009 appear new | Early cohorts and customer age are distorted | Three-month warm-up; model refit without warm-up customers (A-005) |
| The purchase model fits poorly, for example through seasonal or wholesale buying | P(alive), customer value and revenue at risk are wrong | Pass mark and fallback fixed before any prediction is seen (A-007) |
| A few very large customers dominate the results | Segment shares, clusters, customer value and revenue at risk depend on a handful of accounts | Top 1% flagged and four results rerun without them |
| Censoring shortens T | The inactive rate is overstated | Gaps measured only from purchases before the holdout; 75th and 95th percentiles as sensitivity checks |
| Prior knowledge of this dataset's results | Rules shaped by known results make the findings look stronger | Blinding statement; no published analyses read until the Phase 4 results are written (A-001) |
| Memory on an 8 GB laptop when reading the Excel file | Loads are slow or fail | The file is read once into the raw layer; later steps read the processed files |

---

# Constraints

- Data: transactions only. There are no costs or margins, no campaign or contact records, and no customer attributes beyond country, so value is revenue and campaigns cannot be measured.
- Identity: Customer ID is the only customer key; rows without one cannot be linked to a customer.
- Time: about two years of data, with a partial final month; the 26-week holdout limits how far ahead the purchase model is used.
- Tools: an 8 GB laptop; DuckDB runs in the Python process, and the purchase models use PyMC-Marketing.
- Licence: CC BY 4.0, so the dataset is credited wherever data or results are shared.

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
| A-007: Each customer buys at a steady rate while active | The purchase model assumes it | Phase 2 monthly trend; Phase 4 holdout pass mark |
| A-008: Order value is unrelated to purchase frequency | Gamma-Gamma assumes it | Phase 4: correlation check on the calibration period |
| A-009: All recent revenue of a customer who is gone is lost | Revenue at risk is defined as an upper bound | Not testable; stated with every revenue at risk figure |

This table is the Phase 0 snapshot. Validation results are tracked in [docs/assumption_register.md](docs/assumption_register.md).

---

# Dependencies

- [x] Dataset in the Dataset Library with `SOURCE.txt` and `SHA256SUMS.txt`; checksum passed when the project was created (4 December 2026)
- [x] Python environment with DuckDB and PyMC-Marketing; test install passed on the libraries' own example data (4 December 2026)
- [x] Blinding statement dated and committed before the data file is opened

---

# Planned Workflow

- [x] Phase 0 — Scoping & Project Setup
- [x] Phase 1 — Data Loading, Cleaning & Exploration
- [x] Phase 2 — Business Analysis
- [x] Phase 3 — Analytical Method Selection
- [x] Phase 4 — Advanced Analytics & Modelling
- [ ] Phase 5 — Reporting, Communication & Publication

---

# Project Notes

Confirmed in `notebooks/01_data_loading.ipynb` (4 December 2026):

- The file matches its recorded checksum. It has two sheets, Year 2009-2010 (525,461 lines) and Year 2010-2011 (541,910 lines), 1,067,371 in total, as documented.
- Both sheets have the same eight headers. Three differ from the names on the UCI page: `Invoice` (InvoiceNo), `Price` (UnitPrice) and `Customer ID` (CustomerID).
- Every InvoiceDate value arrived as an Excel date; none arrived as text.
- Customer ID is empty on 243,007 lines; every other value arrived as a whole number.

Confirmed in `notebooks/02_cleaning_eda.ipynb` (4 December 2026):

- Every InvoiceDate parses with the explicit format; the range is 1 December 2009 to 9 December 2011, as documented, and all 31 days of the month appear.
- The two sheets hold identical lines for 1 to 9 December 2010 (22,523 lines each).
- Invoice prefixes are "C" (cancellations) and "A" (six bad-debt adjustments, not mentioned in the documentation).
- 5,839 customers have at least one valid purchase; the clean layer reconciles with the raw layer on lines, invoices, customers, countries, revenue and dates.

---

# Revision History

| Date | Version | Summary |
|------|---------|---------|
| 2026-12-04 | 1.0 | Initial project charter created. |
| 2026-12-04 | 1.1 | Phase 0 scoping: business question, scope, metric definitions and Analysis Rules (committed in four groups before the data file was opened), assumptions A-001 to A-009. |
| 2026-12-04 | 1.2 | Analysis Rules: Copies and Reversed purchases added; Valid product line and Net customer revenue now leave out copies and reversed pairs. Changed after the Phase 1 quality checks found the two sheets overlapping on 1 to 9 December 2010, exact repeats within a sheet, and fully cancelled orders counting as purchases; no RFM, retention, T or model figure had been computed. |
| 2026-12-04 | 1.3 | Analysis Rules → Reversed purchases: pairs must also have the same price. Changed after the Phase 1 price check found 218 of 6,228 pairs with different prices on their two lines (net £55,582.66); no RFM, retention, T or model figure had been computed. |
| 2026-12-05 | 1.4 | Analysis Rules: Repeat customer rate, Revenue per customer and Average purchase value (monthly) added for the Phase 2 KPI baseline, before any Phase 2 query was run. Phase 1 exploration had already shown lines by month and the spread of net revenue per customer; no repeat rate, RFM, retention, T or model figure had been computed. |
