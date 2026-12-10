customers
	customer_id PK
	customer_unique_id
	customer_zip_code_prefix
	customer_city
	customer_state

order_items
	order_item_id 
	order_id 
	product_id 
	seller_id 
	shipping_limit_date
	price
	freight_value

order_payments
	order_payments_id PK (criada)
	order_id 
	payment_sequential
	payment_type
	payment_installments
	payment_value

order_reviews
	review_id PK
	order_id 
	review_score
	review_comment_title
	review_comment_message
	review_creation_date
	review_answer_timestamp

orders
	order_id PK
	customer_id
	order_status
	order_purchase_timestamp
	order_approved_at
	order_delivered_carrier_date
	order_delivered_customer_date
	order_estimated_delivery_date

products
	product_id PK
	product_category_name
	product_name_lenght
	product_description_lenght
	product_photos_qty
	product_weight_g
	product_length_cm
	product_height_cm
	product_width_cm

sellers
	seller_id PK
	seller_zip_code_prefix
	seller_city
	seller_state

geolocation
	geolocation_id PK (criada)
	geolocation_zip_code_prefix
	geolocation_lat
	geolocation_lng
	geolocation_city
	geolocation_state

Relacionamentos
Um cliente pode realizar diversos pedidos. Um pedido está relacionado a um cliente
Um cliente vive em um endereço. Um endereço está associado ao cliente.
Um Pedido pode conter diversos itens. Diversos itens podem compor um pedido
Um Pedido por ter diversas formas de pagamento. Diversas formas de pagamento podem estar em um pedido
Um Pedido pode ter diversos reviews. Um review está associado a um pedido.
Diversos itens podem ser vendidos por um vendedor. Diversos vendedores podem vender diversos itens
Uma lista de itens pode conter diversos produtos. Um produto está contido em diversas listas de itens
Um vendedor está alocado em um endereço. Um endereço contem diversos vendedores

	
