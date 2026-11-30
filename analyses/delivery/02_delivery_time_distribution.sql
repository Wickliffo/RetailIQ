-- Batch 11.2: Distribution of confirmed delivery durations

SELECT
    COUNT(*) AS delivered_orders,
    ROUND(MIN(delivery_days)::numeric, 2)
        AS minimum_delivery_days,
    ROUND(AVG(delivery_days)::numeric, 2)
        AS average_delivery_days,
    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY delivery_days)::numeric, 2
    ) AS median_delivery_days,
    ROUND(
        PERCENTILE_CONT(0.75)
        WITHIN GROUP (ORDER BY delivery_days)::numeric, 2
    ) AS p75_delivery_days,
    ROUND(
        PERCENTILE_CONT(0.90)
        WITHIN GROUP (ORDER BY delivery_days)::numeric, 2
    ) AS p90_delivery_days,
    ROUND(
        PERCENTILE_CONT(0.95)
        WITHIN GROUP (ORDER BY delivery_days)::numeric, 2
    ) AS p95_delivery_days,
    ROUND(MAX(delivery_days)::numeric, 2)
        AS maximum_delivery_days
FROM retailiq_dbt_marts.mart_delivery_performance
WHERE is_delivered = TRUE
  AND delivery_days IS NOT NULL;
