# Phase 4 — Advanced Analytics & Modelling

This document records the analyses run in Phase 4 and their results: the purchase model checked on a holdout, P(alive) and customer value, revenue at risk on the value-risk grid, k-means against the RFM segments, and the sensitivity checks fixed in Phase 3. They inform which customers the CRM team should protect, win back or leave alone, and how much recent revenue sits with customers who are probably no longer active. The methods and their justification are in [phase_03_method_selection.md](phase_03_method_selection.md); the rules are in [PROJECT_INFO.md](../PROJECT_INFO.md).

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | Complete |
| Started | 2026-12-05 |
| Completed | 2026-12-05 |
| Owner | Taofeek Salami |
| Branch | `phase-4-advanced-analysis` |

---

# Work Done

<!-- One row per notebook section, in the order run. Say which inputs were reconciled with Phase 2 before testing. -->

| Section | Analysis | Method |
|---------|----------|--------|
| 4.1 Step 1: model inputs | Frequency, recency, T and holdout purchases for the 4,935 customers first seen in the calibration period (`sql/04_modelling.sql` steps 1 to 3) | SQL. Reconciled with `purchase_days`: 23,206 calibration purchases and 7,720 holdout purchases by these customers; recency never above T; T at least 1 |
| 4.1 Step 2: calibration fits | MBG/NBD and BG/NBD on 1 December 2009 to 9 June 2011 | PyMC-Marketing 1.5.0, MAP with flat priors, seed 42; each fit asserted to return one point |
| 4.1 Step 3: holdout check | Predicted against actual purchases from 10 June to 9 December 2011, in total and by repeat-purchase group | Model pass mark (Analysis Rules) |
| 4.1 Step 4: hand check | P(alive) for three customers from the fitted parameters | Closed-form MBG/NBD formula |
| 4.2 Step 5: full-period refit | MBG/NBD and BG/NBD refitted for all 5,839 customers with T measured to 10 December 2011 (`sql/04_modelling.sql` steps 4 and 5); P(alive) and expected purchases over 26 weeks (182 days) | Reconciled with Phases 1 and 2: 32,717 purchases, 1,860 inactive customers, 4,247 in the grid population. MAP with flat priors, seed 42 |
| 4.2 Step 6: P(alive) summaries | P(alive) for one-time and repeat customers under both models, and by RFM segment | Mean, median and share below 0.5 with Wilson intervals |
| 4.2 Step 7: inactive rule against P(alive) | Cross-tab of the Phase 2 inactive flag (T = 281 days) against P(alive) below 0.5 | Agreement rate with Wilson interval (A-006) |
| 4.3 Step 8: Gamma-Gamma check | Pearson's r (Spearman's r alongside) between repeat purchases and average repeat order value, calibration period (`sql/04_modelling.sql` step 6) | Gamma-Gamma check rule. Repeat counts reconciled with the purchase model's frequency in both periods |
| 4.3 Step 9: expected order value | Gamma-Gamma on the 4,172 full-period repeat customers; one-time buyers at the population mean | MAP with flat priors, seed 42; hand check of the expected-spend formula |
| 4.3 Step 10: customer value | Expected purchases over 26 weeks × expected order value, by customer type and RFM segment | Customer value horizon rule; not discounted |
| 4.5 Step 11: grid population | Every customer placed in the grid population, Lapsed or zero/negative net revenue (`sql/04_modelling.sql` steps 7 and 8) | Value-risk grid population rule. Reconciled: 4,247 grid customers as in group 2; revenue adds back to the Phase 2 RFM-window total |
| 4.5 Step 12: revenue at risk | (1 − P(alive)) × net customer revenue in the RFM window, in total, by grid cell and by RFM segment | Value-risk grid axes and cut-offs, Revenue at risk rules; cells and segments add back to the total |
| 4.4 Step 13: clustering features | Purchases, average order value, recency and tenure for the 4,247 grid customers (`sql/04_modelling.sql` step 9); seeds and bootstrap samples drawn once from `default_rng(42)` | log1p on purchases and average order value, then standardised (Clustering features rule) |
| 4.4 Step 14: choosing k | k = 2 to 8: median ARI across 10 seeds and 20 bootstrap samples, smallest cluster share, silhouette | k-means, n_init 20, seed 42 (Choosing k rule) |
| 4.4 Step 15: profiles and comparison with RFM | Clusters in original units; cross-tab and ARI against the RFM segments | Clustering against RFM rule |
| 4.6 Step 16: invoice-based purchases | Model inputs counted in invoices (`sql/04_modelling.sql` steps 10 and 11); MBG/NBD calibration fit, pass mark, full refit and revenue at risk | Sensitivity check for A-004 (Purchase rule) |
| 4.6 Step 17: without warm-up customers | MBG/NBD refitted without the 1,691 warm-up customers; revenue at risk for the same customers under both fits | Sensitivity check for A-005 |
| 4.6 Step 18: without the largest customers | RFM segment revenue shares, choice of k and profiles, Gamma-Gamma check and customer value, revenue at risk, each without the 59 largest customers | Largest customers rule; compared on the same customers |
| 4.6 Step 19: sensitivity summary | Main and sensitivity results side by side | Relative change; same decision where a rule decides |

---

# Decision

<!-- The outcome the rules fixed in Phase 0 give, in one or two sentences, including "collect more evidence" where that is the result. -->

MBG/NBD passes the pass mark on the holdout, so its P(alive) and expected purchases are used for customer value and revenue at risk, and the Model fallback does not apply. Gamma-Gamma passes its check and is used for expected order value. k-means finds a stable grouping at k = 3, so the clusters are reported alongside the RFM segments.

---

# Results

<!-- One subsection per question, primary first. Effect sizes with confidence intervals before p-values; practical significance against the threshold set in advance; corrected and exploratory comparisons kept apart. -->

## How much revenue sits with customers of high value and high risk?

Sources: `outputs/grid_population_accounting.csv`, `revenue_at_risk_total.csv`, `revenue_at_risk_by_cell.csv`, `revenue_at_risk_by_segment.csv`. Revenue at risk is predicted, from P(alive), and is an upper bound: it assumes all of a gone customer's recent revenue is lost and none is recovered (A-009).

- **Grid population.** 4,247 customers bought in the RFM window with net customer revenue above zero, worth £7,974,511.14 in that window. The 1,589 Lapsed customers are a separate group, and 3 customers with net revenue of zero or below (−£1,694.50 together) are left out.
- **Revenue at risk.** £242,647.85, 3.04% of the grid population's net revenue in the RFM window.
- **High value.** The top 20% (850 customers) hold 73.53% of the grid's revenue.
- **High risk is rare.** 37 grid customers have P(alive) below 0.5. The high-value, high-risk cell holds 9 of them, with £29,285.35 of revenue of which £24,353.20 is at risk (10.04% of the total); the other-value, high-risk cell holds 28. Both cells are below 100 customers, so they are flagged and not compared.
- **Most of the risk sits with customers the cut-off calls lower risk.** The two lower-risk cells carry 86.33% of revenue at risk: £98,834.53 from the 841 high-value customers (1.69% of their revenue) and £110,649.22 from the 3,369 others (5.27% of theirs). Revenue at risk weights every customer by 1 − P(alive), so a small risk on a large account adds up.
- **By RFM segment.** Hibernating holds the most revenue at risk (£76,330.64, 31.46%), then At risk (high value) (£67,808.32, 27.95%) and Champions (£51,237.13, 21.12%). As a share of each segment's own revenue, At risk (high value) is highest (13.95%) and Champions lowest (0.95%); Champions appear high in the ranking because they hold 67.55% of the grid's revenue.

## Does the purchase model predict purchases it has not seen?

Sources: `outputs/model_calibration_summary.csv`, `model_parameters_calibration.csv`, `holdout_by_group.csv`, `holdout_pass_mark.csv`.

- **Population.** 4,935 customers first bought in the calibration period; 1,608 of them (32.58%) made only one purchase in it. Over the 183 holdout days they made 7,720 purchases; customers first seen in the holdout made the other 1,791 of the 9,511.
- **Pass mark (i).** MBG/NBD predicted 7,591.34 holdout purchases against 7,720 actual, a ratio of 0.9833 (1.67% under), inside the ±10% allowed.
- **Pass mark (ii).** All eight repeat-purchase groups (0 to 6 and 7+) have at least 100 customers, and every predicted ÷ actual ratio is between 0.920 (7+) and 1.088 (1), inside 0.8 to 1.2. Groups 0 to 3, 5 and 6 are over-predicted and groups 4 and 7+ under-predicted, so the groups are not all on one side. MBG/NBD passes.
- **Where it misses.** The largest gap is the 7+ group, the heaviest buyers: 3,658.73 predicted against 3,976 actual. One-time buyers (group 0) are over-predicted by 8.3% (785.31 against 725).
- **BG/NBD alongside.** BG/NBD predicts 7,564.69 in total (ratio 0.9799), with group ratios from 0.931 to 1.112; it would also pass. Its one-time buyers are over-predicted by 11.2%, more than MBG/NBD's 8.3%.
- **Parameters.** MBG/NBD: $r = 0.7337$, $\alpha = 70.30$, $a = 0.2132$, $b = 5.757$ (time in days).
- **Seasonality (A-007).** The holdout covers September to November 2011, the months of the autumn peak, and the model passes both parts. This tests the predictions over these six months; it does not show that each customer's buying rate is steady.

## How likely is each customer to still be active?

Sources: `outputs/model_parameters_full.csv`, `palive_summary.csv`, `palive_by_segment.csv`, `inactive_vs_palive.csv`. P(alive) is predicted by MBG/NBD refitted on the full period, as of 10 December 2011.

- **Parameters.** The full-period fit gives $r = 0.7344$, $\alpha = 68.28$, $a = 0.1448$, $b = 3.337$. The purchase-rate parameters are close to the calibration fit ($r = 0.7337$, $\alpha = 70.30$); the drop-out parameters are lower ($a = 0.2132$, $b = 5.757$ in calibration).
- **Most customers are predicted to be still buying.** Mean P(alive) is 0.880 and the median 0.939. 217 of 5,839 customers (3.72%; 95% interval 3.26% to 4.23%) have P(alive) below 0.5, all of them repeat customers.
- **One-time buyers.** Under MBG/NBD their mean P(alive) is 0.865 and none is below 0.5; under BG/NBD every one of the 1,667 has P(alive) = 1, as the model's structure requires.
- **By segment.** Lapsed customers have the lowest mean P(alive) (0.729) and the most customers below 0.5 (179 of 1,589, 11.26%). At risk (high value) has 9 of 224 below 0.5 (4.02%) and Hibernating 29 of 1,476 (1.96%); no customer in the other five segments is below 0.5. Recency and frequency drive both P(alive) and the segments, so these differences partly restate how the segments were built.
- **Expected purchases.** MBG/NBD predicts 9,212.07 purchases by these 5,839 customers over the 26 weeks after the reference date.
- **Inactive rule against P(alive) (A-006).** The two agree for 4,174 of 5,839 customers (71.48%; 70.31% to 72.63%). Of the 1,860 customers the rule calls inactive, 206 have P(alive) below 0.5 and 1,654 have P(alive) of 0.5 or more (mean 0.795). Of the 3,979 the rule calls active, 11 have P(alive) below 0.5. The rule marks far more customers as gone than the model does. Neither is a ground truth: the data has no record of who has stopped.
- **What this means for the grid.** With P(alive) below 0.5 as the high-risk cut-off (fixed in Analysis Rules), few customers in the grid population will be high risk; revenue at risk, which weights every customer by 1 − P(alive), still counts the partial risk of the rest.

## What is each customer expected to spend over the next 26 weeks?

Sources: `outputs/gamma_gamma_check.csv`, `model_parameters_gamma_gamma.csv`, `gamma_gamma_hand_check.csv`, `customer_value_summary.csv`. Customer value is predicted: expected purchases from MBG/NBD × expected order value from Gamma-Gamma, for the 26 weeks after 10 December 2011, gross revenue, not discounted.

- **Gamma-Gamma check (A-008).** Among the 3,327 customers with a repeat purchase in the calibration period, Pearson's r between repeat purchases and average repeat order value is 0.132, below the 0.3 limit, so Gamma-Gamma is used. Spearman's r is 0.246: on ranks the link is stronger but still below 0.3.
- **Expected order value.** Gamma-Gamma gives $p = 2.196$, $q = 3.601$, $v = 462.83$. A one-time buyer's expected order value is the population mean, £390.89. A repeat customer's is pulled from their own average towards that mean, less the more purchases they have: a customer with one repeat purchase averaging £142.31 gets £277.07; the heaviest buyer (244 repeat purchases averaging £1,062.23) gets £1,058.99.
- **Customer value.** The 5,839 customers are expected to spend £4,359,482.97 over the next 26 weeks, £746.61 per customer on average. Repeat customers account for 93% (£4,064,756.96) and one-time buyers 7% (£294,726.01).
- **By segment.** Champions account for 60% (£2,610,500.92; £2,628.90 per customer), Hibernating 10%, Loyal 8%, Potential loyalists 7%, At risk (high value) and Need attention 5% each, Lapsed 4% (£155,141.63) and Recent, low value 1%.

## Do behaviour-based clusters find groups the RFM segments miss?

Sources: `outputs/clustering_feature_summary.csv`, `k_selection.csv`, `cluster_profiles.csv`, `cluster_vs_rfm.csv`, `cluster_rfm_ari.csv`. Exploratory: clusters describe the grid population's behaviour in four features; they are associations, not predictions.

- **Choosing k.** Every k from 2 to 8 except 7 is eligible (median ARI at least 0.8, every cluster at least 5% of customers); k = 7 has a median ARI of 0.762. Among the eligible k, k = 3 has the highest silhouette (0.306) and is chosen; it is also the most stable (median ARI 0.982, lowest 0.897).
- **The three clusters** (medians in original units; names proposed after reading the profiles):

| Cluster | Customers | Purchases in the RFM window | Average order value | Recency (days) | Tenure (days) | Share of RFM-window revenue | Mean P(alive) | Revenue at risk |
|---------|----------:|----:|----:|----:|----:|----:|----:|----:|
| 1 Established regulars | 1,811 (42.6%) | 4 | £346.89 | 26 | 657 | 81.6% | 0.972 | £121,484.86 |
| 2 Newer customers | 1,409 (33.2%) | 2 | £274.16 | 37 | 127 | 13.5% | 0.948 | £54,582.36 |
| 3 Quiet occasional buyers | 1,027 (24.2%) | 1 | £213.70 | 235 | 487 | 4.9% | 0.857 | £66,580.62 |

- **Agreement with RFM.** The ARI between the clusters and the RFM segments is 0.227: the two groupings overlap only partly. Cluster 3 is almost all Hibernating (991 of 1,027 customers, 96.5%), so it repeats an RFM segment. Cluster 1 holds most Champions (808 of 993), Loyal (236 of 285) and At risk (high value) customers (169 of 224).
- **What clustering adds.** Cluster 2 separates customers by tenure, which RFM does not use: its members first bought a median 127 days before the reference date. RFM spreads them across six segments, mostly Potential loyalists (362), Need attention (354), Hibernating (325) and Champions (185). RFM's only segment for new customers, Recent, low value, holds 132 customers, 103 of them in cluster 2.
- **Proposed actions.** Cluster 1: protect, as for Champions and Loyal, with personal contact for the largest accounts. Cluster 2: second-purchase onboarding for customers in their first months, whatever their RFM segment. Cluster 3: low-cost automated reactivation, as for Hibernating.

## What the results mean for the CRM decision

This reading uses the evidence levels of the results above: P(alive), customer value and revenue at risk are predicted by models that passed their checks; differences between segments and clusters are associations, partly built into how the groups are defined; nothing here shows what a contact would change.

- **Revenue at risk is modest and spread out.** The model puts £242,647.85, 3.04% of the past year's net revenue from the grid population, with customers who are probably no longer active; counting purchases as invoices or leaving out customers who may predate the data puts it higher (up to £330,813.46, 4.15%). In every version, most of it sits with customers whose individual risk is low, not with a short list of high-risk accounts: only 37 grid customers have P(alive) below 0.5.
- **Protect first, because value is concentrated.** Champions hold 67.56% of the past year's revenue (54.72% without the 59 largest customers) and the established-regulars cluster 81.6%; their mean P(alive) is above 0.97. A small loss rate on these customers is still £51,237.13 of revenue at risk among Champions.
- **Win back by segment, not by a list.** Hibernating (£76,330.64) and At risk (high value) (£67,808.32) together hold 59.40% of revenue at risk; At risk (high value) has the highest share of its own revenue at risk (13.95%), which supports the segment map's personal win-back contact for it, and Hibernating's size supports low-cost automated contact.
- **Onboard newer customers whatever their RFM segment.** The newer-customers cluster (1,409 customers, median tenure 127 days) is spread across six RFM segments; the Phase 2 inactive rate for one-time buyers (60.95%) and month-1 retention (median 20.27%) point to the second purchase as the step to support.
- **Use P(alive), not the 281-day rule, to rank risk.** The model passed its holdout check and the rule did not have one; the two disagree for 28.52% of customers, almost all of them customers the rule calls inactive and the model rates 0.5 or more.

## Model

- **Features:** for each customer, repeat purchases (frequency), days from first to last purchase (recency) and days from first purchase to the observation date (T), in customer-days; built in SQL from `purchase_days` and reconciled with Phases 1 and 2 before every fit.
- **Held-out performance:** fitted on 1 December 2009 to 9 June 2011, MBG/NBD predicted 7,591.34 purchases in the 26-week holdout against 7,720 actual (ratio 0.983) and every repeat-purchase group within 0.920 to 1.088, passing the pass mark set before the fit. Classification measures (AUC, recall, precision) do not apply: the model predicts purchase counts and a probability of being active, and the data has no observed drop-out to classify.
- **Calibration:** in aggregate, by repeat-purchase group, as above; individual P(alive) values cannot be checked, because no customer's drop-out is observed.

---

# Robustness and Sensitivity

<!-- Every check from the Validation Plan, reported whatever its result. Sensitivity checks do not replace the main result. -->

| Analysis | Result | Same decision? |
|----------|--------|----------------|
| P(alive) by hand for three customers (validation plan) | The formula matches the library exactly (difference 0.0) for the first one-time buyer (0.9266), the first customer at the median repeat frequency (0.9464) and the heaviest buyer (0.9984) (`outputs/palive_hand_check.csv`) | Yes: the library computes P(alive) as the formula defines it |
| BG/NBD in place of MBG/NBD on the holdout | Total ratio 0.9799; group ratios 0.931 to 1.112; would also pass | Yes |
| Inactive rule (T = 281 days) against P(alive) below 0.5 (A-006) | Agree for 71.48% of customers; the rule calls 1,654 customers inactive whom the model gives P(alive) of 0.5 or more, the model flags 11 the rule calls active | Not a decision check: the rule is the fallback, which does not apply; the disagreement is reported as a limit on the rule |
| Purchases counted as invoices (A-004) | 36,337 invoices against 32,717 customer-days. MBG/NBD still passes: total ratio 0.951, all eight groups between 0.8 and 1.2, not all on one side. Revenue at risk rises from £242,647.85 to £330,813.46 (+36.3%; 4.15% of the grid's revenue instead of 3.04%) | Yes for the model and the direction; revenue at risk depends on the purchase definition |
| T at the 75th and 95th percentiles | Not rerun in Phase 4: the validation plan uses them only if the Model fallback applies, and it does not. Phase 2 reports the inactive rate at both | Not applicable |
| Refit without warm-up customers (A-005) | 4,148 customers; $\alpha$ 87.65 against 68.28, $b$ 2.871 against 3.337. Revenue at risk of the same customers rises from £155,997.97 to £200,131.45 (+28.3%) | Direction kept; size depends on including customers who may have bought before the data starts |
| Without the largest customers: RFM segment revenue shares | Champions' share of RFM-window revenue falls from 67.56% to 54.72% and every other segment's share rises; Champions remain the largest segment | Yes |
| Without the largest customers: choice of k and profiles | k = 3 again (median ARI 0.988, silhouette 0.304); the three clusters keep their profiles, with cluster 2 at a median tenure of 117 days | Yes |
| Without the largest customers: Gamma-Gamma and customer value | Pearson's r 0.025 (check still passes); customer value of the other customers £3,163,294.67 against £3,203,145.19 under the main fit (−1.2%) | Yes |
| Without the largest customers: revenue at risk | Revenue at risk of the other customers £230,854.88 against £215,718.03 under the main fit (+7.0%) | Yes |
| Expected order value by hand for three repeat customers and the one-time value (validation plan) | The formula matches the library exactly (difference 0.0) at 1, 3 and 244 repeat purchases and for one-time buyers (`outputs/gamma_gamma_hand_check.csv`) | Yes |

---

# Limitations

## Validity

<!-- Assumptions the results depend on that the data cannot confirm, each with its register ID. -->

- **A customer-day is one buying occasion (A-004).** The model passes either way, but revenue at risk is 36.3% higher when purchases are counted as invoices.
- **First purchase in the data is the first with the business (A-005).** Not testable; refitting without warm-up customers raises revenue at risk for the same customers by 28.3%.
- **Steady buying rate while active (A-007).** The holdout covers the autumn peak and the model passes, but the assumption itself is not tested; P(alive) taken in December, after the peak, may read the post-peak quiet as drop-out.
- **All recent revenue of a gone customer is lost (A-009).** Not testable; revenue at risk is an upper bound.
- **Customers act independently.** Not testable; linked accounts would make the fit look more certain than it is.
- **Point estimates only.** MAP fits give no interval on P(alive), customer value or revenue at risk; the sensitivity checks are the only measure of how far they could move.

## What the Results Do Not Show

<!-- What a reader might take from the results that they do not support: causes, effects of a change, outcomes outside the data. -->

- Revenue at risk is not a forecast of revenue that will be lost: it weights recent revenue by the probability that a customer has stopped, assumes none would be recovered, and says nothing about next year's revenue from customers who stay.
- No result shows that contacting a customer would change their behaviour; the data has no contact or campaign records.
- P(alive) is checked only in aggregate; a single customer's value is an estimate, not an observation.
- Customer value is gross revenue over 26 weeks, not margin and not lifetime value.
- Segment and cluster differences describe the customers in this data; they do not say why customers behave as they do.

---

# Methods Explained

<!-- The reasoning behind this phase's choices, written for a reviewer such as a hiring manager or a client's analyst (Playbook Part V → Reasoning in the Project Files). One block per method, rule or definition; state each point once, plainly. This is a decision record, not a tutorial: background on how a method works belongs in analyst-knowledge-base. Delete the example block if the phase used none. -->

### Priors for the MAP fits

- **Decision:** every PyMC-Marketing model is fitted by MAP with flat (`HalfFlat`) priors on all parameters, so each fit is the maximum-likelihood fit. This replaces "the library's default priors" recorded in Phase 3; it was decided on 5 December 2026, before any model was fitted to project data.
- **Alternatives considered:** the library's default priors are Weibull distributions with scale 1 or 10. On simulated data with known parameters, in days and pounds, they pulled the MAP estimates away from the true values (MBG/NBD: $\alpha$ 78 against a true 120; Gamma-Gamma: $v$ 189 against a true 1,500), while flat priors recovered them closely ($\alpha$ 108; $v$ 1,995). Custom priors scaled to this data would need scales chosen for each parameter, with a risk of fitting them to the data.
- **How to read the result:** the parameters are the same kind of estimates as the `lifetimes` library and the published BG/NBD method give; they carry no interval.

### Repeatable model runs

- **Decision:** the maths libraries run on one thread (`OMP_NUM_THREADS`, `VECLIB_MAXIMUM_THREADS`, `OPENBLAS_NUM_THREADS` and `MKL_NUM_THREADS` set to 1 before numpy loads), and every table written to `outputs/` is rounded: money to the penny, other decimals to 6 places.
- **Alternatives considered:** rounding alone would hide most of the variation but leave its cause, and a total in millions of pounds could still change in the pence; leaving it would rewrite output files on every run.
- **How to read the result:** on the author's Mac, the full-period MBG/NBD fit changed in its 9th to 10th significant digit between two runs (for example $\alpha$ = 68.27827225 and 68.27827219), most likely because the Accelerate maths library adds large sums in a different order across threads. No quoted figure changed. With one thread, two consecutive runs wrote identical output files.

### Model inputs and observation dates

- **Decision:** frequency = repeat purchases, recency = days from first to last purchase, T = days from first purchase to the observation date, all in purchases (customer-days). The observation date is the day after a period's last date: 10 June 2011 for the calibration fit, 10 December 2011 (the reference date) for the full-period refit. The holdout is 183 days.
- **Alternatives considered:** measuring T to 9 June 2011 would give T = 0 to a customer first seen on the last calibration day and would not match how recency is measured elsewhere in the project.
- **How to read the result:** inputs are reconciled with `purchase_days` before any fit: every calibration purchase and every holdout purchase of the calibration customers is counted once.

---

# AI Assistance

<!-- Principle 9: record which parts of this phase an AI tool drafted or wrote, and how each was checked against the files or outputs. One row per part; write "None" if no AI tool was used. -->

| Part | What the AI tool did | How it was checked |
|------|----------------------|--------------------|
| Prior test | Simulated data with known MBG/NBD and Gamma-Gamma parameters and compared default and flat priors under MAP | Results reported in Methods Explained; the decision was the author's |
| `sql/04_modelling.sql` steps 1 to 3 and the group 1 notebook cells | Wrote the model inputs, the fits, the pass-mark code and the hand check; checked the PyMC-Marketing 1.5.0 calls against the installed library and ran them on a small made-up table before the author ran them | The author ran the notebook from a restarted kernel; the reconciliation, one-draw and hand-check assertions passed |
| This document's group 1 sections | Wrote Work Done, Decision, the holdout Results subsection and the first robustness rows from the saved outputs | Every figure traced to an output file; reviewed by the author in `git diff` |
| `sql/04_modelling.sql` steps 4 and 5 and the group 2 notebook cells | Wrote the full-period inputs, the refits, the P(alive) summaries and the cross-tab; ran them on a small made-up table and checked that repeated MAP fits give identical parameters | The author ran the notebook from a restarted kernel; the reconciliation with Phases 1 and 2 passed |
| This document's group 2 sections | Wrote the Work Done rows, the P(alive) Results subsection and the A-006 robustness row from the saved outputs | Every figure traced to an output file; reviewed by the author in `git diff` |
| `sql/04_modelling.sql` step 6 and the group 3 notebook cells | Wrote the order values, the Gamma-Gamma check, fit, fallback and hand check, and customer value; checked the spend formulas against the installed library on simulated data | The author ran the notebook from a restarted kernel; the reconciliation and hand-check assertions passed |
| This document's group 3 sections | Wrote the Work Done rows, the customer value Results subsection and the hand-check robustness row from the saved outputs | Every figure traced to an output file; reviewed by the author in `git diff` |
| Reproducibility fix | Found that the full-period fit changed in its 9th to 10th digit between runs on the author's Mac, proposed one-thread maths and rounded outputs, and tested two consecutive runs in the cloud | The author ran the notebook twice and compared the outputs before committing |
| `sql/04_modelling.sql` steps 7 and 8 and the group 4 notebook cells | Wrote the grid, the accounting and the revenue-at-risk tables; ran them on a small made-up table before the author ran them | The author ran the notebook from a restarted kernel; the population, revenue and total-reconciliation checks passed |
| This document's group 4 sections | Wrote the Work Done rows and the revenue-at-risk Results subsection from the saved outputs | Every figure traced to an output file; reviewed by the author in `git diff` |
| `sql/04_modelling.sql` step 9 and the group 5 notebook cells | Wrote the features, the stability check, the choice of k, the profiles and the comparison with RFM; ran them on a small made-up table before the author ran them | The author ran the notebook from a restarted kernel; the population and total checks passed |
| This document's group 5 sections, cluster names and actions | Wrote the Work Done rows and the clustering Results subsection from the saved outputs, and proposed the cluster names and actions | Every figure traced to an output file; names and actions approved by the author; reviewed in `git diff` |
| `sql/04_modelling.sql` steps 10 and 11 and the group 6 notebook cells | Wrote the invoice-based inputs and every sensitivity rerun, comparing each on the same customers; ran them on a small made-up table before the author ran them | The author ran the notebook from a restarted kernel; the input checks passed |
| This document's group 6 rows | Wrote the Work Done rows and the sensitivity rows from the saved outputs | Every figure traced to an output file; reviewed by the author in `git diff` |
| This document's closing sections | Wrote the Decision update, the CRM interpretation, the Model subsection, Validity, What the Results Do Not Show and Phase Outcome from the results above | Every figure traced to an output file or an earlier section; reviewed by the author in `git diff` |

---

# Exit Checklist

Proceed only when:

- [x] Methods run as selected in Phase 3, with inputs reconciled to Phase 2
- [x] Library results checked by a manual calculation or a second method
- [x] Effect sizes reported with confidence intervals, not p-values alone — rates carry Wilson intervals; model outputs are MAP point estimates, recorded under Validity, with the sensitivity checks as their range
- [x] Practical significance stated against the threshold set in advance
- [x] Multiple comparisons handled: primary comparison fixed in advance, others marked exploratory or corrected
- [x] No split or filter on a variable measured after assignment (experiments) — not applicable: observational data
- [x] Predictive inputs were known before the outcome; performance measured on held-out data (predictive models)
- [x] Random seeds set for every random step
- [x] Robustness and sensitivity checks reported whatever their result
- [x] Assumption register updated; validity limits and what the results do not show documented
- [x] Findings supported by evidence, with business implications explained and ready for stakeholder communication
- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [x] README updated: Progress, Reproducibility steps and Documentation table
- [x] AI Assistance filled in: what each AI tool did and how it was checked (Principle 9)
- [x] `python3 tools/check_phase.py 4` passes (includes every notebook run from a fresh kernel)

---

# Phase Outcome

<!-- Two to four sentences: the decision, how firmly the checks support it, and what Phase 5 reports. -->

MBG/NBD passed its holdout check, so P(alive), customer value and revenue at risk come from the model: £242,647.85 of the past year's revenue, 3.04%, sits with customers who are probably no longer active, rising to as much as £330,813.46 under the sensitivity checks, and most of it sits with lower-risk customers rather than a short high-risk list. Every rule-based decision (pass mark, Gamma-Gamma check, chosen k) held in every sensitivity check. Phase 5 reports revenue at risk with that range, the protect, win-back and onboarding actions by segment and cluster, and the limits above.
