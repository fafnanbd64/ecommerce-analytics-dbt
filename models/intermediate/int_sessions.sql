WITH events AS (
    SELECT * FROM {{ ref('stg_events') }}
),

session_agg AS (
    SELECT
        session_id,
        user_id,
        MIN(occurred_at)                          AS session_start,
        MAX(occurred_at)                          AS session_end,
        DATEDIFF('minute',
            MIN(occurred_at),
            MAX(occurred_at))                     AS session_duration_min,
        COUNT(*)                                  AS total_events,
        COUNT_IF(event_type = 'page_view')        AS page_views,
        COUNT_IF(event_type = 'product_view')     AS product_views,
        COUNT_IF(event_type = 'add_to_cart')      AS add_to_carts,
        COUNT_IF(event_type = 'checkout_start')   AS checkout_starts,
        COUNT_IF(event_type = 'purchase')         AS purchases,
        MAX(CASE WHEN event_type = 'purchase'
            THEN price END)                       AS purchase_value,
        DATE(MIN(occurred_at))                    AS session_date
    FROM events
    GROUP BY session_id, user_id
)

SELECT
    session_id,
    user_id,
    session_start,
    session_end,
    session_duration_min,
    total_events,
    page_views,
    product_views,
    add_to_carts,
    checkout_starts,
    purchases,
    purchase_value,
    session_date,
    CASE WHEN purchases > 0 THEN TRUE ELSE FALSE END AS converted
FROM session_agg