# Phase 4 — Advanced Analytics & Modelling

This document records the analyses run in Phase 4 and their results. The methods and their justification are in [phase_03_method_selection.md](phase_03_method_selection.md); the rules are in [PROJECT_INFO.md](../PROJECT_INFO.md).

<!-- Replace the paragraph above with two or three sentences: what was run and what decision it informs. -->

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | In Progress |
| Started | 2026-12-05 |
| Completed | |
| Owner | Taofeek Salami |
| Branch | `phase-4-advanced-analysis` |

---

# Work Done

<!-- One row per notebook section, in the order run. Say which inputs were reconciled with Phase 2 before testing. -->

| Section | Analysis | Method |
|---------|----------|--------|
| | | |

---

# Decision

<!-- The outcome the rules fixed in Phase 0 give, in one or two sentences, including "collect more evidence" where that is the result. -->

---

# Results

<!-- One subsection per question, primary first. Effect sizes with confidence intervals before p-values; practical significance against the threshold set in advance; corrected and exploratory comparisons kept apart. -->

## [Primary question]

## Model (predictive models only)

<!-- Delete this subsection if no predictive model was built. Otherwise: features and how each was built, held-out or out-of-time performance (AUC or Gini with recall and precision at the threshold used), and calibration. -->

---

# Robustness and Sensitivity

<!-- Every check from the Validation Plan, reported whatever its result. Sensitivity checks do not replace the main result. -->

| Analysis | Result | Same decision? |
|----------|--------|----------------|
| | | |

---

# Limitations

## Validity

<!-- Assumptions the results depend on that the data cannot confirm, each with its register ID. -->

-

## What the Results Do Not Show

<!-- What a reader might take from the results that they do not support: causes, effects of a change, outcomes outside the data. -->

-

---

# Methods Explained

<!-- The reasoning behind this phase's choices, written for a reviewer such as a hiring manager or a client's analyst (Playbook Part V → Reasoning in the Project Files). One block per method, rule or definition; state each point once, plainly. This is a decision record, not a tutorial: background on how a method works belongs in analyst-knowledge-base. Delete the example block if the phase used none. -->

### Priors for the MAP fits

- **Decision:** every PyMC-Marketing model is fitted by MAP with flat (`HalfFlat`) priors on all parameters, so each fit is the maximum-likelihood fit. This replaces "the library's default priors" recorded in Phase 3; it was decided on 5 December 2026, before any model was fitted to project data.
- **Alternatives considered:** the library's default priors are Weibull distributions with scale 1 or 10. On simulated data with known parameters, in days and pounds, they pulled the MAP estimates away from the true values (MBG/NBD: $\alpha$ 78 against a true 120; Gamma-Gamma: $v$ 189 against a true 1,500), while flat priors recovered them closely ($\alpha$ 108; $v$ 1,995). Custom priors scaled to this data would need scales chosen for each parameter, with a risk of fitting them to the data.
- **How to read the result:** the parameters are the same kind of estimates as the `lifetimes` library and the published BG/NBD method give; they carry no interval.

### Model inputs and observation dates

- **Decision:** frequency = repeat purchases, recency = days from first to last purchase, T = days from first purchase to the observation date, all in purchases (customer-days). The observation date is the day after a period's last date: 10 June 2011 for the calibration fit, 10 December 2011 (the reference date) for the full-period refit. The holdout is 183 days.
- **Alternatives considered:** measuring T to 9 June 2011 would give T = 0 to a customer first seen on the last calibration day and would not match how recency is measured elsewhere in the project.
- **How to read the result:** inputs are reconciled with `purchase_days` before any fit: every calibration purchase and every holdout purchase of the calibration customers is counted once.

---

# AI Assistance

<!-- Principle 9: record which parts of this phase an AI tool drafted or wrote, and how each was checked against the files or outputs. One row per part; write "None" if no AI tool was used. -->

| Part | What the AI tool did | How it was checked |
|------|----------------------|--------------------|
| | | |

---

# Exit Checklist

Proceed only when:

- [ ] Methods run as selected in Phase 3, with inputs reconciled to Phase 2
- [ ] Library results checked by a manual calculation or a second method
- [ ] Effect sizes reported with confidence intervals, not p-values alone
- [ ] Practical significance stated against the threshold set in advance
- [ ] Multiple comparisons handled: primary comparison fixed in advance, others marked exploratory or corrected
- [ ] No split or filter on a variable measured after assignment (experiments)
- [ ] Predictive inputs were known before the outcome; performance measured on held-out data (predictive models)
- [ ] Random seeds set for every random step
- [ ] Robustness and sensitivity checks reported whatever their result
- [ ] Assumption register updated; validity limits and what the results do not show documented
- [ ] Findings supported by evidence, with business implications explained and ready for stakeholder communication
- [ ] Methods Explained filled in for every method, rule or definition used in this phase
- [ ] README updated: Progress, Reproducibility steps and Documentation table
- [ ] AI Assistance filled in: what each AI tool did and how it was checked (Principle 9)
- [ ] `python3 tools/check_phase.py 4` passes (includes every notebook run from a fresh kernel)

---

# Phase Outcome

<!-- Two to four sentences: the decision, how firmly the checks support it, and what Phase 5 reports. -->
