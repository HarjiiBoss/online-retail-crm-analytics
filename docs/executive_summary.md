# Executive Summary

Decision-focused summary of the project for the CRM / retention manager and the commercial lead. Every figure comes from the project's saved outputs; model results are estimates.

---

# Project Overview

| Field | Value |
|--------|-------|
| Project | Online Retail CRM Analytics: Segmentation, Retention & Customer Value |
| Repository | online-retail-crm-analytics |
| Industry | E-commerce |
| Domain | CRM Analytics |
| Project Type | Portfolio Project |
| Analyst | Taofeek Salami |
| Date | 2026-12-05 |
| Data | UCI Online Retail II: 1,067,371 invoice lines from a UK-based online retailer, 1 December 2009 to 9 December 2011 |

---

# Business Problem

Many of the retailer's customers are wholesalers, according to the dataset's documentation. Customers have no contract to cancel, so they may stop ordering without notice. The CRM team needs to know which customers are probably no longer active, which valuable customers are at risk, and how much revenue depends on customers who may already be lost, so that retention money goes where it protects the most revenue.

---

# Business Objective

- Decide, for each customer segment, whether to protect, win back, use low-cost contact or leave alone.
- Size the past year's revenue that sits with customers who are probably no longer active (revenue at risk).
- Check whether behaviour-based clusters find customers the RFM segments miss.

---

# Key Findings

| Finding | Business Implication |
|----------|----------------------|
| Revenue is concentrated: the top 1% of customers hold 31.22% of net revenue over two years, and the 993 Champions hold 67.56% of the past year's revenue (54.72% without the 59 largest accounts) | Revenue is concentrated among Champions and the largest accounts, so they warrant early attention |
| An estimated £242,648 of the past year's revenue, 3.04% of revenue from customers who bought in that year, sits with customers who are probably no longer active. Counting purchases as invoices instead of days puts it 36% higher, at £330,813 | Treat revenue at risk as an estimate: it changes with how purchases are counted |
| Only 37 of the 4,247 customers who bought in the past year are more likely gone than still buying. Most revenue at risk comes from many customers with a small risk each: Hibernating (£76,331, 31.46%) and At risk (high value) (£67,808, 27.95%) hold the most | Act by segment, not on a short list of high-risk accounts |
| The purchase model was checked on six months it had not seen: it predicted 7,591 purchases against 7,720 actual (ratio 0.983), and every customer group was within the limits set before the test | Its estimates of who is still active can be used to rank customers |
| A simple rule ("no purchase for more than 281 days") calls 31.85% of customers inactive; the model rates only 217 customers (3.72%) as more likely gone than active, and the two agree for 71.48% of customers | The rule flags far more customers than the model does, and the data cannot show who has really left; rank risk with the model, which passed its holdout check |
| One-time buyers are far more often inactive than repeat buyers (60.95% against 20.23%), and a median 20.27% of a month's new customers buy again the next month. Clustering finds 1,409 newer customers (median 127 days since their first purchase) spread across six RFM segments | The second purchase is the step to support, whatever segment a new customer falls in |
| Customer revenue was highest in November in both years | Contact plans and results should be read against the autumn peak |

---

# Recommendations

| Recommendation | Expected Benefit |
|----------------|------------------|
| Protect the Champions and the largest accounts: rewards and early access, no discounts; the commercial lead owns the largest accounts | Focuses protection on the 993 Champions, who hold 67.56% of the past year's revenue and £51,237 of revenue at risk despite a low risk each |
| Give the 224 At risk (high value) customers a personal win-back contact | Targets the segment with the highest share of its own revenue at risk (13.95%) |
| Use low-cost automated reactivation for the 1,476 Hibernating customers, and only a low-cost test for the 1,589 Lapsed customers | Covers the largest pool of revenue at risk (£76,331) without spending on customers who bought nothing in the past year |
| Run second-purchase onboarding for customers in their first months, whatever their RFM segment | Addresses the drop after the first purchase among newer customers |
| Rank customers for retention work by the model's probability of still being active, refreshed with each month's data | Replaces a rule that marks many customers as inactive whom the model rates as probably still active |
| Record a Customer ID on more sales | 13.49% of product revenue cannot be linked to a customer, so it cannot be segmented or retained |

---

# Expected Business Impact

The analysis sizes what is at stake; it cannot say how much a contact would recover, because the data has no contact or campaign records. Revenue at risk is estimated at £242,648 of the past year's revenue; counting purchases as invoices instead of days gives an estimate of £330,813, 36% higher. If the model's probabilities are right, either figure is an upper bound on the recent revenue the recommendations aim to protect, because it assumes none of it would come back without action. Focusing retention spend on Champions, At risk (high value) and Hibernating directs it to the customers who hold most of the revenue and most of the revenue at risk, and moves low-value, long-silent customers to low-cost contact.

---

# Risks & Limitations

- Model results are estimates: the probability of being active, customer value and revenue at risk come from fitted models with no error range, and revenue at risk is 36% higher when purchases are counted as invoices instead of days, and 28% higher for the same customers when customers who may have bought before the data started are left out of the model.
- Revenue at risk is revenue, not margin, and assumes a customer who has gone takes all of their recent revenue with them.
- No result shows that contacting a customer changes what they do.
- 13.49% of product revenue has no Customer ID and is outside every customer figure.
- The data covers one retailer from December 2009 to December 2011.

---

# Next Steps

- Test the win-back and onboarding contacts against a randomly held-out control group, to measure what they recover before scaling them.
- Refresh the purchase model and the segments with each month's data, checking the model against the following months each time.
- Add margin to the data, so revenue at risk can be stated as profit at risk.

---

# Supporting Deliverables

| Deliverable | Location |
|-------------|----------|
| README | README.md |
| Technical Documentation | docs/ |
| SQL Scripts | sql/ |
| Python Notebooks | notebooks/ |
| Dashboard | tableau/ |
| Outputs | outputs/ |

---

# Executive Takeaway

Customers stop ordering without warning, so the CRM team cannot see who has left. A purchase model, checked on six months of purchases it had not seen, estimates that £242,648 of the past year's revenue (3.04%) sits with customers who are probably no longer active. Counting purchases as invoices instead of days gives an estimate of £330,813, 36% higher.

That money is spread across many customers rather than held by a few high-risk accounts, while two-thirds of the year's revenue comes from the 993 Champions. Protect the Champions and the largest accounts first, give At risk (high value) customers a personal win-back contact, use low-cost contact for Hibernating customers, and help new customers to a second purchase. Test each contact against a control group before scaling it, because the data cannot show what a contact recovers.
