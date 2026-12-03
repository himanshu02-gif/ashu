create database test;
use test;
create table orders(order_id int,customer_id int,product_id int,order_date date,quantity int,status varchar(255), payment_method varchar(255));

 load data infile "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/orders (1).csv"
into  table orders
fields terminated by ','
    optionally enclosed by '"'
    lines terminated by '\n'
    ignore 1 rows;
    
    create table products(product_id int,	product_name varchar(255),	category varchar(255),price int,stock int);
    
     load data infile "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/products.csv"
into  table products
fields terminated by ','
    optionally enclosed by '"'
    lines terminated by '\n'
    ignore 1 rows;
    
    create table customers(customer_id int,	customer_name varchar(255),	email varchar(255),	city varchar(255),	state varchar(255));
load data infile "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/customers (1).csv"
into  table customers
fields terminated by ','
    optionally enclosed by '"'
    lines terminated by '\n'
    ignore 1 rows;
    
    
--     1. Display order ID, date, status, customer name, city, product name, category, quantity, unit price, and calculated line total.
-- ## Part 2 — 10 mixed SQL questions
-- 1. Display order ID, date, status, customer name, city, product name, category, quantity, unit price, and calculated line total.
select orders.order_id,orders.order_date,orders.status,customers.customer_name,customers.city,orders.quantity,products.product_name,
products.category,products.price
from orders
JOIN customers ON orders.customer_id = customers.customer_id
join products on orders.product_id = products.product_id;
-- 2. Find Delivered orders placed in February 2025 with quantity >= 2.
SELECT order_id ,monthname(order_date),status
FROM orders
WHERE status = 'Delivered'AND order_date >= '2025-02-01'AND order_date < '2025-03-01'AND quantity >= 2;
-- 3. Show total orders and total quantity per customer; keep customers with at least 2 orders.
SELECT customers.customer_id,customers.customer_name,COUNT(orders.order_id) AS r,SUM(orders.quantity) AS quantity
FROM customers 
JOIN orders ON customers.customer_id = orders.customer_id
GROUP BY customers.customer_id,customers.customer_name
HAVING COUNT(orders.order_id) >= 2;
-- 4. Show product name, category, price and stock, sorted by price descending; return only the top 5 using `LIMIT`.
select product_name,category,price,stock
from products
order by price desc limit 5;
-- 5. Calculate sales value by product category using `SUM(unit_price * quantity)`, excluding Cancelled orders.
select category ,sum(price * quantity) as sales
from products
join orders on orders.product_id = products.product_id
where orders.status !="cancelled"
group by category;
-- 6. Show average line total (`unit_price * quantity`) for each payment method.
select payment_method,avg(price * quantity) as sales_value
from products
join orders on orders.product_id = products.product_id
group by payment_method;
-- 7. Use `CASE` to classify each order: High Value >= 20000, Medium Value >= 5000 and < 20000, otherwise Low Value.
select orders.order_id,case
when (products.price*orders.quantity) >= 20000 then "High_value"
when (products.price*orders.quantity) between 5000 and 20000 then "Medium_value"
else "Low_value" 
end as "value"
from orders
join products on orders.product_id=products.product_id;
-- 8. List all customers and their orders, including customers with no orders, using `LEFT JOIN`.
SELECT distinct *
FROM customers 
LEFT JOIN orders ON customers.customer_id = orders.customer_id;
-- 9. List all products and matching orders, including products never ordered. Use `LEFT JOIN` from products, then rewrite with `RIGHT JOIN` if possible.
select products.product_id, orders.order_id
from products left join orders on products.product_id = orders.product_id
union
select products.product_id, orders.order_id from orders 
 right join products  on orders.product_id = products.product_id;
-- 10. Return highest product price, lowest product price, average product price, and total stock using `MAX`, `MIN`, `AVG` and `SUM`.
select max(price),min(price),avg(price),sum(price) from products;

use data_cleaning;
-- **C1. Missing and whitespace values:** Find customer names that are `NULL`, empty, or whitespace-only; trim names and city.
select customer_name, trim(customer_name) as trimmed_name, trim(city) 
from retail_orders_dirty
where customer_name is null or trim(customer_name) = '';

-- **C2. Standardize gender:** Standardize variants (`Male`, `male`, `M`, `Female`, `FEMALE`, `F`) to `Male` or `Female` using `CASE`.
select gender,
case
when lower(trim(gender)) in ('male', 'm') then 'Male'
when lower(trim(gender)) in ('female', 'f') then 'Female'
else gender end as standardized_gender
from retail_orders_dirty;

-- **C3. Duplicates:** Find duplicate `order_id` values using `GROUP BY` and `HAVING`; remove duplicates while retaining one row and explain your deletion choice.
select  distinct count(*) as total
from retail_orders_dirty
group by order_id
having count(*) > 1;

delete from retail_orders_dirty
where order_id = 'ORD105' ;

-- **C4. Email validation:** Find invalid email addresses (must contain `@` and `.`); set invalid emails to `NULL`.
SELECT *
FROM retail_orders_dirty
WHERE customer_email NOT LIKE '%@%
'OR customer_email NOT LIKE '%.%';
-- **C5. Phone validation:** Find phone numbers that are not exactly 10 digits; copy them to an `invalid_phone_numbers` table with an `error_reason`.
INSERT INTO invalid_phone_numbers
(row_id, order_id, customer_name, phone_number, error_reason)

SELECT
    row_id,
    order_id,
    customer_name,
    phone_number,
    'Invalid phone number'
FROM retail_orders_dirty
WHERE phone_number IS NULL
   OR LENGTH(phone_number) != 10
   OR phone_number NOT REGEXP '^[0-9]{10}$';
-- **C6. Date cleaning:** Convert supported `order_date` formats to `YYYY-MM-DD` in a separate clean-date column; invalid dates such as `2025-13-01` should remain `NULL`.

-- **C7. Numeric validation:** Identify invalid `quantity`, `unit_price`, `customer_age` and `discount` values. Document correction rules, handle invalid values, then change column data types.

-- **C8. Standardization and derived field:** Standardize city and `order_status` casing, validate `payment_method` against `UPI`, `Card`, `COD`, `Cash`, and create `full_address` from city, state_name and country.

