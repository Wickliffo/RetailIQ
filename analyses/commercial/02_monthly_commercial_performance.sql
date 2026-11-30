-- ============================================================
-- RETAILIQ: COMMERCIAL ANALYTICS
-- ANALYSIS 02: MONTHLY COMMERCIAL PERFORMANCE
-- ============================================================

-- BUSINESS QUESTION:
-- How does commercial activity vary over time?

-- GRAIN:
-- One row per purchase month.

-- METRICS:
-- Order volume, delivered orders, cancellations,
-- total order value and average order value.

-- LIMITATION:
-- Monthly patterns alone do not establish seasonality
-- or explain why performance changes.

SELECT
    order_purchase_month,

    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE is_delivered = TRUE
    ) AS delivered_orders,

    COUNT(*) FILTER (
        WHERE is_canceled = TRUE
    ) AS canceled_orders,

    ROUND(
        SUM(total_order_value)::numeric,
        2
    ) AS total_order_value,

    ROUND(
        AVG(total_order_value)::numeric,
        2
    ) AS average_order_value

FROM retailiq_dbt_marts.mart_order_performance

GROUP BY order_purchase_month

ORDER BY order_purchase_month;
