--dimensão customers
INSERT INTO estudos_kaggle_ecommerce_dw.dim_customers (
    customer_unique_id, customer_id, customer_zip_code_prefix, customer_city, customer_state
)
SELECT DISTINCT 
    customer_unique_id, customer_id, customer_zip_code_prefix, customer_city, customer_state
FROM estudos_kaggle_ecommerce.customers
ON CONFLICT (customer_unique_id) DO NOTHING;

--dimensão sellers
INSERT INTO estudos_kaggle_ecommerce_dw.dim_sellers (
    seller_id, seller_zip_code_prefix, seller_city, seller_state
)
SELECT DISTINCT 
    seller_id, seller_zip_code_prefix, seller_city, seller_state
FROM estudos_kaggle_ecommerce.sellers
ON CONFLICT (seller_id) DO NOTHING;

--dimensão products
INSERT INTO estudos_kaggle_ecommerce_dw.dim_products (
    product_id, product_category_name, product_name_lenght, product_description_lenght, 
    product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm
)
SELECT DISTINCT 
    product_id, product_category_name, product_name_lenght, product_description_lenght, 
    product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm
FROM estudos_kaggle_ecommerce.products
ON CONFLICT (product_id) DO NOTHING;

--dimensão geolocation
INSERT INTO estudos_kaggle_ecommerce_dw.dim_geolocation (
    geolocation_zip_code_prefix, 
    geolocation_lat, 
    geolocation_lng, 
    geolocation_city, 
    geolocation_state
)
SELECT DISTINCT 
    geolocation_zip_code_prefix, 
    REPLACE(geolocation_lat, ',', '.')::NUMERIC(12,10), -- Converte a vírgula para ponto e transforma em número
    REPLACE(geolocation_lng, ',', '.')::NUMERIC(12,10), -- Converte a vírgula para ponto e transforma em número
    geolocation_city, 
    geolocation_state
FROM estudos_kaggle_ecommerce.geolocation
ON CONFLICT DO NOTHING;

--dimensão order e review unidas
INSERT INTO estudos_kaggle_ecommerce_dw.dim_orders (
    order_id, order_status, order_purchase_timestamp, 
    order_approved_at, order_delivered_carrier_date, order_delivered_customer_date, 
    order_estimated_delivery_date, review_id, review_score, 
    review_comment_title, review_comment_message, review_creation_date, review_answer_timestamp
)
WITH ranked_reviews AS (
    SELECT 
        review_id, order_id, review_score, review_comment_title, 
        review_comment_message, review_creation_date, review_answer_timestamp,
        ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC) as rn
    FROM estudos_kaggle_ecommerce.order_reviews
)
SELECT 
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    r.review_id,
    r.review_score,
    r.review_comment_title,
    r.review_comment_message,
    r.review_creation_date,
    r.review_answer_timestamp
FROM estudos_kaggle_ecommerce.orders o
LEFT JOIN ranked_reviews r ON o.order_id = r.order_id AND r.rn = 1
ON CONFLICT (order_id) DO NOTHING;

--dimensão data
INSERT INTO estudos_kaggle_ecommerce_dw.dim_data (complete_date, year, month, day)
SELECT DISTINCT 
    d::date AS complete_date,
    EXTRACT(YEAR FROM d)::INT AS year,
    EXTRACT(MONTH FROM d)::INT AS month,
    EXTRACT(DAY FROM d)::INT AS day
FROM generate_series(
    '2016-01-01'::timestamp, 
    '2020-12-31'::timestamp, 
    interval '1 day'
) t(d)
ON CONFLICT (complete_date) DO NOTHING;

--fato order_payments
INSERT INTO estudos_kaggle_ecommerce_dw.fato_order_payments (
    order_id, payment_sequential, payment_type, payment_installments, payment_value
)
SELECT 
    order_id, payment_sequential, payment_type, payment_installments, payment_value
FROM estudos_kaggle_ecommerce.order_payments;

--fato order_items
INSERT INTO estudos_kaggle_ecommerce_dw.fato_order_items (
    order_item_id, customer_unique_id, order_id, product_id, seller_id, shipping_limit_date, price, freight_value
)
SELECT 
    oi.order_item_id, 
    c.customer_unique_id, -- Resgatado através da tabela orders e customers
    oi.order_id, 
    oi.product_id, 
    oi.seller_id, 
    oi.shipping_limit_date::date, 
    oi.price, 
    oi.freight_value
FROM estudos_kaggle_ecommerce.order_items oi
JOIN estudos_kaggle_ecommerce.orders o ON oi.order_id = o.order_id
JOIN estudos_kaggle_ecommerce.customers c ON o.customer_id = c.customer_id;

