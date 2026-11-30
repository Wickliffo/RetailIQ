-- RetailIQ — Batch 10.4
-- Repeat vs one-time customer commercial comparison
-- Population: order_status = delivered
-- Grain: unique customer before segmentation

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

customer_summary AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS delivered_orders,
        SUM(total_order_value) AS customer_order_value,
        AVG(total_order_value) AS average_order_value
    FROM delivered_orders
    GROUP BY customer_unique_id
),

segmented_customers AS (
    SELECT
        customer_unique_id,
        delivered_orders,
        customer_order_value,
        average_order_value,
        CASE
            WHEN delivered_orders = 1 THEN '1 order'
            WHEN delivered_orders = 2 THEN '2 orders'
            WHEN delivered_orders BETWEEN 3 AND 5 THEN '3-5 orders'
            ELSE '6+ orders'
        END AS purchase_frequency_segment
    FROM customer_summary
),

segment_summary AS (
    SELECT
        purchase_frequency_segment,
        COUNT(*) AS customers,
        SUM(delivered_orders) AS delivered_orders,
        SUM(customer_order_value) AS group_order_value,
        AVG(customer_order_value) AS average_customer_value,
        PERCENTILE_CONT(0.50)
            WITHIN GROUP (ORDER BY customer_order_value)
            AS median_customer_value,
        AVG(average_order_value) AS average_order_value
    FROM segmented_customers
    GROUP BY purchase_frequency_segment
)

SELECT
    purchase_frequency_segment,
    customers,
    delivered_orders,
    ROUND(group_order_value::numeric, 2) AS group_order_value,
    ROUND(average_customer_value::numeric, 2) AS average_customer_value,
    ROUND(median_customer_value::numeric, 2) AS median_customer_value,
    ROUND(average_order_value::numeric, 2) AS average_order_value,
    ROUND(
        (group_order_value / SUM(group_order_value) OVER () * 100)::numeric,
        2
    ) AS percentage_of_total_order_value,
    ROUND(
        (customers::numeric / SUM(customers) OVER () * 100),
        2
    ) AS percentage_of_customers
FROM segment_summary
ORDER BY
    CASE purchase_frequency_segment
        WHEN '1 order' THEN 1
        WHEN '2 orders' THEN 2
        WHEN '3-5 orders' THEN 3
        WHEN '6+ orders' THEN 4
    END;
