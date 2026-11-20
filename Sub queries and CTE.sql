-- Q1. List customers from the state of NY who have no phone number on file. Show their first name, last name, email and city with the aliases First Name, Last Name, Email and City. Sort by last name, then first name, and return only the first 10 rows.
use BikeStores
select first_name as FirstName , last_name as LastName , email as Email , city as City from sales.customers where phone is Null order by last_name , first_name offset 0 rows fetch next 10 rows only;

-- Q2. Find products with a model year of 2017 or 2018, a list price between 500 and 1500, whose name contains Trek but does not contain Kids. Show product_id, product_name, model_year and list_price, sorted by list_price from highest to lowest.
select product_id , product_name , model_year ,list_price from production.products where model_year in (2017,2018) and list_price between 500 and 1500 and product_name like ('%Trek%') and product_name not like ('%kids%') order by list_price desc

-- Q3. (a) List the distinct values of order_status in sales.orders. (b) List orders that have not been shipped yet, placed at store 1 or 3 during 2018. Show order_id, customer_id, store_id, order_date and required_date, sorted by order_date.
select distinct(order_status) from sales.orders ;
select order_id,customer_id,store_id,order_date,required_date from sales.orders where shipped_date is null and store_id in (1,3) and YEAR(order_date)=2018;

-- Q4 For order_id = 1, show one row per order line with: order_id, order_date, customer full name, product_name, brand_name, category_name, quantity, list_price, discount and line_revenue, where line_revenue = quantity * list_price * (1 - discount) from sales.order_items.

SELECT oi.order_id,o.order_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,p.product_name,b.brand_name,cat.category_name,oi.quantity,oi.list_price,oi.discount,
    ROUND(oi.quantity * oi.list_price * (1 - oi.discount), 2) AS line_revenue
FROM sales.order_items oi
INNER JOIN sales.orders o 
    ON oi.order_id = o.order_id
INNER JOIN sales.customers c 
    ON o.customer_id = c.customer_id
INNER JOIN production.products p 
    ON oi.product_id = p.product_id
INNER JOIN production.brands b 
    ON p.brand_id = b.brand_id
INNER JOIN production.categories cat 
    ON p.category_id = cat.category_id
WHERE oi.order_id = 1;


-- Q5. Show every staff member with their store_name and their manager's full name. Staff who have no manager must still appear, with the manager shown as 'No Manager'.
SELECT 
    CONCAT(s.first_name, ' ', s.last_name) AS staff_name,
    st.store_name,
    COALESCE(CONCAT(m.first_name, ' ', m.last_name), 'No Manager') AS manager_name
FROM sales.staffs s
INNER JOIN sales.stores st 
    ON s.store_id = st.store_id
LEFT JOIN sales.staffs m 
    ON s.manager_id = m.staff_id;

-- Q6. List products that have never been ordered. Show product_id, product_name, brand_name and model_year.
SELECT  p.product_id,p.product_name,b.brand_name,p.model_year
FROM production.products p
INNER JOIN production.brands b 
    ON p.brand_id = b.brand_id
LEFT JOIN sales.order_items oi 
    ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

-- Q7. (a) Create a view sales.vw_order_line_details that returns the Q4 details for all orders, also including store_name and order_status. (b) Query the view to return all order lines from January 2018, sorted by order_date, then order_id.
CREATE VIEW sales.vw_order_line_details AS
SELECT 
    oi.order_id,
    o.order_date,
    o.order_status,
    st.store_name,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    p.product_name,
    b.brand_name,
    cat.category_name,
    oi.quantity,
    oi.list_price,
    oi.discount,
    oi.quantity * oi.list_price * (1 - oi.discount) AS line_revenue
FROM sales.order_items oi
INNER JOIN sales.orders o 
    ON oi.order_id = o.order_id
INNER JOIN sales.stores st 
    ON o.store_id = st.store_id
INNER JOIN sales.customers c 
    ON o.customer_id = c.customer_id
INNER JOIN production.products p 
    ON oi.product_id = p.product_id
INNER JOIN production.brands b 
    ON p.brand_id = b.brand_id
INNER JOIN production.categories cat 
    ON p.category_id = cat.category_id;

-- (b)
SELECT *
FROM sales.vw_order_line_details
WHERE YEAR(order_date) = 2018 
  AND MONTH(order_date) = 1
ORDER BY order_date ASC, order_id ASC;

-- Q8. (a) Create a view production.vw_product_catalog with product_id, product_name, brand_name, category_name, model_year and list_price. (b) Using only this view, return all Electric Bikes priced above 3000, sorted by price from highest to lowest.
CREATE VIEW production.vw_product_catalog AS
SELECT 
    p.product_id,
    p.product_name,
    b.brand_name,
    c.category_name,
    p.model_year,
    p.list_price
FROM production.products p
INNER JOIN production.brands b 
    ON p.brand_id = b.brand_id
INNER JOIN production.categories c 
    ON p.category_id = c.category_id;

-- (b)
SELECT *
FROM production.vw_product_catalog
WHERE category_name = 'Electric Bikes'
  AND list_price > 3000
ORDER BY list_price DESC;

-- Q9. Using sales.vw_order_line_details, show the total number of distinct orders and total revenue for each store in each year. Sort by store_name, then year.
SELECT 
    store_name,
    YEAR(order_date) AS order_year,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(line_revenue), 2) AS total_revenue
FROM sales.vw_order_line_details
GROUP BY store_name, YEAR(order_date)
ORDER BY store_name ASC, order_year ASC;

-- Q10. For each brand, show the number of products and the minimum, average and maximum list price. Keep only brands with more than 10 products, sorted by average price from highest to lowest.
SELECT 
    b.brand_name,
    COUNT(p.product_id) AS total_products,
    MIN(p.list_price) AS min_price,
    ROUND(AVG(p.list_price), 2) AS avg_price,
    MAX(p.list_price) AS max_price
FROM production.brands b
INNER JOIN production.products p 
    ON b.brand_id = p.brand_id
GROUP BY b.brand_name
HAVING COUNT(p.product_id) > 10
ORDER BY avg_price DESC;

-- Q11. Find products whose list price is higher than the average list price of their own category. Show product_name, category_name, list_price and the category's average price.
SELECT 
    p.product_name,
    c.category_name,
    p.list_price,
    ROUND(cat_avg.avg_price, 2) AS category_avg_price
FROM production.products p
INNER JOIN production.categories c 
    ON p.category_id = c.category_id
INNER JOIN (
    SELECT 
        category_id, 
        AVG(list_price) AS avg_price
    FROM production.products
    GROUP BY category_id
) AS cat_avg 
    ON p.category_id = cat_avg.category_id
WHERE p.list_price > cat_avg.avg_price;

-- Q12. Find customers who placed at least one order in 2016 but no orders in 2018. Show customer_id, full name, email and state. Write the query twice: once with IN / NOT IN and once with EXISTS / NOT EXISTS.
SELECT 
    customer_id,
    CONCAT(first_name, ' ', last_name) AS full_name,
    email,
    state
FROM sales.customers
WHERE customer_id IN (
    SELECT customer_id 
    FROM sales.orders 
    WHERE YEAR(order_date) = 2016
)
AND customer_id NOT IN (
    SELECT customer_id 
    FROM sales.orders 
    WHERE YEAR(order_date) = 2018
      AND customer_id IS NOT NULL
);

-- Q13. Using two CTEs in one WITH clause, first calculate the total revenue for each store, then the average of those store totals. Return only the stores whose revenue is above the average, with store_name, total_revenue, average and the difference.
WITH StoreTotals AS (
    SELECT 
        st.store_name,
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_revenue
    FROM sales.stores st
    INNER JOIN sales.orders o 
        ON st.store_id = o.store_id
    INNER JOIN sales.order_items oi 
        ON o.order_id = oi.order_id
    GROUP BY st.store_name
),
AverageRevenue AS (
    SELECT 
        AVG(total_revenue) AS avg_revenue
    FROM StoreTotals
)
SELECT 
    s.store_name,
    ROUND(s.total_revenue, 2) AS total_revenue,
    ROUND(a.avg_revenue, 2) AS average,
    ROUND(s.total_revenue - a.avg_revenue, 2) AS difference
FROM StoreTotals s
CROSS JOIN AverageRevenue a
WHERE s.total_revenue > a.avg_revenue;
