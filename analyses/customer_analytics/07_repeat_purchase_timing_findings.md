# Repeat-Purchase Timing Analysis

## Objective
Measure the elapsed time between consecutive delivered purchases among repeat customers.

## Methodology
- Population: delivered orders (`order_status = 'delivered'`).
- Customer identifier: `customer_unique_id`.
- Purchase timestamp: `order_purchase_timestamp`.
- Orders were sequenced chronologically within each customer.
- The interval was calculated between consecutive purchases.
- Customers with only one delivered order were excluded because they have no repeat-purchase interval.
- Interval measurements are expressed in days.

## Results
- Repeat-purchase intervals: 3,120.
- Repeat customers: 2,801.
- Average interval: 79.15 days.
- Median interval: 29.46 days.
- 90th percentile interval: 240.28 days.
- Minimum interval: 0 days.
- Maximum interval: 608.98 days.

## Observations
- The mean interval exceeds the median considerably, suggesting a right-skewed distribution.
- The median interval indicates that half of the observed intervals were no longer than approximately 29.46 days.
- The 90th percentile interval was approximately 240.28 days.
- Some consecutive purchases occurred within the same day.
- The maximum observed interval was approximately 608.98 days.
- Multiple intervals per customer are possible where a customer made three or more delivered purchases.

## Business Interpretation
Repeat-purchase intervals vary substantially across customers and purchasing occasions.

The difference between the mean and median indicates that longer intervals influence the average substantially. The median provides a more representative measure of the typical interval in this skewed distribution.

These findings may help inform further investigation into purchasing cycles, customer engagement and repeat-purchase behaviour.

## Limitations
- The dataset is historical and finite.
- The analysis measures intervals between recorded delivered purchases, not current customer behaviour.
- A zero-day interval does not necessarily imply a separate shopping occasion; it may reflect purchases occurring within the same day.
- The mean and median describe observed intervals, not a universal customer purchasing cycle.
- Purchase timing alone does not establish churn, dissatisfaction or campaign effectiveness.
- The analysis is descriptive and does not establish causation.

## Conclusion
Repeat-purchase timing varies considerably. The median interval was 29.46 days, while the mean was 79.15 days, indicating that longer intervals influence the overall distribution. Further analysis could examine interval patterns by customer value, product category and geographic location.
