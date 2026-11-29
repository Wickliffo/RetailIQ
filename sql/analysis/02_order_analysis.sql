
-- =====================================================
-- RetailIQ
-- Batch 5B: Order Analysis
-- Purpose: Analyze order volume and order status.
-- =====================================================


-- 1. Total orders

SELECT
    COUNT(*) AS total_orders
FROM raw.olist_orders_dataset;


-- 2. Orders by status

SELECT
    order_status,
    COUNT(*) AS order_count
FROM raw.olist_orders_dataset
GROUP BY order_status
ORDER BY order_count DESC;


-- 3. Order status percentages

SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_orders
FROM raw.olist_orders_dataset
GROUP BY order_status
ORDER BY order_count DESC;


-- 4. Number of unique customers placing orders

SELECT
    COUNT(DISTINCT customer_id) AS unique_ordering_customers
FROM raw.olist_orders_dataset;


-- 5. Orders with missing approval timestamps

SELECT
    COUNT(*) AS missing_approval_timestamps
FROM raw.olist_orders_dataset
WHERE order_approved_at IS NULL
   OR TRIM(order_approved_at) = '';


-- 6. Orders by purchase date

SELECT
    DATE(order_purchase_timestamp::timestamp) AS purchase_date,
    COUNT(*) AS orders
FROM raw.olist_orders_dataset
GROUP BY DATE(order_purchase_timestamp::timestamp)
ORDER BY purchase_date;


-- 7. Orders by purchase month

SELECT
    DATE_TRUNC(
        'month',
        order_purchase_timestamp::timestamp
    ) AS purchase_month,
    COUNT(*) AS monthly_orders
FROM raw.olist_orders_dataset
GROUP BY purchase_month
ORDER BY purchase_month;


-- 8. Orders by purchase year

SELECT
    EXTRACT(
        YEAR FROM order_purchase_timestamp::timestamp
    ) AS purchase_year,
    COUNT(*) AS annual_orders
FROM raw.olist_orders_dataset
GROUP BY purchase_year
ORDER BY purchase_year;
