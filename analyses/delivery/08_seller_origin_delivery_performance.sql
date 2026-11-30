-- Batch 11.7: Delivery performance by seller-origin state
-- An order involving sellers from multiple states appears in each
-- relevant state group. State-level counts are not additive.

SELECT
    s.seller_state,
    COUNT(DISTINCT d.order_id) AS delivered_orders,
    COUNT(DISTINCT d.order_id) FILTER (
        WHERE d.delivery_outcome = 'late'
    ) AS late_orders,
    ROUND(
        100.0 * COUNT(DISTINCT d.order_id) FILTER (
            WHERE d.delivery_outcome = 'late'
        ) / NULLIF(COUNT(DISTINCT d.order_id), 0), 2
    ) AS late_delivery_percentage,
    ROUND(AVG(d.delivery_days)::numeric, 2)
        AS average_delivery_days,
    COUNT(DISTINCT s.seller_id) AS active_sellers
FROM retailiq_dbt_marts.mart_delivery_performance d
JOIN retailiq_dbt_staging.stg_olist_order_items i
    ON d.order_id = i.order_id
JOIN retailiq_dbt_staging.stg_olist_sellers s
    ON i.seller_id = s.seller_id
WHERE d.is_delivered = TRUE
GROUP BY s.seller_state
ORDER BY late_delivery_percentage DESC;
