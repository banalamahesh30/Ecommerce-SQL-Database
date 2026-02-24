-- Get all orders placed by a specific user (user_id = 7701).

select * from orders
where user_id = 7701

-- Show all products with quantity less than or eqaul to 2.

select 
	p.id,
	p.name,
	ci.quantity
from products  as p
left join cart_items as ci on p.id = ci.product_id
where ci.quantity <= 2

-- Count how many orders each user has.

select
	u.full_name,
	count(o.id) as total_orders
from
	users as u
left join orders as o on u.id = o.user_id
group by 
	u.full_name
order by total_orders desc;

-- Find the most expensive product ordered in any order.

select top 1
	p.id,
	p.name,
	p.price
from
	products as p
order by price desc;

-- Find the number of items in each order.

select 
	o.id,
	count(oi.id) as number_of_oders
from
	orders as o
join order_items as oi on o.id = oi.order_id
group by 
		o.id;

-- Get the total revenue per day (SUM by created_date)

select 
	o.created_at as order_date,
	sum(o.total_amount) as total_revenue
from
	orders as o
group by o.created_at
order by order_date;

-- Find average product price in each category.

select 
	p.category_id,
	avg(p.price) as avg_price
from
	products as p
group by 
	p.category_id

--  Show top 5 users who spent the most.

select
	user_id,
	sum(o.total_amount) as spent_amount
from
	orders as o
group by user_id
order by spent_amount desc;

-- For each order, show total quantity of items.

select 
	oi.order_id,
	sum(oi.quantity) as total_quantity
from
	order_items as oi
group by
	oi.order_id
order by 
	total_quantity desc;


--  Count number of successful, failed, pending payments.

select
	payment_status,
	count(*) as count_
from
	payments
group by payment_status
order by count_ desc;

-- Show total number of  returned  per user

select
	customer_id,
	count(*) as return_count
from
	returns
group by 
	customer_id
order by 
	return_count desc;

-- Show the most sold product (by order_items quantity).

select top 1
	product_id,
	sum (quantity) as total_sold
from
	order_items
group by 
		product_id
order by
	total_sold desc;

-- List users and how many times they returned products.

select
	customer_id,
	count(id) as count_returns
from
	returns
group by
		customer_id
order by
	count_returns desc;

-- Find the product with the highest return rate.



-- Return the top 10 users with the highest total order amount.

select top 10
	u.id as user_id,
	u.full_name,
	sum ( quantity * price ) as total_amount
from users as u
inner join orders as o on u.id = o.user_id
inner join order_items as oi on o.id = oi.order_id
group by 
	u.id ,
	u.full_name
order by 
	total_amount desc;

-- Get the list of users who placed more than 2 orders in 2025.

select 
	u.id,
	full_name,
	count (o.id) as total_orders
from users as u
left join orders as o on u.id = o.user_id
where year (u.created_at) = 2025
group by u.id,
	full_name,
	o.user_id
having count (o.id ) > 2
order by  total_orders desc;

-- Find the users who never added any item to any cart.

select  
	u.id,
	full_name
from users as u
left join cart as c on u.id = c.user_id
left join cart_items as ci on c.id = ci.cart_id
where ci.cart_id is null;

-- Get all users who purchased more than 10 different products.

select 
	u.id,
	u.full_name,
	count (distinct oi.product_id ) as  total_products
from users as u
left join orders as o on u.id = o.user_id
left join order_items as oi on o.id = oi.order_id
group by 	
	u.id,
	u.full_name
having count (oi.product_id) > 10
order by total_products;

-- List users who requested at least 2 refunds.

select 
	u.id,
	u.full_name,
	count (rf.id) as refunds
from 
	users as u
left join returns as rt on u.id = rt.customer_id
left join refunds as rf on rt.id = rf.return_id
group by 
	u.id,
	u.full_name
having count (rf.id) >= 2 
order by refunds;

-- Find users who placed orders from more than 2 different addresses.

select 
	u.id,
	u.full_name,
	count (distinct a.id) as num_orders
from
	users u
left join orders as o on u.id = o.user_id
left join addresses as a on u.id = a.user_id
group by 
	u.id,
	u.full_name
having count (distinct a.id) > 2
order by num_orders


-- Get products whose total sold quantity is greater than 60.

select 
	p.id,
	p.name,
	sum (oi.quantity) as total_product
from
	products as p
inner join order_items as oi on p.id = oi.product_id
group by p.id,
	p.name
having sum (oi.quantity) > 60;

-- List products that have been returned more than 3 times.

select 
	p.id,
	p.name,
	count (r.id) as returns
from
	products as p 
join order_items as oi on p.id = oi.product_id
join returns as r on oi.id = r.order_item_id
group by p.id,
	p.name
having count (r.id) > 3
order by returns desc;

-- Find products that appear in at least 50 carts

select 
	p.id,
	p.name,
	count (distinct ci.cart_id) as total_carts
from
	products as p 
left join cart_items as ci on p.id = ci.product_id
group by 
	p.id,
	p.name
having 
	count (distinct ci.cart_id) > 50
order by total_carts;

-- Get products with sales value greater than the category average.

with product_total_sales as (
	select 
		p.id as product_id,
		p.name,
		p.category_id,
		sum (oi.quantity * oi.price) as total_sales
	from
		products as p
	join order_items as oi on p.id = oi.product_id
	group by 
		p.id,
		p.name,
		p.category_id
	),
catogery_avg  as (
	select 
		category_id,
		avg (total_sales) as avg_catogery
	from 
		product_total_sales
	group by 
		category_id
	)
select 
	pts.product_id,
	pts.name,
	pts.total_sales,
	avg_catogery
from product_total_sales as pts
join catogery_avg as ca on ca.category_id = pts.category_id
where pts.total_sales > ca.avg_catogery
order by pts.total_sales desc;

--  Get categories where more than 7 products were returned.

select 
	c.id,
	c.name,
	count (distinct p.id) as returned
from 
	categories as c
join products as p on p.category_id = c.id
join order_items as oi on oi.product_id = p.id
join returns as r on r.order_item_id = oi.id
group by 
	c.id,
	c.name
having count (distinct p.id) >= 7
order by returned;

-- List categories with average product price above 2500.

select 
	c.id,
	c.name,
	avg (p.price) as avg_price
from 
	categories as c
join products as p on c.id = p.category_id
group by 
		c.id,
	c.name
having 
	avg (p.price) > 2500
order by 
	avg_price desc ;

--  Show categories ordered by highest total revenue.

select 
	c.id,
	c.name,
	sum (oi.quantity * oi.price) total_revenue
from
	categories as c
join products as p on c.id = p.category_id
join order_items as oi on p.id = oi.product_id
group by 
	c.id,
	c.name
order by 
	total_revenue desc;

--  List orders that have at least one product returned.

select 
	distinct o.id,
	o.user_id,
	o.total_amount
from 
	orders as o
join order_items as oi on o.id = oi.order_id
join returns as r on oi.id = r.order_item_id;

-- Find orders containing products from more than 2 categories.

select 
	oi.order_id,
	count (c.id) as categories_count
from
	order_items as oi

join products as p on oi.product_id = p.id
join categories as c on p.category_id = c.id
group by 
		oi.order_id
having 
	count (c.id) > 2
order by 
	categories_count desc;

-- Find orders where the user purchased the same product more than once.
select 
	order_id,
	product_id,
	count (*) as time_purchased
from order_items
group by 
	order_id,
	product_id
having 
	count (*) > 1
order by time_purchased;

-- Find products that appear in the same order together more than 1 times.

select 
	oi1.product_id as product1,
	oi2.product_id as product2,
	count(*) as together
from order_items as oi1
join order_items as oi2 on oi1.order_id = oi2.order_id
and oi1.product_id < oi2.product_id
group by 
		oi1.product_id,
	oi2.product_id 
having 
	count(*)  > 1
order by together desc;

-- Find all orders that include at least 10 different products.
select 
	oi.order_id,
	count (distinct oi.product_id) as product_count
from order_items as oi
group by 
	oi.order_id
having 
	count (distinct oi.product_id) >= 3
order by
	product_count desc;

-- List items where price differs from product base price (price change).

select 
	oi.order_id,
	oi.product_id,
	p.name as product_name,
	p.price as base_price,
	oi.price as order_price,
	(oi.price - p.price) as price_difference
from
	order_items as oi
join products as p on oi.product_id = p.id
where 
	oi.price <> p.price


-- List users who used more than 1 different addresses for orders.

select 
	u.id,
	u.full_name,
	count(distinct a.id) as total_addresses
from
	users as u
join addresses as a on u.id = a.user_id
group by
		u.id,
	u.full_name
having 
	count(distinct a.id) > 1
order by
	total_addresses desc;
	

-- Find addresses used by more than 10 users

select
	a.line1,
	a.city,
	a.state,
	count(distinct a.user_id) total_addesses
from 
	addresses as a
group by
	a.line1,
	a.city,
	a.state
having 
	count(distinct a.user_id) > 1
order by
	total_addesses
	
--  Get states from which the most orders were placed.
	
select 
	a.state,
	count(o.id) as no_of_orders
from
	orders as o
join users as u on o.user_id = u.id
join addresses a on a.user_id = u.id
group by
	a.state
order by 
	no_of_orders desc;

-- Get states where total revenue is above 7777777 (or your value).

select
	a.state,
	sum(oi.quantity * oi.price) as total_amount
from	
	addresses as a
join orders as o on a.user_id = o.user_id
join order_items as oi on o.id = oi.order_id
group by 
	a.state
having 
	sum(line_total) > 7777777
order by total_amount desc;

	
-- Find return requests submitted within 24 hours of delivery.

SELECT 
    r.id AS return_id,
    r.order_item_id,
    o.id AS order_id,
    o.updated_at AS delivered_at,
    r.created_at AS return_requested_at
FROM 
    returns AS r
JOIN order_items AS oi 
    ON r.order_item_id = oi.id
JOIN orders AS o 
    ON oi.order_id = o.id
WHERE
    DATEDIFF(HOUR, o.updated_at, r.created_at) <= 24
ORDER BY 
    r.created_at;


-- List refunds where refund amount is less than 50% of the item value.

select
	rf.id as refund_id,
	rf.refund_amount,
	oi.line_total,
	rt.order_item_id
from	
	refunds as rf
join returns as rt on rf.return_id = rt.id
join order_items as oi on oi.order_id = rt.order_id
where rf.refund_amount < 0.5 * (oi.line_total)
order by rf.refund_amount;


