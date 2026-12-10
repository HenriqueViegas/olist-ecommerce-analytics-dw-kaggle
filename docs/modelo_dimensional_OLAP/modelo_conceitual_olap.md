dim_customers
    customer_id PK
    customer_unique_id 
    customer_zip_code_prefix
    customer_city
    customer_state

dim_geolocation ***
    geolocation_sk SK
    geolocation_zip_code_prefix
    geolocation_lat
    geolocation_lng
    geolocation_city
    geolocation_state

dim_sellers
    seller_id PK
    seller_zip_code_prefix
    seller_city
    seller_state

dim_products
    product_id PK
    product_category_name
    product_name_lenght
    product_description_lenght
    product_photos_qty
    product_weight_g
    product_length_cm
    product_height_cm
    product_width_cm

fato_order_payments
    order_payments_sk SK
    order_id 
    payment_sequential
    payment_type
    payment_installments
    payment_value

dim_orders
    order_id PK
    customer_id FK
    order_status
    order_purchase_timestamp
    order_approved_at
    order_delivered_carrier_date
    order_delivered_customer_date
    order_estimated_delivery_date
    review_id  
    review_score
    review_comment_title
    review_comment_message
    review_creation_date
    review_answer_timestamp

fato_order_items
    order_sk SK
    order_item_id 
    order_id FK
    product_id FK
    seller_id FK
    shipping_limit_date (retirar para uma tabela data)
    price
    freight_value

