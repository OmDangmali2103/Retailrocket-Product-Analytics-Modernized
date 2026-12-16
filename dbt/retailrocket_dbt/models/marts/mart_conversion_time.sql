WITH visitor_item_conversion AS (

    SELECT v.visitor_id, v.item_id,
        v.first_view_timestamp_ms AS first_view_timestamp_ms,
        t.first_transaction_timestamp_ms,

        CASE
            WHEN t.first_transaction_timestamp_ms IS NOT NULL
            THEN t.first_transaction_timestamp_ms - v.first_view_timestamp_ms
            ELSE NULL
        END AS conversion_time_ms

    FROM {{ ref('int_visitor_item_first_view') }} v

    LEFT JOIN {{ ref('int_visitor_item_first_transaction') }} t
        ON v.visitor_id = t.visitor_id AND v.item_id = t.item_id

),

conversion_summary AS (

    SELECT
        COUNT(*) AS total_viewed_pairs,

        SUM(
            IFF(conversion_time_ms > 0
                AND conversion_time_ms <= 3600000, 1, 0)
        ) AS converted_within_1_hour,

        SUM(
            IFF(conversion_time_ms > 0
                AND conversion_time_ms <= 86400000, 1, 0)
        ) AS converted_within_24_hours,

        SUM(
            IFF(conversion_time_ms > 0
                AND conversion_time_ms <= 604800000, 1, 0)
        ) AS converted_within_7_days

    FROM visitor_item_conversion

)

SELECT
    total_viewed_pairs,

    converted_within_1_hour,
    ROUND(
        converted_within_1_hour * 100.0
        / NULLIF(total_viewed_pairs, 0), 2
    ) AS conversion_rate_1_hour,

    converted_within_24_hours,
    ROUND(
        converted_within_24_hours * 100.0
        / NULLIF(total_viewed_pairs, 0), 2
    ) AS conversion_rate_24_hours,

    converted_within_7_days,
    ROUND(
        converted_within_7_days * 100.0
        / NULLIF(total_viewed_pairs, 0), 2
    ) AS conversion_rate_7_days

FROM conversion_summary
