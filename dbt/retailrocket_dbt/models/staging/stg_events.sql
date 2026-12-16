
WITH source_events AS (

    SELECT
        TIMESTAMP AS event_timestamp_ms,
        VISITORID AS visitor_id,
        EVENT AS event,
        ITEMID AS item_id,
        TRANSACTIONID AS transaction_id

    FROM {{ source('retailrocket_landing', 'EVENTS_RAW') }}

),

deduplicated_events AS (

    SELECT
        event_timestamp_ms,
        visitor_id,
        event,
        item_id,
        transaction_id

    FROM source_events

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY
            event_timestamp_ms,
            visitor_id,
            event,
            item_id,
            transaction_id
        ORDER BY event_timestamp_ms
    ) = 1

)

SELECT
    event_timestamp_ms,

    TO_TIMESTAMP_NTZ(
        event_timestamp_ms,
        3
    ) AS event_timestamp,

    visitor_id,
    event,
    item_id,
    transaction_id

FROM deduplicated_events
