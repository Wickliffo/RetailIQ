-- Batch 11.1: Overall delivery performance baseline

SELECT
    COUNT(*) AS confirmed_delivered_orders,
    COUNT(*) FILTER (
        WHERE delivery_outcome = 'on_time_or_early'
    ) AS on_time_or_early_orders,
    COUNT(*) FILTER (
        WHERE delivery_outcome = 'late'
    ) AS late_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE delivery_outcome = 'on_time_or_early'
        ) / NULLIF(COUNT(*), 0), 2
    ) AS on_time_or_early_percentage,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE delivery_outcome = 'late'
        ) / NULLIF(COUNT(*), 0), 2
    ) AS late_delivery_percentage,
    ROUND(AVG(delivery_days)::numeric, 2)
        AS average_delivery_days,
    ROUND(AVG(delivery_delay_days)::numeric, 2)
        AS average_delivery_delay_days
FROM retailiq_dbt_marts.mart_delivery_performance
WHERE is_delivered = TRUE;
