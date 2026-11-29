
-- =====================================================
-- RetailIQ
-- Batch 5A: Database Exploration
-- Purpose: Explore structure, volumes and source values.
-- =====================================================


-- 1. Confirm database and schema

SELECT current_database(), current_schema();


-- 2. List tables in the raw schema

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'raw'
ORDER BY table_name;


-- 3. Count records in orders

SELECT COUNT(*) AS total_orders
FROM raw.olist_orders_dataset;


-- 4. Count records in order items

SELECT COUNT(*) AS total_order_items
FROM raw.olist_order_items_dataset;


-- 5. Count records in payments

SELECT COUNT(*) AS total_payment_records
FROM raw.olist_order_payments_dataset;


-- 6. Count customers

SELECT COUNT(*) AS total_customer_records
FROM raw.olist_customers_dataset;


-- 7. Examine order status distribution

SELECT
    order_status,
    COUNT(*) AS order_count
FROM raw.olist_orders_dataset
GROUP BY order_status
ORDER BY order_count DESC;


-- 8. Examine payment types

SELECT
    payment_type,
    COUNT(*) AS payment_records
FROM raw.olist_order_payments_dataset
GROUP BY payment_type
ORDER BY payment_records DESC;


-- 9. Examine review scores

SELECT
    review_score,
    COUNT(*) AS review_records
FROM raw.olist_order_reviews_dataset
GROUP BY review_score
ORDER BY review_score;


-- 10. Examine the structure of an order

SELECT *
FROM raw.olist_orders_dataset
LIMIT 10;


-- 11. Examine an order item

SELECT *
FROM raw.olist_order_items_dataset
LIMIT 10;


-- 12. Examine payment records

SELECT *
FROM raw.olist_order_payments_dataset
LIMIT 10;
