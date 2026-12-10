# Tableau Dashboard Blueprint

The plan for the Tableau Public dashboard, agreed before it is built. The house style (`docs/house_style.md`) sets the palette, typography, canvas, KPI cards, panels, chart treatment and tooltips; this file records what this dashboard shows and anything it adds.

---

# Dashboard Overview

| Field | Value |
|--------|-------|
| Dashboard Name | DB01 - Revenue at Risk |
| Workbook | `tableau/online_retail_crm_dashboard.twbx` |
| Business Question | Which customers should the CRM team protect, win back or leave alone, and how much of the revenue base sits with customers who are probably no longer active? |
| Audience | CRM / retention manager (primary); commercial or finance lead (secondary) |
| Snapshot | As of 10 December 2011 (the reference date); no filters |
| Published | [Tableau Public](https://public.tableau.com/app/profile/taofeek.salami/viz/RevenueatRiskOnlineRetailCRM/DB01-RevenueatRisk) |
| Last Updated | 2026-12-09 |

---

# Dashboard Objective

Show, on one screen, how much of the past year's revenue sits with customers who are probably no longer active, which RFM segments hold it, and the action the segment map gives each segment, so the CRM manager can decide where retention effort goes first.

---

# Target Audience

- Business Manager: the CRM / retention manager, who decides segment actions.
- Executive: the commercial or finance lead, who owns the largest accounts and the revenue view.

---

# Primary KPIs

Every value comes from a field in the source table; none is typed.

| KPI | Definition | Business Purpose | Source |
|-----|------------|------------------|--------|
| Revenue at risk (upper bound) | Sum of (1 − P(alive)) × net customer revenue in the RFM window over the grid population; an estimate and an upper bound (A-009) | The primary metric: recent revenue with customers who are probably no longer active | `outputs/revenue_at_risk_total.csv` → `revenue_at_risk` |
| Share of revenue at risk | Revenue at risk ÷ net customer revenue of the grid population in the RFM window | Puts revenue at risk against the revenue base | `revenue_at_risk_total.csv` → `at_risk_share_of_revenue` |
| Past-year customers more likely gone | Grid customers with P(alive) below 0.5, shown as "37 of 4,247" with the grid population; the population is named because 217 of all 5,839 modelled customers are below 0.5 | Shows that high individual risk is rare | `revenue_at_risk_total.csv` → `high_risk_customers`, `grid_customers` |
| Champions' revenue share | Champions' share of net customer revenue in the RFM window | Shows where value is concentrated | `outputs/rfm_segments.csv` → `rfm_revenue_share` (Champions row) |

---

# Planned Visualizations

| Worksheet | Visualization | Business Question Answered | Source |
|-----------|---------------|----------------------------|--------|
| 01 - KPI - Revenue at Risk | KPI card | How much recent revenue is at risk? | `revenue_at_risk_total.csv` |
| 02 - KPI - Share at Risk | KPI card | What share of the revenue base is that? | `revenue_at_risk_total.csv` |
| 03 - KPI - Customers More Likely Gone | KPI card | How many customers are individually high risk? | `revenue_at_risk_total.csv` |
| 04 - KPI - Champions Revenue Share | KPI card | How concentrated is value? | `rfm_segments.csv` |
| 05 - Chart - Revenue at Risk by Segment | Sorted bar (ranking), Hibernating in gold, value label on each bar; same design as `chart_02` | Which segments hold the revenue at risk? | `revenue_at_risk_by_segment.csv` |
| 06 - Chart - Monthly Customer Revenue | Line (change over time), both Novembers in gold, December 2011 left out; same design as `chart_06`. Subtitle: "Customer product revenue by month, Dec 2009 to Nov 2011 (full months only)" | When in the year is revenue highest? | `kpi_by_month.csv` |
| 07 - Table - Value-Risk Grid | Highlight table (Table/KPI), 2 × 2: value (top 20% / other) by risk (P(alive) below 0.5 / 0.5 or above); each cell shows revenue at risk, customers and revenue; cells under 100 customers marked. Title: "Only 37 high-risk customers; most revenue at risk is in lower-risk cells"; key line under it with the lower-risk cells' total from a calculated field and "darker = more revenue at risk" | Where do high value and high risk meet? | `revenue_at_risk_by_cell.csv` |
| 08a - Text - Insight 1 to 08c - Text - Insight 3 | Three text worksheets, one bullet each, each built from calculated fields in one source table, stacked in the insight panel | What does the data say? | `revenue_at_risk_total.csv`, `revenue_at_risk_by_segment.csv`, `rfm_segments.csv` |

The recommendation panel holds actions from the RFM segment map and no figures. Any figure in either panel comes from a calculated field, never from typed text (Chart Integrity).

## Panel wording (from the executive summary)

**Insight.** Every figure comes from a calculated field; no figure is typed (Chart Integrity):

1. Revenue at risk is [revenue_at_risk], [at_risk_share_of_revenue] of the past year's revenue; only [high_risk_customers] of the [grid_customers] past-year customers are more likely gone than active.
2. Hibernating ([Hibernating revenue at risk]) and At risk (high value) ([At risk revenue at risk]) hold the most revenue at risk.
3. The [Champions customers] Champions hold [Champions share] of the past year's revenue.

**Recommendation.** Actions only; if a figure is ever added, it comes from a calculated field, never typed text:

1. Protect Champions and the largest accounts: rewards and early access, no discounts.
2. Personal win-back contact for At risk (high value) customers.
3. Low-cost automated reactivation for Hibernating; help newer customers to a second purchase.

---

# Filters

None. The dashboard is a snapshot as of 10 December 2011, and each title states one finding; a filter would let a viewer change the marks so that they no longer match the title.

---

# Dashboard Layout

Fixed size, 1366 × 768 px (`docs/house_style.md` → Dashboard Canvas and Layout).

```text
+--------------------------------------------------------------------------+
| Revenue at Risk: Online Retail CRM                                       |
| UCI Online Retail II · customers who bought 10 Dec 2010 to 9 Dec 2011 ·  |
| snapshot as of 10 Dec 2011                                               |
+------------------+------------------+------------------+-----------------+
| £242,648         | 3.04%            | 37 of 4,247      | 67.56%          |
| Revenue at risk  | Share of revenue | Past-year custo- | Champions'      |
| (upper bound)    | at risk          | mers more likely | revenue share   |
|                  |                  | gone             |                 |
+------------------+------------------+------------------+-----------------+
| 05 Revenue at risk by segment         | 07 Value-risk grid (2 x 2)       |
| (sorted bar, Hibernating gold)        | (highlight table)                |
|                                       | (no gold mark)                   |
+---------------------------------------+-----------------+----------------+
| 06 Monthly customer revenue           | Insight         | Recommendation |
| (line, Novembers gold)                | (3 bullets)     | (3 bullets)    |
+---------------------------------------+-----------------+----------------+
| Source: UCI Online Retail II (CC BY 4.0) · Revenue at risk and           |
| P(alive) are estimates from the MBG/NBD model; revenue at risk is an     |
| upper bound · Taofeek Salami                                             |
+--------------------------------------------------------------------------+
```

---

# User Interactions

- Filters: none.
- Highlight actions: none.
- Drill-down: none.
- Tooltips: 05 shows segment, customers, revenue at risk and its share of the segment's revenue; 07 shows cell, customers, revenue, revenue at risk and whether the cell is under 100 customers; 06 shows month and customer product revenue. KPI and text sheets have no tooltip.
- Navigation buttons: none.

Tooltip settings on every sheet with a tooltip (05, 06, 07; `docs/house_style.md` → Tooltips): Show tooltips on, Responsive; Include command buttons off; Allow selection by category off. Keep Only and Exclude would let a viewer change what the dashboard shows, so the titles would no longer match the marks.

---

# Design Notes

House style throughout, with four departures recorded in `docs/house_style.md` → Departures: tooltip values in Tableau Bold navy, panel figures in Tableau Bold blue-grey, no gold mark on 07, and the layout of rows 2 and 3.

## Colour Palette

- Gold marks the one thing each chart's title is about: Hibernating in 05, the two Novembers in 06. Every other bar and line is navy.
- 07 shades cells by revenue at risk from white to navy and has no gold mark. The two lower-risk cells, which the title is about, are named by their column in the key line, which states their total: "Lower-risk column: [Lower Risk Revenue at Risk] of [Total Revenue at Risk] at risk · darker = more revenue at risk".

---

## Typography

House style.

---

## Accessibility

House style contrast ratios apply. The gold mark in 05 carries its value label in bold navy (5.52 : 1 on gold); the two November points in 06 are named in the sheet title, so the finding does not depend on colour.

---

## Layout Notes

The KPI row uses four equal cards. The chart area splits 55 / 45 so the segment labels in 05 fit; the commentary row keeps 06 under 05 and the two panels under 07.

---

# Validation Checklist

- [x] KPIs verified against source data (every figure from a field, checked against `outputs/`; `check_twbx.py` passes)
- [x] Calculated fields validated
- [x] Filters tested (none: confirm none is shown)
- [x] Parameters tested (none)
- [x] Tooltips reviewed
- [x] Titles and annotations completed
- [x] Dashboard answers the intended business question
- [x] Performance acceptable (the workbook reads only small aggregated tables)
- [x] Ready for publication

---

# Business Commentary

The dashboard shows that revenue at risk is modest against the revenue base and spread across many customers with a small risk each, led by Hibernating and At risk (high value), while Champions hold most of the year's revenue. It supports protecting Champions first, a personal win-back for At risk (high value) and low-cost contact for Hibernating, with each contact tested against a control group before it is scaled.

---

# Future Improvements

- A second dashboard page with the behaviour clusters and the cohort retention table.
- Refresh from monthly data once the model is rerun each month.

---

# Notes

The workbook connects only to aggregated tables in `outputs/`; no customer-level row is published.
