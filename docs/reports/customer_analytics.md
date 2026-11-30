# RetailIQ — Customer Analytics Report

## 1. Executive Summary

This analysis examines customer purchasing behaviour using the historical Brazilian Olist e-commerce dataset.

The analysis focuses on delivered orders and uses `customer_unique_id` to identify individual customers across their orders.

The analysis covers purchasing frequency, customer value, value concentration, repeat purchasing, recency, cohort retention, repeat-purchase timing, geographic distribution and customer segmentation.

Key findings:

- 93,358 unique customers recorded 96,478 delivered orders.
- 97.00% of customers made only one delivered purchase.
- One-time customers contributed 94.40% of delivered-order value.
- The top 20% of customers contributed 53.53% of total delivered-order value.
- The median customer value was 107.78.
- The median repeat-purchase interval was 29.46 days.
- Customer activity and order value were geographically concentrated, particularly in São Paulo.
- Repeat customers represented 2.99% of the customer population.

These findings describe historical purchasing behaviour. They do not establish why customers did not return or whether a retention intervention would improve future purchasing.

## 2. Analytical Scope and Methodology

### Population

The analysis uses orders satisfying:

`order_status = 'delivered'`

Customer identity is established using `customer_unique_id` from the raw customer dataset.

The principal analytical source is:

`retailiq_dbt_marts.mart_order_performance`

### Data-quality consideration

Eight records were identified with `order_status = 'delivered'` but `is_delivered = FALSE` and a missing delivered-customer timestamp.

For consistency with the customer analysis population, delivered orders were defined using `order_status = 'delivered'`.

The analysis therefore uses 96,478 status-delivered orders rather than the 96,470 records identified by the delivery flag.

### Customer value definition

Customer value is the sum of `total_order_value` across a customer's delivered orders.

This is an analytical order-value measure. It should not be interpreted as profit or verified accounting revenue.

## 3. Customer Purchasing Frequency

The delivered-order population contained:

| Metric | Result |
|---|---:|
| Unique customers | 93,358 |
| Delivered orders | 96,478 |
| One-time customers | 90,557 |
| Repeat customers | 2,801 |
| Repeat customer percentage | 3.00% |
| Average orders per customer | 1.03 |
| Maximum orders by one customer | 15 |

Frequency distribution:

| Segment | Customers | Delivered orders | Customer share |
|---|---:|---:|---:|
| 1 order | 90,557 | 90,557 | 97.00% |
| 2 orders | 2,573 | 5,146 | 2.76% |
| 3–5 orders | 218 | 700 | 0.23% |
| 6+ orders | 10 | 75 | 0.01% |

Repeat purchasing was uncommon within the observed period.

This does not establish customer dissatisfaction or prove that customers permanently stopped purchasing.

## 4. Customer Order-Value Contribution

| Metric | Result |
|---|---:|
| Total delivered-order value | 15,419,773.75 |
| Average customer value | 165.17 |
| Median customer value | 107.78 |
| P90 customer value | 317.99 |
| Minimum customer value | 9.59 |
| Maximum customer value | 13,664.08 |
| Average order value per customer | 160.29 |

The mean customer value exceeds the median, indicating that higher-value customers influence the average.

The median provides a useful complementary measure of the typical customer's cumulative value.

## 5. Customer Value Concentration

| Customer group | Customers | Share of customers | Share of total value |
|---|---:|---:|---:|
| Top 1% | 934 | 1.00% | 10.35% |
| Top 5% | 4,668 | 5.00% | 26.80% |
| Top 10% | 9,336 | 10.00% | 38.25% |
| Top 20% | 18,672 | 20.00% | 53.53% |
| Top 50% | 46,679 | 50.00% | 80.76% |

The top 20% contributed 53.53% of delivered-order value.

This demonstrates a concentration of historical customer value. It may justify further investigation into the characteristics and purchasing behaviour of higher-value customers.

## 6. One-Time versus Repeat Customers

| Segment | Customers | Delivered orders | Average customer value | Share of total value |
|---|---:|---:|---:|---:|
| 1 order | 90,557 | 90,557 | 160.73 | 94.40% |
| 2 orders | 2,573 | 5,146 | 291.03 | 4.86% |
| 3–5 orders | 218 | 700 | 490.95 | 0.69% |
| 6+ orders | 10 | 75 | 834.81 | 0.05% |

Average cumulative customer value increases across the purchase-frequency groups.

This is an association, not proof that increasing purchase frequency causes customer value to increase.

The six-or-more-order segment contains only 10 customers, so its average should be interpreted cautiously.

## 7. Customer Purchase Recency

Recency was calculated relative to the latest delivered purchase timestamp in the dataset.

| Recency segment | Customers | Customer share |
|---|---:|---:|
| 0–30 days | 6,893 | 7.38% |
| 31–90 days | 11,627 | 12.45% |
| 91–180 days | 19,706 | 21.11% |
| 181–365 days | 34,452 | 36.90% |
| 366+ days | 20,680 | 22.15% |

Key observations:

- 19.83% had purchased within 90 days of the reference date.
- 59.05% had last purchased more than 180 days before the reference date.
- 22.15% had a recency exceeding 365 days.
- Maximum observed recency was 713 days.

These measurements are relative to the historical dataset, not the current date. They do not establish present-day customer inactivity or confirmed churn.

## 8. Customer Cohort Retention

Customers were grouped by the month of their first delivered purchase.

Monthly activity was measured by identifying whether a customer recorded another delivered purchase in each subsequent calendar month.

The analysis produced 23 monthly cohorts.

Key observations:

- Month 0 retention is 100% by definition.
- Subsequent monthly activity retention percentages were generally below 1%.
- The January 2017 cohort contained 717 customers, with Month 1 retention of 0.28% and Month 12 retention of 0.70%.
- The March 2017 cohort contained 2,503 customers, with Month 1 retention of 0.44% and Month 12 retention of 0.20%.
- Later cohorts have fewer observable months because the dataset ends in 2018.

This is monthly activity retention, not cumulative repeat-purchase retention.

The results describe monthly purchasing activity and do not independently establish customer churn or dissatisfaction.

## 9. Repeat-Purchase Timing

Consecutive delivered purchases were sequenced chronologically for each customer.

| Metric | Result |
|---|---:|
| Repeat-purchase intervals | 3,120 |
| Repeat customers | 2,801 |
| Average interval | 79.15 days |
| Median interval | 29.46 days |
| P90 interval | 240.28 days |
| Minimum interval | 0 days |
| Maximum interval | 608.98 days |

The mean is considerably higher than the median, suggesting a right-skewed interval distribution.

Some customers contributed multiple intervals because they made more than two delivered purchases.

The median interval should not be interpreted as a universal purchasing cycle.

## 10. Customer Geographic Analysis

Customer distribution and delivered-order value were analyzed by Brazilian state.

### Leading states by customer population

| State | Customers | Customer share |
|---|---:|---:|
| SP | 39,156 | 41.92% |
| RJ | 11,917 | 12.76% |
| MG | 11,001 | 11.78% |

The three leading states account for approximately 66.46% of customers.

### Leading states by delivered-order value

| State | Total order value | Value share |
|---|---:|---:|
| SP | 5,769,703.15 | 37.42% |
| RJ | 2,055,401.57 | 13.33% |
| MG | 1,818,891.67 | 11.80% |

The three leading states account for approximately 62.55% of delivered-order value.

São Paulo leads in customer population and total order value.

However, Paraíba recorded the highest average customer value at 273.49, with a much smaller customer population of 504.

Geographic concentration does not establish regional profitability or logistics performance.

## 11. Customer Segmentation Synthesis

Customers were segmented using three dimensions.

### Frequency

- One-time: one delivered order.
- Repeat: two to five delivered orders.
- Frequent: six or more delivered orders.

### Customer value

- Low value: below 100.
- Medium value: 100 to below 300.
- High value: 300 or more.

### Recency

- Recent: 0–90 days.
- Intermediate: 91–365 days.
- Long inactive period: more than 365 days.

The frequency summary was:

| Segment | Customers | Customer share | Total customer value | Average customer value | Value share |
|---|---:|---:|---:|---:|---:|
| One-time | 90,557 | 97.00% | 14,555,586.29 | 160.73 | 94.40% |
| Repeat | 2,791 | 2.99% | 855,839.40 | 306.64 | 5.55% |
| Frequent | 10 | 0.01% | 8,348.06 | 834.81 | 0.05% |

The segmentation identifies several groups for further investigation:

1. High-value one-time customers: customers with substantial historical value but only one delivered purchase.
2. Recent repeat customers: customers who have made multiple purchases and whose latest purchase is relatively close to the dataset reference date.
3. Long-inactive high-value customers: customers with substantial historical value and a long interval since their latest recorded purchase.
4. Frequent customers: a very small group with six or more delivered purchases.

The segmentation thresholds are analytical choices rather than validated commercial standards.

## 12. Business Recommendations for Further Investigation

The findings suggest several possible areas for further analysis:

### Customer engagement
Investigate the characteristics of one-time customers and whether their purchasing behaviour differs by product category, acquisition period or geography.

### High-value customer analysis
Examine the products, order characteristics and geographic distribution associated with high-value customers.

### Repeat-purchase behaviour
Investigate whether repeat-purchase intervals vary across product categories and customer groups.

### Geographic operations
Combine customer geography with delivery performance and freight analysis before making regional operational decisions.

### Retention measurement
If retention initiatives are eventually evaluated, use a controlled experimental design where feasible rather than treating descriptive associations as proof of intervention effectiveness.

These are analytical opportunities, not proven business outcomes.

## 13. Limitations

- The dataset is historical and ends in 2018.
- The analysis describes Brazilian e-commerce behaviour, not the current Kenyan market.
- Delivered-order value is not profit or verified accounting revenue.
- Historical recency is not a current-date churn measure.
- Monthly cohort activity is not cumulative retention.
- The segmentation thresholds are provisional.
- Small customer segments can produce unstable averages.
- Descriptive associations do not establish causation.
- The analysis does not measure the effectiveness of marketing or retention campaigns.

## 14. Conclusion

RetailIQ customer analytics identifies a customer population dominated by one-time purchasers, with delivered-order value concentrated among a smaller proportion of customers.

Repeat customers have higher average cumulative customer value, while customer purchasing activity and order value are geographically concentrated.

The analysis also demonstrates the importance of distinguishing between customer frequency, cumulative value, purchase recency and monthly cohort activity.

Together, these findings provide a foundation for more advanced customer analysis and operational investigation.

The results should be interpreted as historical descriptive evidence rather than predictions of future behaviour or direct evidence of customer dissatisfaction.
