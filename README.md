# Online Retail CRM Analytics: Segmentation, Retention & Customer Value

CRM analysis of two years of UK online retail transactions: which customers to protect, win back or leave alone, and how much revenue sits with customers who are probably no longer active.

Built with the Data Analysis Playbook v3.10.1.

> **Status:** Complete. Project page: [taofeeksalami.com/online-retail-crm-analytics](https://taofeeksalami.com/online-retail-crm-analytics/)

---

# Business Problem

Many of the retailer's customers are wholesalers, according to the dataset's documentation. Customers have no contract to cancel, so they may stop ordering without notice. The CRM team needs to know which customers are probably no longer active, which valuable customers are at risk, and how much revenue depends on customers who may already be lost.

# Business Question

Which customers should the CRM team protect, win back or leave alone, and how much of the revenue base sits with customers who are probably no longer active?

# Key Findings

- **Revenue at risk is an estimated £242,648**, 3.04% of the past year's revenue from customers who bought in that year. Counting purchases as invoices instead of days puts it 36% higher, at £330,813; either figure is an upper bound if the model's probabilities are right.
- **It is spread across many customers, not a few high-risk accounts:** only 37 of the 4,247 customers who bought in the past year are more likely gone than still buying. Hibernating (£76,331) and At risk (high value) (£67,808) hold the most revenue at risk.
- **Revenue is concentrated:** the top 1% of customers hold 31.22% of net revenue over two years, and the 993 Champions hold 67.56% of the past year's revenue.
- **The purchase model passed its holdout check:** on six months it had not seen, it predicted 7,591 purchases against 7,720 actual (ratio 0.983), and every customer group was within the limits set before the test.
- **A simple inactivity rule flags far more customers than the model does:** "no purchase for more than 281 days" calls 31.85% of customers inactive; the model rates 217 customers (3.72%) as more likely gone than active.
- **The second purchase is the weak step:** one-time buyers are inactive far more often than repeat buyers (60.95% against 20.23%), and a median 20.27% of a month's new customers buy again the next month.

![Hibernating customers hold the most revenue at risk: £76,331 of £242,648](outputs/chart_02_revenue_at_risk_by_segment.png)

![Predicted purchases were 0.92 to 1.09 times actual in every group, inside the pass band](outputs/chart_03_holdout_check.png)

**Recommendation:** protect the Champions and the largest accounts first, give At risk (high value) customers a personal win-back contact, use low-cost contact for Hibernating customers, and help new customers to a second purchase. Test each contact against a control group before scaling it, because the data cannot show what a contact recovers.

Full summary, with risks and next steps: [docs/executive_summary.md](docs/executive_summary.md)

The case for a CRM manager in ten slides, plus backup: [docs/online_retail_crm_slides.pdf](docs/online_retail_crm_slides.pdf)

---

# Dashboard

[![Dashboard preview: Revenue at Risk, Online Retail CRM](assets/dashboard_preview.png)](https://public.tableau.com/app/profile/taofeek.salami/viz/RevenueatRiskOnlineRetailCRM/DB01-RevenueatRisk)

Interactive version on Tableau Public: [Revenue at Risk: Online Retail CRM](https://public.tableau.com/app/profile/taofeek.salami/viz/RevenueatRiskOnlineRetailCRM/DB01-RevenueatRisk). It is a snapshot as of 10 December 2011, with no filters.

---

# Approach

- **Primary metric:** revenue at risk, each customer's net revenue over the last year weighted by the model's probability that they are no longer active; an upper bound if those probabilities are right.
- **Methods:** RFM segmentation and cohort retention in SQL; an inactivity rule from repeat customers' gaps between purchases; MBG/NBD and Gamma-Gamma for P(alive) and customer value, checked on a holdout period against a pass mark set in advance; k-means clustering compared with the RFM segments.
- **Rules:** the definitions and thresholds were committed before the data file was opened. Three revisions followed the Phase 1 quality checks, before any outcome figure was computed: the Copies and Reversed purchases rules (1.2), a same-price condition for reversals (1.3) and three KPI definitions (1.4); each is recorded with its reason in [PROJECT_INFO.md → Revision History](PROJECT_INFO.md#revision-history).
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
- [x] Phase 5 — Reporting, Communication & Publication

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
2. Download `online_retail_II.xlsx` from the UCI page linked under Dataset, place it in `data/raw/`, and check it against the committed checksum:
   ```bash
   cd data/raw && shasum -a 256 -c SHA256SUMS.txt && cd ../..
   ```

3. Run `notebooks/01_data_loading.ipynb` from a restarted kernel. It checks the checksum and builds the raw layer, the table `raw_lines` in `data/processed/online_retail.duckdb` (a few minutes).
4. Run `notebooks/02_cleaning_eda.ipynb` from a restarted kernel. It checks the dates and data quality, then runs `sql/01_data_preparation.sql` to build the clean layer (`clean_lines`) and the customer table (`customers`), and reconciles them with the raw layer. `sql/00_setup.sql` lists the tables and their row counts.
5. Run `notebooks/03_business_analysis.ipynb` from a restarted kernel. It runs `sql/02_business_analysis.sql` step by step for the KPI baseline, revenue concentration, RFM segments, cohort retention and inactivity, checks each result against the Phase 1 tables, and writes the aggregated tables to `outputs/`.
6. Run `notebooks/04_modelling.ipynb` from a restarted kernel. It builds the model inputs with `sql/04_modelling.sql`, fits MBG/NBD, BG/NBD and Gamma-Gamma by MAP (flat priors, seed 42, one maths thread), checks MBG/NBD on the holdout, sizes revenue at risk on the value-risk grid, runs k-means against the RFM segments and every sensitivity check, and writes the aggregated tables to `outputs/` (a few minutes).
7. Run `notebooks/05_report_charts.ipynb`: it reads the saved tables in `outputs/` and saves the six report charts (`outputs/chart_01` to `chart_06`). It runs no query.

---

# Repository Structure

```text
online-retail-crm-analytics/
├── assets/            # Images used in documentation
├── data/
│   └── raw/           # Checksum and source notes; the downloaded file is not committed
├── docs/              # Phase documents, registers and notes
├── notebooks/         # Jupyter notebooks, run in numbered order
├── outputs/           # Finished charts (chart_*.png) and result tables
├── sql/               # SQL scripts, run in numbered order
├── tableau/           # Dashboard files
├── tools/             # Playbook check tools
├── PROJECT_INFO.md    # Project charter
├── README.md
└── requirements.txt
```

---

# Documentation

| Document | Purpose |
|----------|---------|
| [PROJECT_INFO.md](PROJECT_INFO.md) | Project charter: question, metrics, decision rules, scope, risks |
| [docs/executive_summary.md](docs/executive_summary.md) | Findings, recommendations, risks and next steps for decision-makers |
| [docs/phase_00_setup.md](docs/phase_00_setup.md) | Phase 0 record: setup, issues and exit checklist |
| [docs/phase_01_data_preparation.md](docs/phase_01_data_preparation.md) | Phase 1 record: provenance, profiling, data quality, cleaning and reconciliation |
| [docs/phase_02_business_analysis.md](docs/phase_02_business_analysis.md) | Phase 2 record: KPI baseline, revenue concentration, RFM segments, cohort retention and inactivity |
| [docs/phase_03_method_selection.md](docs/phase_03_method_selection.md) | Phase 3 record: methods for Phase 4, their assumptions and the validation plan |
| [docs/phase_04_advanced_analysis.md](docs/phase_04_advanced_analysis.md) | Phase 4 record: purchase model and holdout check, P(alive), customer value, revenue at risk, clustering and sensitivity checks |
| [docs/phase_05_reporting.md](docs/phase_05_reporting.md) | Phase 5 record: deliverables, dashboard, publication checks and lessons |
| [docs/tableau_blueprint.md](docs/tableau_blueprint.md) | Dashboard plan: question, KPIs, worksheets, layout and tooltips |
| [docs/house_style.md](docs/house_style.md) | Colours, fonts, canvas and tooltips for the dashboard and report charts, with departures |
| [docs/presentation_notes.md](docs/presentation_notes.md) | Briefing for presenting the findings to the CRM team |
| [docs/online_retail_crm_slides.pdf](docs/online_retail_crm_slides.pdf) | The slides for a CRM manager: one action per segment, what is at stake, and the limits |
| [docs/index.html](https://taofeeksalami.com/online-retail-crm-analytics/) | Project page (GitHub Pages) |
| [docs/charts.md](docs/charts.md) | Register of kept charts, with the relationship each shows (Chart Selection) |
| [docs/data_dictionary.md](docs/data_dictionary.md) | Definition of every column |
| [docs/cleaning_log.md](docs/cleaning_log.md) | Every change between the raw and clean data |
| [docs/project_glossary.md](docs/project_glossary.md) | Terms used in the project |
| [docs/assumption_register.md](docs/assumption_register.md) | Assumptions and their validation status |
| [docs/security_notes.md](docs/security_notes.md) | Security checks and data handling |
| [docs/documentation_index.md](docs/documentation_index.md) | Index of all project documents |
| [docs/published_surfaces.md](docs/published_surfaces.md) | Every place the findings appear outside this repository |

---

# License

The code and documentation in this repository are released under the MIT License. The dataset is not part of this repository: it is published by the UCI Machine Learning Repository under a Creative Commons Attribution licence and is credited under Dataset.

