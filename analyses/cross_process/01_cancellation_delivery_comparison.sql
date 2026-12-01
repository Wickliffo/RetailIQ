-- RetailIQ Batch 14
-- Cross-process comparison: order cancellations and late deliveries
--
-- Dataset: Brazilian Olist public e-commerce dataset
-- Grain: one row per order
--
-- Important population definitions:
-- 1. Cancellation rate denominator: all orders.
-- 2. Late-delivery rate denominator: confirmed deliveries only.
-- 3. Cancelled orders are never treated as completed deliveries.
-- 4. All results are observational and do not establish causality.
--
-- Run in psql:
-- \i analyses/cross_process/01_cancellation_delivery_comparison.sql


-- ============================================================
-- 1. BUILD REPRODUCIBLE ORDER-LEVEL ANALYSIS POPULATION
-- ============================================================

DROP TABLE IF EXISTS batch14_order_outcomes;

CREATE TEMP TABLE batch14_order_outcomes AS
SELECT
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.is_canceled,
    o.total_order_value,

    d.is_delivered,
    d.is_late_delivery,

    c.customer_state

FROM retailiq_dbt_marts.mart_order_performance o

LEFT JOIN retailiq_dbt_marts.mart_delivery_performance d
    ON o.order_id = d.order_id

LEFT JOIN retailiq_dbt_staging.stg_olist_customers c
    ON o.customer_id = c.customer_id;


-- ============================================================
-- 2. POPULATION AND JOIN VALIDATION
-- ============================================================

SELECT
    COUNT(*) AS joined_rows,
    COUNT(DISTINCT order_id) AS distinct_orders,

    COUNT(*) FILTER (
        WHERE is_canceled IS TRUE
    ) AS canceled_orders,

    COUNT(*) FILTER (
        WHERE is_delivered IS TRUE
    ) AS confirmed_deliveries,

    COUNT(*) FILTER (
        WHERE is_delivered IS TRUE
          AND is_late_delivery IS TRUE
    ) AS late_deliveries,

    COUNT(*) FILTER (
        WHERE is_canceled IS TRUE
          AND is_delivered IS TRUE
    ) AS canceled_and_delivered,

    COUNT(*) FILTER (
        WHERE is_canceled IS TRUE
          AND is_late_delivery IS TRUE
    ) AS canceled_and_late,

    COUNT(*) FILTER (
        WHERE is_delivered IS NULL
    ) AS missing_delivery_match

FROM batch14_order_outcomes;


-- ============================================================
-- 3. ORDER STATUS AND DELIVERY OUTCOME CLASSIFICATION
-- ============================================================

SELECT
    order_status,
    is_canceled,
    is_delivered,
    is_late_delivery,
    COUNT(*) AS order_count

FROM batch14_order_outcomes

GROUP BY
    order_status,
    is_canceled,
    is_delivered,
    is_late_delivery

ORDER BY order_count DESC;


-- ============================================================
-- 4. STATE-LEVEL CANCELLATION AND DELIVERY COMPARISON
-- ============================================================

DROP TABLE IF EXISTS batch14_state_outcomes;

CREATE TEMP TABLE batch14_state_outcomes AS
SELECT
    customer_state,

    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE is_canceled IS TRUE
    ) AS canceled_orders,

    COUNT(*) FILTER (
        WHERE is_delivered IS TRUE
    ) AS confirmed_deliveries,

    COUNT(*) FILTER (
        WHERE is_delivered IS TRUE
          AND is_late_delivery IS TRUE
    ) AS late_deliveries,

    100.0 * COUNT(*) FILTER (
        WHERE is_canceled IS TRUE
    ) / NULLIF(COUNT(*), 0) AS cancellation_rate_pct,

    100.0 * COUNT(*) FILTER (
        WHERE is_delivered IS TRUE
          AND is_late_delivery IS TRUE
    ) / NULLIF(
        COUNT(*) FILTER (WHERE is_delivered IS TRUE),
        0
    ) AS late_delivery_rate_pct

FROM batch14_order_outcomes

WHERE customer_state IS NOT NULL

GROUP BY customer_state;


-- Display eligible states.
-- Both denominators must contain at least 200 observations.

SELECT
    customer_state,
    total_orders,
    canceled_orders,
    ROUND(cancellation_rate_pct::numeric, 2)
        AS cancellation_rate_pct,
    confirmed_deliveries,
    late_deliveries,
    ROUND(late_delivery_rate_pct::numeric, 2)
        AS late_delivery_rate_pct

FROM batch14_state_outcomes

WHERE total_orders >= 200
  AND confirmed_deliveries >= 200

ORDER BY late_delivery_rate_pct DESC;


-- State-level Spearman rank correlation.
-- RANK() is used to preserve consistency with the original
-- Batch 14 state-level calculation.

WITH eligible_states AS (
    SELECT
        customer_state,
        cancellation_rate_pct,
        late_delivery_rate_pct
    FROM batch14_state_outcomes
    WHERE total_orders >= 200
      AND confirmed_deliveries >= 200
),
ranked_states AS (
    SELECT
        RANK() OVER (
            ORDER BY cancellation_rate_pct
        )::double precision AS cancellation_rank,

        RANK() OVER (
            ORDER BY late_delivery_rate_pct
        )::double precision AS late_delivery_rank

    FROM eligible_states
)
SELECT
    COUNT(*) AS eligible_states,

    ROUND(
        CORR(
            cancellation_rank,
            late_delivery_rank
        )::numeric,
        4
    ) AS state_level_spearman

FROM ranked_states;


-- ============================================================
-- 5. MONTHLY CANCELLATION AND DELIVERY OUTCOMES
-- ============================================================

DROP TABLE IF EXISTS batch14_monthly_outcomes;

CREATE TEMP TABLE batch14_monthly_outcomes AS
SELECT
    DATE_TRUNC(
        'month',
        order_purchase_timestamp
    )::date AS purchase_month,

    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE is_canceled IS TRUE
    ) AS canceled_orders,

    COUNT(*) FILTER (
        WHERE is_delivered IS TRUE
    ) AS confirmed_deliveries,

    COUNT(*) FILTER (
        WHERE is_delivered IS TRUE
          AND is_late_delivery IS TRUE
    ) AS late_deliveries

FROM batch14_order_outcomes

WHERE order_purchase_timestamp IS NOT NULL

GROUP BY 1;


-- Monthly rates, with separate denominators.

DROP TABLE IF EXISTS batch14_monthly_rates;

CREATE TEMP TABLE batch14_monthly_rates AS
SELECT
    purchase_month,
    total_orders,
    canceled_orders,
    confirmed_deliveries,
    late_deliveries,

    100.0 * canceled_orders
        / NULLIF(total_orders, 0)
        AS cancellation_rate_pct,

    100.0 * late_deliveries
        / NULLIF(confirmed_deliveries, 0)
        AS late_delivery_rate_pct

FROM batch14_monthly_outcomes;


-- Display monthly outcomes, including small boundary cohorts.

SELECT
    purchase_month,
    total_orders,
    canceled_orders,
    ROUND(cancellation_rate_pct::numeric, 2)
        AS cancellation_rate_pct,
    confirmed_deliveries,
    late_deliveries,
    ROUND(late_delivery_rate_pct::numeric, 2)
        AS late_delivery_rate_pct

FROM batch14_monthly_rates

ORDER BY purchase_month;


-- ============================================================
-- 6. MONTHLY CROSS-PROCESS CORRELATION
-- ============================================================

-- First calculation: months with at least one confirmed delivery.
-- This includes small boundary cohorts and is therefore sensitive
-- to extreme rates based on very small denominators.

WITH eligible_months AS (
    SELECT
        purchase_month,
        cancellation_rate_pct,
        late_delivery_rate_pct
    FROM batch14_monthly_rates
    WHERE confirmed_deliveries > 0
),
ranked_months AS (
    SELECT
        RANK() OVER (
            ORDER BY cancellation_rate_pct
        )::double precision AS cancellation_rank,

        RANK() OVER (
            ORDER BY late_delivery_rate_pct
        )::double precision AS late_delivery_rank

    FROM eligible_months
)
SELECT
    COUNT(*) AS eligible_months,

    ROUND(
        CORR(
            cancellation_rank,
            late_delivery_rank
        )::numeric,
        4
    ) AS monthly_spearman

FROM ranked_months;


-- Primary sensitivity analysis:
-- require at least 200 total orders and 200 confirmed deliveries.

WITH eligible_months AS (
    SELECT
        purchase_month,
        cancellation_rate_pct,
        late_delivery_rate_pct
    FROM batch14_monthly_rates
    WHERE total_orders >= 200
      AND confirmed_deliveries >= 200
),
ranked_months AS (
    SELECT
        RANK() OVER (
            ORDER BY cancellation_rate_pct
        )::double precision AS cancellation_rank,

        RANK() OVER (
            ORDER BY late_delivery_rate_pct
        )::double precision AS late_delivery_rank

    FROM eligible_months
)
SELECT
    COUNT(*) AS eligible_months,

    ROUND(
        CORR(
            cancellation_rank,
            late_delivery_rank
        )::numeric,
        4
    ) AS monthly_spearman

FROM ranked_months;


-- Pearson correlation on the same eligible monthly observations.

WITH eligible_months AS (
    SELECT
        cancellation_rate_pct,
        late_delivery_rate_pct
    FROM batch14_monthly_rates
    WHERE total_orders >= 200
      AND confirmed_deliveries >= 200
)
SELECT
    COUNT(*) AS eligible_months,

    ROUND(
        CORR(
            cancellation_rate_pct,
            late_delivery_rate_pct
        )::numeric,
        4
    ) AS monthly_pearson

FROM eligible_months;


-- ============================================================
-- 7. TEMPORAL RANK CORRELATIONS
-- ============================================================

-- Measures whether the ranks of each monthly outcome tend to
-- increase or decrease with chronological month order.

WITH eligible_months AS (
    SELECT
        purchase_month,
        cancellation_rate_pct,
        late_delivery_rate_pct
    FROM batch14_monthly_rates
    WHERE total_orders >= 200
      AND confirmed_deliveries >= 200
),
ranked AS (
    SELECT
        ROW_NUMBER() OVER (
            ORDER BY purchase_month
        )::double precision AS month_index,

        RANK() OVER (
            ORDER BY cancellation_rate_pct
        )::double precision AS cancellation_rank,

        RANK() OVER (
            ORDER BY late_delivery_rate_pct
        )::double precision AS late_delivery_rank

    FROM eligible_months
)
SELECT
    COUNT(*) AS eligible_months,

    ROUND(
        CORR(
            month_index,
            cancellation_rank
        )::numeric,
        4
    ) AS cancellation_time_spearman,

    ROUND(
        CORR(
            month_index,
            late_delivery_rank
        )::numeric,
        4
    ) AS late_delivery_time_spearman

FROM ranked;


-- ============================================================
-- 8. PARTIAL SPEARMAN CORRELATION CONTROLLING FOR TIME
-- ============================================================

-- Spearman correlation is calculated as Pearson correlation
-- between average ranks.
--
-- Each outcome's ranks are separately regressed on chronological
-- month index. The correlation between residuals is the partial
-- rank correlation controlling for the linear time component.

WITH eligible_months AS (
    SELECT
        purchase_month,
        cancellation_rate_pct,
        late_delivery_rate_pct
    FROM batch14_monthly_rates
    WHERE total_orders >= 200
      AND confirmed_deliveries >= 200
),
ranked AS (
    SELECT
        ROW_NUMBER() OVER (
            ORDER BY purchase_month
        )::double precision AS month_index,

        (
            RANK() OVER (
                ORDER BY cancellation_rate_pct
            )
            +
            (
                COUNT(*) OVER (
                    PARTITION BY cancellation_rate_pct
                ) - 1
            ) / 2.0
        )::double precision AS cancellation_rank,

        (
            RANK() OVER (
                ORDER BY late_delivery_rate_pct
            )
            +
            (
                COUNT(*) OVER (
                    PARTITION BY late_delivery_rate_pct
                ) - 1
            ) / 2.0
        )::double precision AS late_delivery_rank

    FROM eligible_months
),
regression_parameters AS (
    SELECT
        REGR_SLOPE(
            cancellation_rank,
            month_index
        ) AS cancellation_slope,

        REGR_INTERCEPT(
            cancellation_rank,
            month_index
        ) AS cancellation_intercept,

        REGR_SLOPE(
            late_delivery_rank,
            month_index
        ) AS late_slope,

        REGR_INTERCEPT(
            late_delivery_rank,
            month_index
        ) AS late_intercept

    FROM ranked
),
residuals AS (
    SELECT
        r.cancellation_rank
        - (
            p.cancellation_intercept
            + p.cancellation_slope * r.month_index
        ) AS cancellation_residual,

        r.late_delivery_rank
        - (
            p.late_intercept
            + p.late_slope * r.month_index
        ) AS late_residual

    FROM ranked r
    CROSS JOIN regression_parameters p
)
SELECT
    COUNT(*) AS eligible_months,

    ROUND(
        CORR(
            cancellation_residual,
            late_residual
        )::numeric,
        4
    ) AS partial_spearman_controlling_for_time

FROM residuals;


-- ============================================================
-- END OF BATCH 14 SQL ANALYSIS
-- ============================================================
