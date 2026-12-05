# Project Glossary

Terms used in this project's documentation, code and findings. Definitions are written for this project.

# Glossary

| Term | Category | Definition | Notes |
|------|----------|------------|------|
| Cancellation | Business | An invoice whose number starts with "C", reversing goods sold | Documented by UCI |
| Inactive customer | Business | A customer whose silence since their last purchase is longer than T | Called "inactive", never "churned" |
| Net customer revenue | Business | Valid product-line revenue minus counted cancellations, in a stated window | GBP; revenue, not margin |
| Order value | Business | Gross valid product-line revenue in one purchase | Gamma-Gamma input only |
| Purchase | Business | A customer-day with at least one valid product line | One buying occasion |
| Revenue at risk | Business | Sum of (1 − P(alive)) × net customer revenue over the RFM window | Primary metric; an upper bound |
| Counted cancellation | Dataset | A cancellation line on a product code that is not a copy or reversed | Subtracted in net customer revenue |
| Duplicate copy | Dataset | An extra copy of a line repeated exactly within one sheet | Left out of every count and total |
| Non-product code | Dataset | A stock code that is not goods: postage, adjustments, fees, samples, test products, gift vouchers | Listed in the cleaning log |
| Overlap copy | Dataset | A 2009-2010 sheet line dated 1 to 9 December 2010, also held in the 2010-2011 sheet | Left out of every count and total |
| Reversed pair | Dataset | A purchase line and the cancellation of the same customer, product, quantity and price that reverses it | Both lines left out |
| Valid product line | Dataset | A sale of a product with quantity and price above 0, not a copy and not reversed | — |
| Warm-up customers | Dataset | Customers whose first purchase falls in December 2009 to February 2010 | May have bought before the data starts |
| Clean layer | Technical | `clean_lines`: every raw line, typed and flagged | Built by `sql/01_data_preparation.sql` |
| Raw layer | Technical | `raw_lines`: the file as read, every value as text with its arrival type | Never edited |
| MBG/NBD | Analytical | Modified BG/NBD: a model of repeat buying in which a customer can stop after any purchase, including the first | Primary purchase model |
| P(alive) | Analytical | The model's probability that a customer is still buying at the reference date | A model estimate |
| T | Analytical | The inactivity threshold: the 90th percentile of repeat customers' median gaps between purchases | Set in Phase 2 |
