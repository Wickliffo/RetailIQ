# Customer Cohort Retention Analysis

## Objective
Measure monthly repeat-purchase activity among customers grouped by the month of their first recorded delivered purchase.

## Methodology
- Population: delivered orders (`order_status = 'delivered'`).
- Customer identifier: `customer_unique_id`.
- Cohort assignment: month of each customer's first delivered purchase.
- Activity: distinct months in which a customer made at least one delivered purchase.
- Cohort index: number of calendar months elapsed since the cohort acquisition month.
- Retention: active customers in a cohort and activity month divided by the original cohort size.
- Month 0 represents the acquisition month.
- The retention matrix displays Months 0-12 where available.

## Observations
- All cohorts begin at 100% in Month 0, as expected.
- Subsequent monthly retention percentages are generally below 1%.
- January 2017 cohort:
  - Cohort size: 717 customers.
  - Month 1 retention: 0.28%.
  - Month 2 retention: 0.28%.
  - Month 12 retention: 0.70%.
- March 2017 cohort:
  - Cohort size: 2,503 customers.
  - Month 1 retention: 0.44%.
  - Month 12 retention: 0.20%.
- Later cohorts have fewer observed months because the dataset ends in 2018.
- The retention matrix contains 23 cohort months.

## Business Interpretation
Monthly repeat-purchase activity is low relative to the original customer cohort sizes. The results indicate that relatively few customers recorded another delivered purchase in any given subsequent month during the observed period.

This pattern may warrant further investigation into customer engagement, purchasing cycles, product characteristics and customer retention strategies.

## Limitations
- This is monthly activity retention, not cumulative repeat-purchase retention.
- Customers who purchase in a month are counted for that month only; they are not automatically counted in subsequent months.
- A customer may purchase again outside a particular monthly interval and still be absent from that month's active count.
- The dataset is historical and finite, ending in 2018.
- Monthly repeat-purchase behaviour alone does not establish customer dissatisfaction, churn or campaign effectiveness.
- Cohorts with very small sizes can produce unstable retention percentages.
- The analysis is descriptive and does not establish causation.

## Conclusion
Cohort retention analysis provides a time-based view of repeat purchasing. The observed monthly retention rates are low across the cohorts. Further analysis of purchase timing, customer value, product categories and customer characteristics may help contextualize these patterns before any retention strategy is proposed.
