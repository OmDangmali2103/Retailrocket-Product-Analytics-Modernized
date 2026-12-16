
WITH view_counts AS (

    SELECT
        item_id,
        COUNT(*) AS viewed_pairs
    FROM {{ ref('int_visitor_item_first_view') }}
    GROUP BY item_id

),

cart_counts AS (

    SELECT
        item_id,
        COUNT(*) AS cart_pairs
    FROM {{ ref('int_visitor_item_first_cart') }}
    GROUP BY item_id

),

purchase_counts AS (

    SELECT
        item_id,
        COUNT(*) AS purchased_pairs
    FROM {{ ref('int_visitor_item_first_transaction') }}
    GROUP BY item_id

),

product_performance AS (

    SELECT
        vc.item_id,
        vc.viewed_pairs,
        COALESCE(cc.cart_pairs, 0) AS cart_pairs,
        COALESCE(pc.purchased_pairs, 0) AS purchased_pairs

    FROM view_counts vc

    LEFT JOIN cart_counts cc
        ON vc.item_id = cc.item_id

    LEFT JOIN purchase_counts pc
        ON vc.item_id = pc.item_id

)

SELECT
    item_id,
    viewed_pairs,
    cart_pairs,
    purchased_pairs,

    ROUND(
        cart_pairs * 100.0 / NULLIF(viewed_pairs, 0), 2
    ) AS view_to_cart_conversion,

    ROUND(
        purchased_pairs * 100.0 / NULLIF(cart_pairs, 0), 2
    ) AS cart_to_purchase_conversion,

    ROUND(
        purchased_pairs * 100.0 / NULLIF(viewed_pairs, 0), 2
    ) AS view_to_purchase_conversion

FROM product_performance
