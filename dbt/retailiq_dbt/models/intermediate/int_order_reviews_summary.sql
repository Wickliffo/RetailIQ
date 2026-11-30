
-- RetailIQ intermediate model: review summary
--
-- Purpose:
-- Aggregate customer-review records into one record per order.
--
-- Grain:
-- One row per order_id.
--
-- This model supports:
-- - Customer satisfaction analysis
-- - Review-score analysis
-- - Delivery-performance vs satisfaction analysis
-- - Negative-review investigations
--
-- Review classification:
-- Scores 1-2: Negative reviews
-- Score 3: Neutral reviews
-- Scores 4-5: Positive reviews
--
-- These classifications are analytical groupings,
-- not claims about individual customer intent.

SELECT

    -- Order identifier used for aggregation.
    order_id,

    -- Total review records associated with the order.
    COUNT(*) AS review_count,

    -- Average customer rating for the order.
    AVG(review_score) AS avg_review_score,

    -- Lowest score recorded for the order.
    MIN(review_score) AS min_review_score,

    -- Highest score recorded for the order.
    MAX(review_score) AS max_review_score,

    -- Number of reviews classified as negative.
    COUNT(*) FILTER (
        WHERE review_score IN (1, 2)
    ) AS negative_review_count,

    -- Number of reviews classified as neutral.
    COUNT(*) FILTER (
        WHERE review_score = 3
    ) AS neutral_review_count,

    -- Number of reviews classified as positive.
    COUNT(*) FILTER (
        WHERE review_score IN (4, 5)
    ) AS positive_review_count

FROM {{ ref('stg_olist_order_reviews') }}

-- Produces one record per order.
GROUP BY order_id

