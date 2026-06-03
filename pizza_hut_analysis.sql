CREATE DATABASE Pizzahut;
USE Pizzahut;
SELECT * FROM pizzas;

CREATE TABLE orders (
    order_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_time TIME NOT NULL,
    PRIMARY KEY (order_id)
);

CREATE TABLE order_details (
    order_details_id INT NOT NULL,
    order_id INT NOT NULL,
    pizza_id TEXT NOT NULL,
    quantity INT NOT NULL,
    PRIMARY KEY (order_details_id)
);

SELECT * FROM order_details;
SELECT * FROM orders;

-- Retrieve the total number of orders placed.
  SELECT COUNT(order_id) AS Total_Orders FROM orders;

-- Calculate the total revenue generated from pizza sales.
 SELECT 
    ROUND(SUM(p.price * o.quantity), 2) AS Total_Revenue
FROM order_details o
        JOIN pizzas p 
        ON o.pizza_id = p.pizza_id;
 
 -- Identify the highest-priced pizza.
SELECT 
    pt.name, 
    p.price 
FROM pizzas p
        JOIN pizza_types pt 
        ON p.pizza_type_id = pt.pizza_type_id
ORDER BY p.price  DESC
LIMIT 1;

-- Identify the most common pizza size ordered.
SELECT 
    p.size, 
    COUNT(od.order_details_id) AS order_count
FROM pizzas p
JOIN order_details od 
ON p.pizza_id = od.pizza_id
GROUP BY size
ORDER BY order_count DESC;

-- List the top 5 most ordered pizza types along with their quantities.
SELECT 
    pt.name, 
    SUM(od.quantity) AS order_quantity
FROM order_details od
        JOIN pizzas p 
        ON od.pizza_id = p.pizza_id
        JOIN pizza_types pt 
        ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY order_quantity DESC
LIMIT 5;

-- Join the necessary tables to find the total quantity of each pizza category ordered.
SELECT pt.category, 
SUM(od.quantity) AS order_quantity
FROM order_details od
        JOIN pizzas p 
        ON od.pizza_id = p.pizza_id
        JOIN pizza_types pt 
        ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category
ORDER BY order_quantity DESC;

-- Determine the distribution of orders by hour of the day.
SELECT 
    HOUR(order_time) AS per_hour_orders,
    COUNT(order_id) AS order_count
FROM orders
GROUP BY HOUR(order_time)
ORDER BY order_count DESC;

-- find the category-wise distribution of pizzas.
SELECT category, COUNT(name) AS pizza_count  FROM pizza_types
GROUP BY category;
        
-- Group the orders by date and calculate the average number of pizzas ordered per day.
WITH order_quantity AS(
SELECT 
    o.order_date, 
    SUM(od.quantity) AS quantity_ordered
FROM orders o 
	JOIN order_details od 
	ON o.order_id = od.order_id
GROUP BY o.order_date)
SELECT 
    ROUND(AVG(quantity_ordered),0) AS avg_quantity_ordered
FROM order_quantity;

-- Determine the top 3 most ordered pizza types based on revenue.
SELECT pt.name, 
       ROUND(SUM(p.price * od.quantity), 2) AS Revenue
FROM order_details od
        JOIN pizzas p 
        ON od.pizza_id = p.pizza_id
        JOIN pizza_types pt 
        ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY Revenue DESC
LIMIT 3;

-- Calculate the percentage contribution of each pizza type to total revenue.
 -- WITH Per_Distri_by_Rev AS(SELECT pt.category, COUNT(od.order_id) AS order_quantity,
--        ROUND(SUM(p.price * od.quantity), 2) AS Revenue
-- FROM order_details od
--         JOIN pizzas p 
--         ON od.pizza_id = p.pizza_id
--         JOIN pizza_types pt 
--         ON p.pizza_type_id = pt.pizza_type_id
-- GROUP BY pt.category
-- ORDER BY Revenue DESC
-- )
-- SELECT *,
-- ROUND((Revenue / order_quantity),2) AS Per_Revenue
-- FROM Per_Distri_by_Rev;

 SELECT 
    pt.category,
    ROUND(SUM(od.quantity * p.price) 
    / (SELECT 
          ROUND(SUM(od.quantity * p.price), 2) AS Total_Revenue
      FROM order_details od
				JOIN pizzas p 
                ON od.pizza_id = p.pizza_id) * 100,2) AS Revenue
FROM pizza_types pt
	  JOIN pizzas p 
      ON pt.pizza_type_id = p.pizza_type_id
	  JOIN order_details od 
      ON p.pizza_id = od.pizza_id
GROUP BY pt.category
ORDER BY Revenue DESC;

-- Analyze the cumulative revenue generated over time.
SELECT order_date, 
       Revenue, 
       ROUND(SUM(Revenue) OVER(ORDER BY order_date),2) AS Cum_Revenue
FROM(
SELECT o.order_date,
       ROUND(SUM(od.quantity * p.price),2) AS Revenue 
FROM  pizzas p 
JOIN order_details od
ON p.pizza_id = od.pizza_id
JOIN orders o 
ON od.order_id = o.order_id
GROUP BY o.order_date
ORDER BY Revenue DESC) AS Total_Revenue;

-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.
SELECT 
    category, 
    name, 
    Revenue   
FROM(
SELECT 
    *, 
    RANK() OVER(PARTITION BY category ORDER BY Revenue DESC) AS Ranking 
FROM (
SELECT 
    pt.category, 
    pt.name,
    ROUND(SUM(od.quantity * p.price),2) AS Revenue 
FROM pizza_types pt
JOIN pizzas p 
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od 
ON p.pizza_id = od .pizza_id
GROUP BY pt.category, pt.name
) AS Total_Revenue
) AS Rn
WHERE Ranking <=3;


