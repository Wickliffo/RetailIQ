-- Batch 11.7: Delivery performance by number of sellers per order

SELECT
    CASE
        WHEN total_sellers = 1 THEN 'Single seller'
        WHEN total_sellers > 1 THEN 'Multiple sellers'
        ELSE 'Unknown'
    END AS seller_group,
    COUNT(*) AS delivered_orders,
    COUNT(*) FILTER (
        WHERE delivery_outcome = 'late'
    ) AS late_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE delivery_outcome = 'late'
        ) / NULLIF(COUNT(*), 0), 2
    ) AS late_delivery_percentage,
    ROUND(AVG(delivery_days)::numeric, 2)
        AS average_delivery_days,
    ROUND(AVG(total_freight_value)::numeric, 2)
        AS average_freight_value
FROM retailiq_dbt_marts.mart_delivery_performance
WHERE is_delivered = TRUE
GROUP BY seller_group
ORDER BY seller_group;
