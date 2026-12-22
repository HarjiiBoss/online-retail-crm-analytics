# Presentation Notes

> This document supports the preparation and delivery of presentations based on the completed analytical project.
>
> It is intended to help structure the narrative, anticipate stakeholder questions, and ensure that technical findings are communicated in a clear, business-focused manner.
>
> Slides should support the presentation—not replace it.

---

# Presentation Overview

| Field | Value |
|--------|-------|
| Project | Online Retail CRM Analytics: Segmentation, Retention & Customer Value |
| Audience | CRM / retention manager and commercial lead |
| Presenter | Taofeek Salami |
| Date | Prepared 2026-12-09 |
| Duration | 10 minutes, then questions |
| Presentation Type | Stakeholder briefing, presented from the Tableau dashboard |

---

# Presentation Objective

- The audience can say how much of the past year's revenue sits with customers who are probably no longer active, and which segments hold it.
- The audience sees why the purchase model can be used to rank customers: it was checked on six months it had not seen, against a pass mark set before the test.
- The audience leaves with an action for each segment, and with the next step: test each contact against a control group before scaling it.

---

# Audience

| Audience | Primary Interest |
|----------|------------------|
| CRM / retention manager | Which segments to protect, win back or leave alone, and how sure the evidence is |
| Commercial or finance lead | How much revenue is at stake, and which large accounts need personal attention |

---

# Core Message

> An estimated £242,648 of the past year's revenue sits with customers who are probably no longer active, spread across many customers rather than a few high-risk accounts, so retention work should be planned by segment: protect the Champions, win back At risk (high value) customers personally, and use low-cost contact for Hibernating customers.

---

# Story Structure

```
Situation
↓
Business Problem
↓
Evidence
↓
Key Insights
↓
Recommendations
↓
Expected Business Impact
```

---

# Presentation Outline

| Step | Purpose | Key Message |
|-------|---------|-------------|
| 1 | Title and question | Which customers to protect, win back or leave alone, and how much revenue sits with customers who are probably no longer active |
| 2 | Context | Two years of invoice lines from a UK-based online retailer; customers have no contract, so they stop ordering without notice |
| 3 | How much is at risk (KPI row) | An estimated £242,648, 3.04% of the past year's revenue; an upper bound if the model's probabilities are right |
| 4 | Why the model can be trusted | On six months it had not seen, it predicted 7,591 purchases against 7,720 actual |
| 5 | Where the risk sits (segment chart and grid) | Hibernating (£76,331) and At risk (high value) (£67,808) hold the most; only 37 of 4,247 customers are individually high risk |
| 6 | Where the value sits | The 993 Champions hold 67.56% of the past year's revenue |
| 7 | Recommendation | Protect, win back, low-cost contact and second-purchase onboarding, each by segment |
| 8 | Limits | Estimates, not a measured effect of contact; test against a control group first |

---

# Key Talking Points

## Business Context

- The data is the UCI Online Retail II dataset: 1,067,371 invoice lines from a UK-based online retailer, December 2009 to December 2011.
- Many of the retailer's customers are wholesalers, according to the dataset's documentation.

---

## Business Problem

- Customers stop ordering without warning, so the CRM team cannot see who has left or how much revenue went with them.

---

## Methodology

- RFM segments group customers by how recently, how often and how much they bought in the past year.
- A purchase model (MBG/NBD) gives each customer a probability of still being active, P(alive). It was checked on a six-month holdout against a pass mark written before the test.
- Revenue at risk weights each customer's past-year revenue by the chance they are no longer active, 1 − P(alive). It assumes none of that revenue comes back without action, so it is an upper bound if the model's probabilities are right.

---

## Key Findings

- Revenue at risk is an estimated £242,648, 3.04% of the past year's revenue; counting purchases as invoices instead of days puts it at £330,813.
- Only 37 of the 4,247 past-year customers are more likely gone than still buying. Most revenue at risk comes from many customers with a small risk each.
- A simple rule ("no purchase for more than 281 days") calls 31.85% of customers inactive; the model rates 3.72% as more likely gone.

---

## Recommendations

- Protect the Champions and the largest accounts: rewards and early access, no discounts.
- Personal win-back contact for the 224 At risk (high value) customers.
- Low-cost automated reactivation for the 1,476 Hibernating customers; second-purchase onboarding for newer customers, whatever their segment.

---

## Business Impact

- The analysis sizes what is at stake and points retention spend at the segments that hold most of the revenue and most of the revenue at risk. It cannot say how much a contact recovers, because the data has no contact or campaign records.

---

# Demonstrations

| Item | Purpose |
|------|---------|
| [Tableau dashboard](https://public.tableau.com/app/profile/taofeek.salami/viz/RevenueatRiskOnlineRetailCRM/DB01-RevenueatRisk), KPI row and segment chart | Show the size of revenue at risk and where it sits |
| Tableau dashboard, value-risk grid and hover | Show that most revenue at risk is in the lower-risk cells, and the figures behind each cell |
| `outputs/chart_03_holdout_check.png` | Show every customer group inside the pass band on the holdout |

---

# Questions to Anticipate

| Question | Response |
|----------|----------|
| Why not use a simple "no purchase for X days" rule? | The 281-day rule calls 1,654 customers inactive whom the model still rates 0.5 or more; many are slow buyers for whom a long silence is normal. The rule and the model agree for 71.48% of customers |
| Why is revenue at risk an upper bound? | It assumes a customer who has gone takes all of their recent revenue with them, and that none of it comes back without action. It is an upper bound only if the model's probabilities are right: counting purchases as invoices changes them and gives £330,813 |
| Why does the figure change with how purchases are counted? | Counting invoices instead of days gives the model more purchases per customer; revenue at risk rises 36%, to £330,813. Treat either figure as an estimate that depends on how purchases are counted |
| If only 37 customers are high risk, why act at all? | 86.33% of revenue at risk sits with customers the cut-off calls lower risk: a small risk on a large account adds up |
| Will contacting these customers bring them back? | The data cannot say. It has no contact or campaign records, so each contact should be tested against a control group before it is scaled |
| Why no discounts for Champions? | Their mean P(alive) is above 0.97: they are still buying, so the recommendation is rewards and early access to keep them, not price cuts |

---

# Risks During Presentation

- Reading revenue at risk as money that will be lost: it is an estimate, and an upper bound only if the model's probabilities are right.
- Reading the segment actions as proven: no result shows that contacting a customer changes what they do.
- Data limits: 13.49% of product revenue has no Customer ID, and the data covers one retailer over two years.

---

# Presentation Checklist

Before presenting, confirm:

- [x] Business objective is clear.
- [x] Story follows a logical sequence.
- [x] Every claim is supported by evidence.
- [x] Visualizations are accurate.
- [x] Recommendations are actionable.
- [x] Technical language matches the audience.
- Timing has been rehearsed: not applicable. The briefing was written for a portfolio project and has not been presented; rehearse it before any real presentation.
- [x] Questions have been anticipated.

---

# Follow-up Actions

- Share the Tableau Public link and the repository.
- Agree a control-group design for the first win-back and onboarding contacts.
- Record any question that could not be answered, and add it to Questions to Anticipate.

---

# Presentation Notes

- Present from the dashboard. Start at the KPI row, then the segment chart, then the grid; keep the holdout chart ready for step 4.
