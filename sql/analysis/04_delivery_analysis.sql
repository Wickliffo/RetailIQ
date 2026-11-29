
-- =====================================================
-- RetailIQ
-- Batch 5D: Delivery Analysis
-- Purpose: Analyze delivery performance.
--
-- Only delivered orders with both actual and estimated
-- delivery dates are used for these calculations.
-- =====================================================


-- 1. Delivered orders with valid delivery timestamps

SELECT
    COUNT(*) AS delivered_orders_with_dates
FROM raw.olist_orders_dataset
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND TRIM(order_delivered_customer_date) <> ''
  AND order_estimated_delivery_date IS NOT NULL
  AND TRIM(order_estimated_delivery_date) <> '';


-- 2. Overall on-time delivery rate

SELECT
    COUNT(*) AS eligible_orders,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date::timestamp
              <= order_estimated_delivery_date::timestamp
    ) AS on_time_orders,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date::timestamp
              > order_estimated_delivery_date::timestamp
    ) AS late_orders,

    ROUND(
        COUNT(*) FILTER (
            WHERE order_delivered_customer_date::timestamp
                  <= order_estimated_delivery_date::timestamp
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS on_time_delivery_percentage

FROM raw.olist_orders_dataset

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND TRIM(order_delivered_customer_date) <> ''
  AND order_estimated_delivery_date IS NOT NULL
  AND TRIM(order_estimated_delivery_date) <> '';


-- 3. Average delivery duration in days

SELECT
    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    order_delivered_customer_date::timestamp
                    - order_purchase_timestamp::timestamp
                )
            ) / 86400
        )::numeric,
        2
    ) AS average_delivery_duration_days

FROM raw.olist_orders_dataset

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND TRIM(order_delivered_customer_date) <> '';


-- 4. Average delivery delay in days
-- Positive = late
-- Negative = early

SELECT
    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    order_delivered_customer_date::timestamp
                    - order_estimated_delivery_date::timestamp
                )
            ) / 86400
        )::numeric,
        2
    ) AS average_delivery_delay_days

FROM raw.olist_orders_dataset

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND TRIM(order_delivered_customer_date) <> ''
  AND order_estimated_delivery_date IS NOT NULL
  AND TRIM(order_estimated_delivery_date) <> '';


-- 5. Delivery performance by purchase month

SELECT
    DATE_TRUNC(
        'month',
        order_purchase_timestamp::timestamp
    ) AS purchase_month,

    COUNT(*) AS delivered_orders,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date::timestamp
              <= order_estimated_delivery_date::timestamp
    ) AS on_time_orders,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date::timestamp
              > order_estimated_delivery_date::timestamp
    ) AS late_orders,

    ROUND(
        COUNT(*) FILTER (
            WHERE order_delivered_customer_date::timestamp
                  <= order_estimated_delivery_date::timestamp
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS on_time_percentage

FROM raw.olist_orders_dataset

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND TRIM(order_delivered_customer_date) <> ''
  AND order_estimated_delivery_date IS NOT NULL
  AND TRIM(order_estimated_delivery_date) <> ''

GROUP BY purchase_month
ORDER BY purchase_month;


-- 6. Distribution of delivery delays

SELECT

    CASE

        WHEN order_delivered_customer_date::timestamp
             <= order_estimated_delivery_date::timestamp
        THEN 'On time or early'

        WHEN order_delivered_customer_date::timestamp
             > order_estimated_delivery_date::timestamp
        THEN 'Late'

    END AS delivery_category,

    COUNT(*) AS order_count

FROM raw.olist_orders_dataset

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND TRIM(order_delivered_customer_date) <> ''
  AND order_estimated_delivery_date IS NOT NULL
  AND TRIM(order_estimated_delivery_date) <> ''

GROUP BY delivery_category
ORDER BY order_count DESC;
