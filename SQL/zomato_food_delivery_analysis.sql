/*
Project: Zomato Food Delivery Analysis
Database: zomato_food_delivery
Tool: PostgreSQL

This project covers 40 SQL queries across 8 business areas,
including sales, customers, restaurants, delivery, payments
and customer reviews.
Dataset: https://github.com/edusatyaki/DBMS-Zomato-Food-Delivery
GitHub: https://github.com/vansh-sql/zomato-food-delivery-sql-analysis
*/

DROP DATABASE IF EXISTS "zomato food delivery";
Create database zomato_food_delivery;

CREATE TABLE cities (
    city_id INTEGER PRIMARY KEY,
   city_name VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL
);
SELECT * FROM cities;
COPY cities (city_id, city_name, state)
FROM 'C:\Zomato_Data_Analtics_project\cities.csv'
WITH (FORMAT CSV,
HEADER TRUE,DELIMITER ',');

Drop Table if Exists customers;
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20),
    city_id INTEGER NOT NULL,
    signup_date DATE NOT NULL,
    is_gold_member BOOLEAN NOT NULL DEFAULT FALSE,
    gold_expires_on DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
        FOREIGN KEY (city_id)
        REFERENCES cities(city_id)
);
COPY customers (customer_id,full_name,email,phone,city_id,signup_date,is_gold_member,gold_expires_on,is_active)
FROM 'C:\Zomato_Data_Analtics_project\customers.csv'
WITH (FORMAT CSV,
HEADER TRUE,DELIMITER ',');
select * From customers;


CREATE TABLE coupons (
    coupon_code VARCHAR(50) PRIMARY KEY,
    discount_pct NUMERIC(5,2) NOT NULL,
    max_discount NUMERIC(10,2),
    min_order_value NUMERIC(10,2) NOT NULL,
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL
);

COPY coupons (coupon_code,discount_pct,max_discount,min_order_value,valid_from,valid_to)
FROM 'C:\Zomato_Data_Analtics_project\coupons.csv'
WITH (FORMAT CSV,
HEADER TRUE,DELIMITER ',');
select * From coupons;


CREATE TABLE delivery_partners (
partner_id INTEGER PRIMARY KEY,
 full_name VARCHAR(150) NOT NULL,
 phone VARCHAR(20) UNIQUE,
   city_id INTEGER NOT NULL,
 vehicle_type VARCHAR(50) ,
 joined_on DATE NOT NULL,
  rating NUMERIC(3,2),
  status VARCHAR(30) NOT NULL,
  CONSTRAINT fk_delivery_partners_city
      FOREIGN KEY (city_id)
       REFERENCES cities(city_id));
		
COPY delivery_partners (partner_id,full_name,phone,city_id,vehicle_type,joined_on,rating,status)
FROM 'C:\Zomato_Data_Analtics_project\delivery_partners.csv'
WITH (FORMAT CSV,
HEADER TRUE,DELIMITER ',');
   select * From delivery_partners;

CREATE TABLE localities (
    locality_id INTEGER PRIMARY KEY,
    city_id INTEGER NOT NULL,
    locality_name VARCHAR(150) NOT NULL,
    pincode VARCHAR(10),
    CONSTRAINT fk_localities_city
      FOREIGN KEY (city_id)
        REFERENCES cities(city_id)
);

COPY localities (locality_id,city_id,locality_name,pincode)
FROM 'C:\Zomato_Data_Analtics_project\localities.csv'
WITH (FORMAT CSV,
HEADER TRUE,DELIMITER ',');
   select * From localities;

CREATE TABLE restaurants (
    restaurant_id INTEGER PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    locality_id INTEGER NOT NULL,
    cuisines VARCHAR(200),
    avg_cost_for_two NUMERIC(10,2),
    rating NUMERIC(3,2),
    rating_count INTEGER NOT NULL DEFAULT 0,
    opens_at TIME,
    closes_at TIME,
    is_pure_veg BOOLEAN NOT NULL DEFAULT FALSE,
    status VARCHAR(30) NOT NULL,
    onboarded_on DATE,
  FOREIGN KEY (locality_id)
   REFERENCES localities(locality_id)
);
COPY restaurants (restaurant_id,name,locality_id,cuisines,avg_cost_for_two,	rating,	rating_count,	
opens_at,closes_at,	is_pure_veg,status,onboarded_on)
FROM 'C:\Zomato_Data_Analtics_project\restaurants.csv'
WITH 
(FORMAT CSV,
HEADER TRUE,DELIMITER ',');
  select * From restaurants;

CREATE TABLE menu_items (
    item_id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL,
    item_name VARCHAR(150) NOT NULL,
    category VARCHAR(100),
    price NUMERIC(10,2) NOT NULL,
    is_veg BOOLEAN NOT NULL,
    is_bestseller BOOLEAN NOT NULL DEFAULT FALSE,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
 CONSTRAINT fk_menu_items_restaurant
            FOREIGN KEY (restaurant_id)
   REFERENCES restaurants(restaurant_id));
 COPY menu_items (item_id,restaurant_id,item_name,category,price,is_veg,is_bestseller,is_available)
FROM 'C:\Zomato_Data_Analtics_project\menu_items.csv'
WITH 
(FORMAT CSV,
HEADER TRUE,DELIMITER ',');
  select * From menu_items;

  
Drop Table If Exists payments; 
  CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    amount NUMERIC(10,2) NOT NULL,
    method VARCHAR(50) NOT NULL,
    payment_status VARCHAR(50) NOT NULL,
    attempted_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id));


CREATE TABLE reviews (
    review_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    customer_id INTEGER NOT NULL,
    restaurant_id INTEGER NOT NULL,
    food_rating NUMERIC(3,2),
    delivery_rating NUMERIC(3,2),
    review_text TEXT,
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_reviews_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id),
    CONSTRAINT fk_reviews_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),
    CONSTRAINT fk_reviews_restaurant
        FOREIGN KEY (restaurant_id)
        REFERENCES restaurants(restaurant_id));
COPY reviews(review_id,order_id,customer_id,restaurant_id,food_rating,delivery_rating,review_text,created_at)
FROM 'C:\Zomato_Data_Analtics_project\reviews.csv'
WITH 
(FORMAT CSV,
HEADER TRUE,DELIMITER ',');
select * From reviews;

Drop Table if Exists orders;
CREATE TABLE orders (
 order_id INTEGER PRIMARY KEY,
  customer_id INTEGER NOT NULL,
   restaurant_id INTEGER NOT NULL,
       partner_id INTEGER,
   coupon_code VARCHAR(50) ,
    placed_at TIMESTAMPTZ NOT NULL,
    accepted_at TIMESTAMPTZ,
    picked_up_at TIMESTAMPTZ,
  delivered_at TIMESTAMPTZ,
    distance_km NUMERIC(6,2),
    item_total NUMERIC(10,2) NOT NULL,
     delivery_fee NUMERIC(10,2) NOT NULL,
    discount NUMERIC(10,2) NOT NULL,
      total_amount NUMERIC(10,2) NOT NULL,
    status VARCHAR(50) NOT NULL,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),
    CONSTRAINT fk_orders_restaurant
        FOREIGN KEY (restaurant_id)
        REFERENCES restaurants(restaurant_id),
    CONSTRAINT fk_orders_partner
        FOREIGN KEY (partner_id)
        REFERENCES delivery_partners(partner_id),
    CONSTRAINT fk_orders_coupon
        FOREIGN KEY (coupon_code)
        REFERENCES coupons(coupon_code)
);
 Select * From orders;
  COPY orders(order_id,customer_id,restaurant_id,partner_id,coupon_code,placed_at,accepted_at,picked_up_at,delivered_at,distance_km,
  item_total,delivery_fee,discount,total_amount,status)
FROM 'C:\Zomato_Data_Analtics_project\orders.csv'
WITH 
(FORMAT CSV,
HEADER TRUE,DELIMITER ',');

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    amount NUMERIC(10,2) NOT NULL,
    method VARCHAR(50) NOT NULL,
    payment_status VARCHAR(50) NOT NULL,
    attempted_at TIMESTAMPTZ NOT NULL,
    CONSTRAINT fk_payments_order
 FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
);
Select * From payments;
COPY payments(payment_id,order_id,amount,method,payment_status,attempted_at)
FROM 'C:\Zomato_Data_Analtics_project\payments.csv'
WITH 
(FORMAT CSV,
HEADER TRUE,DELIMITER ',');
select * From reviews;


CREATE TABLE order_items (
    order_id INTEGER NOT NULL,
    item_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    CONSTRAINT pk_order_items
        PRIMARY KEY (order_id, item_id),
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id),
    CONSTRAINT fk_order_items_menu
        FOREIGN KEY (item_id)
        REFERENCES menu_items(item_id)
);

Select * From order_items;
COPY order_items(order_id,item_id,quantity,unit_price)
FROM 'C:\Zomato_Data_Analtics_project\order_items.csv'
WITH 
(FORMAT CSV,
HEADER TRUE,DELIMITER ',');
select * From reviews;



Select * From Payments;

-- Module 01 Business Overview & Basic Aggregations
Select  Count(*) From order_items;

-- Query 01 — Overall Order Performance
SELECT COUNT(order_id) AS total_orders,
 COUNT(DISTINCT customer_id) AS unique_customers,
 ROUND(AVG(total_amount), 2) AS avg_order_value ,
 ROUND(SUM(total_amount), 2) AS total_order_value
FROM orders;

-- Query 02 — Order Status Distribution
SELECT status,COUNT(order_id) AS total_orders
FROM orders
GROUP BY status
ORDER BY total_orders DESC;

-- Query 03 — Monthly Order Trend
SELECT DATE_TRUNC('month', placed_at)::DATE AS order_month,
COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_month
ORDER BY order_month;

-- Query 04 — Restaurant-wise Order Performance
SELECT r.name AS restaurant_name,
COUNT(o.order_id) AS total_orders,
  ROUND(SUM(o.total_amount), 2) AS total_sales
FROM orders o
JOIN restaurants r 
ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'DELIVERED'
GROUP BY r.restaurant_id, r.name
ORDER BY total_sales DESC
LIMIT 10;

-- Query 05 — Best-Selling Food Items
SELECT m.item_name,SUM(oi.quantity) AS total_quantity_sold,
ROUND(SUM(oi.quantity * oi.unit_price),2) AS item_sales
FROM order_items oi
JOIN menu_items m
    ON oi.item_id = m.item_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.status = 'DELIVERED'
GROUP BY m.item_id, m.item_name
ORDER BY total_quantity_sold DESC
LIMIT 10;

-- Module 02  Sales & Revenue Analysis -- 

-- Query 06 — Total Delivered Revenue
SELECT COUNT(order_id) AS delivered_orders,
   ROUND(SUM(total_amount), 2) AS delivered_revenue,
    ROUND(AVG(total_amount), 2) AS avg_order_value FROM orders
WHERE status = 'DELIVERED';


-- Query 07 — Monthly Revenue Performance
SELECT DATE_TRUNC('month', placed_at)::DATE AS order_month,
COUNT(order_id) AS delivered_orders, 
ROUND(SUM(total_amount), 2) AS monthly_revenue FROM orders
WHERE status = 'DELIVERED'
GROUP BY order_month
ORDER BY order_month;

-- Query 08 — Revenue by Restaurant
SELECT r.name AS restaurant_name, 
COUNT(o.order_id) AS delivered_orders,
ROUND(SUM(o.total_amount), 2) AS total_revenue FROM orders o
JOIN restaurants r
ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'DELIVERED'
GROUP BY r.restaurant_id, r.name
ORDER BY total_revenue DESC
LIMIT 10;


-- Query 09 — Revenue by City
SELECT c.city_name, COUNT(o.order_id) AS delivered_orders,
ROUND(SUM(o.total_amount), 2) AS total_revenue,
ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM orders o
JOIN restaurants r
ON o.restaurant_id = r.restaurant_id
JOIN localities l
ON r.locality_id = l.locality_id
JOIN cities c
ON l.city_id = c.city_id
WHERE o.status = 'DELIVERED'
GROUP BY c.city_id, c.city_name
ORDER BY total_revenue DESC;


-- Query 10 — Order Value Segmentation
SELECT
CASE
WHEN total_amount < 300 THEN 'Low Value'
WHEN total_amount BETWEEN 300 AND 700 THEN 'Medium Value'
ELSE 'High Value'
END AS order_category,
COUNT(order_id) AS total_orders ,
ROUND(AVG(total_amount), 2) AS avg_order_value,
ROUND(SUM(total_amount), 2) AS total_revenue
FROM orders
WHERE status = 'DELIVERED'
GROUP BY order_category
ORDER BY total_revenue DESC;

-- Module 03 – Customer Behaviour Analysis

-- Query 11 – Customer-wise Total Orders
SELECT c.customer_id, c.full_name,
  COUNT(o.order_id) AS total_orders
FROM customers c
INNER JOIN orders as o
ON c.customer_id = o.customer_id
GROUP BY
c.customer_id,
c.full_name
ORDER BY total_orders DESC;

-- Query 12 – Repeat vs One-Time Customers
WITH customer_orders AS (
SELECT customer_id,
COUNT(order_id) AS total_orders
FROM orders
GROUP BY customer_id)
SELECT CASE WHEN total_orders = 1 THEN 'One-Time Customer'
ELSE 'Repeat Customer'
END AS customer_type,
COUNT(customer_id) AS total_customers
FROM customer_orders
GROUP BY customer_type
ORDER BY total_customers DESC;


-- Query 13 – Top 10 Customers by Total Spending
WITH customer_order_dates AS (
SELECT customer_id,placed_at::DATE AS order_date
FROM orders
 WHERE status = 'DELIVERED'),
customer_gaps AS (
   SELECT customer_id,order_date,
LAG(order_date) OVER (PARTITION BY customer_id
 ORDER BY order_date) AS previous_order_date
FROM customer_order_dates)
SELECT customer_id,
COUNT(*) AS total_orders,
 ROUND(
  AVG(order_date - previous_order_date),2
    ) AS avg_days_between_orders
FROM customer_gaps
WHERE previous_order_date IS NOT NULL
GROUP BY customer_id
ORDER BY avg_days_between_orders;


-- Query 15 – Gold vs Non-Gold Customer Analysis

SELECT
 CASE
 WHEN c.is_gold_member = TRUE THEN 'Gold Member'
      ELSE 'Non-Gold Member'
    END AS customer_type,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(o.order_id) AS total_orders,
   ROUND(SUM(o.total_amount), 2) AS total_revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM customers AS c
INNER JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE o.status = 'DELIVERED'
GROUP BY customer_type
ORDER BY total_revenue DESC;

-- Module 04 – Restaurant & Menu Performance
select * From restaurants;
where name = 'Royal House';



-- Query 16 – Top 10 Restaurants by Average Food Rating
SELECT r.restaurant_id,r.name AS restaurant_name,
COUNT(rv.review_id) AS total_reviews,
ROUND(AVG(rv.food_rating), 2) AS avg_food_rating
FROM restaurants AS r
INNER JOIN reviews AS  rv
ON r.restaurant_id = rv.restaurant_id
WHERE rv.food_rating IS NOT NULL
GROUP BY r.restaurant_id,r.name
ORDER BY avg_food_rating DESC,
total_reviews DESC
LIMIT 10;



-- Query 17 – Top 10 Best-Selling Menu Items
SELECT m.item_id,m.item_name,
SUM(oi.quantity) AS total_quantity_sold,
COUNT(DISTINCT oi.order_id) AS total_orders,
ROUND(SUM(oi.quantity * oi.unit_price),2) AS total_item_revenue
FROM menu_items AS m
INNER JOIN order_items AS oi
    ON m.item_id = oi.item_id
INNER JOIN orders AS o
    ON oi.order_id = o.order_id
WHERE o.status = 'DELIVERED'
GROUP BY m.item_id,m.item_name
ORDER BY  total_quantity_sold DESC
LIMIT 10;


-- Query 18 – Restaurant-wise Total Revenue
SELECT r.restaurant_id, 
r.name AS restaurant_name,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.total_amount), 2) AS total_revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM restaurants AS r
INNER JOIN orders AS o
    ON r.restaurant_id = o.restaurant_id
WHERE o.status = 'DELIVERED'
GROUP BY r.restaurant_id,r.name
ORDER BY total_revenue DESC
LIMIT 10;

-- Query 19 – Restaurant-wise Menu Analysis
SELECT r.restaurant_id,r.name AS restaurant_name,
COUNT(m.item_id) AS total_menu_items,
COUNT(
CASE
WHEN m.is_available = TRUE THEN 1
END) AS available_items,
ROUND(AVG(m.price), 2) AS avg_menu_price
FROM restaurants AS r
INNER JOIN menu_items AS m
    ON r.restaurant_id = m.restaurant_id
GROUP BY r.restaurant_id, r.name
ORDER BY total_menu_items DESC
LIMIT 10;

-- Query 20 – Food Category-wise Sales Performance

SELECT m.category,
COUNT(DISTINCT oi.order_id) AS total_orders,
 SUM(oi.quantity) AS total_quantity_sold,
 ROUND(SUM(oi.quantity * oi.unit_price),2) AS total_revenue
FROM menu_items AS m
INNER JOIN order_items AS oi
    ON m.item_id = oi.item_id
INNER JOIN orders AS o
    ON oi.order_id = o.order_id
WHERE o.status = 'DELIVERED'
GROUP BY m.category
ORDER BY total_revenue DESC;

-- Module 05 – Delivery & Operational Analysis

-- Query 21 – Restaurant-wise Average Delivery Time
SELECT r.restaurant_id,r.name AS restaurant_name,
COUNT(o.order_id) AS total_delivered_orders,
ROUND(AVG(EXTRACT(EPOCH FROM (o.delivered_at - o.placed_at)) / 60),2) AS avg_delivery_time_minutes
FROM restaurants AS r
INNER JOIN orders AS o
ON r.restaurant_id = o.restaurant_id
WHERE o.status = 'DELIVERED'AND o.delivered_at IS NOT NULL
    AND o.placed_at IS NOT NULL
GROUP BY r.restaurant_id,r.name
ORDER BY avg_delivery_time_minutes ASC
LIMIT 10;


-- Query 22 – Late vs On-Time Delivery Analysis
SELECT
CASE
 WHEN EXTRACT(EPOCH FROM (delivered_at - placed_at)) / 60 > 60 THEN 'Late Delivery'
 ELSE 'Within 60 Minutes'
 END AS delivery_category,
COUNT(order_id) AS total_orders,
    ROUND(AVG(EXTRACT(EPOCH FROM (delivered_at - placed_at)) / 60) 2) AS 'avg_delivery_time_minutes'
FROM orders
WHERE status = 'DELIVERED'
    AND delivered_at IS NOT NULL
    AND placed_at IS NOT NULL
GROUP BY delivery_category
ORDER BY total_orders DESC;


-- Query 23 – Delivery Partner-wise Performance Analysis
SELECT dp.partner_id, dp.full_name AS delivery_partner,
COUNT(o.order_id) AS total_delivered_orders,
ROUND(AVG(EXTRACT(EPOCH FROM (o.delivered_at - o.picked_up_at)) / 60), 2) AS avg_delivery_time_minutes
FROM delivery_partners AS dp
INNER JOIN orders AS o
    ON dp.partner_id = o.partner_id
WHERE o.status = 'DELIVERED'
    AND o.picked_up_at IS NOT NULL
    AND o.delivered_at IS NOT NULL
GROUP BY dp.partner_id, dp.full_name
ORDER BY total_delivered_orders DESC
LIMIT 10;

-- Query 24 – Order Cancellation Analysis
SELECT status AS cancellation_type, COUNT(order_id) AS total_cancelled_orders,
ROUND(COUNT(order_id) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS cancellation_percentage
FROM orders
WHERE status IN ('CANCELLED_BY_CUSTOMER', 'CANCELLED_BY_RESTAURANT')
GROUP BY status
ORDER BY total_cancelled_orders DESC;


-- Query 25 – Distance-wise Delivery Performance Analysis
SELECT
 CASE
   WHEN distance_km <= 5 THEN  ' Short Distance'
   WHEN distance_km <= 10 THEN 'Medium Distance'
  ELSE 'Long Distance'
END AS distance_category,
    COUNT(order_id) AS total_delivered_orders,
    ROUND(AVG(distance_km), 2) AS avg_distance_km,
    ROUND(AVG(EXTRACT(EPOCH FROM (delivered_at - picked_up_at)) / 60), 2) AS avg_delivery_time_minutes
FROM orders
WHERE status = 'DELIVERED'
    AND distance_km IS NOT NULL
    AND picked_up_at IS NOT NULL
    AND delivered_at IS NOT NULL
GROUP BY distance_category
ORDER BY avg_distance_km;

-- Module 06 – Payment & Coupon Analysis
SELECT COUNT(*) AS total_payment_records
FROM payments;
-- Query 26 – Payment Method-wise Transaction Analysis
SELECT
    method AS payment_method,
    COUNT(payment_id) AS total_transactions,
    COUNT(CASE WHEN payment_status = 'SUCCESS' THEN 1 END) AS successful_transactions,
    COUNT(CASE WHEN payment_status <> 'SUCCESS' THEN 1 END) AS unsuccessful_transactions,
    ROUND(SUM(CASE WHEN payment_status = 'SUCCESS' THEN amount ELSE 0 END), 2) AS successful_payment_amount
FROM payments
GROUP BY method
ORDER BY total_transactions DESC;

SELECT * FROM payments
LIMIT 10;

-- Query 27 – Payment Status-wise Analysis karte hain.
SELECT payment_status, COUNT(payment_id) AS total_transactions,
ROUND(COUNT(payment_id) * 100.0 / SUM(COUNT(payment_id)) OVER (), 2) AS transaction_percentage,
ROUND(SUM(amount), 2) AS total_payment_amount
FROM payments
GROUP BY payment_status
ORDER BY total_transactions DESC;

-- Module 06 – Payment & Coupon Analysis

-- Query 28 – Coupon-wise Usage & Discount Analysis
SELECT c.coupon_code,c.discount_pct,
COUNT(o.order_id) AS total_orders,
ROUND(COALESCE(SUM(o.discount), 0), 2) AS total_discount,
ROUND(AVG(o.discount), 2) AS avg_discount_per_order,
ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS total_revenue
FROM coupons AS c
LEFT JOIN orders AS o
ON c.coupon_code = o.coupon_code
AND o.status = 'DELIVERED'
GROUP BY c.coupon_code, c.discount_pct
ORDER BY total_orders DESC;

-- Query 29 – Coupon Discount Percentage-wise Performance Analysis karte hain

-- Query 29: Coupon Discount Percentage-wise Performance Analysis

SELECT c.discount_pct, COUNT(o.order_id) AS total_orders,
COUNT(DISTINCT c.coupon_code) AS total_coupons,
ROUND(SUM(o.discount), 2) AS total_discount,
  ROUND(AVG(o.discount), 2) AS avg_discount_per_order,
 ROUND(SUM(o.total_amount), 2) AS total_revenue
FROM coupons AS c
LEFT JOIN orders AS o
ON c.coupon_code = o.coupon_code
  AND o.status = 'DELIVERED '
GROUP BY c.discount_pct
ORDER BY total_orders DESC;

-- Query 30 – Food Rating vs Delivery Rating Analysis

-- Query 30: Food Rating vs Delivery Rating Analysis

SELECT ROUND(AVG(food_rating), 2) AS avg_food_rating,
ROUND(AVG(delivery_rating), 2) AS avg_delivery_rating,
    COUNT(food_rating) AS total_food_ratings,
    COUNT(delivery_rating) AS total_delivery_ratings
FROM reviews;

-- Rating-wise Customer Review Distribution
SELECT food_rating, COUNT(review_id) AS total_reviews,
ROUND(COUNT(review_id) * 100.0 / SUM(COUNT(review_id)) OVER (),2 ) AS review_percentage
FROM reviews
WHERE food_rating IS NOT NULL
GROUP BY food_rating
ORDER BY food_rating DESC;


-- Query 32: Delivery Rating-wise Customer Review Distribution
SELECT  delivery_rating, COUNT(review_id) AS total_reviews,
ROUND(COUNT(review_id) * 100.0 / SUM(COUNT(review_id)) OVER (), 2) AS review_percentage FROM reviews
WHERE delivery_rating IS NOT NULL
GROUP BY delivery_rating
ORDER BY delivery_rating DESC;

select count(distinct order_id) From orders;

-- Query 33 – Review Text Availability & Rating Analysis karte hain.

select *  From Reviews;

-- Query 33: Review Text Availability & Rating Analysis
SELECT
 CASE
  WHEN NULLIF(TRIM(review_text),'') IS NOT NULL THEN 'With Written Review'
 ELSE 'Rating Only'
  END AS review_type,
 COUNT(review_id) AS total_reviews,
ROUND(AVG(food_rating), 2) AS avg_food_rating,
 ROUND(AVG(delivery_rating), 2) AS avg_delivery_rating
FROM reviews
GROUP BY review_type
ORDER BY total_reviews DESC;

-- Customer Value & Business Analysis
-- Query 34: Top 10 Customers by Lifetime Spending
SELECT c.customer_id,c.full_name, COUNT(o.order_id) AS total_orders ,
ROUND(SUM(o.total_amount), 2) AS total_spending,
ROUND(AVG(o.total_amount), 2) AS avg_order_value FROM customers AS c
INNER JOIN orders AS o
ON c.customer_id = o.customer_id
WHERE o.status = 'DELIVERED'
GROUP BY c.customer_id, c.full_name
ORDER BY total_spending DESC
LIMIT 10 ;

-- Query 35 – Customer Spending Segmentation
WITH customer_spending 
AS (SELECT customer_id,SUM(total_amount) AS total_spending FROM orders
    WHERE status = 'DELIVERED'
    GROUP BY customer_id), customer_segments AS (
SELECT customer_id,total_spending,
NTILE(4) OVER (ORDER BY total_spending DESC) AS spending_quartile
FROM customer_spending)
SELECT 'Q' || spending_quartile AS customer_segment,COUNT(customer_id) AS total_customers,
ROUND(AVG(total_spending), 2) AS avg_customer_spending,
ROUND(SUM(total_spending), 2) AS total_segment_revenue
FROM customer_segments
GROUP BY spending_quartile
ORDER BY spending_quartile;

-- Query 36: Customer Recency & Purchase Frequency Analysis
WITH customer_activity AS (
 SELECT customer_id,COUNT(order_id) AS total_orders,
 MAX(placed_at) AS last_order_date FROM orders
WHERE status = 'DELIVERED'
GROUP BY customer_id),
dataset_date AS (
    SELECT MAX(placed_at) AS latest_order_date
    FROM orders
    WHERE status = 'DELIVERED')
SELECT ca.customer_id,c.full_name,ca.total_orders,ca.last_order_date,
(dd.latest_order_date::DATE - ca.last_order_date::DATE) AS days_since_last_order
FROM customer_activity AS ca
INNER JOIN customers AS c
    ON ca.customer_id = c.customer_id
CROSS JOIN dataset_date AS dd
ORDER BY days_since_last_order DESC
LIMIT 10;

-- Query 37 – Customer Cohort Retention Analysis
WITH customer_cohorts AS (
 SELECT customer_id,DATE_TRUNC('month', MIN(placed_at))::DATE AS cohort_month FROM orders
  WHERE status = 'DELIVERED'
 GROUP BY customer_id),
monthly_activity AS (SELECT DISTINCT customer_id,DATE_TRUNC('month', placed_at)::DATE AS activity_month
 FROM orders
WHERE status = 'DELIVERED'),
cohort_retention AS (
 SELECT cc.cohort_month,
   (EXTRACT(YEAR FROM ma.activity_month) * 12
   + EXTRACT(MONTH FROM ma.activity_month)
   - EXTRACT(YEAR FROM cc.cohort_month) * 12
   - EXTRACT(MONTH FROM cc.cohort_month)
        )::INT AS months_since_first_order,
        cc.customer_id
    FROM customer_cohorts AS cc
    INNER JOIN monthly_activity AS ma
        ON cc.customer_id = ma.customer_id
)
SELECT cr.cohort_month, cr.months_since_first_order,
    COUNT(DISTINCT cr.customer_id) AS active_customers,
    COUNT(DISTINCT cc.customer_id) AS cohort_size, ROUND(COUNT(DISTINCT cr.customer_id) * 100.0
/ COUNT(DISTINCT cc.customer_id),2) AS retention_percentage
FROM cohort_retention AS cr
INNER JOIN customer_cohorts AS cc
    ON cr.cohort_month = cc.cohort_month
GROUP BY cr.cohort_month, cr.months_since_first_order
ORDER BY cr.cohort_month, cr.months_since_first_order;

-- Query 38: RFM Customer Segmentation Analysis

WITH customer_rfm AS (
SELECT customer_id,COUNT(order_id) AS frequency,
SUM(total_amount) AS monetary,MAX(placed_at)::DATE AS last_order_date FROM orders
WHERE status = 'DELIVERED'
GROUP BY customer_id),rfm_scores AS (
SELECT customer_id,(MAX(last_order_date) OVER () - last_order_date) AS recency_days,frequency,monetary, 6 - NTILE(5) OVER (
ORDER BY last_order_date DESC) AS recency_score, 6 - NTILE(5) OVER (ORDER BY frequency DESC) AS frequency_score,
6 - NTILE(5) OVER (ORDER BY monetary DESC) AS monetary_scoreFROM customer_rfm),
customer_segments AS (SELECT customer_id,recency_days,frequency,monetary,recency_score,frequency_score, monetary_score,
CASE
WHEN recency_score >= 4 AND frequency_score >= 4  AND monetary_score >= 4 THEN 'Champions'
WHEN frequency_score >= 4
 AND monetary_score >= 3
   THEN 'Loyal Customers'
  WHEN recency_score >= 4
 AND frequency_score >= 2
 THEN 'Potential Loyalists'
 WHEN recency_score <= 2 AND frequency_score >= 3
THEN 'At Risk Customers'
ELSE 'Others'
END AS customer_segment
    FROM rfm_scores)
SELECT
    customer_segment,
    COUNT(customer_id) AS total_customers,
    ROUND(AVG(recency_days), 2) AS avg_recency_days,
    ROUND(AVG(frequency), 2) AS avg_orders,
    ROUND(AVG(monetary), 2) AS avg_customer_spending,
    ROUND(SUM(monetary), 2) AS total_revenue
FROM customer_segments
GROUP BY customer_segment
ORDER BY total_revenue DESC;

-- Query 39: Monthly Revenue Growth Analysis
WITH monthly_revenue AS 
( SELECT DATE_TRUNC('month', placed_at)::DATE AS order_month,SUM(total_amount) AS total_revenue
    FROM orders
    WHERE status = 'DELIVERED'
    GROUP BY order_month),
revenue_comparison AS (
SELECT order_month,total_revenue,LAG(total_revenue) OVER (ORDER BY order_month) AS previous_month_revenue
FROM monthly_revenue)
SELECT order_month,ROUND(total_revenue, 2) AS current_month_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(total_revenue - previous_month_revenue, 2) AS revenue_change,
    ROUND((total_revenue - previous_month_revenue) * 100.0/ NULLIF(previous_month_revenue, 0),2) AS revenue_growth_percentage
FROM revenue_comparison
ORDER BY order_month;


-- Query 40: Restaurant Performance Ranking
WITH restaurant_sales AS (
    SELECT
        restaurant_id,
        COUNT(order_id) AS total_orders,
        ROUND(SUM(total_amount), 2) AS total_revenue,
        ROUND(AVG(total_amount), 2) AS avg_order_value
    FROM orders
    WHERE status = 'DELIVERED'
    GROUP BY restaurant_id
),
restaurant_ratings AS (
    -- Step 2: Calculate restaurant-wise customer ratings
    SELECT
        restaurant_id,
        COUNT(review_id) AS total_reviews,
        ROUND(AVG(food_rating), 2) AS avg_food_rating
    FROM reviews
    WHERE food_rating IS NOT NULL
    GROUP BY restaurant_id
),
restaurant_delivery AS (
    -- Step 3: Calculate average delivery duration
    SELECT
        restaurant_id,
        ROUND(
            AVG(EXTRACT(EPOCH FROM (delivered_at - picked_up_at)) / 60),
            2
        ) AS avg_delivery_time_minutes
    FROM orders
    WHERE status = 'DELIVERED'
        AND picked_up_at IS NOT NULL
        AND delivered_at IS NOT NULL
    GROUP BY restaurant_id
)
SELECT Count(distinct(name)) From Restaurants;


-- Query 40: Restaurant Performance Ranking
WITH restaurant_sales AS (
    SELECT
        restaurant_id,
        COUNT(order_id) AS total_orders,
        ROUND(SUM(total_amount), 2) AS total_revenue,
        ROUND(AVG(total_amount), 2) AS avg_order_value
    FROM orders
    WHERE status = 'DELIVERED'
    GROUP BY restaurant_id
),
restaurant_ratings AS (
    SELECT
        restaurant_id,
        COUNT(review_id) AS total_reviews,
        ROUND(AVG(food_rating), 2) AS avg_food_rating
    FROM reviews
    WHERE food_rating IS NOT NULL
    GROUP BY restaurant_id
),
restaurant_delivery AS (
    SELECT
        restaurant_id,
        ROUND(AVG(EXTRACT(EPOCH FROM (delivered_at - picked_up_at)) / 60), 2) AS avg_delivery_time_minutes
    FROM orders
    WHERE status = 'DELIVERED'
        AND picked_up_at IS NOT NULL
        AND delivered_at IS NOT NULL
    GROUP BY restaurant_id
)
SELECT r.restaurant_id,r.name AS restaurant_name,rs.total_orders,rs.total_revenue,rs.avg_order_value,rr.avg_food_rating, rr.total_reviews,
    rd.avg_delivery_time_minutes,
    DENSE_RANK() OVER (
        ORDER BY rs.total_revenue DESC
    ) AS revenue_rank
FROM restaurant_sales AS rs
INNER JOIN restaurants AS r
    ON rs.restaurant_id = r.restaurant_id
LEFT JOIN restaurant_ratings AS rr
    ON r.restaurant_id = rr.restaurant_id
LEFT JOIN restaurant_delivery AS rd
    ON r.restaurant_id = rd.restaurant_id
ORDER BY revenue_rank
LIMIT 10;

select * From orders;