-- RetailIQ — Batch 10.2
-- Customer order-value contribution
-- Grain: one row per unique customer
-- Population: order_status = delivered

WITH delivered_orders AS (
    SELECT
        o.order_id,
        c.customer_unique_id,
        o.total_order_value
    FROM retailiq_dbt_marts.mart_order_performance AS o
    JOIN raw.olist_customers_dataset AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),

customer_value AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS delivered_orders,
        SUM(total_order_value) AS customer_order_value,
        AVG(total_order_value) AS average_order_value
    FROM delivered_orders
    GROUP BY customer_unique_id
)

SELECT
    COUNT(*) AS unique_customers,
    SUM(delivered_orders) AS delivered_orders,
    SUM(customer_order_value) AS total_order_value,
    AVG(customer_order_value) AS average_customer_value,
    PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY customer_order_value)
        AS median_customer_value,
    PERCENTILE_CONT(0.90)
        WITHIN GROUP (ORDER BY customer_order_value)
        AS p90_customer_value,
    MIN(customer_order_value) AS minimum_customer_value,
    MAX(customer_order_value) AS maximum_customer_value,
    AVG(average_order_value) AS average_order_value_per_customer
FROM customer_value;
