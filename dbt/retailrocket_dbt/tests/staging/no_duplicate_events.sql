
SELECT
    event_timestamp_ms,
    visitor_id,
    event,
    item_id,
    transaction_id,
    COUNT(*) AS duplicate_count

FROM {{ ref('stg_events') }}

GROUP BY
    event_timestamp_ms,
    visitor_id,
    event,
    item_id,
    transaction_id

HAVING COUNT(*) > 1
