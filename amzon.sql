-- ======================================================
-- CLEAN & FIXED AMAZON PROJECT DATABASE SCHEMA
-- ======================================================

-- DROP TABLES IN SAFE ORDER
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS shippings CASCADE;
DROP TABLE IF EXISTS inventory CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS sellers CASCADE;
DROP TABLE IF EXISTS category CASCADE;

-- ======================================================
-- CATEGORY TABLE
-- ======================================================

CREATE TABLE category
(
    category_id INT PRIMARY KEY,
    category_name VARCHAR(20)
);

-- ======================================================
-- CUSTOMERS TABLE
-- ======================================================

CREATE TABLE customers
(
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(20),
    last_name VARCHAR(20),
    states VARCHAR(20)
);

-- ======================================================
-- SELLERS TABLE
-- ======================================================

CREATE TABLE sellers
(
    seller_id INT PRIMARY KEY,
    seller_name VARCHAR(25),
    origin VARCHAR(5)
);

-- ======================================================
-- PRODUCTS TABLE
-- ======================================================

CREATE TABLE products
(
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    price FLOAT,
    cogs FLOAT,
    category_id INT,
    CONSTRAINT fk_products_category 
        FOREIGN KEY (category_id) REFERENCES category(category_id)
);

-- ======================================================
-- ORDERS TABLE
-- ======================================================

CREATE TABLE orders
(
    order_id INT PRIMARY KEY,
    order_date DATE,
    customer_id INT,
    seller_id INT,
    order_status VARCHAR(15),

    CONSTRAINT fk_orders_customers 
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id),

    CONSTRAINT fk_orders_sellers 
        FOREIGN KEY (seller_id) REFERENCES sellers(seller_id)
);

-- ======================================================
-- ORDER_ITEMS TABLE
-- ======================================================

CREATE TABLE order_items
(
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price_per_unit FLOAT,

    CONSTRAINT fk_orderitems_orders 
        FOREIGN KEY (order_id) REFERENCES orders(order_id),

    CONSTRAINT fk_orderitems_products 
        FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ======================================================
-- PAYMENTS TABLE
-- ======================================================

CREATE TABLE payments
(
    payment_id INT PRIMARY KEY,
    order_id INT,
    payment_date DATE,
    payment_status VARCHAR(20),

    CONSTRAINT fk_payments_orders 
        FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- ======================================================
-- SHIPPING TABLE (FIXED CONSTRAINT NAME)
-- ======================================================

CREATE TABLE shippings
(
    shipping_id INT PRIMARY KEY,
    order_id INT,
    shipping_date DATE,
    return_date DATE,
    shipping_providers VARCHAR(15),
    delivery_status VARCHAR(15),

    CONSTRAINT fk_shippings_orders 
        FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- ======================================================
-- INVENTORY TABLE
-- ======================================================

CREATE TABLE inventory
(
    inventory_id INT PRIMARY KEY,
    product_id INT,
    stock INT,
    warehouse_id INT,
    last_stock_date DATE,

    CONSTRAINT fk_inventory_products 
        FOREIGN KEY (product_id) REFERENCES products(product_id)
);

select * 
from inventory 
order by inventory_id ASC
limit 1000


select * from inventory;
select * from sellers; 
select * from shippings;

select DISTINCT Payment_status
from Payments;

TRUNCATE TABLE 
order_items,
payments,
shippings,
inventory,
orders,
products,
customers,
sellers,
category
RESTART IDENTITY CASCADE;



SELECT COUNT(*) FROM category;
SELECT * FROM Shippings;
SELECT * FROM sellers;

Select * 
from Shippings
where return_date is NOT NULL;

Select shipping_id, order_id, return_date
from Shippings
where shipping_id ='84';

Select * 
from Shippings
where return_date is NULL;

-------------------------------
-- Top Selling Products
-- Query the top 10 products by total sales value.
-- Challenge: Include product name, total quantity sold, and total sales value.


select * from order_items;

--Total Sells:

--Create A new column
Alter Table order_items
ADD Column total_sales float;

Update order_items
SET total_sales = quantity * price_per_unit;
select * from order_items;
------------------------------

select * from order_items
order by quantity desc;


select *
from orders as a
join order_items as oi
on oi.order_id = a.order_id

join products as p
on p.product_id = oi.product_id;

----------------------------
SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.price_per_unit) AS total_sales_value
FROM order_items oi
JOIN products p 
    ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sales_value DESC
LIMIT 10;

------------------------------
SELECT 
    p.product_id,
    p.product_name,
    SUM(oi.quantity * oi.price_per_unit) AS total_sale,
    COUNT(oi.order_id) AS total_orders
FROM order_items oi
JOIN products p 
    ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_sale DESC;

---------------------------------------Q2
-- Revenue by Category
-- Calculate total revenue generated by each product category.
-- Challenge: Include the percentage contribution of each category to total revenue.

SELECT
    p.category_id,
    c.category_name,
    SUM(oi.quantity * oi.price_per_unit) AS total_sale
FROM order_items AS oi
JOIN products AS p
    ON p.product_id = oi.product_id
LEFT JOIN category AS c
    ON c.category_id = p.category_id
GROUP BY 1, 2
ORDER BY 3 DESC;

------------------------------------------Q3

-- Average Order Value (AOV)
-- Compute the average order value for each customer.
-- Challenge: Include only customers with more than 5 orders.

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    SUM(total_sales) / COUNT(o.order_id) AS AOV,
    COUNT(o.order_id) AS total_orders --- filter
FROM orders AS o
JOIN customers AS c
    ON c.customer_id = o.customer_id
JOIN order_items AS oi
    ON oi.order_id = o.order_id
GROUP BY 1, 2
HAVING COUNT(o.order_id) > 5;

--------------------------------------------------Q4

-- Monthly Sales Trend
-- Query monthly total sales over the past year.
-- Challenge: Display the sales trend, grouping by month, return current_month sale, last month sale!

select
     years,
	 Months,
	 total_sale as current_month_sale,
	 LAG(total_sale,1) OVER( ORDER BY years, Months) as last_month
from
(
Select 
  EXTRACT(MONTH FROM o.order_date) as months,
  EXTRACT(YEAR FROM o.order_date) as years,
  ROUND(SUM(oi.quantity * oi.price_per_unit)::numeric, 2) AS total_sale
  
from orders as o
JOIN order_items as oi
ON oi.order_id = o.order_id
WHERE order_date >= CURRENT_DATE - INTERVAL '8 year'
group by 1,2
ORDER by years, Months
) as t1

----------------------------------------------------Q5

-- Customers With No Purchases
-- Find customers who have registered but never placed an order.
-- Challenge: List customer details and the time since their registration.

SELECT *
-- reg_date - CURRENT_DATE
FROM customers
WHERE customer_id NOT IN (
        SELECT
            DISTINCT customer_id
        FROM orders
);

SELECT *
FROM customers AS c
LEFT JOIN orders AS o
ON o.customer_id = c.customer_id
WHERE o.customer_id IS NULL;

----------------------------------------------------Q6

-- Best-Selling Categories by State
-- Identify the best-selling product category for each state.
-- Challenge: Include the total sales for that category within each state.

select 
     c.state,
	 cd.category_name,
	  SUM(oi.quantity * oi.price_per_unit) AS total_sale,
     RANK() OVER(PARTITION BY cd.category_name ORDER BY SUM(oi.quantity * oi.price_per_unit)  ASC) AS rank
FROM orders AS o

JOIN 
customers as c
ON o.customer_id = c.customer_id
JOIN
order_items oi
ON o.order_id = oi.order_id
JOIN 
products as p
ON oi.product_id = p.product_id
JOIN 
category as cd
ON cd.category_id = p.category_id
GROUP BY 1,2
ORDER BY 1,3 ASC;

-----------------------------------------------------Q7
/*
Customer Lifetime Value (CLTV)
Calculate the total value of orders placed by each customer over their lifetime.
Challenge: Rank customers based on their CLTV.
*/

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    SUM(oi.quantity * oi.price_per_unit) AS total_sale,
    DENSE_RANK() OVER(ORDER BY SUM(oi.quantity * oi.price_per_unit) DESC) AS cx_ranking
FROM orders AS o
JOIN customers AS c
    ON c.customer_id = o.customer_id
JOIN order_items AS oi
    ON oi.order_id = o.order_id
GROUP BY 1, 2;

---------------------------------------------------------------Q8
/*
8. Inventory Stock Alerts
Query products with stock levels below a certain threshold (e.g., less than 10 units).
Challenge: Include last restock date and warehouse information.
*/

SELECT 
    i.inventory_id,
    p.product_name,
    i.stock AS current_stock_left,
    i.last_stock_date,
    i.warehouse_id
FROM inventory AS i
JOIN products AS p
    ON p.product_id = i.product_id
WHERE i.stock < 10;

---------------------------------------------------Q9
/*
9. Shipping Delays
Identify orders where the shipping date is later than 7 days after the order date.
Challenge: Include customer, order details, and delivery provider.
*/
SELECT *,  
       s.shipping_date - o.order_date AS days_took_to_ship
FROM orders AS o
JOIN customers AS c
    ON c.customer_id = o.customer_id
JOIN shippings AS s
    ON o.order_id = s.order_id
WHERE s.shipping_date - o.order_date > 3;

---------------------------------------------Q10
/*
10. Payment Success Rate
Calculate the percentage of successful payments across all orders.
Challenge: Include breakdowns by payment status (e.g., failed, pending).
*/

SELECT  
    payment_status,
    COUNT(*) AS total_payments,
    ROUND(
        COUNT(*) FILTER (WHERE payment_status = 'Completed') 
        * 100.0 / COUNT(*),
        2
    ) AS success_rate_percentage
FROM payments
GROUP BY payment_status
ORDER BY total_payments DESC;
-----------------------------------------------Q11

/*
11. Top Performing Sellers
Find the top 5 sellers based on total sales value.
Challenge: Include both successful and failed orders, and display their percentage of successful orders.
*/

SELECT
    s.seller_id,
    s.seller_name,
    SUM(oi.quantity * oi.price_per_unit) AS total_sales,

    -- Total orders for each seller
    COUNT(o.order_id) AS total_orders,

    -- Successful orders
    SUM(CASE WHEN o.order_status = 'Completed' THEN 1 ELSE 0 END) AS successful_orders,
	SUM(CASE WHEN o.order_status = 'Failed' THEN 1 ELSE 0 END) AS Cancelled_orders,

    -- Percentage of successful orders
    ROUND(
        SUM(CASE WHEN o.order_status = 'Completed' THEN 1 ELSE 0 END)::decimal 
        / COUNT(o.order_id) * 100,
        2
    ) AS success_percentage

FROM orders o
JOIN sellers s 
    ON o.seller_id = s.seller_id
JOIN order_items oi 
    ON oi.order_id = o.order_id

GROUP BY s.seller_id, s.seller_name
ORDER BY total_sales DESC
LIMIT 5;

-----------------------------------------------------------Q12

/*
12. Product Profit Margin
Calculate the profit margin for each product (difference between price and cost of goods sold).
Challenge: Rank products by their profit margin, showing highest to lowest.
*/

-- o - oi - prod
-- group pid sum(total_sale - cogs * qty) as profit

select 
       p.product_id,
	   p.product_name,
       sum(oi.quantity * oi.price_per_unit - cogs * quantity) as profit,
	   sum(oi.quantity * oi.price_per_unit - cogs * quantity) / sum(oi.quantity * oi.price_per_unit) * 100  as profit_margin,
	   DENSE_RANK() OVER(ORDER BY SUM(oi.quantity * oi.price_per_unit -(p.cogs - oi.quantity)) DESC) as product_rank
from orders as o
JOIN order_items as oi 
ON o.order_id = oi.order_id
JOIN products as p
ON oi.product_id = p.product_id
group by 1,2
LIMIT 100;

-------------------------------------------------Q13
/*
13. Most Returned Products
Query the top 10 products by the number of returns.
Challenge: Display the return rate as a percentage of total units sold for each product.
*/

select 
       p.product_id,
	   p.product_name,
	   
	   -- Total units sold
       SUM(oi.quantity) AS total_units_sold,

	   -- Total returned units
       SUM(
        CASE 
            WHEN s.delivery_status = 'Returned' THEN oi.quantity 
            ELSE 0 
        END
       ) AS total_returns,

	   -- Return Rate (%)
       ROUND(
        SUM(CASE WHEN s.delivery_status = 'Returned' THEN oi.quantity ELSE 0 END)::decimal
        / NULLIF(SUM(oi.quantity), 0) * 100,
        2
       ) AS return_rate_percent


FROM order_items oi
JOIN products p 
    ON p.product_id = oi.product_id
JOIN orders o 
    ON o.order_id = oi.order_id
JOIN shippings s
    ON s.order_id = o.order_id
GROUP BY p.product_id, p.product_name
order by total_returns desc
limit 10;

-----------------------------------------------Q15

/*
15. Inactive Sellers
Identify sellers who haven’t made any sales in the last 6 months.
Challenge: Show the last sale date and total sales from those sellers.
*/

SELECT
    s.seller_id,
    s.seller_name,
    SUM(oi.quantity * oi.price_per_unit) AS total_sales,
    MAX(o.order_date) AS last_sale_date
FROM sellers s
LEFT JOIN orders o 
    ON s.seller_id = o.seller_id
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY s.seller_id, s.seller_name
HAVING 
    MAX(o.order_date) IS NULL       -- seller never made a sale
    OR MAX(o.order_date) < CURRENT_DATE - INTERVAL '6 months'
ORDER BY last_sale_date;

----------------------------------------------------16
/*
16. IDENTITY customers into returning or new
If the customer has done more than 5 return categorize them as returning otherwise new.
Challenge: List customers id, name, total orders, total returns
*/

SELECT
    full_name AS customers,
    total_orders,
    total_return,
    CASE 
        WHEN total_return > 5 THEN 'Returning_customer'
        ELSE 'New'
    END AS cx_category
FROM
(
    SELECT
        CONCAT(c.first_name, ' ', c.last_name) AS full_name,
        COUNT(o.order_id) AS total_orders,
        SUM(CASE WHEN o.order_status = 'Returned' THEN 1 ELSE 0 END) AS total_return
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    GROUP BY 1
) AS t;

----------------------------------------------------Q17
/*
17. Top 5 Customers by Orders in Each State
Identify the top 5 customers with the highest number of orders for each state.
Challenge: Include the number of orders and total sales for each customer.
*/

Select *
from(
select 
      c.state,
      CONCAT(c.first_name,' ',c.last_name) as customers,
	  count(o.order_id) as total_orders,
	  SUM(oi.quantity * oi.price_per_unit) AS total_sales,
	  DENSE_RANK() OVER(PARTITION BY c.state ORDER BY COUNT(o.order_id) DESC) as RANK

from orders as o
JOIN order_items as oi
ON oi.order_id = o.order_id
JOIN customers as c
ON c.customer_id = o.customer_id
GROUP BY 1,2
limit 10)
where Rank <=5

----------------------------------------------Q18
/*
18. Revenue by Shipping Provider
Calculate the total revenue handled by each shipping provider.
Challenge: Include the total number of orders handled and the average delivery time for each provider.
*/
SELECT
    s.shipping_providers,
    COUNT(DISTINCT o.order_id) AS order_handled,
    SUM(oi.quantity * oi.price_per_unit) AS total_sale,
    COALESCE(AVG(s.return_date - s.shipping_date), 0) AS average_days
FROM orders AS o
JOIN order_items AS oi
    ON oi.order_id = o.order_id
JOIN shippings AS s
    ON s.order_id = o.order_id
GROUP BY s.shipping_providers
ORDER BY total_sale DESC;

------------------------------------------------Q19
/*
19. Top 10 product with highest decreasing revenue ratio compare to last year (2022) and current_year (2023)
Challenge: Return product_id, product_name, category_name, 2022 revenue and 2023 revenue decrease ratio at end. 
Note: Decrease ratio = (cr - ls) / ls * 100   (cr = current_year, ls = last_year)
*/

SELECT
    p.product_id,
    p.product_name,

    SUM(CASE WHEN EXTRACT(YEAR FROM o.order_date) = 2024
             THEN oi.quantity * oi.price_per_unit END) AS rev_2024,

    SUM(CASE WHEN EXTRACT(YEAR FROM o.order_date) = 2025
             THEN oi.quantity * oi.price_per_unit END) AS rev_2025,

    ROUND(
        (
            (SUM(CASE WHEN EXTRACT(YEAR FROM o.order_date) = 2025
                      THEN oi.quantity * oi.price_per_unit END)
            -
             SUM(CASE WHEN EXTRACT(YEAR FROM o.order_date) = 2024
                      THEN oi.quantity * oi.price_per_unit END))
        /
         NULLIF(SUM(CASE WHEN EXTRACT(YEAR FROM o.order_date) = 2024
                         THEN oi.quantity * oi.price_per_unit END),0)
        )::numeric, 2
    ) AS decrease_ratio

FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
JOIN orders o ON o.order_id = oi.order_id

GROUP BY p.product_id, p.product_name
ORDER BY decrease_ratio ASC
LIMIT 10;

---------------------------------------------------Final
/*
Final Task
-- Store Procedure
create a function as soon as the product is sold the the same quantity should reduced from inventory table
after adding any sales records it should update the stock in the inventory table based on the product and qty purchased
--
*/


                           -- For Practices
select * from products;

select * from inventory;

CREATE OR REPLACE PROCEDURE add_sales(
    product_id INT,
	customer_id INT,
	seller_id INT,
	order_items INT,
	product_id INT,
	quantity INT,
)
language plpgsql
AS $$

DECLARE 
---all variable

Begin
select * from inventory 
where
                                                           ---all your code and Logic

END 
$$

---------------------------------------------

-- 1) Create the function
CREATE OR REPLACE FUNCTION reduce_stock()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE inventory
    SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- 2) Create the trigger

CREATE TRIGGER trg_reduce_stock
AFTER INSERT ON order_items
FOR EACH ROW
EXECUTE FUNCTION reduce_stock();

SELECT * FROM inventory WHERE product_id = 50;


-- 3) Inserting

INSERT INTO orders (order_id, order_date, customer_id, seller_id, order_status)
VALUES (1001, '2025-01-01', 1, 1, 'Completed');

INSERT INTO order_items (order_id, product_id, quantity, price_per_unit)
VALUES (1001, 50, 5, 200);

SELECT * FROM inventory WHERE product_id = 50;



