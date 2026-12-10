# Phase 5 — Reporting, Communication & Publication

This document records the deliverables produced in Phase 5 for the CRM / retention manager and the commercial lead, and the checks made before publication. The executive summary was written and approved first; the README, report charts, dashboard, project page and presentation notes reuse its wording and figures. The results behind them are in [phase_04_advanced_analysis.md](phase_04_advanced_analysis.md).

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | Complete |
| Started | 2026-12-05 |
| Completed | 2026-12-10 |
| Owner | Taofeek Salami |
| Branch | `phase-5-reporting` |

---

# Deliverables

| Deliverable | Audience | Location |
|-------------|----------|----------|
| Executive summary | Decision-makers | [docs/executive_summary.md](executive_summary.md) |
| README findings and charts | All readers | [README.md](../README.md); charts from `notebooks/05_report_charts.ipynb` |
| Dashboard | Decision-makers and reviewers | `tableau/online_retail_crm_dashboard.twbx`; [Tableau Public](https://public.tableau.com/app/profile/taofeek.salami/viz/RevenueatRiskOnlineRetailCRM/DB01-RevenueatRisk) |
| Dashboard preview | All readers | `assets/dashboard_preview.png` |
| Dashboard plan | Reviewers | [docs/tableau_blueprint.md](tableau_blueprint.md) |
| Presentation notes | Presenter | [docs/presentation_notes.md](presentation_notes.md) |
| Project page | All readers | `docs/index.html` |

No customer-level data is published. The dashboard reads only the aggregated tables in `outputs/`; customer-level rows stay in the local DuckDB file, which is not committed.

---

# Publication Checks

| Check | Date | Result |
|-------|------|--------|
| Assumption register review | 2026-12-10 | Every assumption's status matches the Phase 4 results; no change needed |
| Secrets scan of the full Git history | 2026-12-10 | All 56 commits on every branch: no credential, key or `.env` file, no key or token patterns in any change, no data file or database, and no committed CSV with a Customer ID column |
| Clean re-run of every notebook | 2026-12-10 | `tools/check_notebooks.py --execute`: all five notebooks run from a fresh kernel without errors; outputs and charts unchanged |
| Dashboard figures against the outputs | 2026-12-09 | The saved `.twbx` read as XML: every figure in a title, KPI card or panel comes from a field, none is typed; each matches `outputs/` |
| `tools/check_figures.py` and `tools/check_publication.py` | 2026-12-10 | Every figure in the README, executive summary and project page found in the outputs; no template comments, placeholders, local paths or unused scaffolding left |

---

# Issues and Resolutions

| Issue | What happened | Resolution |
|-------|---------------|------------|
| Chart 3 failed `check_charts.py` | A y-axis limit of −0.3 on a bar chart broke the zero-baseline check | Limit removed; the bars start at zero |
| Figures multiplied on FIXED fields | A FIXED calculation repeats its value on every row, so SUM over a 7-row table would show seven times the value | Insight and KPI fields that use FIXED calculations aggregate with MIN |
| Dashboard tooltip showed £0.5M | On the dual-axis line chart the axis's Millions format reached the tooltip | The tooltip reads its own field, `Tooltip Revenue`, with a full £ format |
| Insight 1 showed ##### on Tableau Public | Tableau Public draws fonts slightly larger than Tableau Desktop, so four lines no longer fitted the text box | Box height raised from 66 to 84 px; checked on the published view |
| Panels did not line up | Floating objects placed by coordinates drifted apart: one panel was built as a single text object, the other as three sheets | Both panels rebuilt as one object per bullet, top-aligned; later dashboards use tiled containers (issue #2) |
| Gold outline on the grid | A floating outline does not stay fixed to the table cells | Outline removed; the key line states the lower-risk column's total; recorded under Departures in `docs/house_style.md` |

---

# Lessons Learned

- Writing the executive summary first gave every deliverable one source of wording; checking each draft with `check_figures.py --text` before it was written into a file kept every figure traceable to `outputs/`.
- A build guide is only as good as its check against the tool: steps written from memory of Tableau's menus failed in the details, and the layout should have followed the previous project's tiled containers instead of floating coordinates. Both are logged in issue #2.
- A dashboard has to be checked where it is published: the ##### on Tableau Public did not appear in Tableau Desktop.

---

# Future Opportunities

- Test the win-back and second-purchase contacts against a randomly held-out control group, to measure what they recover.
- Refresh the purchase model and segments monthly, checking each fit against the following months.
- Add margin to the data, so revenue at risk can be stated as profit at risk.

---

# Methods Explained

### Executive summary first

- **Decision:** the executive summary was written and approved before any other reader-facing text; the README, dashboard panels, project page and presentation notes reuse its wording and figures.
- **Alternatives considered:** writing each deliverable separately, which lets wording and figures drift apart.
- **How to read the result:** a figure that appears in more than one place has one source, and `tools/check_figures.py` confirms it exists in `outputs/`.

### Report charts drawn by code

- **Decision:** the six report charts are drawn in `notebooks/05_report_charts.ipynb` from saved tables in `outputs/`; each title's figure is read from the data, and an assert stops the notebook if the finding a title states no longer holds.
- **Alternatives considered:** saving charts from the analysis notebooks, or screenshots of the dashboard, which go stale without warning.
- **How to read the result:** re-running notebook 05 redraws every chart from the current results; the dashboard image in `assets/` is a preview only.

### Dashboard design

- **Decision:** one dashboard for the business question, in the house style at 1366 × 768, reading only aggregated `outputs/` tables, with no filters; every figure in a title or panel comes from a field; revenue at risk is labelled an upper bound; four departures from the house style are recorded in `docs/house_style.md`.
- **Alternatives considered:** filters by segment or country, which would let a viewer change the marks so they no longer match the titles; customer-level data, which the project does not publish.
- **How to read the result:** the dashboard is a snapshot as of 10 December 2011 and shows the same figures as the README and the executive summary.

---

# AI Assistance

| Part | What the AI tool did | How it was checked |
|------|----------------------|--------------------|
| `docs/executive_summary.md` | Drafted the summary from the Phase 2 and Phase 4 outputs | The author reworded and approved it; `check_figures.py --text` found every figure in `outputs/` |
| `notebooks/05_report_charts.ipynb` | Wrote the chart code from the playbook template | The author ran it from a restarted kernel; each title's assert passed; `check_charts.py` passes |
| `docs/tableau_blueprint.md`, the mockup and the build guide | Drafted the dashboard plan, a colour mockup and step-by-step build instructions | The author reviewed the mockup and built the dashboard; the saved `.twbx` XML was read to check fields, formats, aggregations, positions and tooltip settings |
| README, this document and `docs/presentation_notes.md` | Drafted the text from the executive summary and the outputs | `check_figures.py`; reviewed by the author in `git diff` |

---

# Exit Checklist

The project is complete only when:

## Findings

- [x] Business objectives in PROJECT_INFO.md addressed, and every deliverable in the table complete
- [x] Every conclusion is supported by evidence, and recommendations are actionable
- [x] Executive summary written first; README, dashboard text and presentation built from it
- [x] Assumptions and limitations stated in the summary, dashboard and presentation notes
- [x] Each metric's name matches its definition
- [x] Every external figure has a linked source (none is used; every figure comes from the project's outputs)

## Charts and Dashboard

- [x] README finding charts drawn by `notebooks/05_report_charts.ipynb` and saved as `outputs/chart_*.png`, each with a row in `docs/charts.md`
- [x] Dashboard reviewed, including Chart Integrity (zero baselines, axes, filter scope, no typed figures)
- [x] Dashboard and report charts follow `docs/house_style.md` (1366 × 768 canvas, palette, tooltip settings), or the departure is recorded there
- [x] Dashboard preview saved as `assets/dashboard_preview.png`, labelled as a preview and linked to the live dashboard

## Repository

- [x] Folder structure matches the README tree; SQL scripts, notebooks, outputs and the packaged workbook committed
- [x] Every notebook run from a restarted kernel; no debug cells or absolute local paths
- [x] Requirements file updated, with exact versions pinned
- [x] Raw data access documented (source, licence, checksum or warehouse snapshot); raw files not committed
- [x] `.gitignore` verified; no credentials committed, including in the full Git history

## Publication

- [x] `tools/check_figures.py` passes on README, project page and executive summary
- [x] `python3 tools/check_publication.py` passes: no template comments or placeholders left, no local paths, no private notes, no unused scaffolding in the repository
- [x] `docs/published_surfaces.md` filled in, each surface checked and dated (project page, dashboard, portfolio card and profile README on 2026-12-10; resume and social posts added when made)

## Documentation

- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [x] README updated: Progress, Reproducibility steps and Documentation table
- [x] AI Assistance filled in: what each AI tool did and how it was checked (Principle 9)
- [x] `python3 tools/check_phase.py 5` passes (adds figures in text and the publication check)

---

# Phase Outcome

The executive summary, README, report charts, Tableau dashboard, project page and presentation notes are complete, and every figure in them traces to the saved outputs. The full-history secret scan, the fresh-kernel run of every notebook and the publication checks passed. The project is complete; it is published once the repository is made public and the surfaces in `docs/published_surfaces.md` are updated.
