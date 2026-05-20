-- Monthly Revenue Report

create function monthly_revenue_report(a timestamp, b timestamp)
returns table (
    month_num int,
    total_orders bigint,
    total_quantity bigint,
    total_revenue numeric(20,2)
)
language plpgsql
as $$
begin
    return QUERY

    select

        extract(month from o.order_date)::int as month_num,
        count(distinct o.order_id ) as total_orders,
		sum(oi.quantity) as total_quantity,
        sum(oi.subtotal)::numeric(20,2) as total_revenue

    from order_item as oi

	left join orders as o
	on o.order_id=oi.order_id

    where o.order_date between a and b and 
	o.status not in ('CANCELLED', 'RETURNED')

    group by month_num
    order by month_num;

END;
$$;
select * from monthly_revenue_report(
  '2025-08-01',
  '2025-10-31');

--Daily Revenue Report

create function daily_revenue_report(a timestamp, b timestamp, c int[] )
returns table (
    month_num int,
    total_orders bigint,
    product_id int,
    total_quantity bigint,
    total_revenue numeric(20,2)
)
language plpgsql
as $$
begin
    return QUERY

    select

        extract(month from o.order_date)::int as month_num,
        count(distinct o.order_id ) as total_orders,
		oi.product_id as product_id,
		sum(oi.quantity) as total_quantity,
        sum(oi.subtotal)::numeric(20,2) as total_revenue

    from order_item as oi

	left join orders as o
	on o.order_id=oi.order_id

    where o.order_date between a and b and 
	o.status not in ('CANCELLED', 'RETURNED') 
	and oi.product_id = any(c)

    group by oi.product_id,month_num
    order by month_num;
END;
$$;
drop function daily_revenue_report

select * from daily_revenue_report(
  '2025-08-01',
  '2025-10-31',
array[1,2,3,4]);


-- Seller Performance Report

create function seller_performance_report(s timestamp,
										  e timestamp,
										  c int)
returns table (

	seller_id int,
	seller_name varchar,
	total_orders bigint,
	category_id int,
    total_quantity bigint,
    total_revenue numeric(20,2)
)
language plpgsql
as $$
begin
    return QUERY

    select

		se.seller_id as seller_id,
		se.seller_name as seller_name,
        count(distinct o.order_id ) as total_orders,
		p.category_id as category_id,
		sum(oi.quantity) as total_quantity,
        sum(oi.subtotal)::numeric(20,2) as total_revenue

    from order_item as oi

	left join orders as o
	on o.order_id=oi.order_id
	
	left join seller as se
	on se.seller_id=o.seller_id
	
	left join product as p
	on p.product_id=oi.product_id

    where o.order_date between s and e and 
	o.status not in ('CANCELLED', 'RETURNED') 
	and p.category_id=c

    group by se.seller_id,se.seller_name,p.category_id

    order by seller_id;
END;
$$;
drop function seller_performance_report

select * from seller_performance_report(
 '2025-08-01',
  '2025-10-31',
12)


--Top Products per Brand


create function top_product_brand(s timestamp,
								  e timestamp,
								  c int[])
returns table (

	brand_id int,
	brand_name varchar,
	seller_id int,
	product_id int,
	product_name varchar,
    total_quantity bigint,
    total_revenue numeric(20,2)
)
language plpgsql
as $$
begin
    return QUERY

    select
		b.brand_id as brand_id,
		b.brand_name as brand_name,
		se.seller_id as seller_id,
		p.product_id as product_id,
		p.product_name as product_name,
		sum(oi.quantity) as total_quantity,
        sum(oi.subtotal)::numeric(20,2) as total_revenue

    from order_item as oi

	left join orders as o
	on o.order_id=oi.order_id
	
	left join seller as se
	on se.seller_id=o.seller_id
	
	left join product as p
	on p.product_id=oi.product_id

	left join brand as b
	on b.brand_id=p.brand_id

    where o.order_date between s and e and 
	o.status not in ('CANCELLED', 'RETURNED') 
	and se.seller_id=any(c)

    group by b.brand_id,b.brand_name,se.seller_id,p.product_id,p.product_name

    order by brand_id,seller_id;
END;
$$;

select * from top_product_brand(
 '2025-08-01',
  '2025-10-31',
array[1,2,3])


--Orders Status Summary

create function orders_status_summary(
								start_date timestamp,
								end_date timestamp,
								cate int
)

returns table(
		order_status varchar,
		total_orders bigint,
		total_revenue NUMERIC 
)
language plpgsql
as $$
begin
	return QUERY
	
	select 
	
	o.status as order_status,
	count(distinct o.order_id) as total_orders,
	sum(oi.subtotal) as total_revenue
	
	from orders as o
	
	left join order_item as oi
	on o.order_id=oi.order_id
	
	left join product as p
	on oi.product_id=p.product_id
	
	where o.order_date between start_date and end_date and
	o.status in ('DELIVERED', 'SHIPPED', 'CANCELLED') and
	p.category_id=cate
	group by order_status;
	
end;
$$ 


drop function orders_status_summary

select * from orders_status_summary(
	'2025-08-01',
  	'2025-10-31',
	1)
	
select * from product; 	 	
select * from order_item;

select status from  orders;

