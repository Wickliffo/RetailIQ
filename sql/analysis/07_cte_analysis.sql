
-- =====================================================
-- RetailIQ
-- Batch 5G: Common Table Expressions
-- Purpose: Structure analytical SQL into logical steps.
-- =====================================================


-- 1. Monthly delivery performance using CTEs

WITH delivered_orders AS (

    SELECT
        order_id,
        order_purchase_timestamp::timestamp
            AS purchase_timestamp,
        order_delivered_customer_date::timestamp
            AS actual_delivery,
        order_estimated_delivery_date::timestamp
            AS estimated_delivery

    FROM raw.olist_orders_dataset

    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND TRIM(order_delivered_customer_date) <> ''
      AND order_estimated_delivery_date IS NOT NULL
      AND TRIM(order_estimated_delivery_date) <> ''

),

monthly_metrics AS (

    SELECT

        DATE_TRUNC(
            'month',
            purchase_timestamp
        ) AS purchase_month,

        COUNT(*) AS total_orders,

        COUNT(*) FILTER (
            WHERE actual_delivery <= estimated_delivery
        ) AS on_time_orders,

        COUNT(*) FILTER (
            WHERE actual_delivery > estimated_delivery
        ) AS late_orders

    FROM delivered_orders
    GROUP BY purchase_month

)

SELECT

    purchase_month,
    total_orders,
    on_time_orders,
    late_orders,

    ROUND(
        on_time_orders * 100.0
        / NULLIF(total_orders, 0),
        2
    ) AS on_time_percentage

FROM monthly_metrics
ORDER BY purchase_month;


-- 2. Customer ordering frequency

WITH customer_order_counts AS (

    SELECT
        customer_id,
        COUNT(*) AS orders
    FROM raw.olist_orders_dataset
    GROUP BY customer_id

),

customer_categories AS (

    SELECT

        customer_id,
        orders,

        CASE

            WHEN orders = 1
                THEN 'One order'

            WHEN orders BETWEEN 2 AND 3
                THEN '2-3 orders'

            WHEN orders BETWEEN 4 AND 5
                THEN '4-5 orders'

            ELSE '6+ orders'

        END AS order_frequency_category

    FROM customer_order_counts

)

SELECT

    order_frequency_category,
    COUNT(*) AS customers

FROM customer_categories

GROUP BY order_frequency_category

ORDER BY customers DESC;
