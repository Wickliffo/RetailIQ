# RetailIQ — Customer Order-Value Contribution

## Objective

Quantify customer-level order-value contribution using delivered orders
to understand the monetary distribution across unique customers.

## Methodology

- Source: `retailiq_dbt_marts.mart_order_performance`
- Customer mapping: `raw.olist_customers_dataset`
- Customer identifier: `customer_unique_id`
- Order identifier: `order_id`
- Population: orders with `order_status = 'delivered'`
- Aggregation grain: unique customer

Each delivered order was mapped to its unique customer identifier.
Order values were aggregated per customer before calculating
distribution statistics.

## Results

| Metric | Result |
|---|---:|
| Unique customers | 93,358 |
| Delivered orders | 96,478 |
| Total order value | 15,419,773.75 |
| Average customer value | 165.17 |
| Median customer value | 107.78 |
| 90th percentile customer value | 317.99 |
| Minimum customer value | 9.59 |
| Maximum customer value | 13,664.08 |
| Average of customer-level average order values | 160.29 |

## Findings

- The average customer order-value contribution was 165.17.
- The median customer value was 107.78.
- The 90th percentile customer value was 317.99.
- The maximum customer contribution was 13,664.08.
- The mean customer value was higher than the median, indicating
  a distribution influenced by customers with comparatively large
  order-value contributions.
- Customer value varies substantially across the observed population.

## Business interpretation

Customer order-value contribution is not evenly distributed.
The difference between the mean, median and upper percentile suggests
that some customers contributed substantially more order value than
the typical customer during the observation period.

This provides a basis for investigating customer value concentration
and comparing purchasing frequency with commercial contribution.

These figures represent order-value contribution rather than profit,
customer profitability or accounting revenue.

## Data-quality observation

The mart contains eight records with `order_status = 'delivered'`
but `is_delivered = FALSE` and missing customer-delivery timestamps.

For consistency with the purchasing-frequency analysis, this analysis
uses `order_status = 'delivered'` as the population definition.

The discrepancy between the order status and delivery flag should
be investigated as a data-quality issue.

## Limitations

- The observation window is finite.
- Customer order-value contribution does not measure profitability.
- Costs, acquisition costs, operating expenses and margins are not
  included.
- High customer contribution does not necessarily indicate loyalty.
- The dataset is Brazilian Olist e-commerce data, not Kenyan data.
- The findings are descriptive and do not establish causation.

## Next analytical direction

Investigate customer order-value concentration to determine how
commercial contribution is distributed across the customer population.
