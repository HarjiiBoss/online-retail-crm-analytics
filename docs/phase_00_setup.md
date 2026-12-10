# Phase 0 — Scoping & Project Setup

This document records what was done and decided during Phase 0. The scoping decisions themselves (business question, metrics, analysis rules, scope, risks and assumptions) are kept in [PROJECT_INFO.md](../PROJECT_INFO.md) so they exist in one place only.

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | Complete |
| Started | 2026-12-01 (scope written); repository created 2026-12-04 |
| Completed | 2026-12-04 |
| Owner | Taofeek Salami |
| Branch | `phase-0-scoping` |

---

# Decisions Made

| Decision | Where it is recorded |
|----------|----------------------|
| Value-and-risk framing: which customers to protect, win back or leave alone, and how much revenue sits with customers who are probably no longer active | PROJECT_INFO.md → Primary Business Question |
| Six analyses in scope; campaign measurement, uplift, next-best-action, a churn classifier, survival analysis, margin-based value and basket analysis out | PROJECT_INFO.md → Scope |
| Customer = Customer ID; rows without one kept in business totals only | PROJECT_INFO.md → Analysis Rules |
| Purchase = customer-day with a valid product line; invoices as a sensitivity check | PROJECT_INFO.md → Analysis Rules |
| Two revenue metrics: net customer revenue and order value | PROJECT_INFO.md → Analysis Rules; Planned Success Metrics |
| Explicit date format, with the range checked against the documentation | PROJECT_INFO.md → Analysis Rules |
| Reference date, 365-day RFM window, partial months left out of trends and cohort cells | PROJECT_INFO.md → Analysis Rules |
| RFM scores by quintile cut-offs (R, M) and fixed bands (F); eight-segment map with actions and owners | PROJECT_INFO.md → Analysis Rules |
| Monthly cohorts with a three-month warm-up; minimum cohort size of 100 | PROJECT_INFO.md → Analysis Rules |
| Inactivity threshold T: 90th percentile of repeat customers' median gaps, 75th and 95th as sensitivity checks | PROJECT_INFO.md → Analysis Rules |
| MBG/NBD as the purchase model, BG/NBD alongside; 26-week holdout, pass mark and fallback | PROJECT_INFO.md → Analysis Rules |
| Gamma-Gamma correlation check and fallback; 26-week customer value, not discounted | PROJECT_INFO.md → Analysis Rules |
| Value-risk grid: 1 − P(alive) against net customer revenue, cut-offs at 0.5 and the top 20%; revenue at risk as an upper bound | PROJECT_INFO.md → Analysis Rules |
| k-means on four behaviour features, k chosen by stability, cluster size and silhouette, with a fallback to RFM only | PROJECT_INFO.md → Analysis Rules |
| Minimum reporting size of 100; no significance tests, Wilson intervals instead | PROJECT_INFO.md → Analysis Rules |
| Top 1% of customers flagged, kept in, and four results rerun without them | PROJECT_INFO.md → Analysis Rules |
| Revenue at risk as the primary metric | PROJECT_INFO.md → Planned Success Metrics |
| Blinding statement: partly exposed | PROJECT_INFO.md → Analysis Rules |
| DuckDB as the SQL engine and PyMC-Marketing for the purchase and spend models | This document → Environment Setup; Methods Explained |

The Analysis Rules were agreed in four groups and committed in three commits on 4 December 2026 (`6545434`, `33ad606` and `0214e97`), before the data file was opened. `new_project.py` only computed the file's checksum; it does not read rows.

---

# Environment Setup

| Component | Setting |
|-----------|---------|
| Repository | `online-retail-crm-analytics`, created with `new_project.py` from Playbook v3.10.1 |
| Branching | Work on `phase-N-description` branches, merged into `main` by pull request |
| Python | Version in a project virtual environment (`.venv`), packages from `requirements.txt` |
| Database / warehouse | DuckDB, run inside the Python process; any database file is kept in `data/processed/` and ignored by Git (`*.duckdb`, `*.duckdb.wal`) |
| Authentication | None needed: the data is a downloaded public file |
| Configuration | None: the project reads no settings, so `.env` and `.env.example` were removed in Phase 5 |
| Connection test | Test install on 4 December 2026 with Python 3.13.9: DuckDB 2.0.1 ran a `QUANTILE_CONT` query, and PyMC-Marketing 1.5.0 fitted MBG/NBD, BG/NBD and Gamma-Gamma on the library's own example data (not the project data) |

---

# Issues and Resolutions

| Issue | What happened | Resolution |
|-------|---------------|------------|
| Earlier work on the same transactions | The withdrawn project excel-customer-retention-revenue-analysis used a Kaggle copy whose row count and column names match UCI's Online Retail dataset, a period this dataset includes | Disclosed in the blinding statement as partly exposed (PROJECT_INFO.md → Analysis Rules; A-001) |
| Fit argument ignored silently | The test script passed `fit_method="map"`, taken from the library's docstrings; PyMC-Marketing 1.5.0 uses `method=`, so it ran full sampling without an error | Phase 4 fits pass `method=` and `random_seed=42` explicitly and print the method used |
| SQL template assumes MySQL | `sql/` stubs show `-- USE database_name;`, which does not apply to DuckDB | Left for Phase 1, when the stubs are rewritten; logged in analytics-playbook issue #2 as [P11] |
| DuckDB files not ignored | The template `.gitignore` covered `*.db` and `*.sqlite` only | `*.duckdb` and `*.duckdb.wal` added; logged in issue #2 as [P11] |

---

# Methods Explained

### Customer population and purchase

- **Decision:** a customer is a Customer ID; rows without one stay in business totals only. A purchase is a customer-day with at least one valid product line.
- **Alternatives considered:** dropping rows without an ID would hide how much of the business the customer view covers; treating each such invoice as a customer would invent one-time buyers. Counting invoices would split one basket into several purchases; it is kept as a sensitivity check.
- **How to read the result:** frequencies and gaps describe buying days, and every customer figure is read against the reported share of revenue without an ID.

### Net customer revenue and order value

- **Decision:** two named metrics. Net customer revenue subtracts product cancellations on their own dates and is used for RFM, the grid and revenue at risk. Order value is gross spend per purchase, and its mean over repeat purchases is the Gamma-Gamma input.
- **Alternatives considered:** one gross figure everywhere would overstate customers who cancel a lot; one net figure cannot feed Gamma-Gamma, which needs a positive value per purchase.
- **How to read the result:** customer revenue figures are net of cancellations; order values are not.

### Dates, reference date and windows

- **Decision:** dates are parsed with an explicit format and checked against the documented range. The reference date is the day after the last invoice date; frequency and monetary value use the 365 days before it; partial months are left out of trends and cohort cells.
- **Alternatives considered:** the default parser caused the withdrawn project's error. A full-history window would mix old and current behaviour.
- **How to read the result:** RFM describes the last year of each customer's buying, and recency counts from the end of the data.

### RFM scores and segment map

- **Decision:** R and M scored 1 to 5 by quintile cut-offs on the values, F by fixed bands (1, 2, 3–4, 5–9, 10+); segments named on R against FM from a map fixed before scoring, with a Lapsed group for customers with no purchase in the window.
- **Alternatives considered:** NTILE splits tied customers across scores; quintiles on frequency fail when many customers bought once. Naming segments after seeing them would let the results shape the segments.
- **How to read the result:** a segment describes where a customer is now, not what they will do next; the actions are standard practice, not findings.

### Cohorts and warm-up

- **Decision:** monthly cohorts by first purchase, month-N retention with unreached cells blank, the first three months reported separately as customers active at data start, and cohorts under 100 customers flagged.
- **Alternatives considered:** leaving out only December 2009 would keep customers from before the data who skipped that month in later cohorts.
- **How to read the result:** reading across a row shows how one cohort falls away; reading down a column compares cohorts at the same age.

### Inactivity threshold

- **Decision:** T is the 90th percentile of repeat customers' median gaps between purchases, using gaps that start before 10 June 2011; a customer is inactive when recency exceeds T. The 75th and 95th percentiles are sensitivity checks.
- **Alternatives considered:** pooling every gap lets frequent buyers pull T down; a fixed number of days has no basis in this business's buying rhythm.
- **How to read the result:** "inactive" means silent longer than 9 in 10 repeat customers usually are, not that the customer has left.

### Purchase model, holdout and pass mark

- **Decision:** MBG/NBD, with BG/NBD alongside, in days; fitted on 1 December 2009 to 9 June 2011, checked on the next 26 weeks against a two-part pass mark, then refitted on the full period. If it fails, the inactivity rule replaces P(alive) and no customer value is reported.
- **Alternatives considered:** plain BG/NBD gives every one-time buyer P(alive) = 1, which the test install confirmed on the library's example data. A churn classifier was left out of scope.
- **How to read the result:** P(alive) is a model estimate. The pass mark was set before any prediction was seen.

### Gamma-Gamma and customer value

- **Decision:** Gamma-Gamma is used only if Pearson's r between repeat purchases and average repeat order value is below 0.3 in absolute value, with each customer's historical average as the fallback. Customer value covers 26 weeks, matching the holdout, and is not discounted.
- **Alternatives considered:** a 12-month horizon would use the model twice as far ahead as it was tested; a discount rate would need a cost of capital the data does not give.
- **How to read the result:** customer value is expected revenue, not margin; one-time buyers' values rest on the population average.

### Value-risk grid and revenue at risk

- **Decision:** risk is 1 − P(alive); value is net customer revenue over the RFM window; high risk below 0.5, high value the top 20%. Revenue at risk sums (1 − P(alive)) × that revenue.
- **Alternatives considered:** predicted customer value on the value axis already includes P(alive), so the high-value, high-risk cell would be empty by construction.
- **How to read the result:** revenue at risk is an upper bound: it assumes nothing is recovered and no contact works.

### Clustering

- **Decision:** k-means on purchases, average order value, recency and tenure for the grid population; k from 2 to 8 chosen by stability, minimum cluster size and silhouette score; RFM stays the only segmentation if no k is stable.
- **Alternatives considered:** clustering on R, F and M alone would mostly reproduce the RFM segments.
- **How to read the result:** a cluster is a description of behaviour, compared with RFM to see whether it adds a group RFM misses.

### Reporting size, tests and largest customers

- **Decision:** groups under 100 customers are shown and flagged; no significance tests, with 95% Wilson intervals on every rate; the top 1% of customers by net revenue are flagged, kept in, and four results rerun without them.
- **Alternatives considered:** tests between RFM segments would be circular, because the segments are built from the same values; removing the largest customers would drop real, important accounts.
- **How to read the result:** differences are described with their intervals; each rerun shows whether a result depends on a handful of accounts.

### DuckDB and PyMC-Marketing

- **Decision:** SQL runs in DuckDB inside Python; MBG/NBD, BG/NBD and Gamma-Gamma come from PyMC-Marketing.
- **Alternatives considered:** MySQL needs a server and credentials for anyone re-running the project and has no `PERCENTILE_CONT`. The lifetimes library is no longer maintained.
- **How to read the result:** anyone can rebuild the results from `requirements.txt`; package versions are pinned before publication.

---

# AI Assistance

| Part | What the AI tool did | How it was checked |
|------|----------------------|--------------------|
| Project workflow and scope text | Drafted the workflow and the Business Problem, Primary Business Question, Supporting Analytical Questions and Scope sections, with options for each decision | The author chose the framing, stakeholders and exclusions, and corrected the Business Problem to remove claims no source supports |
| Analysis Rules, metric blocks and assumption register | Set out options and trade-offs for each rule, drafted the wording, and wrote the agreed text into `PROJECT_INFO.md` and `docs/assumption_register.md` | Each value and threshold was chosen by the author from the options set out, several of them changed; each change was listed by section, read in `git diff` and committed by the author |
| Independent review of each commit | A separate AI session, which did not draft the text, compared each commit with the agreed decisions and the playbook | The author checked each finding against the files before fixing it: two agreed wording changes not applied, an empty Stakeholders table, the experiment-only Decision Rules section left in, assumption statuses outside the register's definitions, and a revenue-at-risk fallback that could report £0 by construction |
| Dataset documentation facts | Read the UCI dataset page for the retailer description, column meanings, cancellation prefix and currency | Recorded as documentation-based; each is checked against the file in Phase 1 |
| Prior exposure check | Read the withdrawn repository's README and Phase 1 document to identify its data source, and the UCI Online Retail page for that dataset's row count and dates | The match rests on the row count and column names, not on a file comparison, and the blinding statement says so |
| Library versions and test install script | Looked up current versions and Python requirements on PyPI and wrote the test script | The author ran it; the output showed full NUTS sampling (4 chains of 1,000 draws) instead of the MAP fit the script asked for, because PyMC-Marketing 1.5.0 takes `method=` and passed the script's `fit_method="map"` on to the sampler without an error. The install check still holds, but every fit was MCMC, not MAP. Recorded under Issues and Resolutions |
| This document, the README and the remaining PROJECT_INFO sections | Drafted the text from the agreed decisions | Reviewed by the author in `git diff` before commit |

---

# Exit Checklist

## Business

- [x] Business problem clearly defined
- [x] Business question documented
- [x] Success criteria agreed
- [x] Stakeholders identified
- [x] Project scope established
- [x] Decision rules set before data access (experiments): not applicable, this is an observational project
- [x] Analysis rules set before any outcome data, each with its reason (observational projects)

## Data

- [x] Required dataset identified
- [x] Data ownership and licence confirmed
- [x] Data availability verified

## Technical

- [x] Repository structure created
- [x] Development environment configured
- [x] Version control initialised and pushed
- [x] Database connection verified

## Documentation

- [x] PROJECT_INFO.md completed
- [x] README initialised: Progress, Reproducibility steps and Documentation table
- [x] Phase documentation updated
- [x] Assumption register started
- [x] Security notes started
- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [x] AI Assistance filled in: what each AI tool did and how it was checked (Principle 9)
- [x] `python3 tools/check_phase.py 0` passes

---

# Phase Outcome

Phase 0 fixed the business question, scope, metric definitions and Analysis Rules, including the blinding statement, and committed them on 4 December 2026 before the data file was opened; the only contact with the file was the checksum check when the project was created. DuckDB and PyMC-Marketing were installed and tested on the library's own example data. Two items carry into Phase 1: the `sql/` stubs still show MySQL's `USE` line and are rewritten when the first SQL is written, and the PII review is done against the file's columns. The project is ready for Phase 1.
