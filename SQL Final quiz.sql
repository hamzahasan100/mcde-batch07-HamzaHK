-- Q.1
select product_name, model_year,list_price
from production.products
where model_year in (2017,2018) and (list_price between 500 and 1200) and product_name not like '%Frame%' 
order by list_price
offset 10 rows fetch next 10 rows only

-- as we know in pagination sql server assigns records a number to look into , that's why order by is necessary so sql server has an entity to sort the result.

-- Q.2 
select order_id , order_date , required_date, order_status 
from sales.orders
where shipped_date is NULL and order_status = 1 or order_status = 2 
order by order_date asc

SELECT order_id, store_id, order_status
FROM sales.orders
WHERE (order_status = 1 OR order_status = 2) and store_id = 1; 
-- it returns orders from store 3 as well because the OR condition wasn't placed in parenthesis sql server was treating OR condition as seperate.
-- Cuause it is comparing it to NULL which returns UNKNOWN value that's why it shows zero records instead of throwing an error.

-- Q.3
select CONCAT(sc.first_name , ' ',sc.last_name) as Customer_name , st.store_name , CONCAT(ss.first_name , ' ' ,ss.last_name) as Staff_name,so.order_date
from sales.orders so
left join sales.customers sc
on so.customer_id = sc.customer_id
left join sales.staffs ss
on so.staff_id = ss.staff_id
left join sales.stores st
on so.store_id = st.store_id	
where so.order_date like '2017%'
order by so.order_date

select pp.product_id , pp.product_name , pb.brand_name from production.products pp left join production.stocks ps on pp.product_id = ps.product_id left join production.brands pb on
pp.brand_id = pb.brand_id
-- Inner join cannot produce the desire results cause its going to bring only those products that are common in production and stocks.

-- Q.4
select pb.brand_name  , count(*) as product_count , AVG(list_price) , max(list_price) as max_price 
from production.products pp inner join production.brands pb on pp.brand_id =pb.brand_id group by pb.brand_name	

select pb.brand_name ,pp.product_name , count(*) as product_count
from production.products pp left join production.brands pb on pp.brand_id = pb.brand_id
group by pb.brand_name,pp.product_name





