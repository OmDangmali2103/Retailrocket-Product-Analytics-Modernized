with View_count as (
    select count(*) as viewed_pairs
    from {{ ref('int_visitor_item_first_view') }} v
    
),

Cart_count as (
    select count(*) as cart_pairs
    from {{ ref('int_visitor_item_first_cart') }} c
),

Purchase_count as (
    select count(*) as purchase_pairs
    from {{ ref('int_visitor_item_first_transaction') }} t
)




select viewed_pairs, cart_pairs, purchase_pairs, 
        (round((cart_pairs/nullif(viewed_pairs, 0))*100, 2)) as view_to_cart_conversion, 
        (round((purchase_pairs/nullif(cart_pairs, 0))*100, 2)) as cart_to_purchase_conversion, 
        (round((purchase_pairs/nullif(viewed_pairs, 0))*100, 2)) as view_to_purchase_conversion
from View_count, Cart_count, Purchase_count