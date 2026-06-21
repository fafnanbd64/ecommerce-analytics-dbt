{{ config(materialized='view') }}

WITH events AS (
    SELECT * FROM {{ ref('stg_events') }}
)

SELECT
    product_id,
    product_name,
    category,
    price,
    COUNT_IF(event_type = 'product_view')  AS product_views,
    COUNT_IF(event_type = 'add_to_cart')   AS add_to_carts,
    COUNT_IF(event_type = 'purchase')      AS purchases,
    SUM(CASE WHEN event_type = 'purchase'
        THEN price ELSE 0 END)             AS total_revenue,
    ROUND(
        COUNT_IF(event_type = 'purchase') /
        NULLIF(COUNT_IF(event_type = 'product_view'), 0) * 100
    , 2)                                   AS view_to_purchase_pct
FROM events
WHERE event_type IN ('product_view','add_to_cart','purchase')
GROUP BY product_id, product_name, category, price
ORDER BY total_revenue DESC