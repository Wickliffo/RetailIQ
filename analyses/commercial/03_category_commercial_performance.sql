-- ============================================================
-- Batch 9.4: Category Commercial Performance
-- Purpose:
--   Evaluate product category contribution to commercial activity.
--
-- Metrics:
--   - Items sold
--   - Distinct orders
--   - Distinct products
--   - Total item price
--   - Total freight value
--   - Total item value
--   - Average item price
--
-- Grain:
--   Aggregated by product category.
-- Source:
--   retailiq_dbt_marts.mart_product_performance
-- ============================================================

SELECT
    COALESCE(product_category_name_english, 'Unknown category') AS category,
    COUNT(*) AS total_items_sold,
    COUNT(DISTINCT order_id) AS distinct_orders,
    COUNT(DISTINCT product_id) AS distinct_products,
    ROUND(SUM(price)::numeric, 2) AS total_item_price,
    ROUND(SUM(freight_value)::numeric, 2) AS total_freight_value,
    ROUND(SUM(item_total_value)::numeric, 2) AS total_item_value,
    ROUND(AVG(price)::numeric, 2) AS average_item_price
FROM retailiq_dbt_marts.mart_product_performance
GROUP BY COALESCE(product_category_name_english, 'Unknown category')
ORDER BY total_item_value DESC;
