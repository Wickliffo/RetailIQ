
-- RetailIQ intermediate model: order item summary
--
-- Purpose:
-- Aggregate individual order-item records into
-- one business-level record per order.
--
-- Grain:
-- One row per order_id.
--
-- This model supports:
-- - Order-value analysis
-- - Basket-size analysis
-- - Seller concentration analysis
-- - Product-category analysis
-- - Freight analysis
--
-- Financial definitions:
-- total_item_price excludes freight.
-- total_freight_value contains freight only.
-- total_order_value is item price + freight.
--
-- Aggregation occurs before joining this model
-- to other order-level models to prevent fan-out.

SELECT

    -- Grouping key: one record per order.
    order_id,

    -- Number of individual items in the order.
    COUNT(*) AS total_items,

    -- Number of unique products in the order.
    COUNT(DISTINCT product_id) AS total_products,

    -- Number of unique sellers fulfilling the order.
    COUNT(DISTINCT seller_id) AS total_sellers,

    -- Total merchandise value before freight.
    SUM(price) AS total_item_price,

    -- Total freight charges.
    SUM(freight_value) AS total_freight_value,

    -- Combined merchandise and freight value.
    SUM(price + freight_value) AS total_order_value,

    -- Number of unique product categories.
    COUNT(DISTINCT product_category_name)
        AS distinct_categories

FROM {{ ref('int_order_items') }}

-- Ensures aggregation is at order level.
GROUP BY order_id

