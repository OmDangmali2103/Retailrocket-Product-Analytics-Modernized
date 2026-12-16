WITH eligible_products AS (

    SELECT
        item_id,
        viewed_pairs,
        cart_pairs,
        purchased_pairs,
        view_to_cart_conversion,
        cart_to_purchase_conversion,
        view_to_purchase_conversion

    FROM {{ ref('mart_product_performance') }}

    WHERE viewed_pairs >= 100
      AND purchased_pairs > 0

),

ranked_products AS (

    SELECT
        item_id,
        viewed_pairs,
        cart_pairs,
        purchased_pairs,
        view_to_cart_conversion,
        cart_to_purchase_conversion,
        view_to_purchase_conversion,

        RANK() OVER (
            ORDER BY purchased_pairs DESC
        ) AS purchase_rank,

        RANK() OVER (
            ORDER BY view_to_purchase_conversion DESC
        ) AS conversion_rank

    FROM eligible_products

)

SELECT *
FROM ranked_products
ORDER BY purchase_rank, item_id