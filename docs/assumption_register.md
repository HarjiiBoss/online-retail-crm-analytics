# Assumption Register

This register tracks every significant assumption in the project, from when it is made until it is validated, revised or retired. The Phase 0 snapshot is in [PROJECT_INFO.md](../PROJECT_INFO.md) → Initial Assumptions; this register is the version kept up to date. A status changes only after the check has actually been carried out.

<!-- Keep assumptions separate from observations. Each status entry gives the date and the evidence, for example the query or notebook cell that checked it. -->

| ID | Assumption | Category | Reason | Phase | Potential Impact | Validation Status | Owner |
|----|------------|----------|--------|-------|------------------|-------------------|-------|
| A-001 | Rules fixed in Phase 0 were not shaped by prior knowledge of this dataset's results | Analytical | The author analysed a copy of the 2010–2011 transactions in a withdrawn project, Online Retail II is widely used in published RFM and CLV analyses, and the AI assistant's training data may include them | 0 | Rules shaped by known results make the findings look stronger than they are | Not testable: a pre-specified decision; the exposure is disclosed in the blinding statement | Taofeek Salami |
| A-002 | Prices and revenue are in pounds sterling | Data | Stated in the UCI documentation; the file has no currency column | 0 | Currency labels on every revenue figure would be wrong | Not testable: documentation-based, the data cannot confirm the currency | Taofeek Salami |
| A-003 | One Customer ID identifies one buying account across the whole period | Data | Every customer-level analysis links purchases by Customer ID | 0 | Merged or reused IDs would distort frequency, recency and value | Untested: Phase 1 checks customers recorded in more than one country and unusual purchase patterns; reuse of an ID cannot be confirmed | Taofeek Salami |
| A-004 | A customer-day is one buying occasion | Analytical | Purchases are defined as customer-days (Analysis Rules → Purchase) | 0 | Separate orders on one day would be merged, lowering frequency | Partially Validated (2026-12-05): with purchases counted as invoices the purchase model still passes the holdout pass mark (ratio 0.951) and every decision holds, but revenue at risk is 36.3% higher (`outputs/sensitivity_summary.csv`) | Taofeek Salami |
| A-005 | A customer's first purchase in the data is their first purchase with the business | Data | Cohorts and the purchase model's customer age start from the first purchase in the data | 0 | Customers who bought before December 2009 look newer than they are, which affects early cohorts and lowers their customer age | Not testable: the data starts in December 2009. Refitting MBG/NBD without the warm-up customers raises revenue at risk for the other customers by 28.3% (2026-12-05, `outputs/sensitivity_summary.csv`); recorded as a limitation | Taofeek Salami |
| A-006 | A customer silent for longer than T has probably stopped buying | Analytical | Customers do not cancel, so inactivity is inferred from silence | 0 | The inactive rate would overstate or understate customers who have left | Rejected (2026-12-05): compared with P(alive) from MBG/NBD, which passed its holdout check, 1,654 of the 1,860 customers the rule calls inactive have P(alive) of 0.5 or more (mean 0.795); the rule and the model agree for 71.48% of customers (`outputs/inactive_vs_palive.csv`). Neither is observed drop-out; P(alive) is used as the risk measure | Taofeek Salami |
| A-007 | Each customer buys at a steady rate while active | Analytical | MBG/NBD assumes a constant purchase rate per customer; the holdout runs from June to December | 0 | A seasonal pattern would make predictions too high or too low for part of the year, and P(alive) less reliable | Partially Validated (2026-12-05): Phase 2 shows an autumn peak at business level; MBG/NBD's predictions pass the holdout pass mark over June to December 2011, which includes the peak (ratio 0.983, every group within 0.92 to 1.09; `outputs/holdout_pass_mark.csv`). Each customer's rate being steady is not itself tested | Taofeek Salami |
| A-008 | Order value is unrelated to purchase frequency | Analytical | Gamma-Gamma assumes it | 0 | Expected order values would be biased for light or heavy buyers | Validated (2026-12-05): Pearson's r between repeat purchases and average repeat order value is 0.132 on the calibration period (Spearman's r 0.246), below 0.3; 0.025 without the largest customers (`outputs/gamma_gamma_check.csv`, `outputs/sensitivity_summary.csv`) | Taofeek Salami |
| A-010 | A cancellation from the same customer for the same product, quantity and price, dated after a purchase, reverses that purchase | Analytical | Reversed purchases are paired and left out (Analysis Rules → Reversed purchases); the data has no field linking a cancellation to its order | 1 | Pairing the wrong purchase would remove a real purchase or keep a reversed one; a different quantity cannot be paired, so partial cancellations still count against net revenue only | Partially Validated (4 December 2026): when pairing ignored price, 6,010 of 6,228 pairs had the same price on both lines and 218 did not (net £55,582.66). After revision 1.3 requires the same price, 6,023 pairs are formed and net to £0.00 (`outputs/reversed_pair_prices.csv`). Whether each pair is the order the customer cancelled cannot be confirmed | Taofeek Salami |
| A-009 | All recent revenue of a customer who is gone is lost | Analytical | Revenue at risk is defined as an upper bound | 0 | Revenue at risk overstates the revenue that would actually be lost | Not testable: the data has no record of recovered customers; stated with every revenue at risk figure | Taofeek Salami |

<!-- Category: Business, Data, Analytical or Technical. -->

---

# High-Risk Assumptions

<!-- Assumptions that would change the conclusion or recommendation if wrong. -->

| ID | Reason for High Risk | Mitigation Plan |
|----|----------------------|-----------------|
| A-007 | Phase 2 shows customer revenue and cohort retention highest from September to November in both years. If customers' buying rates rise and fall with the season, MBG/NBD predictions and P(alive), and so revenue at risk, could be too high or too low | The holdout (10 June to 9 December 2011) includes the autumn peak, so the Phase 4 pass mark tests predictions through it; if the model fails, the Model fallback replaces P(alive) with the inactive customer rule |

---

# Validation Status Definitions

| Status | Meaning |
|---------|---------|
| Untested | The assumption has not yet been evaluated. |
| Partially Validated | Some supporting evidence exists, but uncertainty remains. |
| Validated | Evidence supports the assumption within the scope of the project. |
| Rejected | Evidence indicates the assumption was incorrect. |
| No Longer Applicable | The assumption is no longer relevant due to changes in scope or analysis. |
| Not testable | A pre-specified decision or framing that data cannot confirm or reject. Recorded for transparency. |

---

# Review Checklist

Before completing the project, confirm:

- [ ] Every major assumption has been documented.
- [ ] Assumptions are clearly distinguished from observations.
- [ ] Validation status has been updated where applicable.
- [ ] High-risk assumptions have been identified.
- [ ] Business recommendations acknowledge any unresolved assumptions.
