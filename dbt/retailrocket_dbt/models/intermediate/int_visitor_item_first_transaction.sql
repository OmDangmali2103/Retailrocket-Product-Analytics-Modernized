WITH int_first_transaction AS (

    SELECT s.visitor_id, s.item_id, c.first_cart_timestamp_ms, MIN(s.event_timestamp_ms) AS first_transaction_timestamp_ms
    FROM {{ ref('stg_events') }} s
    join {{ ref('int_visitor_item_first_cart') }} c
    on s.visitor_id = c.visitor_id AND s.item_id = c.item_id
    where s.event = 'transaction' and s.event_timestamp_ms > c.first_cart_timestamp_ms
    GROUP BY s.visitor_id, s.item_id, c.first_cart_timestamp_ms
    
)

SELECT
    visitor_id, item_id, first_cart_timestamp_ms, first_transaction_timestamp_ms,
    TO_TIMESTAMP_NTZ(first_cart_timestamp_ms, 3) AS first_cart_timestamp,
    TO_TIMESTAMP_NTZ(first_transaction_timestamp_ms, 3) AS first_transaction_timestamp

from int_first_transaction