dim_customers
    customer_id VARCHAR PK,
    customer_unique_id VARCHAR,
    customer_zip_code_prefix INT,
    customer_city VARCHAR,
    customer_state CHAR

dim_geolocation 
    geolocation_sk SK,
    geolocation_zip_code_prefix INT,
    geolocation_lat NUMERIC,
    geolocation_lng NUMERIC,
    geolocation_city VARCHAR,
    geolocation_state CHAR

dim_sellers
    seller_id VARCHAR PK,
    seller_zip_code_prefix INT,
    seller_city VARCHAR,
    seller_state CHAR

dim_products
    product_id VARCHAR PK,
    product_category_name VARCHAR,
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT

fato_order_payments
    order_payments_sk SK,
    order_id FK,
    payment_sequential INT,
    payment_type VARCHAR,
    payment_installments INT,
    payment_value DECIMAL

dim_orders
    order_id VARCHAR PK,
    customer_id VARCHAR FK,
    order_status VARCHAR,
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    review_id VARCHAR,
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP

fato_order_items
    order_sk SK
    order_item_id INT,
    order_id VARCHAR FK,
    product_id VARCHAR FK,
    seller_id VARCHAR FK,
    shipping_limit_date TIMESTAMP,
    price DECIMAL,
    freight_value DECIMAL

