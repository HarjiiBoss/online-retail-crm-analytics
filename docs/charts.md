# Chart Register

<!-- One row for every chart kept in the project (Playbook Part IV → Chart Selection):
     - every image saved to outputs/ or reports/;
     - every worksheet in a Tableau workbook, written as  tableau/<workbook> > <worksheet name>.
     Relationship: deviation, correlation, ranking, distribution, change over time, magnitude,
     part-to-whole, spatial, flow, or Table/KPI for a text table or KPI card.
     Chart type: one listed for that relationship in Chart Selection, or give the reason in Note.
     Title: the finding, not the measure ("Defaults doubled after June", not "Default trend").
     tools/check_charts.py checks this file. Exploratory plots that are not saved need no row.
     Delete this comment before the repository goes public. -->

| File | Relationship | Chart type | Title | Note |
|---|---|---|---|---|
| outputs/chart_01_revenue_share_by_segment.png | Ranking | Sorted bar | The 993 Champions hold 67.56% of the past year's revenue | Lapsed customers have no revenue in the window and no bar |
| outputs/chart_02_revenue_at_risk_by_segment.png | Ranking | Sorted bar | Hibernating customers hold the most revenue at risk: £76,331 of £242,648 | Estimate from MBG/NBD; an upper bound |
| outputs/chart_03_holdout_check.png | Deviation | Diverging bar | Predicted purchases were 0.92 to 1.09 times actual in every group, inside the pass band | Bars show predicted minus actual as % of actual, from zero; the shaded band is the 0.8–1.2 pass band |
| outputs/chart_04_rule_vs_model.png | Magnitude | Column | The 281-day rule calls 31.85% of customers inactive; the model rates 3.72% as more likely gone | |
| outputs/chart_05_retention_after_first_purchase.png | Change over time | Line | A median 20.27% of a month's new customers buy again the next month | Shaded band: lowest to highest comparable cohort |
| outputs/chart_06_monthly_revenue.png | Change over time | Line | Customer revenue peaked in November in both years: £1.14m in 2010 and £1.12m in 2011 | December 2011 left out as a partial month |
| tableau/online_retail_crm_dashboard.twbx > 01 - KPI - Revenue at Risk | Table/KPI | KPI card | Revenue at risk (upper bound): £242,648 | Estimate from MBG/NBD; an upper bound |
| tableau/online_retail_crm_dashboard.twbx > 02 - KPI - Share at Risk | Table/KPI | KPI card | Share of revenue at risk: 3.04% | Of the past year's revenue from customers who bought in that year |
| tableau/online_retail_crm_dashboard.twbx > 03 - KPI - Customers More Likely Gone | Table/KPI | KPI card | 37 of 4,247 past-year customers more likely gone | P(alive) below 0.5 |
| tableau/online_retail_crm_dashboard.twbx > 04 - KPI - Champions Revenue Share | Table/KPI | KPI card | Champions' revenue share: 67.56% |  |
| tableau/online_retail_crm_dashboard.twbx > 05 - Chart - Revenue at Risk by Segment | Ranking | Sorted bar | Hibernating customers hold the most revenue at risk: £76,331 | Same design as chart_02; Hibernating in gold |
| tableau/online_retail_crm_dashboard.twbx > 06 - Chart - Monthly Customer Revenue | Change over time | Line | Customer revenue peaked in November in both years | Same design as chart_06; both Novembers in gold; December 2011 left out as a partial month |
| tableau/online_retail_crm_dashboard.twbx > 07 - Table - Value-Risk Grid | Table/KPI | Table | Only 37 high-risk customers; most revenue at risk is in lower-risk cells | Highlight table, 2 × 2, shaded by revenue at risk; no gold mark (house style Departures) |
| tableau/online_retail_crm_dashboard.twbx > 08a - Text - Insight 1 | Table/KPI | Text | Revenue at risk is £242,648, 3.04% of the past year's revenue | Insight panel; figures from fields |
| tableau/online_retail_crm_dashboard.twbx > 08b - Text - Insight 2 | Table/KPI | Text | Hibernating (£76,331) and At risk (high value) (£67,808) hold the most revenue at risk | Insight panel; figures from fields |
| tableau/online_retail_crm_dashboard.twbx > 08c - Text - Insight 3 | Table/KPI | Text | The 993 Champions hold 67.56% of the past year's revenue | Insight panel; figures from fields |
