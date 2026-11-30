# RetailIQ — Delivery and Operational Analytics Report

## 1. Executive summary

This report evaluates delivery performance in the Brazilian Olist
e-commerce dataset using the RetailIQ analytical marts.

The analysis covers 96,470 confirmed delivered orders.

Key findings:

- 8.11% of confirmed delivered orders were late.
- Average delivery duration was 12.56 days; median duration was
  10.22 days.
- Actual delivery occurred approximately 11.18 days before the
  estimated timestamp on average.
- March 2018 recorded the highest late-delivery rate among
  substantial-volume purchase months, at 21.36%.
- Late-delivery rates varied considerably across customer
  destination states.
- Late deliveries had slightly higher average freight values.
- Orders involving multiple sellers had a lower observed late rate
  than single-seller orders.
- Seller-origin analysis showed substantial concentration of
  activity in São Paulo.

These are descriptive findings. They do not establish the causes
of delivery delays.

## 2. Business context

Delivery reliability affects customer experience and operational
planning. RetailIQ examines historical delivery performance to
identify patterns that could inform further investigation.

The analysis uses the Olist dataset from Brazil. Its results should
not be presented as measurements of Kenyan logistics performance.

Potential applications to Kenyan retail and distribution are
hypotheses for future investigation, not conclusions established
by this dataset.

## 3. Data and methodology

Primary analytical model:

`retailiq_dbt_marts.mart_delivery_performance`

Supporting models and tables:

- `retailiq_dbt_staging.stg_olist_order_items`
- `retailiq_dbt_staging.stg_olist_sellers`
- `raw.olist_customers_dataset`

The delivery mart has order-level grain.

Confirmed delivered orders are defined using:

`is_delivered = TRUE`

This produces a population of 96,470 orders.

Eight records have `order_status = 'delivered'` but
`is_delivered = FALSE`. They are excluded because they do not have
confirmed delivery timestamps.

Late-delivery classification uses the delivery outcome recorded
in the delivery mart.

Delivery estimation error is interpreted as:

- Negative: actual delivery occurred before the estimated timestamp.
- Zero: actual and estimated timestamps were equal.
- Positive: actual delivery occurred after the estimated timestamp.

## 4. Overall delivery performance

| Metric | Result |
|---|---:|
| Confirmed delivered orders | 96,470 |
| On-time or early orders | 88,644 |
| Late orders | 7,826 |
| On-time or early rate | 91.89% |
| Late-delivery rate | 8.11% |
| Average delivery duration | 12.56 days |
| Average estimation error | -11.18 days |

The majority of confirmed deliveries arrived before their estimated
delivery timestamps. Nevertheless, 7,826 orders were late.

The negative average estimation error indicates that delivery
estimates were generally conservative relative to actual delivery.

## 5. Delivery duration distribution

| Metric | Result |
|---|---:|
| Minimum | 0.53 days |
| Average | 12.56 days |
| Median | 10.22 days |
| 75th percentile | 15.72 days |
| 90th percentile | 23.10 days |
| 95th percentile | 29.27 days |
| Maximum | 209.63 days |

The mean exceeding the median indicates a right-skewed distribution.
The 90th percentile shows that approximately 90% of confirmed
deliveries took no more than 23.10 days.

The maximum duration is an extreme observation that warrants
separate investigation.

## 6. Estimated versus actual delivery

| Metric | Result |
|---|---:|
| Average estimation error | -11.18 days |
| Median estimation error | -11.95 days |
| 10th percentile | -21.29 days |
| 90th percentile | -1.14 days |
| Delivered early | 88,644 |
| Exact timestamp matches | 0 |
| Delivered late | 7,826 |

The results suggest that estimated delivery dates were generally
conservative.

There were no exact timestamp matches. This does not establish
that no orders arrived on the same calendar date as estimated;
timestamp equality is more restrictive than calendar-date equality.

A review of delivery-estimation accuracy may help improve the
precision of customer-facing delivery promises.

## 7. Monthly delivery performance

The analysis groups delivered orders by purchase month.

Selected results:

| Purchase month | Delivered orders | Late orders | Late rate |
|---|---:|---:|---:|
| November 2017 | 7,288 | 1,043 | 14.31% |
| February 2018 | 6,555 | 1,048 | 15.99% |
| March 2018 | 7,003 | 1,496 | 21.36% |
| April 2018 | 6,798 | 361 | 5.31% |
| August 2018 | 6,351 | 660 | 10.39% |

March 2018 recorded the highest late-delivery rate among the
substantial-volume months.

April 2018 subsequently recorded a lower rate despite substantial
delivery volume.

These variations identify periods for further operational
investigation but do not establish their causes.

The analysis uses purchase month rather than shipment or delivery
month. Later purchase cohorts may also have incomplete observation
periods.

## 8. Customer destination geography

Selected customer destination state results:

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

AL had the highest observed late-delivery rate in the results,
based on 397 orders.

RJ had 1,664 late deliveries, making it an important destination
market to investigate.

SP had the largest delivery volume and a comparatively low
late-delivery rate.

Smaller samples require caution. Destination state alone does not
measure distance, carrier quality or logistics complexity.

## 9. Freight value and delivery outcomes

| Metric | Late | On time or early |
|---|---:|---:|
| Delivered orders | 7,826 | 88,644 |
| Average freight value | 24.62 | 22.62 |
| Median freight value | 18.06 | 17.07 |
| Average delivery duration | 31.52 days | 10.88 days |
| Average estimation error | 9.55 days | -13.01 days |

Late deliveries had slightly higher average and median freight
values.

The difference is descriptive. It does not establish that higher
freight charges cause delays or that freight value directly
represents shipping distance or service quality.

## 10. Seller count and delivery outcomes

| Metric | Multiple sellers | Single seller |
|---|---:|---:|
| Delivered orders | 1,275 | 95,195 |
| Late orders | 18 | 7,808 |
| Late-delivery rate | 1.41% | 8.20% |
| Average delivery duration | 9.14 days | 12.60 days |
| Average freight value | 46.67 | 22.47 |

Orders involving multiple sellers had a lower observed late rate.

However, the multiple-seller group was much smaller. Differences
in order composition, shipping arrangements and customer
destinations may contribute to the result.

The analysis does not demonstrate that multiple sellers improve
delivery performance.

## 11. Seller-origin geography

Selected seller-origin results:

| Seller state | Order-state observations | Late observations | Late rate |
|---|---:|---:|---:|
| AM | 3 | 2 | 66.67% |
| MA | 389 | 90 | 23.14% |
| SP | 68,635 | 6,002 | 8.74% |
| RJ | 4,227 | 355 | 8.40% |
| PR | 7,512 | 485 | 6.46% |
| MG | 7,733 | 432 | 5.59% |
| RS | 1,962 | 84 | 4.28% |

SP accounts for most seller-origin order observations.

MA has an elevated observed late-delivery rate. AM's percentage
is based on only three observations and should not be generalized.

An order involving sellers in multiple states appears in multiple
state groups. These counts are not mutually exclusive national
order counts.

The analysis attributes an order's delivery outcome to each
seller state involved; it cannot identify which seller or shipment
caused a delay.

## 12. Operational recommendations

1. Investigate the November 2017 and February–March 2018
   deterioration periods.
2. Review delivery estimates for systematic overestimation.
3. Investigate destination states with elevated late-delivery
   rates while accounting for sample size.
4. Examine seller-origin and customer-destination combinations
   jointly.
5. Evaluate carrier performance using shipment-level data.
6. Investigate extreme delivery-duration observations separately.
7. Avoid treating freight value or seller count as causal
   explanations for delivery outcomes.

## 13. Limitations

- The dataset represents historical Brazilian e-commerce activity.
- The results do not measure current Kenyan logistics performance.
- The analysis is observational and does not establish causation.
- Eight inconsistent delivered-status records are excluded from
  confirmed delivery calculations.
- Monthly analysis uses purchase month rather than actual
  delivery month.
- Smaller state samples can produce unstable percentages.
- Seller-origin groups overlap when orders involve sellers from
  multiple states.
- Freight value is not a direct measure of distance or
  logistics quality.
- Carrier-level responsibility has not been established.

## 14. Conclusion

RetailIQ's delivery analysis establishes a descriptive baseline
for historical Olist delivery performance.

The overall late-delivery rate was 8.11%, with substantial
variation across delivery duration, purchase month, customer
destination and seller-related groups.

The most important opportunities for further investigation are
monthly performance deterioration, delivery-estimation accuracy
and origin-destination and carrier relationships.

Further shipment-level and causal analysis is required before
specific logistics interventions can be recommended.

## 15. Reproducibility and project artifacts

Detailed findings:

`analyses/delivery/delivery_findings.md`

SQL analysis scripts:

- `analyses/delivery/01_delivery_baseline.sql`
- `analyses/delivery/02_delivery_time_distribution.sql`
- `analyses/delivery/03_estimated_vs_actual_delivery.sql`
- `analyses/delivery/04_monthly_delivery_performance.sql`
- `analyses/delivery/05_geographic_delivery_performance.sql`
- `analyses/delivery/06_freight_and_delivery_relationship.sql`
- `analyses/delivery/07_seller_count_and_delivery.sql`
- `analyses/delivery/08_seller_origin_delivery_performance.sql`

Primary analytical model:

`retailiq_dbt_marts.mart_delivery_performance`

Supporting models and tables:

- `retailiq_dbt_staging.stg_olist_order_items`
- `retailiq_dbt_staging.stg_olist_sellers`
- `raw.olist_customers_dataset`
