# RetailIQ — Customer Purchase Frequency

## Objective

Analyse delivered-order purchasing frequency using unique customer
identifiers to distinguish one-time buyers from repeat purchasers.

## Methodology

- Source: `retailiq_dbt_marts.mart_order_performance`
- Customer mapping: `raw.olist_customers_dataset`
- Customer identifier: `customer_unique_id`
- Order identifier: `order_id`
- Population: delivered orders only
- Counting method: distinct orders grouped by unique customer

Customers were grouped by the number of delivered orders recorded
during the dataset's observation period.

## Overall results

| Metric | Result |
|---|---:|
| Unique delivered customers | 93,358 |
| Delivered orders | 96,478 |
| One-time customers | 90,557 |
| Repeat customers | 2,801 |
| Repeat customer percentage | 3.00% |
| Average delivered orders per customer | 1.03 |
| Maximum delivered orders by one customer | 15 |

## Purchase-frequency segmentation

| Segment | Customers | Delivered orders | Customer share |
|---|---:|---:|---:|
| 1 order | 90,557 | 90,557 | 97.00% |
| 2 orders | 2,573 | 5,146 | 2.76% |
| 3-5 orders | 218 | 700 | 0.23% |
| 6+ orders | 10 | 75 | 0.01% |
| Total | 93,358 | 96,478 | 100% |

## Findings

- 97.00% of unique delivered customers recorded one delivered order.
- 2,801 customers recorded more than one delivered order.
- The repeat-customer proportion was 3.00%.
- Only 228 customers recorded three or more delivered orders.
- Ten customers recorded six or more delivered orders.
- The average delivered-order count per unique customer was 1.03.

## Business interpretation

Repeat purchasing is relatively uncommon in the observed dataset.
This creates a potential area for customer engagement and retention
analysis.

The frequency distribution is heavily concentrated in one-time
purchasers. However, the results are descriptive and do not establish
why customers did not purchase again or whether a retention campaign
would improve purchasing frequency.

## Limitations

- The dataset covers a finite observation period.
- One-time customers may not have had sufficient time to return.
- Repeat purchasing does not independently measure customer loyalty.
- Delivered-order frequency does not measure profitability or customer
  lifetime value.
- The dataset is Brazilian Olist e-commerce data, not Kenyan data.

## Next analytical direction

Investigate customer order-value contribution and compare purchasing
frequency with commercial value before proposing retention strategies.
