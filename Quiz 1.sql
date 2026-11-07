-- QUIZ 1
-- Q1. (LIKE, IN, ORDER BY with multiple columns) Return the first_name, last_name and city of customers who live in the state NY or CA, whose email ends in .com and whose last_name starts with the letter M. Sort by city ascending, then last_name ascending.
	select first_name , last_name , email from sales.customers where city in ('NY','CA') and (email like '%.com' and last_name like 'M%') order by city asc , last_name asc;

-- Q2. (Aliases, calculated column, ORDER BY, pagination) Show product_name, list_price and a calculated column called discounted_price (10% off) for products with a list_price above 500. Skip the 10 most expensive products and return the next 10 (the 11th to 20th most expensive).
	select product_name , list_price , (list_price/10) as discount from production.products where list_price > 500 order by list_price offset 10 rows fetch next 10 rows only

-- Q3. (NULL, BETWEEN, AND/OR precedence) Find all orders that are either Pending or Processing, have not shipped yet, and were placed between 2018-01-01 and 2018-06-30. Return order_id, order_date, required_date and order_status. Your AND/OR logic must be explicitly grouped.
	select order_id , order_date , order_status,required_date from sales.orders where (order_status in (1,2) and shipped_date is Null) and (order_date between '2018-01-01'and'2018-06-30')

-- Q4. (Multi-table INNER JOIN, 5 tables) For all Completed orders placed in 2018, return the customer's full name, order_id, order_date, store_name, product_name and quantity. Sort by order_date, newest first.
	select concat(c.first_name,c.last_name)as customer_name,so.order_id , so.order_date , st.store_name,p.product_name,oi.quantity from sales.customers c inner join sales.orders so on c.customer_id=so.customer_id inner join sales.stores st on so.store_id = st.store_id inner join sales.order_items oi on so.order_id = oi.order_id inner join production.products p on oi.product_id = p.product_id where so.order_status=4  and YEAR(so.order_date)=2018 order by so.order_date desc

-- Q5. (LEFT JOIN + NULL check, 4 tables) List every product that has never been sold, showing product_name, category_name and brand_name.
	select product_name , brand_name , category_name from production.products p left join sales.order_items so on p.product_id = so.product_id left join production.categories c on p.category_id= c.category_id left join production.brands b on p.brand_id = b.brand_id 
	
--	Q6. (Self join + extra join) Show every staff member's full name, their manager's full name (NULL for the top-level person) and the name of the store they work in.
	select concat(s.first_name,' ',s.last_name) , concat(st.first_name, ' ',st.last_name) from sales.staffs s left join sales.staffs st on s.staff_id = st.manager_id left join sales.stores on st.store_id = s.staff_id;