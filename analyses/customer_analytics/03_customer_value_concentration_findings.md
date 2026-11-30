# RetailIQ — Customer Value Concentration

## Objective

Analyse the concentration of delivered-order value across unique
customers to understand the contribution of higher-value customer
groups to total order value.

## Methodology

- Source: `retailiq_dbt_marts.mart_order_performance`
- Customer mapping: `raw.olist_customers_dataset`
- Customer identifier: `customer_unique_id`
- Population: orders with `order_status = 'delivered'`
- Aggregation grain: unique customer

Customer-level delivered-order value was aggregated first.
Customers were then ranked in descending order of customer value.

The cumulative customer groups were defined using the top 1%, 5%,
10%, 20% and 50% of customers by order-value contribution.

## Results

| Customer group | Customers | Group order value | Share of total order value | Share of customers |
|---|---:|---:|---:|---:|
| Top 1% | 934 | 1,595,997.78 | 10.35% | 1.00% |
| Top 5% | 4,668 | 4,132,066.26 | 26.80% | 5.00% |
| Top 10% | 9,336 | 5,898,533.45 | 38.25% | 10.00% |
| Top 20% | 18,672 | 8,253,549.61 | 53.53% | 20.00% |
| Top 50% | 46,679 | 12,453,023.54 | 80.76% | 50.00% |

## Findings

- The top 1% of customers contributed 10.35% of total delivered-order
  value.
- The top 5% contributed 26.80% of total delivered-order value.
- The top 10% contributed 38.25% of total delivered-order value.
- The top 20% contributed 53.53% of total delivered-order value.
- The top 50% contributed 80.76% of total delivered-order value.
- The lower half of customers, by customer-value ranking, collectively
  contributed the remaining 19.24% of total delivered-order value.

## Business interpretation

Customer order-value contribution is unevenly distributed.

The top 20% of customers contributed slightly more than half of
observed delivered-order value. The top 10% contributed more than
one-third of the total.

This suggests that customer commercial contribution varies
substantially across the population. Customer-value segmentation
could help businesses explore differentiated engagement strategies.

These results describe order-value concentration. They do not
demonstrate that high-contribution customers are more profitable,
more loyal, or more likely to respond to marketing interventions.

## Limitations

- The observation period is finite.
- Customer ranking is based on delivered-order value, not profit.
- The analysis does not account for acquisition costs, operating
  expenses, discounts or other cost components.
- Customer concentration does not establish causation.
- The dataset is Brazilian Olist e-commerce data, not Kenyan data.

## Next analytical direction

Compare one-time and repeat customers in terms of their customer-level
order-value contribution and purchasing frequency.
