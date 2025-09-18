CREATE TABLE public.sales (
	client_id int8 NOT NULL,
	gender varchar NOT NULL,
	purchase_datetime date NOT NULL,
	"time" time NOT NULL,
	product_id int8 NOT NULL,
	quantity int8 NOT NULL,
	price_per_item numeric NOT NULL,
	discount_per_item numeric NULL,
	total_price numeric NULL,
	CONSTRAINT sales_pk PRIMARY KEY (client_id, purchase_datetime, "time", product_id)
);