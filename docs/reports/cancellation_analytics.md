# RetailIQ — Cancellation Analytics Report

## Executive summary

This report examines order cancellations in the Brazilian Olist e-commerce dataset. The order mart contains 99,441 orders, of which 625 (0.63%) are classified as canceled.

The analysis identifies differences across purchase month, customer state, order value, payment-method combination, purchase time, approval lifecycle, order size, and product category. These are descriptive findings, not evidence of causal relationships.

## Business questions

1. How frequently are orders canceled?
2. Do cancellation rates vary across time, customer geography, order characteristics, payment combinations, and product categories?
3. Which observed patterns warrant further operational investigation?
4. What limitations must be addressed before attempting cancellation prediction?

## Data and analytical approach

The primary source is `retailiq_dbt_marts.mart_order_performance`, which contains one row per order. Supporting customer, payment, and order-item data are joined at their appropriate grains.

The cancellation outcome is `order_status = 'canceled'`.

The reproducible SQL analysis is maintained in:

`analyses/cancellations/01_cancellation_analysis.sql`

The accompanying detailed findings are maintained in:

`analyses/cancellations/cancellation_findings.md`

The SQL script contains 13 validated analysis sections.

## Key findings

### Overall status

There are 625 canceled orders among 99,441 total orders, a cancellation rate of 0.63%.

### Monthly variation

August 2018 had the highest notable full-volume monthly cancellation rate at 1.29% (84 of 6,512 orders). February 2018 recorded 1.09% (73 of 6,728 orders).

The September and October 2018 dataset-edge periods contain very few orders and should not be interpreted as representative months.

### Geography

São Paulo recorded 327 cancellations among 41,746 orders (0.78%), the largest absolute cancellation count among customer states. Rondônia had a 1.19% rate among states with at least 200 orders, but this represents only three cancellations.

### Order value and characteristics

Canceled orders had a higher average order value than non-canceled orders in the broad descriptive comparison (229.69 versus 160.25).

The 1,000+ order-value band had a 1.48% cancellation rate, compared with rates between 0.39% and 0.55% across the bands below 500.

### Payment combinations

Voucher-only orders had a 4.69% cancellation rate (76 of 1,621 orders), higher than the other substantial payment-method groups. This relationship requires further investigation and does not establish that the payment method causes cancellation.

### Purchase timing

Monday and Tuesday had rates of 0.71% and 0.70%, respectively. Friday had the lowest rate at 0.51%.

Hourly rates were broadly stable across the high-volume periods.

### Approval lifecycle

Orders without an approval timestamp had an 88.13% cancellation rate (141 of 160), compared with 0.49% among orders with an approval timestamp (484 of 99,281).

This is a strong lifecycle association. It may reflect cancellation occurring before approval and should not be interpreted as a causal or automatically usable predictive feature.

### Product categories

Books general interest (1.37%), small appliances (1.27%), and musical instruments (1.27%) had relatively high rates among categories with at least 500 orders.

The category populations overlap because orders may contain multiple categories. Many high rates also have small cancellation counts.

There were 1,627 uncategorized items across 1,473 orders. These records should remain represented in category reporting.

## Business interpretation

The most actionable investigation candidates are:

- The elevated cancellation periods in February and August 2018.
- Voucher-only orders and their relationship with order value and approval lifecycle.
- Orders without approval timestamps and the process conditions associated with them.
- Category mapping completeness.
- High-value order cancellations.

These candidates require deeper investigation before operational interventions are designed.

## Limitations and responsible interpretation

The analysis is based on Brazilian historical marketplace data. It does not directly measure Kenyan e-commerce conditions.

The findings are descriptive and have not been adjusted for confounding variables. Several groups have small cancellation counts. Order status does not provide the underlying reason for cancellation. Payment records do not prove settlement, refunds, or financial loss.

Approval timestamps and other lifecycle fields must be assessed against a defined prediction time before use in machine learning. Using information recorded after the cancellation decision could create target leakage.

## Conclusion

RetailIQ's cancellation investigation establishes a reproducible descriptive baseline and identifies several areas for further operational analysis. The strongest observed associations involve missing approval timestamps, voucher-only payment combinations, and selected higher-value orders.

The results do not yet justify causal explanations or a production cancellation-prediction model. Further statistical investigation, explicit prediction-time design, and validation with relevant business data are required.
