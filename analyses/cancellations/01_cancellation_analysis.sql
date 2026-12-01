-- RetailIQ: Cancellation Analysis
-- Dataset: Brazilian Olist e-commerce
-- Primary grain: one row per order in mart_order_performance
-- Outcome: order_status = 'canceled'
-- This analysis is descriptive and does not establish causality.

-- 1. Overall order-status baseline
SELECT
    order_status,
    COUNT(*) AS orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)
        AS percentage_of_orders
FROM retailiq_dbt_marts.mart_order_performance
GROUP BY order_status
ORDER BY orders DESC;


-- 2. Monthly cancellation rates
SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::date AS purchase_month,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE order_status = 'canceled') AS canceled_orders,
    ROUND(
        COUNT(*) FILTER (WHERE order_status = 'canceled') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM retailiq_dbt_marts.mart_order_performance
WHERE order_purchase_timestamp IS NOT NULL
GROUP BY 1
ORDER BY 1;


-- 3. Cancellation rates by customer state
SELECT
    c.customer_state,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE o.order_status = 'canceled') AS canceled_orders,
    ROUND(
        COUNT(*) FILTER (WHERE o.order_status = 'canceled') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM retailiq_dbt_marts.mart_order_performance o
JOIN retailiq_dbt_staging.stg_olist_customers c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
HAVING COUNT(*) >= 200
ORDER BY cancellation_rate_pct DESC, total_orders DESC;


-- 4. Canceled versus non-canceled order characteristics
SELECT
    CASE
        WHEN o.order_status = 'canceled' THEN 'canceled'
        ELSE 'non_canceled'
    END AS order_group,
    COUNT(*) AS orders,
    ROUND(AVG(o.total_items), 2) AS avg_items,
    ROUND(AVG(o.total_sellers), 2) AS avg_sellers,
    ROUND(AVG(o.total_item_price), 2) AS avg_item_price,
    ROUND(AVG(o.total_freight_value), 2) AS avg_freight_value,
    ROUND(AVG(o.total_order_value), 2) AS avg_order_value,
    ROUND(AVG(o.payment_records), 2) AS avg_payment_records
FROM retailiq_dbt_marts.mart_order_performance o
GROUP BY 1
ORDER BY 1;


-- 5. Cancellation rates by order-value band
WITH order_value_bands AS (
    SELECT
        CASE
            WHEN total_order_value < 50 THEN '<50'
            WHEN total_order_value < 100 THEN '50-<100'
            WHEN total_order_value < 200 THEN '100-<200'
            WHEN total_order_value < 500 THEN '200-<500'
            WHEN total_order_value < 1000 THEN '500-<1000'
            ELSE '1000+'
        END AS value_band,
        CASE
            WHEN total_order_value < 50 THEN 1
            WHEN total_order_value < 100 THEN 2
            WHEN total_order_value < 200 THEN 3
            WHEN total_order_value < 500 THEN 4
            WHEN total_order_value < 1000 THEN 5
            ELSE 6
        END AS band_order,
        total_order_value,
        order_status
    FROM retailiq_dbt_marts.mart_order_performance
    WHERE total_order_value IS NOT NULL
)
SELECT
    value_band,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE order_status = 'canceled') AS canceled_orders,
    ROUND(
        COUNT(*) FILTER (WHERE order_status = 'canceled') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct,
    ROUND(AVG(total_order_value), 2) AS avg_order_value
FROM order_value_bands
GROUP BY value_band, band_order
ORDER BY band_order;


-- 6. Cancellation rates by payment-method combination
WITH payment_combinations AS (
    SELECT
        order_id,
        STRING_AGG(DISTINCT payment_type, ' + ' ORDER BY payment_type)
            AS payment_combination
    FROM retailiq_dbt_staging.stg_olist_order_payments
    GROUP BY order_id
)
SELECT
    COALESCE(p.payment_combination, 'no_payment_record')
        AS payment_combination,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE o.order_status = 'canceled') AS canceled_orders,
    ROUND(
        COUNT(*) FILTER (WHERE o.order_status = 'canceled') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM retailiq_dbt_marts.mart_order_performance o
LEFT JOIN payment_combinations p
    ON o.order_id = p.order_id
GROUP BY 1
ORDER BY cancellation_rate_pct DESC, total_orders DESC;


-- 7. Cancellation rates by purchase hour
SELECT
    EXTRACT(HOUR FROM order_purchase_timestamp)::int AS purchase_hour,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE order_status = 'canceled') AS canceled_orders,
    ROUND(
        COUNT(*) FILTER (WHERE order_status = 'canceled') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM retailiq_dbt_marts.mart_order_performance
WHERE order_purchase_timestamp IS NOT NULL
GROUP BY 1
ORDER BY 1;


-- 8. Purchase-to-approval timing by cancellation status
WITH approval_timing AS (
    SELECT
        CASE
            WHEN order_status = 'canceled' THEN 'canceled'
            ELSE 'non_canceled'
        END AS order_group,
        EXTRACT(
            EPOCH FROM (order_approved_at - order_purchase_timestamp)
        ) / 3600.0 AS approval_hours
    FROM retailiq_dbt_marts.mart_order_performance
)
SELECT
    order_group,
    COUNT(*) AS orders,
    COUNT(approval_hours) AS orders_with_approval_timestamp,
    COUNT(*) FILTER (WHERE approval_hours IS NULL) AS missing_approval_timestamp,
    ROUND(AVG(approval_hours)::numeric, 2) AS avg_approval_hours,
    ROUND(
        (PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY approval_hours))::numeric,
        2
    ) AS median_approval_hours
FROM approval_timing
GROUP BY order_group
ORDER BY order_group;


-- 9. Cancellation rates by approval timestamp presence
SELECT
    CASE
        WHEN order_approved_at IS NULL THEN 'approval_missing'
        ELSE 'approval_recorded'
    END AS approval_state,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE order_status = 'canceled') AS canceled_orders,
    ROUND(
        COUNT(*) FILTER (WHERE order_status = 'canceled') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM retailiq_dbt_marts.mart_order_performance
GROUP BY 1
ORDER BY 1;


-- 10. Cancellation rates by purchase weekday
SELECT
    TO_CHAR(order_purchase_timestamp, 'Day') AS weekday,
    EXTRACT(ISODOW FROM order_purchase_timestamp)::int AS weekday_number,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE order_status = 'canceled') AS canceled_orders,
    ROUND(
        COUNT(*) FILTER (WHERE order_status = 'canceled') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM retailiq_dbt_marts.mart_order_performance
WHERE order_purchase_timestamp IS NOT NULL
GROUP BY 1, 2
ORDER BY weekday_number;


-- 11. Cancellation rates by order item count
WITH order_size_bands AS (
    SELECT
        CASE
            WHEN total_items = 1 THEN '1 item'
            WHEN total_items = 2 THEN '2 items'
            WHEN total_items BETWEEN 3 AND 5 THEN '3-5 items'
            WHEN total_items BETWEEN 6 AND 10 THEN '6-10 items'
            ELSE '11+ items'
        END AS item_count_band,
        CASE
            WHEN total_items = 1 THEN 1
            WHEN total_items = 2 THEN 2
            WHEN total_items BETWEEN 3 AND 5 THEN 3
            WHEN total_items BETWEEN 6 AND 10 THEN 4
            ELSE 5
        END AS band_order,
        order_status
    FROM retailiq_dbt_marts.mart_order_performance
)
SELECT
    item_count_band,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE order_status = 'canceled') AS canceled_orders,
    ROUND(
        COUNT(*) FILTER (WHERE order_status = 'canceled') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM order_size_bands
GROUP BY item_count_band, band_order
ORDER BY band_order;


-- 12. Cancellation rates by product category
-- One row per order-category combination.
-- An order can appear in multiple categories.
WITH order_categories AS (
    SELECT DISTINCT
        order_id,
        COALESCE(
            NULLIF(TRIM(product_category_name_english), ''),
            'Uncategorized'
        ) AS product_category
    FROM retailiq_dbt_intermediate.int_order_items
)
SELECT
    oc.product_category,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE o.order_status = 'canceled') AS canceled_orders,
    ROUND(
        COUNT(*) FILTER (WHERE o.order_status = 'canceled') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM order_categories oc
JOIN retailiq_dbt_marts.mart_order_performance o
    ON oc.order_id = o.order_id
GROUP BY oc.product_category
HAVING COUNT(*) >= 500
ORDER BY cancellation_rate_pct DESC, total_orders DESC;


-- 13. Category data coverage
SELECT
    COUNT(*) AS total_order_items,
    COUNT(DISTINCT order_id) AS distinct_orders,
    COUNT(*) FILTER (
        WHERE product_category_name_english IS NULL
           OR TRIM(product_category_name_english) = ''
    ) AS uncategorized_items,
    COUNT(DISTINCT order_id) FILTER (
        WHERE product_category_name_english IS NULL
           OR TRIM(product_category_name_english) = ''
    ) AS orders_with_uncategorized_items,
    COUNT(*) FILTER (
        WHERE product_category_name_english IS NOT NULL
          AND TRIM(product_category_name_english) <> ''
    ) AS categorized_items
FROM retailiq_dbt_intermediate.int_order_items;
