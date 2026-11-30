# Customer Purchase Recency

## Objective
Assess how recently customers made their last recorded delivered purchase relative to the end of the observed dataset period.

## Methodology
- Population: customers associated with delivered orders (`order_status = 'delivered'`).
- Customer identifier: `customer_unique_id`.
- Each customer's last purchase was determined using the maximum purchase timestamp across their delivered orders.
- Reference date: the latest purchase timestamp among delivered orders in the dataset.
- Recency: calendar-day difference between the reference date and each customer's last purchase date.
- Recency segments: 0-30, 31-90, 91-180, 181-365, and 366+ days.

## Results

| Recency segment | Customers | Percentage |
|---|---:|---:|
| 0-30 days | 6,893 | 7.38% |
| 31-90 days | 11,627 | 12.45% |
| 91-180 days | 19,706 | 21.11% |
| 181-365 days | 34,452 | 36.90% |
| 366+ days | 20,680 | 22.15% |
| Total | 93,358 | 99.99%* |

*The difference from 100% is due to rounding.*

- Minimum recency: 0 days.
- Maximum recency: 713 days.

## Business Interpretation
Only 7.38% of customers had their last delivered purchase within 30 days of the dataset reference date. Approximately 19.83% had a last purchase within 90 days, while 59.05% had a last purchase more than 180 days before the reference date.

The distribution indicates that many customers had not made a recent delivered purchase relative to the dataset's observation end. This distribution may inform further customer retention analysis and customer engagement hypotheses.

## Limitations
- Recency is measured relative to the historical dataset reference date, not the present date.
- The dataset observation period is finite and ends in 2018.
- Customers with only one recorded order may naturally exhibit high recency.
- High recency does not establish churn, dissatisfaction, or the likelihood of responding to a retention campaign.
- This analysis is descriptive and does not establish causal relationships.

## Conclusion
Customer purchase recency provides an additional dimension for understanding customer purchasing behaviour. The distribution highlights the proportion of customers whose last observed delivered purchase was relatively recent versus those whose last observed purchase was considerably earlier. Further analysis is required before defining actionable retention strategies.
