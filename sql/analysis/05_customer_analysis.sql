
-- =====================================================
-- RetailIQ
-- Batch 5E: Customer Analysis
-- Purpose: Analyze ordering behavior.
-- =====================================================


-- 1. Number of unique customer IDs in orders

SELECT
    COUNT(DISTINCT customer_id) AS unique_customers
FROM raw.olist_orders_dataset;


-- 2. Orders per customer ID

SELECT
    customer_id,
    COUNT(*) AS order_count
FROM raw.olist_orders_dataset
GROUP BY customer_id
ORDER BY order_count DESC;


-- 3. Customers with more than one order

SELECT
    customer_id,
    COUNT(*) AS order_count
FROM raw.olist_orders_dataset
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY order_count DESC;


-- 4. Order frequency distribution

WITH customer_order_counts AS (

    SELECT
        customer_id,
        COUNT(*) AS order_count
    FROM raw.olist_orders_dataset
    GROUP BY customer_id

)

SELECT
    order_count,
    COUNT(*) AS customer_count
FROM customer_order_counts
GROUP BY order_count
ORDER BY order_count;


-- 5. Customer repeat-order percentage
-- Based on customer_id within the order table.

WITH customer_order_counts AS (

    SELECT
        customer_id,
        COUNT(*) AS order_count
    FROM raw.olist_orders_dataset
    GROUP BY customer_id

)

SELECT

    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE order_count > 1
    ) AS repeat_ordering_customers,

    ROUND(
        COUNT(*) FILTER (
            WHERE order_count > 1
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_percentage

FROM customer_order_counts;


-- 6. Customers with multiple orders

SELECT
    c.customer_unique_id,
    COUNT(*) AS order_count
FROM raw.olist_orders_dataset o
JOIN raw.olist_customers_dataset c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(*) > 1
ORDER BY order_count DESC;
