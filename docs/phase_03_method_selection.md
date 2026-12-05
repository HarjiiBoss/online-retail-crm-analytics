# Phase 3 — Analytical Method Selection

This document records the methods chosen for Phase 4 and why. Four questions remain after Phase 2: how likely each customer is to still be active and what they will spend, whether the autumn peak breaks the purchase model's steady-rate assumption, whether clusters find groups RFM misses, and how much revenue sits with customers of high value and high risk. Each needs a probability or amount per customer, or a grouping not tied to RFM's fixed cut-offs, which description cannot give. The business question, metrics and rules are in [PROJECT_INFO.md](../PROJECT_INFO.md); the results that raised these questions are in [phase_02_business_analysis.md](phase_02_business_analysis.md).

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | Complete |
| Started | 2026-12-05 |
| Completed | 2026-12-05 |
| Owner | Taofeek Salami |
| Branch | `phase-3-method-selection` |

---

# Timing of These Choices

<!-- When the methods were chosen relative to the Phase 2 results, and which rules were already fixed in Phase 0 and are not changed here. Choose the standard method for the type of data, not one selected for the result. -->

The methods, their settings, the holdout pass mark, the Gamma-Gamma check, the grid cut-offs, the rule for choosing k and every sensitivity check were fixed in PROJECT_INFO.md → Analysis Rules and committed on 4 December 2026, before the data file was opened (see [phase_00_setup.md](phase_00_setup.md)). None is changed here.

This phase, on 5 December 2026, comes after the Phase 2 descriptive results and before any model is fitted or any clustering is run. It adds two settings that the rules left open: models are fitted by MAP, and one seeded generator draws every random seed and bootstrap sample for the k-means stability check. Phase 2's autumn peak changed no method; it is handled by the existing holdout pass mark and recorded as a high-risk assumption (A-007).

---

# Selected Methods

<!-- One row per remaining question. Use the simplest method that answers it (Principle 2). Add a block below the table for any method that needs its settings explained. -->

| Question | Method | Role |
|----------|--------|------|
| How likely is each customer to still be active, and how many purchases will they make? | MBG/NBD in days, fitted by MAP on the calibration period, checked against the holdout pass mark, then refitted on the full period | Primary |
| Does a model that lets one-time buyers drop out change the picture? | Plain BG/NBD fitted alongside on the same data | Secondary (comparison) |
| What will each customer spend per purchase? | Gamma-Gamma fitted by MAP on repeat customers, used only if the correlation check passes; otherwise each customer's historical average repeat order value | Secondary |
| What is each customer expected to be worth over the next 26 weeks? | Expected purchases from MBG/NBD × expected order value, not discounted | Secondary |
| How much revenue sits with customers of high value and high risk? | Revenue at risk = sum of (1 − P(alive)) × net customer revenue in the RFM window over the grid population, in total, by grid cell and by RFM segment | Primary |
| Does the autumn peak break the steady-rate assumption (A-007)? | No new method: the holdout (10 June to 9 December 2011) covers the peak and the pass mark tests predictions through it | Guardrail |
| Does the inactive rule agree with P(alive) (A-006)? | Cross-tab of the Phase 2 inactive flag against P(alive) below and above 0.5 | Guardrail |
| Do behaviour-based clusters find groups RFM misses? | k-means on purchases, average order value, recency and tenure (log1p, standardised), k from 2 to 8 chosen by stability, size and silhouette; compared with RFM by cross-tab and ARI | Exploratory |

The settings of each method are in Analysis Rules; the reasons are in phase_00_setup.md → Methods Explained. The two settings added here are explained under Methods Explained below.

---

# Assumptions of the Methods

| Assumption | Why it matters | Status |
|------------|----------------|--------|
| While active, each customer buys at a steady rate of their own; rates differ between customers following a gamma distribution (MBG/NBD, BG/NBD; A-007) | A seasonal rate would make predictions too high or too low for part of the year, and P(alive) less reliable | Untested: Phase 2 shows an autumn peak at business level (high-risk); the Phase 4 holdout pass mark tests the predictions |
| After each purchase (and, for MBG/NBD, at the first) a customer may stop for good, with a probability of their own that follows a beta distribution | Drives P(alive); a customer who pauses and returns is treated as never having stopped | Untested: holdout pass mark by repeat-purchase group (Phase 4) |
| Customers' buying and stopping are independent of each other and of their spend | Joint behaviour (for example, accounts of one group) would make the fit look more certain than it is | Not testable with this data: no account links; recorded as a limitation |
| A customer-day is one buying occasion (A-004) | Frequency and gaps are counted in customer-days | Untested: invoice-based rerun (Phase 4) |
| A customer's first purchase in the data is their first with the business (A-005) | Customer age in the model starts at the first purchase in the data | Not testable; warm-up refit in Phase 4 shows how much it matters |
| A customer silent for longer than T has probably stopped (A-006) | The inactive rule is the fallback risk measure | Untested: cross-tab with P(alive) (Phase 4) |
| Order value is unrelated to purchase frequency (A-008) | Gamma-Gamma's main assumption | Untested: Pearson's r before fitting (Phase 4) |
| All recent revenue of a customer who is gone is lost (A-009) | Makes revenue at risk an upper bound | Not testable |
| Clusters are compact groups of similar size in the standardised feature space (k-means) | k-means splits elongated or very unequal groups badly | Untested: stability (ARI), minimum size and silhouette in Phase 4 |

---

# Validation Plan for Phase 4

<!-- Fix the first three lines before Phase 4 starts. -->

**Primary comparison:** MBG/NBD predicted against actual holdout purchases under the two-part pass mark (total within ±10%; each repeat-purchase group of at least 100 customers between 0.8 and 1.2, not all on one side). If it passes, P(alive) from the full-period refit feeds revenue at risk; if it fails, the Model fallback applies.

**Other comparisons:** BG/NBD alongside, the Gamma-Gamma check, the inactive rule against P(alive), k-means against RFM and every sensitivity check below. No significance test is run (Analysis Rules → Statistical tests), so no multiple-comparison correction is needed; each comparison is fixed in advance and reported as keeping or changing the main result's direction and rough size.

**Random seed:** 42. MAP fits pass `random_seed=42`; k-means uses `random_state=42` for the main fit; `numpy.random.default_rng(42)` draws the 10 k-means seeds and the 20 bootstrap samples for the stability check once, before any clustering.

| Validation Activity | Purpose |
|---------------------|---------|
| Reconcile model inputs with Phase 2: customers, purchases per customer and recency match `customer_rfm` and `purchase_days` | The model sees the same customers and purchases as the descriptive work |
| Holdout pass mark (i) and (ii) on MBG/NBD | Decides whether P(alive) and customer value can be used |
| P(alive) for three customers recomputed by hand from the fitted MBG/NBD parameters | Checks the library result against the closed-form formula |
| Gamma-Gamma correlation check (Pearson's r, Spearman's r alongside) | Decides Gamma-Gamma or the historical-average fallback |
| k-means stability: median ARI across 10 seeds and 20 bootstrap samples, minimum cluster size 5%, silhouette | Decides k, or that no stable clustering exists |
| Inactive rule against P(alive) | Tests A-006 |
| Purchases counted as non-cancelled invoices | Sensitivity check for A-004 |
| T at the 75th and 95th percentiles | Reported in Phase 2; in Phase 4 used only if the Model fallback applies |
| Refit without warm-up customers | Sensitivity check for A-005 |
| Four reruns without the largest customers: RFM segment revenue shares, the k-means choice and profiles, the Gamma-Gamma fit and total customer value, total revenue at risk | Shows how much each result depends on 59 accounts |

---

# Methods Considered and Not Used

<!-- One line each: the method and why it was not used. -->

- **Churn classifier (logistic regression, gradient boosting):** needs an observed churn label, which a business without contracts does not have; out of scope (planned for a later project).
- **Survival analysis:** out of scope in Phase 0; the purchase model already gives a probability of still being active.
- **Plain BG/NBD as the primary model:** gives every one-time buyer P(alive) = 1, which would understate revenue at risk; kept as a comparison.
- **Pareto/NBD:** the same family as BG/NBD with a continuous drop-out process; harder to fit and no better suited to a question answered at one reference date.
- **A purchase model with a seasonal or time-varying rate:** would answer A-007 directly but goes beyond the planned methods; the holdout pass mark tests whether the steady-rate model holds up through the peak.
- **Full MCMC sampling:** gives intervals but takes minutes per fit and much more memory across about eight fits on an 8 GB laptop, and needs convergence checks for each; the rules use point estimates.
- **Gaussian mixture or DBSCAN clustering:** a mixture adds covariance parameters to estimate; DBSCAN replaces k with a density setting usually chosen by eye. k-means is the simplest method that the stability rule can check.
- **Significance tests between segments or clusters:** circular, because the groups are built from the same values.

---

# Limitations

<!-- What the chosen methods cannot do with this data (for example, no causal reading without random assignment). -->

- No causal reading: the data is observational and has no contact or campaign records, so no result shows what an action would change.
- MAP gives point estimates only: P(alive), customer value and revenue at risk carry no interval.
- P(alive) rests on the steady-rate assumption, which Phase 2's autumn peak puts at risk; the pass mark tests the predictions, not the assumption itself.
- Customer value is used only 26 weeks ahead, the length of the holdout.
- Clusters describe behaviour in the four chosen features; other features could group customers differently.

---

# Methods Explained

<!-- The reasoning behind this phase's choices, written for a reviewer such as a hiring manager or a client's analyst (Playbook Part V → Reasoning in the Project Files). One block per method, rule or definition; state each point once, plainly. This is a decision record, not a tutorial: background on how a method works belongs in analyst-knowledge-base. Delete the example block if the phase used none. -->

Methods fixed in Phase 0 are recorded in [phase_00_setup.md](phase_00_setup.md) → Methods Explained. This phase adds two settings.

### Model fitting by MAP

- **Decision:** MBG/NBD, BG/NBD and Gamma-Gamma are fitted in PyMC-Marketing with `method="map"` and `random_seed=42`: the single most probable set of parameters given the data and the library's default priors. *Corrected in Phase 4 before any fit to project data: flat priors replace the defaults (see [phase_04_advanced_analysis.md](phase_04_advanced_analysis.md) → Methods Explained).*
- **Alternatives considered:** full MCMC sampling gives a distribution for every parameter and credible intervals for revenue at risk, at minutes per fit, high memory use on an 8 GB laptop and convergence checks for each of about eight fits; one MCMC fit for the headline figure only would add a result the rules did not plan.
- **How to read the result:** every model output is a point estimate, comparable to the maximum-likelihood fits of the `lifetimes` library. Re-runs give identical numbers.

### Seeds for random steps

- **Decision:** one seed, 42. MAP fits and the main k-means fit use it directly; `numpy.random.default_rng(42)` draws the 10 k-means seeds and the 20 bootstrap samples for the stability check once, before any clustering is run.
- **Alternatives considered:** typing a list of seeds (for example 42 to 51) works but adds a second mechanism to document, and a list written after results are seen could be chosen to suit them.
- **How to read the result:** anyone re-running the notebook gets the same clusters, stability scores and chosen k.

---

# AI Assistance

<!-- Principle 9: record which parts of this phase an AI tool drafted or wrote, and how each was checked against the files or outputs. One row per part; write "None" if no AI tool was used. -->

| Part | What the AI tool did | How it was checked |
|------|----------------------|--------------------|
| This document | Drafted every section from Analysis Rules, the assumption register, the Phase 2 results and the author's decisions on MAP fitting and seeds | Each method and setting traced to an Analysis Rules row or a decision recorded on 5 December 2026; reviewed by the author in `git diff` |

---

# Exit Checklist

Proceed only when:

- [x] The remaining questions need more than description, and each has a method
- [x] Each method is the simplest appropriate approach, with alternatives and reasons recorded
- [x] Assumptions of each method stated with their status
- [x] Validation plan defined: primary comparison, how the other comparisons are handled, and random seeds
- [x] Timing of the choices relative to the Phase 2 results disclosed
- [x] Expected outputs align with the business decision
- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [x] README updated: Progress, Reproducibility steps and Documentation table
- [x] AI Assistance filled in: what each AI tool did and how it was checked (Principle 9)
- [x] `python3 tools/check_phase.py 3` passes (includes every notebook run from a fresh kernel)

---

# Phase Outcome

<!-- Two to four sentences: the methods chosen and what Phase 4 will run. -->

Phase 4 fits MBG/NBD by MAP on the calibration period and checks it against the holdout pass mark; if it passes, the full-period refit gives P(alive) and, with Gamma-Gamma or its fallback, 26-week customer value. Revenue at risk is then sized on the value-risk grid by cell and RFM segment, and k-means is compared with the RFM segments. Every sensitivity check and the four reruns without the largest customers are fixed in the validation plan, with seed 42 for every random step.
