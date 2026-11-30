-- Batch 11.6: Freight value compared with delivery outcomes

SELECT
    delivery_outcome,
    COUNT(*) AS delivered_orders,
    ROUND(AVG(total_freight_value)::numeric, 2)
        AS average_freight_value,
    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY total_freight_value)::numeric, 2
    ) AS median_freight_value,
    ROUND(AVG(delivery_days)::numeric, 2)
        AS average_delivery_days,
    ROUND(AVG(delivery_delay_days)::numeric, 2)
        AS average_delivery_delay_days
FROM retailiq_dbt_marts.mart_delivery_performance
WHERE is_delivered = TRUE
  AND total_freight_value IS NOT NULL
GROUP BY delivery_outcome
ORDER BY delivery_outcome;
