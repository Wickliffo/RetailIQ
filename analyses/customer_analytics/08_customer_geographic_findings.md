# Customer Geographic Analysis

## Objective
Analyze the geographic distribution of customers and delivered-order value across Brazilian states.

## Methodology
- Population: delivered orders (`order_status = 'delivered'`).
- Customer identifier: `customer_unique_id`.
- Geographic attribute: `customer_state`.
- Customer value: sum of delivered-order value per unique customer.
- State-level metrics: unique customers, delivered orders, total order value, average customer value and contribution to total order value.

## Results

### Customer Distribution
- São Paulo (SP): 39,156 customers (41.92%).
- Rio de Janeiro (RJ): 11,917 customers (12.76%).
- Minas Gerais (MG): 11,001 customers (11.78%).
- The three largest states account for approximately 66.46% of customers.

### Order-Value Contribution
- São Paulo: 5,769,703.15 (37.42%).
- Rio de Janeiro: 2,055,401.57 (13.33%).
- Minas Gerais: 1,818,891.67 (11.80%).
- The three largest states contribute approximately 62.55% of delivered-order value.

### Average Customer Value
- Paraíba (PB) has the highest average customer value at 273.49.
- Acre (AC) averages 257.57.
- Rondônia (RO) averages 246.61.
- These states have relatively small customer populations, so their averages should be interpreted cautiously.

## Business Interpretation
Customer activity and delivered-order value are geographically concentrated, particularly in São Paulo, Rio de Janeiro and Minas Gerais.

São Paulo has the largest customer population and total order value, but its share of order value is lower than its share of customers. This indicates that customer concentration and value contribution are not identical.

Smaller states may have higher average customer value despite contributing less to total order value.

Geographic distribution can help inform further investigation into regional demand, logistics capacity and customer-value differences.

## Limitations
- The analysis is based on historical Brazilian e-commerce data.
- Order value is not equivalent to profit or net revenue.
- State-level averages may be unstable in states with relatively few customers.
- The analysis does not measure delivery delays, shipping costs or regional profitability.
- Geographic association does not establish causation.

## Conclusion
The customer base and delivered-order value are concentrated in a small number of states. São Paulo leads in both customer population and total order value, while some smaller states exhibit higher average customer value. Further operational analysis is needed before drawing conclusions about regional profitability or logistics performance.
