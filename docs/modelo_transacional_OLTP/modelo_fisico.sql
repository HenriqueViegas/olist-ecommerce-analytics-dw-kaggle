CREATE TABLE estudos_kaggle_ecommerce.customers (
	customer_id VARCHAR(50) PRIMARY KEY,
	customer_unique_id VARCHAR(50),
	customer_zip_code_prefix INT,
	customer_city VARCHAR(50),
	customer_state CHAR(2)
);

CREATE TABLE estudos_kaggle_ecommerce.geolocation (
	geolocation_sk SERIAL PRIMARY KEY,
	geolocation_zip_code_prefix INT,
	geolocation_lat TEXT,
	geolocation_lng TEXT,
	geolocation_city VARCHAR(50),
	geolocation_state CHAR(2)
);

CREATE TABLE estudos_kaggle_ecommerce.order_items (
	order_item_id INT,
	order_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce.orders(order_id) ON DELETE CASCADE,
	product_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce.products(product_id) ON DELETE CASCADE,
	seller_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce.sellers(seller_id) ON DELETE SET NULL,
	shipping_limit_date TIMESTAMP,
	price DECIMAL (10, 2),
	freight_value DECIMAL (10, 2),
	PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE estudos_kaggle_ecommerce.order_payments (
	order_payments_sk SERIAL PRIMARY KEY,
	order_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce.orders(order_id) ON DELETE CASCADE,
	payment_sequential INT,
	payment_type VARCHAR(20),
	payment_installments INT,
	payment_value DECIMAL (10,2)
);

CREATE TABLE estudos_kaggle_ecommerce.order_reviews (
	review_sk SERIAL PRIMARY KEY,
	review_id VARCHAR(50),
	order_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce.orders(order_id) ON DELETE CASCADE,
	review_score INT,
	review_comment_title TEXT,
	review_comment_message TEXT,
	review_creation_date TIMESTAMP,
	review_answer_timestamp TIMESTAMP
);

CREATE TABLE estudos_kaggle_ecommerce.orders (
	order_id VARCHAR(50) PRIMARY KEY,
	customer_id VARCHAR(50) REFERENCES estudos_kaggle_ecommerce.customers(customer_id) ON DELETE SET NULL,
	order_status VARCHAR(20),
	order_purchase_timestamp TIMESTAMP,
	order_approved_at TIMESTAMP,
	order_delivered_carrier_date TIMESTAMP,
	order_delivered_customer_date TIMESTAMP,
	order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE estudos_kaggle_ecommerce.products (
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

CREATE TABLE estudos_kaggle_ecommerce.sellers (
	seller_id VARCHAR(50) PRIMARY KEY,
	seller_zip_code_prefix INT,
	seller_city VARCHAR(50),
	seller_state CHAR(2)
);


Relacionamentos
Um cliente pode realizar diversos pedidos. Um pedido está relacionado a um cliente
Um cliente vive em um endereço. Um endereço está associado ao cliente.
Um Pedido pode conter diversos itens. Diversos itens podem compor um pedido
Um Pedido por ter diversas formas de pagamento. Diversas formas de pagamento podem estar em um pedido
Um Pedido pode ter diversos reviews. Um review está associado a um pedido.
Diversos itens podem ser vendidos por um vendedor. Diversos vendedores podem vender diversos itens
Uma lista de itens pode conter diversos produtos. Um produto está contido em diversas listas de itens
Um vendedor está alocado em um endereço. Um endereço contem diversos vendedores

	