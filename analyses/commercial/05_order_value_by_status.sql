-- PURPOSE:
-- Compare order value across order statuses.
-- Canceled order values are not automatically treated as lost revenue.
-- This is a status-based commercial analysis.

SELECT
    order_status,

    COUNT(*) AS total_orders,

    ROUND(
        SUM(total_order_value),
        2
    ) AS total_order_value,

    ROUND(
        AVG(total_order_value),
        2
    ) AS average_order_value

FROM retailiq_dbt_marts.mart_order_performance

GROUP BY order_status

ORDER BY total_order_value DESC;
