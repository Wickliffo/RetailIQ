-- ============================================================
-- RETAILIQ: COMMERCIAL ANALYTICS
-- ANALYSIS 01: ORDER VALUE DISTRIBUTION
-- ============================================================

-- BUSINESS QUESTION:
-- How much do customers typically spend per order?
-- How dispersed are order values?

-- GRAIN:
-- One row per order in the order performance mart.

-- METRICS:
-- Mean, median, minimum, maximum and 90th percentile.

-- LIMITATION:
-- total_order_value is a project-defined commercial measure.
-- It should not automatically be interpreted as accounting revenue.

SELECT
    COUNT(*) AS total_orders,

    ROUND(
        AVG(total_order_value)::numeric,
        2
    ) AS average_order_value,

    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY total_order_value)::numeric,
        2
    ) AS median_order_value,

    ROUND(
        MIN(total_order_value)::numeric,
        2
    ) AS minimum_order_value,

    ROUND(
        MAX(total_order_value)::numeric,
        2
    ) AS maximum_order_value,

    ROUND(
        PERCENTILE_CONT(0.90)
        WITHIN GROUP (ORDER BY total_order_value)::numeric,
        2
    ) AS p90_order_value

FROM retailiq_dbt_marts.mart_order_performance

WHERE total_order_value IS NOT NULL;
