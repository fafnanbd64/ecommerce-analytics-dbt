WITH source AS (
    SELECT * FROM {{ source('raw', 'raw_events') }}
),

renamed AS (
    SELECT
        event_id,
        session_id,
        user_id,
        LOWER(TRIM(event_type))  AS event_type,
        product_id,
        product_name,
        LOWER(TRIM(category))    AS category,
        price::FLOAT             AS price,
        page_url,
        occurred_at::TIMESTAMP   AS occurred_at,
        DATE(occurred_at)        AS event_date
    FROM source
    WHERE event_id IS NOT NULL
)

SELECT * FROM renamed