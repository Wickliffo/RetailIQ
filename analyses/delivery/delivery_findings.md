# Batch 11: Delivery and Operational Analytics — Findings

## 1. Analysis scope

This analysis examines delivery performance using the
`retailiq_dbt_marts.mart_delivery_performance` model.

The confirmed delivered population is defined by:

- `is_delivered = TRUE`
- 96,470 confirmed delivered orders.

Eight orders with `order_status = 'delivered'` but
`is_delivered = FALSE` are excluded because they lack confirmed
delivery timestamps.

The analysis covers delivery duration, estimated delivery accuracy,
monthly performance, customer destination, freight value and
seller-related operational patterns.

## 2. Overall delivery performance

| Metric | Result |
|---|---:|
| Confirmed delivered orders | 96,470 |
| On-time or early orders | 88,644 |
| Late orders | 7,826 |
| On-time or early rate | 91.89% |
| Late-delivery rate | 8.11% |
| Average delivery duration | 12.56 days |
| Average estimation error | -11.18 days |

### Interpretation

Most confirmed delivered orders arrived before or on their estimated
delivery timestamps. However, 8.11% were classified as late.

The average estimation error of -11.18 days indicates that actual
delivery occurred approximately 11.18 days before the estimated
timestamp on average.

## 3. Delivery duration distribution

| Metric | Result |
|---|---:|
| Minimum | 0.53 days |
| Average | 12.56 days |
| Median | 10.22 days |
| 75th percentile | 15.72 days |
| 90th percentile | 23.10 days |
| 95th percentile | 29.27 days |
| Maximum | 209.63 days |

### Interpretation

The mean exceeds the median, indicating a right-skewed distribution.
Half of confirmed deliveries took approximately 10.22 days or less,
while 90% took approximately 23.10 days or less.

The maximum of 209.63 days is an extreme observation. It should be
investigated separately rather than automatically treated as an error.

## 4. Estimated versus actual delivery

| Metric | Result |
|---|---:|
| Average estimation error | -11.18 days |
| Median estimation error | -11.95 days |
| 10th percentile | -21.29 days |
| 90th percentile | -1.14 days |
| Delivered early | 88,644 |
| Exact timestamp matches | 0 |
| Delivered late | 7,826 |

### Interpretation

The negative average and median estimation errors indicate that
delivery estimates were generally conservative relative to actual
delivery timestamps.

There were no exact timestamp matches. This does not establish that
no orders arrived on the same calendar date as estimated delivery,
because timestamp equality is more restrictive than date equality.

The findings suggest an opportunity to review delivery-estimation
accuracy and customer-facing delivery promises.

## 5. Monthly delivery performance

The monthly analysis groups orders by purchase month.

Notable results:

| Purchase month | Delivered orders | Late orders | Late rate |
|---|---:|---:|---:|
| November 2017 | 7,288 | 1,043 | 14.31% |
| February 2018 | 6,555 | 1,048 | 15.99% |
| March 2018 | 7,003 | 1,496 | 21.36% |
| April 2018 | 6,798 | 361 | 5.31% |
| August 2018 | 6,351 | 660 | 10.39% |

March 2018 recorded the highest late-delivery rate among the
substantial-volume months, at 21.36%.

April 2018 subsequently recorded a lower rate of 5.31%, despite
substantial order volume.

### Interpretation

The monthly results show considerable variation in delivery
performance. November 2017 and February–March 2018 warrant further
operational investigation.

These patterns do not identify the causes of deterioration.
The analysis is grouped by purchase month, not actual shipment month,
and later purchase cohorts may have incomplete observation periods.

## 6. Customer destination geography

Selected results:

| State | Delivered orders | Late orders | Late rate |
|---|---:|---:|---:|
| AL | 397 | 95 | 23.93% |
| MA | 717 | 141 | 19.67% |
| PI | 476 | 76 | 15.97% |
| CE | 1,279 | 196 | 15.32% |
| BA | 3,256 | 457 | 14.04% |
| RJ | 12,350 | 1,664 | 13.47% |
| SP | 40,494 | 2,387 | 5.89% |
| MG | 11,354 | 637 | 5.61% |
| PR | 4,923 | 246 | 5.00% |

### Interpretation

Delivery outcomes vary considerably by customer destination state.

AL had the highest late-delivery rate in this result set, based on
397 orders. RJ is operationally important because it had 1,664 late
orders across 12,350 deliveries.

SP had the largest delivery volume and a late rate of 5.89%.

Smaller state samples should be interpreted cautiously. Destination
state is not a direct measure of distance, carrier quality or
logistics complexity.

## 7. Freight value and delivery outcomes

| Metric | Late | On time or early |
|---|---:|---:|
| Delivered orders | 7,826 | 88,644 |
| Average freight value | 24.62 | 22.62 |
| Median freight value | 18.06 | 17.07 |
| Average delivery duration | 31.52 days | 10.88 days |
| Average estimation error | 9.55 days | -13.01 days |

### Interpretation

Late deliveries had slightly higher average and median freight
values than on-time or early deliveries.

The average delivery duration differed substantially between the
groups.

The freight differences are associations, not evidence that
higher freight charges cause delivery delays. Freight value should
not be treated as a direct measure of distance or logistics quality.

## 8. Seller count and delivery outcomes

| Metric | Multiple sellers | Single seller |
|---|---:|---:|
| Delivered orders | 1,275 | 95,195 |
| Late orders | 18 | 7,808 |
| Late-delivery rate | 1.41% | 8.20% |
| Average delivery duration | 9.14 days | 12.60 days |
| Average freight value | 46.67 | 22.47 |

### Interpretation

Orders involving multiple sellers had a lower observed late-delivery
rate than single-seller orders.

However, the multiple-seller group was substantially smaller.
Differences in order composition, shipment arrangements, customer
destinations and other factors may contribute to the result.

The comparison does not establish that multiple sellers improve
delivery performance.

## 9. Seller-origin geography

Selected results:

| Seller state | Delivered order-state observations | Late observations | Late rate |
|---|---:|---:|---:|
| AM | 3 | 2 | 66.67% |
| MA | 389 | 90 | 23.14% |
| SP | 68,635 | 6,002 | 8.74% |
| RJ | 4,227 | 355 | 8.40% |
| PR | 7,512 | 485 | 6.46% |
| MG | 7,733 | 432 | 5.59% |
| RS | 1,962 | 84 | 4.28% |

### Interpretation

SP accounts for the largest number of seller-origin order
observations. MA has a higher observed late-delivery rate than
SP, while AM's percentage is based on only three observations.

An order involving sellers from multiple states can appear in
multiple state groups. The counts are therefore not mutually
exclusive national order counts.

This analysis attributes the delivery outcome to every seller
state involved in an order. It cannot identify which seller or
shipment caused a delay.

## 10. Operational recommendations

1. Investigate the November 2017 and February–March 2018
   deterioration periods.
2. Review delivery estimates for systematic overestimation.
3. Investigate destination states with elevated late-delivery rates,
   accounting for sample size.
4. Examine seller-origin and customer-destination combinations
   jointly.
5. Evaluate carrier performance and shipment-level data before
   assigning responsibility to sellers.
6. Investigate extreme delivery-duration observations separately.
7. Avoid treating freight value or seller count as causal
   explanations for delivery performance.

## 11. Limitations

- The dataset represents a historical Olist e-commerce observation
  period, not current Kenyan logistics performance.
- The analysis is observational and does not establish causation.
- Eight inconsistent delivered-status records are excluded from
  confirmed delivery calculations.
- Monthly results use purchase month, which may differ from the
  month in which delivery occurred.
- State-level percentages can be unstable for small samples.
- Seller-origin groups overlap when orders involve sellers in
  multiple states.
- Freight value is not a direct measure of distance or service
  quality.
- The analysis does not independently establish carrier-level
  responsibility.

## 12. Conclusion

The delivery analysis identifies an overall late-delivery rate of
8.11%, substantial variation in delivery duration, conservative
delivery estimates and meaningful differences across monthly,
geographic and seller-related groups.

The strongest operational opportunities are to investigate periods
of deteriorating performance, improve delivery-estimation accuracy
and examine origin-destination and carrier relationships.

These findings provide a descriptive operational baseline. Further
shipment-level and causal analysis would be required before
recommending specific logistics interventions.

## 13. Delivery stage decomposition

This investigation separates confirmed delivery duration into
three chronological stages:

- Pre-handoff: purchase timestamp to carrier handoff timestamp.
- Post-handoff: carrier handoff timestamp to customer delivery.
- Total delivery: purchase timestamp to customer delivery timestamp.

Only records with complete and chronologically valid timestamps
are included in stage-duration calculations.

### Timestamp validation

| Metric | Result |
|---|---:|
| Confirmed delivered orders | 96,470 |
| Valid complete timestamp sequences | 96,281 |
| Invalid timestamp sequences | 189 |
| Valid sequence coverage | 99.80% |

The 189 excluded records were classified as follows:

| Exclusion reason | Total | Late | On-time/early |
|---|---:|---:|---:|
| Carrier timestamp before purchase | 165 | 3 | 162 |
| Customer delivery before carrier handoff | 23 | 0 | 23 |
| Missing carrier timestamp | 1 | 1 | 0 |
| **Total** | **189** | **4** | **185** |

Original timestamps were retained without automatic correction.
Invalid sequences were excluded from stage-duration calculations.

### Overall stage-duration distribution

All durations are measured in days.

| Stage | Orders | Mean | Median | P75 | P90 | P95 | Maximum |
|---|---:|---:|---:|---:|---:|---:|---:|
| Pre-handoff | 96,281 | 3.23 | 2.20 | 4.07 | 6.40 | 8.87 | 125.78 |
| Post-handoff | 96,281 | 9.33 | 7.10 | 12.03 | 18.91 | 24.22 | 205.19 |
| Total delivery | 96,281 | 12.57 | 10.23 | 15.73 | 23.11 | 29.29 | 209.63 |

### Late versus on-time/early stage durations

| Stage | Delivery group | Orders | Mean | Median | P90 |
|---|---|---:|---:|---:|---:|
| Pre-handoff | Late | 7,822 | 5.84 | 3.44 | 13.78 |
| Pre-handoff | On-time or early | 88,459 | 3.00 | 2.14 | 6.09 |
| Post-handoff | Late | 7,822 | 25.68 | 23.92 | 42.67 |
| Post-handoff | On-time or early | 88,459 | 7.89 | 6.92 | 15.08 |
| Total delivery | Late | 7,822 | 31.52 | 29.15 | 47.95 |
| Total delivery | On-time or early | 88,459 | 10.89 | 9.74 | 19.28 |

### Interpretation

The post-handoff stage accounts for approximately 74.2% of the
mean total delivery duration in the valid timestamp population.

Late deliveries have a higher average duration in both stages.
The difference between late and on-time/early groups is 2.84 days
for pre-handoff duration and 17.79 days for post-handoff duration.

The larger post-handoff difference makes this stage a priority for
further operational investigation.

These are descriptive comparisons. They do not establish that
carriers caused the delays or that the post-handoff stage
independently caused late delivery. The late-delivery classification
and stage durations are derived from related delivery timestamps.

### Operational implications

1. Investigate what happens between carrier handoff and customer
   receipt, including transit, sorting, failed delivery attempts
   and last-mile processes.
2. Obtain shipment-level tracking events and carrier identifiers
   before attributing responsibility.
3. Examine extreme stage-duration observations separately.
4. Investigate the 189 invalid timestamp records as data-quality
   exceptions rather than silently correcting them.
5. Preserve the distinction between the 96,470 confirmed deliveries
   in the overall baseline and the 96,281 valid sequences used for
   stage-duration analysis.

## 14. Updated conclusion

The delivery investigation identifies an overall late-delivery
rate of 8.11% among 96,470 confirmed deliveries.

The stage decomposition adds evidence that the post-handoff period
is the larger component of average delivery duration and shows a
substantially larger duration difference between late and
on-time/early deliveries than the pre-handoff period.

This makes the post-handoff process a priority for further
investigation. However, the available timestamps do not identify
the responsible logistics participant or establish causality.

Further shipment tracking, carrier, delivery-attempt and
destination-level operational data are needed before assigning
responsibility or recommending targeted logistics interventions.
