WITH int_first_cart AS (

    SELECT s.visitor_id, s.item_id, i.first_view_timestamp_ms, MIN(s.event_timestamp_ms) AS first_cart_timestamp_ms
    FROM {{ ref('stg_events') }} s
    join {{ ref('int_visitor_item_first_view') }} i
    on s.visitor_id = i.visitor_id AND s.item_id = i.item_id
    where s.event = 'addtocart' and s.event_timestamp_ms > i.first_view_timestamp_ms
    GROUP BY s.visitor_id, s.item_id, i.first_view_timestamp_ms
    
)

SELECT
    visitor_id, item_id, first_view_timestamp_ms, first_cart_timestamp_ms,
    TO_TIMESTAMP_NTZ(first_view_timestamp_ms, 3) AS first_view_timestamp,
    TO_TIMESTAMP_NTZ(first_cart_timestamp_ms, 3) AS first_cart_timestamp

from int_first_cart