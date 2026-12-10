# Project Glossary

Terms used in this project's documentation, code and findings. Definitions are written for this project.

# Glossary

| Term | Category | Definition | Notes |
|------|----------|------------|------|
| Average purchase value (monthly) | Business | Customer product revenue in a month ÷ purchases in that month | Not the same as Order value |
| Behaviour clusters | Business | Three k-means groups of grid customers: Established regulars, Newer customers (median tenure 127 days) and Quiet occasional buyers | Compared with the RFM segments in Phase 4 |
| Cancellation | Business | An invoice whose number starts with "C", reversing goods sold | Documented by UCI |
| Cohort | Business | Customers grouped by the calendar month of their first purchase | Warm-up customers form one group |
| Customer value (26 weeks) | Business | Expected purchases in the 26 weeks after the reference date × expected order value | Gross revenue, not discounted, not margin |
| Inactive customer | Business | A customer whose silence since their last purchase is longer than T | Called "inactive", never "churned" |
| Lapsed | Business | Customers with no purchase in the RFM window | Their own group in the RFM segment map |
| Month-N retention | Business | Share of a cohort with a purchase in the Nth calendar month after the cohort month | Months not yet reached are blank, not 0% |
| Net customer revenue | Business | Valid product-line revenue minus counted cancellations, in a stated window | GBP; revenue, not margin |
| Order value | Business | Gross valid product-line revenue in one purchase | Gamma-Gamma input only |
| Purchase | Business | A customer-day with at least one valid product line | One buying occasion |
| Repeat customer rate | Business | Customers with 2 or more purchases in a window ÷ customers with at least 1 | Full period and RFM window |
| Revenue at risk | Business | Sum of (1 − P(alive)) × net customer revenue over the RFM window | Primary metric; an upper bound |
| Revenue per customer | Business | Net customer revenue in a window ÷ customers with a purchase in it | Full period and RFM window |
| RFM segment | Business | One of eight named groups (Champions to Lapsed) set by a customer's R and FM scores, each with a planned CRM action | Map fixed in Analysis Rules before scoring |
| Value-risk grid | Business | Grid population split by risk (P(alive) below or above 0.5) and value (top 20% of net customer revenue in the RFM window or not) | Revenue at risk is reported by cell |
| Counted cancellation | Dataset | A cancellation line on a product code that is not a copy or reversed | Subtracted in net customer revenue |
| Duplicate copy | Dataset | An extra copy of a line repeated exactly within one sheet | Left out of every count and total |
| Non-product code | Dataset | A stock code that is not goods: postage, adjustments, fees, samples, test products, gift vouchers | Listed in the cleaning log |
| Overlap copy | Dataset | A 2009-2010 sheet line dated 1 to 9 December 2010, also held in the 2010-2011 sheet | Left out of every count and total |
| Reversed pair | Dataset | A purchase line and the cancellation of the same customer, product, quantity and price that reverses it | Both lines left out |
| Valid product line | Dataset | A sale of a product with quantity and price above 0, not a copy and not reversed | — |
| Warm-up customers | Dataset | Customers whose first purchase falls in December 2009 to February 2010 | May have bought before the data starts |
| Clean layer | Technical | `clean_lines`: every raw line, typed and flagged | Built by `sql/01_data_preparation.sql` |
| Raw layer | Technical | `raw_lines`: the file as read, every value as text with its arrival type | Never edited |
| House style | Technical | The colours, fonts, canvas and tooltip rules shared by the dashboard and the report charts | `docs/house_style.md` |
| Departure | Technical | A dated, recorded change from the house style, with its reason | Four in this project |
| Highlight table | Technical | A table whose cells are shaded by a value; used for the value-risk grid | Darker = more revenue at risk |
| Upper bound | Business | The largest a figure can be under its assumptions; revenue at risk assumes none of a gone customer's recent revenue comes back | A-009 |
| Adjusted Rand index (ARI) | Analytical | Agreement between two groupings of the same customers, corrected for chance: 1 is identical, about 0 is chance | Used for k-means stability and to compare clusters with RFM |
| Calibration period | Analytical | 1 December 2009 to 9 June 2011, the purchases the model is fitted on before the holdout check | — |
| Expected order value | Analytical | Gamma-Gamma's estimate of a customer's spend per purchase, between their own average and the population mean | One-time buyers get the population mean |
| FM score | Analytical | (F + M) ÷ 2, rounded with halves up | Segments are named on R against FM |
| Gamma-Gamma | Analytical | A model of spend per purchase across customers, used for expected order value | Used only if its correlation check passes |
| Holdout period | Analytical | 10 June to 9 December 2011 (26 weeks), the purchases the calibrated model must predict | Judged by the pass mark |
| k-means | Analytical | Clustering that splits customers into k groups around group means in the standardised features | k chosen by stability, size and silhouette |
| MAP | Analytical | Maximum a posteriori: the single most probable set of model parameters given the data and the priors | How every model in Phase 4 is fitted |
| MBG/NBD | Analytical | Modified BG/NBD: a model of repeat buying in which a customer can stop after any purchase, including the first | Primary purchase model |
| P(alive) | Analytical | The model's probability that a customer is still buying at the reference date | A model estimate |
| Pass mark | Analytical | The holdout test MBG/NBD had to pass: total predicted purchases within ±10% of actual, each repeat-purchase group of 100+ customers within 0.8 to 1.2, not all on one side | Fixed in Analysis Rules before any fit |
| Reference date | Analytical | The day after the last invoice date, 10 December 2011; recency is measured to it | — |
| RFM scores | Analytical | R (recency) and M (monetary value) scored 1 to 5 by quintile cut-offs, equal values sharing a score; F (frequency) by fixed bands 1, 2, 3–4, 5–9, 10+ | 5 is best |
| RFM window | Analytical | The 365 days ending on the last invoice date: 10 December 2010 to 9 December 2011 | Window for F, M, the grid and clustering |
| Sensitivity check | Analytical | A rerun with one definition or group changed, reported as keeping or changing the main result | Every check is listed in the Phase 3 validation plan |
| Silhouette score | Analytical | How much closer customers are to their own cluster than to the next one, from −1 to 1 | Chooses k among stable options |
| T | Analytical | The inactivity threshold: the 90th percentile of repeat customers' median gaps between purchases | 281 days (Phase 2) |
| Wilson interval | Analytical | A 95% interval for a rate that stays within 0–100% and suits small groups | Reported with every rate; not a significance test |
