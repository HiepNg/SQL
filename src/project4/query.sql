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

select  order_id, seller_id,order_date		
from orders
order by seller_id,order_date ;


--3 Filter data in order_item by product_id
select * from order_item_old
where product_id between 1 and 111
order by product_id;

--4 Find order with highest total_amount
select order_id,seller_id,status,total_amount as Highest_Total_Amount from orders
order by total_amount desc
limit 1;  

--5 List products with highest quantity sold
select product_id,sum(quantity) as highest_quantity_sold, unit_price
from order_item_old
group by product_id, unit_price
order by highest_quantity_sold desc
limit 11;

--6 Orders by Seller in October
select order_id, seller_id, order_date
from orders_old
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


