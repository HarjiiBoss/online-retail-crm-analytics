# House Style

The visual standard for this project's dashboard and report charts: navy and gold, first set in Project 8 (`fintech-credit-risk-analysis`) and fixed in the playbook after Project 10. `docs/tableau_blueprint.md` and `notebooks/05_report_charts.ipynb` take their colours from this file, so the dashboard and the README charts match.

A project that needs a different value (a client's brand, a severity colour) records the change and its reason under Departures; the rest of the file stays as it is.

---

# Colour Palette

| Name | Hex | RGB | Use |
|------|-----|-----|-----|
| `navy` | `#1F3864` | 31, 56, 100 | KPI cards, panels, bars, titles |
| `gold` | `#D4AF37` | 212, 175, 55 | KPI values, panel headings, the one mark the finding is about |
| `light_grey` | `#D9D9D9` | 217, 217, 217 | Marks that are not the finding, axis lines |
| `text` | `#262626` | 38, 38, 38 | Labels, table text, interval whiskers, zero lines |
| `blue_grey` | `#A9B4C2` | 169, 180, 194 | KPI labels and panel text on navy |
| `background` | `#FFFFFF` | 255, 255, 255 | Dashboard and chart background |

Rules:

1. One gold, `#D4AF37`, for text and marks. Project 8's design record also lists `#C9A84C`; it is not used.
2. Gold marks one thing per chart: the finding the title states. Everything else is light grey or navy.
3. Gold and light grey are close in lightness (1.49 : 1), so the gold mark is also labelled in text ("meets rules", "highest"). The finding never depends on colour alone.
4. Red is reserved for severity (Chart Integrity). Add it under Departures only when the chart shows a severity.

The notebook reads this table by the names in the first column; keep the names and the hex format when editing a value.

---

# Typography

## Tableau

| Element | Font | Size | Colour |
|---------|------|-----:|--------|
| Dashboard title | Tableau Bold | 16 pt | navy |
| Dashboard subtitle | Tableau Light | 10 pt | text |
| KPI value | Tableau Bold | 28 pt | gold |
| KPI label | Tableau Bold | 11 pt | blue-grey |
| Chart title | Tableau Bold | 10 pt | navy |
| Axis labels | Tableau Light | 8 pt | text |
| Data labels, table text | Tableau Light | 9 pt | text |
| Tooltip, first line | Tableau Bold | 9 pt | navy |
| Tooltip, labels | Tableau Light | 9 pt | text |
| Tooltip, values | Tableau Bold | 9 pt | navy |
| Panel heading | Tableau Bold | 11 pt | gold |
| Panel text | Tableau Light | 9 pt | blue-grey |
| Panel figures | Tableau Bold | 9 pt | blue-grey |
| Footer | Tableau Light | 8 pt | text, right-aligned |

One font family (Tableau Bold and Tableau Light). No text below 8 pt.

## Report charts (Python)

| Element | Size | Weight | Colour |
|---------|-----:|--------|--------|
| Title (the finding) | 12 pt | Bold | navy, left-aligned |
| Subtitle (what is measured) | 9 pt | Regular | text |
| Axis labels and tick labels | 10 pt | Regular | text |
| Data labels | 9 pt | Regular | text; on a gold bar, navy bold |

Figure size 9 × 4.5 inches, saved at 200 dpi (1800 × 900 pixels). No gridlines; top and right spines off; remaining axis lines light grey.

---

# Dashboard Canvas and Layout

Fixed size, **1366 × 768 px**. A 1600 × 900 canvas scrolled on a 13-inch laptop screen, where most Tableau Public viewers open a dashboard.

From top to bottom:

1. **Title band:** title and one-line subtitle (data source and period), left-aligned; filters on the right.
2. **KPI row:** up to four KPI cards of equal width.
3. **Chart area:** the main chart on the left, the supporting chart on the right.
4. **Commentary row:** a table or third chart on the left; the insight panel and the recommendation panel on the right.
5. **Footer:** source, data notes, project and author, right-aligned.

## KPI Cards

- Navy rounded rectangle, 6 pt corner radius, 8–10 pt internal padding, no border.
- Value in gold, label in blue-grey underneath; the value comes from a field, never typed.

## Insight and Recommendation Panels

- Navy background, gold heading, blue-grey text, three bullets at most.
- A figure in a bullet is Tableau Bold, the words around it Tableau Light, both blue-grey, so the figure stands out without a new colour.
- No typed figures: a figure in a panel comes from a calculated field (Chart Integrity).

## Chart Treatment

- No gridlines, no borders; remove legends and axes that repeat a label.
- Bar charts start at zero; a diverging bar is centred on zero.
- Intervals are thin text-coloured whiskers, drawn behind the labels.

---

# Tooltips

| Setting | Value | Reason |
|---------|-------|--------|
| Show tooltips | On, Responsive | Details on hover without a click |
| Include command buttons | Off | Keep Only and Exclude let a viewer change what the dashboard shows, so the titles no longer match the marks |
| Allow selection by category | Off | Same reason |
| Background | Default white | Navy and text colour both meet the contrast ratio on white |

The first line names the mark (Tableau Bold, navy). On the lines under it, each label is Tableau Light in text colour and each value is Tableau Bold in navy, so the figure a viewer hovers for stands out. Fields shown in a tooltip must be on that sheet's marks card.

---

# Accessibility

| Pair | Contrast | Use |
|------|---------:|-----|
| Gold on navy | 5.52 : 1 | KPI values, panel headings |
| Blue-grey on navy | 5.53 : 1 | KPI labels, panel text |
| Navy on white | 11.62 : 1 | Titles |
| Text on gold | 7.2 : 1 | Label on a gold bar |
| Navy on gold | 5.52 : 1 | Bold label on a gold bar |
| Gold against light grey | 1.49 : 1 | Too close to rely on; label the gold mark in text |

All text meets the WCAG AA ratio of 4.5 : 1.

---

# Departures

| Date | Element | Change | Reason |
|------|---------|--------|--------|
| 2026-12-09 | Tooltip values | Values in Tableau Bold navy instead of Tableau Light text colour; labels stay Tableau Light text colour | Matches the Project 8 dashboard and Tableau's default tooltip, which bolds values; the value is what a viewer hovers for |
| 2026-12-09 | Panel figures | Figures in insight bullets in Tableau Bold blue-grey instead of Tableau Light | Same pattern as the tooltip values: the figure is what the reader looks for; colour stays blue-grey for contrast on navy |
| 2026-12-09 | Gold mark on 07 (value-risk grid) | No gold mark; the key line states the lower-risk column's total instead of a gold outline on its two cells | A highlight table's cells are already shaded navy by revenue at risk, and a floating outline does not stay fixed to the cells; the key line carries the finding as a figure from a field |
| 2026-12-09 | Layout rows 2 and 3 | Row 2 holds the main chart (05) and the table (07) side by side; row 3 holds the supporting chart (06) and the two panels, instead of two charts in row 2 and the table in row 3 | The grid answers the KPI row's question (where the revenue at risk sits by value and risk), so it sits beside the main chart; the monthly chart is context and sits with the panels |
