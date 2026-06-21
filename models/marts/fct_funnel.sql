{{ config(materialized='view') }}

WITH events AS (
    SELECT * FROM {{ ref('stg_events') }}
),

daily AS (
    SELECT
        event_date,
        COUNT_IF(event_type = 'page_view')        AS page_views,
        COUNT_IF(event_type = 'product_view')     AS product_views,
        COUNT_IF(event_type = 'add_to_cart')      AS add_to_carts,
        COUNT_IF(event_type = 'checkout_start')   AS checkout_starts,
        COUNT_IF(event_type = 'purchase')         AS purchases,
        SUM(CASE WHEN event_type = 'purchase'
            THEN price ELSE 0 END)                AS revenue
    FROM events
    GROUP BY event_date
)

SELECT
    event_date,
    page_views,
    product_views,
    add_to_carts,
    checkout_starts,
    purchases,
    ROUND(revenue, 2)                                          AS revenue,
    ROUND(product_views  / NULLIF(page_views,0)    * 100, 2) AS page_to_pdp_pct,
    ROUND(add_to_carts   / NULLIF(product_views,0) * 100, 2) AS pdp_to_cart_pct,
    ROUND(purchases      / NULLIF(add_to_carts,0)  * 100, 2) AS cart_to_purchase_pct
FROM daily
ORDER BY event_date