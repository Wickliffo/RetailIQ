# RetailIQ — Repeat vs One-Time Customer Commercial Comparison

## Objective

Compare purchasing-frequency segments in terms of their customer-level
order-value contribution, average customer value and order value.

## Methodology

- Source: `retailiq_dbt_marts.mart_order_performance`
- Customer mapping: `raw.olist_customers_dataset`
- Customer identifier: `customer_unique_id`
- Population: orders with `order_status = 'delivered'`
- Aggregation grain: unique customer before segmentation

Customers were grouped according to their number of delivered orders.

## Results

| Segment | Customers | Delivered orders | Group order value | Average customer value | Median customer value | Average order value |
|---|---:|---:|---:|---:|---:|---:|
| 1 order | 90,557 | 90,557 | 14,555,586.29 | 160.73 | 105.38 | 160.73 |
| 2 orders | 2,573 | 5,146 | 748,811.57 | 291.03 | 218.94 | 145.51 |
| 3-5 orders | 218 | 700 | 107,027.83 | 490.95 | 370.95 | 151.17 |
| 6+ orders | 10 | 75 | 8,348.06 | 834.81 | 911.74 | 117.06 |

## Order-value contribution by segment

| Segment | Share of customers | Share of total order value |
|---|---:|---:|
| 1 order | 97.00% | 94.40% |
| 2 orders | 2.76% | 4.86% |
| 3-5 orders | 0.23% | 0.69% |
| 6+ orders | 0.01% | 0.05% |

## Findings

- One-time customers constituted 97.00% of the customer population.
- One-time customers contributed 94.40% of total delivered-order value.
- Customers with two delivered orders averaged 291.03 in customer
  order-value contribution.
- Customers with three to five delivered orders averaged 490.95.
- Customers with six or more delivered orders averaged 834.81.
- Average customer contribution increased across the observed
  frequency segments.
- The 6+ order segment contains only 10 customers and should be
  interpreted cautiously.

## Business interpretation

Higher purchasing-frequency groups had greater cumulative
order-value contribution per customer than the one-time customer
segment.

This association is consistent with customers who place more orders
accumulating greater order value over the observation period.

The relationship does not establish causation. The dataset does not
demonstrate that an intervention to increase purchase frequency would
produce these customer-value differences.

The one-time customer segment remains commercially important because
it represents the overwhelming majority of customers and contributed
94.40% of observed delivered-order value.

## Limitations

- The observation window is finite.
- Customer contribution represents order value, not profitability.
- Higher customer value may partly reflect the number of orders
  accumulated rather than differences in individual order size.
- The 6+ order segment has only 10 customers.
- The analysis is descriptive and does not establish causation.
- The dataset is Brazilian Olist e-commerce data, not Kenyan data.

## Next analytical direction

Investigate customer purchase recency to describe the distribution
of time since the latest recorded purchase.
