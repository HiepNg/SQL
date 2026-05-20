-- backup 
ALTER TABLE orders RENAME TO orders_old;

ALTER TABLE order_item RENAME TO order_item_old;

CREATE TABLE orders (
    order_id SERIAL,
    order_date TIMESTAMP NOT NULL,
    seller_id INT REFERENCES seller(seller_id),
    status VARCHAR(20) CHECK (
        status IN ('PLACED', 'PAID', 'SHIPPED', 'DELIVERED', 'CANCELLED', 'RETURNED')
    ),
    total_amount DECIMAL(12,2),
    created_at TIMESTAMP
)
PARTITION BY RANGE (order_date);

CREATE TABLE order_item (
    order_item_id BIGSERIAL NOT NULL,
    order_id INT,
    product_id INT REFERENCES product(product_id),
    quantity INT,
    unit_price NUMERIC(10,2),
    subtotal NUMERIC(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    order_date TIMESTAMP  NOT NULL
)
PARTITION BY RANGE (order_date);


-- Tao partition
CREATE TABLE orders_2025_08 PARTITION OF orders
FOR VALUES FROM ('2025-08-01') TO ('2025-09-01');

CREATE TABLE orders_2025_09 PARTITION OF orders
FOR VALUES FROM ('2025-09-01') TO ('2025-10-01');

CREATE TABLE orders_2025_10 PARTITION OF orders
FOR VALUES FROM ('2025-10-01') TO ('2025-11-01');

CREATE TABLE order_item_2025_08 PARTITION OF order_item
FOR VALUES FROM ('2025-08-01') TO ('2025-09-01');

CREATE TABLE order_item_2025_09 PARTITION OF order_item
FOR VALUES FROM ('2025-09-01') TO ('2025-10-01');

CREATE TABLE order_item_2025_10 PARTITION OF order_item
FOR VALUES FROM ('2025-10-01') TO ('2025-11-01');

-- Tạo index cho product_id của order_item

CREATE INDEX idx_order_item_product_id
ON order_item(product_id);

INSERT INTO orders (
    order_id,
    order_date,
    seller_id,
    status,
    total_amount,
    created_at
)
SELECT
    order_id,
    order_date,
    seller_id,
    status,
    total_amount,
    created_at
FROM orders_old;

INSERT INTO order_item (
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    order_date
)
SELECT
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    order_date
FROM order_item_old;

-- Rewrite
--1 Total revenue per month

select 
	sum(
	case when extract(month from order_date)=10 then total_amount
	else 0
	end
	) as revenue_month_10,
	sum(
	case when extract(month from order_date)=9 then total_amount
	else 0
	end
	) as revenue_month_9,
	sum(
	case when extract(month from order_date)=8 then total_amount
	else 0
	end
	) as revenue_month_8
from orders
where status not in ('CANCELLED','RETURNED');

--2 Orders filtered by seller and date

select
    order_id,
    seller_id,
    order_date
from orders
where order_date >= '2025-08-01'
  and order_date <  '2025-11-01'
order by seller_id, order_date;


--3 Filter data in order_item by product_id
select * from order_item
where product_id between 1 and 111
order by product_id;

--4 Find order with highest total_amount
select order_id,seller_id,status,total_amount as Highest_Total_Amount from orders
order by total_amount desc
limit 1;  

--5 List products with highest quantity sold

select product_id,sum(quantity) as highest_quantity_sold, unit_price
from order_item
group by product_id, unit_price
order by highest_quantity_sold desc
limit 11;

--6 Orders by Seller in October
select order_id, seller_id, order_date
from orders
where order_date >= '2025-10-01'
  and order_date <  '2025-11-01'
order by seller_id, order_date, order_id ;

--7 Revenue per Product per Month
select product_id,
	sum(
	case when extract(month from order_date)=8 then subtotal
	else 0
	end) as revenue_product_month_8,
	sum(
	case when extract(month from order_date)=9 then subtotal
	else 0
	end) as revenue_product_month_9,
	sum(
	case when extract(month from order_date)=10 then subtotal
	else 0
	end) as revenue_product_month_10
from order_item 
group by product_id;

--8 Products Sold per Seller
SELECT
    b.seller_id,
    sum(a.quantity) AS total_products
FROM order_item as a
left join orders as b
on a.order_id=b.order_id
GROUP BY seller_id;

)

