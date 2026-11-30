-- RetailIQ staging model: reviews
-- Purpose:
-- Standardize review identifiers, scores and timestamps.

SELECT

    review_id,
    order_id,

    review_score::integer AS review_score,

    NULLIF(
        TRIM(review_comment_title),
        ''
    ) AS review_comment_title,

    NULLIF(
        TRIM(review_comment_message),
        ''
    ) AS review_comment_message,

    NULLIF(
        TRIM(review_creation_date),
        ''
    )::timestamp AS review_creation_date,

    NULLIF(
        TRIM(review_answer_timestamp),
        ''
    )::timestamp AS review_answer_timestamp

FROM {{ source('olist', 'order_reviews') }}
