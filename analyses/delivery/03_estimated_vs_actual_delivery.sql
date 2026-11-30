-- Batch 11.3: Actual delivery compared with estimated delivery

SELECT
    COUNT(*) AS delivered_orders,
    ROUND(AVG(delivery_delay_days)::numeric, 2)
        AS average_estimation_error_days,
    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY delivery_delay_days)::numeric, 2
    ) AS median_estimation_error_days,
    ROUND(
        PERCENTILE_CONT(0.90)
        WITHIN GROUP (ORDER BY delivery_delay_days)::numeric, 2
    ) AS p90_estimation_error_days,
    ROUND(
        PERCENTILE_CONT(0.10)
        WITHIN GROUP (ORDER BY delivery_delay_days)::numeric, 2
    ) AS p10_estimation_error_days,
    COUNT(*) FILTER (
        WHERE delivery_outcome = 'on_time_or_early'
    ) AS delivered_early,
    COUNT(*) FILTER (
        WHERE delivery_delay_days = 0
    ) AS delivered_on_estimated_timestamp,
    COUNT(*) FILTER (
        WHERE delivery_outcome = 'late'
    ) AS delivered_late
FROM retailiq_dbt_marts.mart_delivery_performance
WHERE is_delivered = TRUE
  AND delivery_delay_days IS NOT NULL;
