-- Batch 11.4: Delivery performance by purchase month

SELECT
    order_purchase_month AS purchase_month,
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
    ROUND(AVG(delivery_delay_days)::numeric, 2)
        AS average_estimation_error_days
FROM retailiq_dbt_marts.mart_delivery_performance
WHERE is_delivered = TRUE
GROUP BY order_purchase_month
ORDER BY order_purchase_month;
