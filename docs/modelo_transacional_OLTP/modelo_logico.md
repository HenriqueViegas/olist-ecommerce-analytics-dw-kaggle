customers
	customer_id VARCHAR PK,
	customer_unique_id VARCHAR,
	customer_zip_code_prefix INT,
	customer_city VARCHAR,
	customer_state CHAR


geolocation
	geolocation_sk SK,
	geolocation_zip_code_prefix INT,
	geolocation_lat NUMERIC,
	geolocation_lng NUMERIC,
	geolocation_city VARCHAR,
	geolocation_state CHAR


order_items
	order_id FK,
	order_item_id INT,
	product_id FK,
	seller_id FK,
	shipping_limit_date TIMESTAMP,
	price DECIMAL,
	freight_value DECIMAL


order_payments
	order_payments_sk SK,
	order_id FK,
	payment_sequential INT,
	payment_type VARCHAR,
	payment_installments INT,
	payment_value DECIMAL


order_reviews
	review_id VARCHAR PK,
	order_id FK,
	review_score INT,
	review_comment_title TEXT,
	review_comment_message TEXT,
	review_creation_date TIMESTAMP,
	review_answer_timestamp TIMESTAMP


orders
	order_id VARCHAR PK,
	customer_id VARCHAR FK,
	order_status VARCHAR,
	order_purchase_timestamp TIMESTAMP,
	order_approved_at TIMESTAMP,
	order_delivered_carrier_date TIMESTAMP,
	order_delivered_customer_date TIMESTAMP,
	order_estimated_delivery_date TIMESTAMP


products
	product_id VARCHAR PK,
	product_category_name VARCHAR,
	product_name_lenght INT,
	product_description_lenght INT,
	product_photos_qty INT,
	product_weight_g INT,
	product_length_cm INT,
	product_height_cm INT,
	product_width_cm INT

sellers
	seller_id VARCHAR PK,
	seller_zip_code_prefix INT,
	seller_city VARCHAR,
	seller_state CHAR


Relacionamentos
Um cliente pode realizar diversos pedidos. Um pedido está relacionado a um cliente
Um cliente vive em um endereço. Um endereço está associado ao cliente.
Um Pedido pode conter diversos itens. Diversos itens podem compor um pedido
Um Pedido por ter diversas formas de pagamento. Diversas formas de pagamento podem estar em um pedido
Um Pedido pode ter diversos reviews. Um review está associado a um pedido.
Diversos itens podem ser vendidos por um vendedor. Diversos vendedores podem vender diversos itens
Uma lista de itens pode conter diversos produtos. Um produto está contido em diversas listas de itens
Um vendedor está alocado em um endereço. Um endereço contem diversos vendedores

	
