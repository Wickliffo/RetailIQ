-- Batch 11.5: Delivery performance by customer destination state

SELECT
    c.customer_state,
    COUNT(*) AS delivered_orders,
    COUNT(*) FILTER (
        WHERE d.delivery_outcome = 'late'
    ) AS late_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE d.delivery_outcome = 'late'
        ) / NULLIF(COUNT(*), 0), 2
    ) AS late_delivery_percentage,
    ROUND(AVG(d.delivery_days)::numeric, 2)
        AS average_delivery_days,
    ROUND(AVG(d.delivery_delay_days)::numeric, 2)
        AS average_estimation_error_days
FROM retailiq_dbt_marts.mart_delivery_performance d
JOIN raw.olist_customers_dataset c
    ON d.customer_id = c.customer_id
WHERE d.is_delivered = TRUE
GROUP BY c.customer_state
ORDER BY late_delivery_percentage DESC;
