
-- =====================================================
-- RetailIQ
-- Batch 5F: Product and Seller Analysis
-- Purpose: Analyze item-level and seller-level activity.
-- =====================================================


-- 1. Number of order-item records

SELECT
    COUNT(*) AS total_order_items
FROM raw.olist_order_items_dataset;


-- 2. Unique products appearing in order items

SELECT
    COUNT(DISTINCT product_id) AS unique_products_sold
FROM raw.olist_order_items_dataset;


-- 3. Unique sellers appearing in order items

SELECT
    COUNT(DISTINCT seller_id) AS unique_sellers
FROM raw.olist_order_items_dataset;


-- 4. Item quantity per order

SELECT
    order_id,
    COUNT(*) AS item_records
FROM raw.olist_order_items_dataset
GROUP BY order_id
ORDER BY item_records DESC;


-- 5. Seller activity

SELECT
    seller_id,
    COUNT(*) AS item_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(price::numeric) AS merchandise_value,
    SUM(freight_value::numeric) AS freight_value
FROM raw.olist_order_items_dataset
GROUP BY seller_id
ORDER BY merchandise_value DESC;


-- 6. Product activity

SELECT
    product_id,
    COUNT(*) AS item_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(price::numeric) AS merchandise_value
FROM raw.olist_order_items_dataset
GROUP BY product_id
ORDER BY merchandise_value DESC
LIMIT 20;


-- 7. Average item price by seller

SELECT
    seller_id,
    AVG(price::numeric) AS average_item_price,
    COUNT(*) AS item_records
FROM raw.olist_order_items_dataset
GROUP BY seller_id
ORDER BY average_item_price DESC
LIMIT 20;
