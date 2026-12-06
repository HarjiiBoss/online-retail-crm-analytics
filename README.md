# Online Retail CRM Analytics: Segmentation, Retention & Customer Value

CRM analysis of two years of UK online retail transactions: which customers to protect, win back or leave alone, and how much revenue sits with customers who are probably no longer active.

Built with the Data Analysis Playbook v3.10.1.

> **Status:** Phase 4 complete. Findings will be added when the project is complete.

<!-- Add an Executive Summary section (key findings, business impact, recommendations) in Phase 5, once the analysis is finished. Until then the status line above is enough. -->

---

# Business Problem

Many of the retailer's customers are wholesalers, according to the dataset's documentation. Customers have no contract to cancel, so they may stop ordering without notice. The CRM team needs to know which customers are probably no longer active, which valuable customers are at risk, and how much revenue depends on customers who may already be lost.

# Business Question

Which customers should the CRM team protect, win back or leave alone, and how much of the revenue base sits with customers who are probably no longer active?

---

# Approach

- **Primary metric:** revenue at risk, each customer's net revenue over the last year weighted by the model's probability that they are no longer active; an upper bound.
- **Methods:** RFM segmentation and cohort retention in SQL; an inactivity rule from repeat customers' gaps between purchases; MBG/NBD and Gamma-Gamma for P(alive) and customer value, checked on a holdout period against a pass mark set in advance; k-means clustering compared with the RFM segments.
- **Rules:** every definition and threshold was fixed and committed before the data file was opened ([PROJECT_INFO.md → Analysis Rules](PROJECT_INFO.md#analysis-rules)).
- **Stack:** SQL in DuckDB; Python (pandas, PyMC-Marketing, scikit-learn); Tableau Public.

Full scoping (hypotheses, metric definitions, scope, risks and assumptions): [PROJECT_INFO.md](PROJECT_INFO.md)

---

# Dataset

| Item | Details |
|------|---------|
| Source | [UCI Machine Learning Repository: Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii). Chen, D. (2012). Online Retail II [Dataset]. [doi](https://doi.org/10.24432/C5CG6D) |
| Contents | Invoice lines (invoice, stock code, description, quantity, date, price, customer ID, country) from a UK-based online retailer, December 2009 to December 2011, according to the documentation |
| Licence | Creative Commons Attribution (CC BY) |
| Size | One Excel file with two sheets, 1,067,371 invoice lines |

The data file is not stored in this repository; Reproducibility explains how to download and check it.

---

# Progress

- [x] Phase 0 — Scoping & Project Setup
- [x] Phase 1 — Data Loading, Cleaning & Exploration
- [x] Phase 2 — Business Analysis
- [x] Phase 3 — Analytical Method Selection
- [x] Phase 4 — Advanced Analytics & Modelling
- [ ] Phase 5 — Reporting, Communication & Publication

---

# Reproducibility

1. Clone the repository and create the environment:
   ```bash
   git clone <repository-url>
   cd online-retail-crm-analytics
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   ```
2. Copy `.env.example` to `.env` and fill in your own values.
3. Download `online_retail_II.xlsx` from the UCI page linked under Dataset, place it in `data/raw/`, and check it against the committed checksum:
   ```bash
   cd data/raw && shasum -a 256 -c SHA256SUMS.txt && cd ../..
   ```

4. Run `notebooks/01_data_loading.ipynb` from a restarted kernel. It checks the checksum and builds the raw layer, the table `raw_lines` in `data/processed/online_retail.duckdb` (a few minutes).
5. Run `notebooks/02_cleaning_eda.ipynb` from a restarted kernel. It checks the dates and data quality, then runs `sql/01_data_preparation.sql` to build the clean layer (`clean_lines`) and the customer table (`customers`), and reconciles them with the raw layer. `sql/00_setup.sql` lists the tables and their row counts.
6. Run `notebooks/03_business_analysis.ipynb` from a restarted kernel. It runs `sql/02_business_analysis.sql` step by step for the KPI baseline, revenue concentration, RFM segments, cohort retention and inactivity, checks each result against the Phase 1 tables, and writes the aggregated tables to `outputs/`.
7. Run `notebooks/04_modelling.ipynb` from a restarted kernel. It builds the model inputs with `sql/04_modelling.sql`, fits MBG/NBD, BG/NBD and Gamma-Gamma by MAP (flat priors, seed 42, one maths thread), checks MBG/NBD on the holdout, sizes revenue at risk on the value-risk grid, runs k-means against the RFM segments and every sensitivity check, and writes the aggregated tables to `outputs/` (a few minutes).

Later steps are added as each phase is completed.

---

# Repository Structure

```text
online-retail-crm-analytics/
├── assets/            # Images used in documentation
├── data/
│   ├── raw/           # Downloaded data (not committed)
│   └── processed/     # Cleaned outputs (not committed)
├── docs/              # Phase documents, registers and notes
├── notebooks/         # Jupyter notebooks, run in numbered order
├── outputs/           # Finished charts (chart_*.png) and result tables
├── reports/           # Written reports
├── sql/               # SQL scripts, run in numbered order
├── tableau/           # Dashboard files
├── .env.example       # Template for local configuration
├── PROJECT_INFO.md    # Project charter
├── README.md
└── requirements.txt
```

---

# Documentation

| Document | Purpose |
|----------|---------|
| [PROJECT_INFO.md](PROJECT_INFO.md) | Project charter: question, metrics, decision rules, scope, risks |
| [docs/phase_00_setup.md](docs/phase_00_setup.md) | Phase 0 record: setup, issues and exit checklist |
| [docs/phase_01_data_preparation.md](docs/phase_01_data_preparation.md) | Phase 1 record: provenance, profiling, data quality, cleaning and reconciliation |
| [docs/phase_02_business_analysis.md](docs/phase_02_business_analysis.md) | Phase 2 record: KPI baseline, revenue concentration, RFM segments, cohort retention and inactivity |
| [docs/phase_03_method_selection.md](docs/phase_03_method_selection.md) | Phase 3 record: methods for Phase 4, their assumptions and the validation plan |
| [docs/phase_04_advanced_analysis.md](docs/phase_04_advanced_analysis.md) | Phase 4 record: purchase model and holdout check, P(alive), customer value, revenue at risk, clustering and sensitivity checks |
| [docs/data_dictionary.md](docs/data_dictionary.md) | Definition of every column |
| [docs/cleaning_log.md](docs/cleaning_log.md) | Every change between the raw and clean data |
| [docs/project_glossary.md](docs/project_glossary.md) | Terms used in the project |
| [docs/assumption_register.md](docs/assumption_register.md) | Assumptions and their validation status |
| [docs/security_notes.md](docs/security_notes.md) | Security checks and data handling |
| [docs/documentation_index.md](docs/documentation_index.md) | Index of all project documents |
| [docs/published_surfaces.md](docs/published_surfaces.md) | Every place the findings appear outside this repository |

<!-- Add each phase document to this table when its phase starts. -->

---

# License

The code and documentation in this repository are released under the MIT License. The dataset is not part of this repository: it is published by the UCI Machine Learning Repository under a Creative Commons Attribution licence and is credited under Dataset.

---

## Corrections

<!-- Dated notes of any figure corrected after publication: what changed, old and new values, and why. Delete this section until there is one. -->
