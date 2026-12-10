CREATE TABLE estudos_kaggle_ecommerce_dw.dim_customers (
    customer_unique_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(50),
    customer_state CHAR(2)
);

CREATE TABLE estudos_kaggle_ecommerce_dw.dim_geolocation (
    geolocation_sk SERIAL PRIMARY KEY,
    geolocation_zip_code_prefix INT,
    geolocation_lat NUMERIC(12,10),
    geolocation_lng NUMERIC(12,10),
    geolocation_city VARCHAR(50),
    geolocation_state CHAR(2)
);

CREATE TABLE estudos_kaggle_ecommerce_dw.dim_sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INT,
    seller_city VARCHAR(50),
    seller_state CHAR(2)
);

CREATE TABLE estudos_kaggle_ecommerce_dw.dim_products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(50),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

-- Criada ANTES para que a fato_order_payments e fato_order_items possam referenciá-la
CREATE TABLE estudos_kaggle_ecommerce_dw.dim_orders (
    order_id VARCHAR(50) PRIMARY KEY,
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    review_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

CREATE TABLE estudos_kaggle_ecommerce_dw.dim_data (
    complete_date DATE PRIMARY KEY,
    year INT,
    month INT,
    day INT
);

CREATE TABLE estudos_kaggle_ecommerce_dw.fato_order_payments (
    order_payments_sk SERIAL PRIMARY KEY,
    order_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce_dw.dim_orders(order_id) ON DELETE CASCADE,
    payment_sequential INT,
    payment_type VARCHAR(50),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);

CREATE TABLE estudos_kaggle_ecommerce_dw.fato_order_items (
    order_sk SERIAL PRIMARY KEY,
    order_item_id INT,
    customer_unique_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce_dw.dim_customers(customer_unique_id) ON DELETE CASCADE,
    order_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce_dw.dim_orders(order_id) ON DELETE CASCADE,
    product_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce_dw.dim_products(product_id) ON DELETE CASCADE,
    seller_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce_dw.dim_sellers(seller_id) ON DELETE CASCADE,
    shipping_limit_date DATE REFERENCES estudos_kaggle_ecommerce_dw.dim_data(complete_date),
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);