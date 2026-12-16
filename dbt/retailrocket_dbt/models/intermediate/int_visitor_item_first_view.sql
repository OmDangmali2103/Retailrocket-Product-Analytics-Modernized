WITH int_first_views AS (

    SELECT visitor_id, item_id, MIN(event_timestamp_ms) AS first_view_timestamp_ms
    FROM {{ ref('stg_events') }}
    where event = 'view'
    GROUP BY visitor_id, item_id
    
)

SELECT
    visitor_id, item_id,first_view_timestamp_ms,
    TO_TIMESTAMP_NTZ(first_view_timestamp_ms, 3) AS first_view_timestamp

from int_first_views