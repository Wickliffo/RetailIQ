
# RetailIQ — SQL Analytical Fundamentals

## Purpose

This batch establishes analytical SQL capabilities using the
PostgreSQL raw schema.

Queries investigate order volumes, commercial activity,
customer behavior, product and seller activity, and
delivery reliability.

## SQL concepts covered

- SELECT and filtering
- Aggregations
- GROUP BY
- HAVING
- CASE expressions
- JOIN
- Common Table Expressions
- Window functions
- Date and timestamp operations
- Percentage calculations
- Ranking
- Cumulative metrics
- Month-over-month comparisons

## Analytical areas

### Orders

- Order volumes
- Status distribution
- Monthly trends
- Annual trends

### Commercial activity

- Payment totals
- Payment types
- Payment installments
- Payment trends

### Delivery performance

- On-time delivery
- Late delivery
- Average delivery duration
- Average delivery delay
- Monthly delivery trends

### Customers

- Order frequency
- Repeat ordering
- Customer identifiers

### Products and sellers

- Item volumes
- Seller activity
- Product activity
- Item-price analysis

## Important analytical considerations

- Payment records may be multiple per order.
- Order items may be multiple per order.
- Joining tables at different grains may inflate aggregates.
- customer_id and customer_unique_id are not interchangeable.
- Merchandise value is not automatically profit or net revenue.
- Raw data has not been standardized in this batch.

## SQL workspace

- `sql/exploratory/01_database_exploration.sql`
- `sql/analysis/02_order_analysis.sql`
- `sql/analysis/03_commercial_analysis.sql`
- `sql/analysis/04_delivery_analysis.sql`
- `sql/analysis/05_customer_analysis.sql`
- `sql/analysis/06_product_seller_analysis.sql`
- `sql/analysis/07_cte_analysis.sql`
- `sql/analysis/08_window_functions.sql`

## Next stage

SQL analysis will be progressively reorganized into
staging, intermediate and mart models using dbt.
