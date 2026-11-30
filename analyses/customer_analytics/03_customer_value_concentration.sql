-- RetailIQ — Batch 10.3
-- Customer value concentration
-- Population: delivered orders
-- Grain: one row per unique customer

WITH customer_value AS (
    SELECT
        c.customer_unique_id,
        SUM(o.total_order_value) AS customer_order_value
    FROM retailiq_dbt_marts.mart_order_performance AS o
    JOIN raw.olist_customers_dataset AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

ranked_customers AS (
    SELECT
        customer_unique_id,
        customer_order_value,
        ROW_NUMBER() OVER (
            ORDER BY customer_order_value DESC,
                     customer_unique_id
        ) AS customer_rank,
        COUNT(*) OVER () AS total_customers,
        SUM(customer_order_value) OVER () AS total_value
    FROM customer_value
),

concentration AS (
    SELECT
        'Top 1%' AS customer_group,
        COUNT(*) FILTER (
            WHERE customer_rank <= CEIL(total_customers * 0.01)
        ) AS customers,
        SUM(customer_order_value) FILTER (
            WHERE customer_rank <= CEIL(total_customers * 0.01)
        ) AS group_order_value,
        MAX(total_customers) AS total_customers,
        MAX(total_value) AS total_value
    FROM ranked_customers

    UNION ALL

    SELECT
        'Top 5%',
        COUNT(*) FILTER (
            WHERE customer_rank <= CEIL(total_customers * 0.05)
        ),
        SUM(customer_order_value) FILTER (
            WHERE customer_rank <= CEIL(total_customers * 0.05)
        ),
        MAX(total_customers),
        MAX(total_value)
    FROM ranked_customers

    UNION ALL

    SELECT
        'Top 10%',
        COUNT(*) FILTER (
            WHERE customer_rank <= CEIL(total_customers * 0.10)
        ),
        SUM(customer_order_value) FILTER (
            WHERE customer_rank <= CEIL(total_customers * 0.10)
        ),
        MAX(total_customers),
        MAX(total_value)
    FROM ranked_customers

    UNION ALL

    SELECT
        'Top 20%',
        COUNT(*) FILTER (
            WHERE customer_rank <= CEIL(total_customers * 0.20)
        ),
        SUM(customer_order_value) FILTER (
            WHERE customer_rank <= CEIL(total_customers * 0.20)
        ),
        MAX(total_customers),
        MAX(total_value)
    FROM ranked_customers

    UNION ALL

    SELECT
        'Top 50%',
        COUNT(*) FILTER (
            WHERE customer_rank <= CEIL(total_customers * 0.50)
        ),
        SUM(customer_order_value) FILTER (
            WHERE customer_rank <= CEIL(total_customers * 0.50)
        ),
        MAX(total_customers),
        MAX(total_value)
    FROM ranked_customers
)

SELECT
    customer_group,
    customers,
    ROUND(group_order_value::numeric, 2) AS group_order_value,
    ROUND(
        (group_order_value / total_value * 100)::numeric,
        2
    ) AS percentage_of_total_order_value,
    ROUND(
        (customers::numeric / total_customers * 100),
        2
    ) AS percentage_of_customers
FROM concentration
ORDER BY
    CASE customer_group
        WHEN 'Top 1%' THEN 1
        WHEN 'Top 5%' THEN 2
        WHEN 'Top 10%' THEN 3
        WHEN 'Top 20%' THEN 4
        WHEN 'Top 50%' THEN 5
    END;
