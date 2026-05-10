-- ============================================================
--  SQL BUSINESS CASE STUDY — E-Commerce Analytics
--  Author  : Akshitha Deshagouni
--  Database: MySQL
--  Description: 20 real interview-level SQL queries covering
--               window functions, CTEs, subqueries,
--               aggregations, and business reporting.
-- ============================================================


-- ─────────────────────────────────────────────
--  SCHEMA SETUP
-- ─────────────────────────────────────────────

CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

CREATE TABLE IF NOT EXISTS customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city          VARCHAR(50),
    state         VARCHAR(50),
    segment       VARCHAR(30),       -- Consumer / Corporate / Home Office
    join_date     DATE
);

CREATE TABLE IF NOT EXISTS products (
    product_id    VARCHAR(20) PRIMARY KEY,
    product_name  VARCHAR(150),
    category      VARCHAR(50),
    sub_category  VARCHAR(50),
    cost_price    DECIMAL(10,2)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id      VARCHAR(20),
    order_date    DATE,
    ship_date     DATE,
    customer_id   INT,
    product_id    VARCHAR(20),
    quantity      INT,
    unit_price    DECIMAL(10,2),
    discount      DECIMAL(4,2),
    revenue       DECIMAL(10,2),
    profit        DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id)  REFERENCES products(product_id)
);

CREATE TABLE IF NOT EXISTS returns (
    order_id   VARCHAR(20),
    reason     VARCHAR(100),
    return_date DATE
);


-- ─────────────────────────────────────────────
--  QUERY 1: Total Revenue, Profit & Orders
--  Concept: Basic aggregation
-- ─────────────────────────────────────────────
SELECT
    COUNT(DISTINCT order_id)   AS total_orders,
    SUM(revenue)               AS total_revenue,
    SUM(profit)                AS total_profit,
    ROUND(SUM(profit)/SUM(revenue)*100, 2) AS profit_margin_pct
FROM orders;


-- ─────────────────────────────────────────────
--  QUERY 2: Monthly Revenue Trend
--  Concept: DATE functions + aggregation
-- ─────────────────────────────────────────────
SELECT
    DATE_FORMAT(order_date, '%Y-%m')  AS month,
    COUNT(DISTINCT order_id)          AS orders,
    ROUND(SUM(revenue), 2)            AS monthly_revenue,
    ROUND(SUM(profit), 2)             AS monthly_profit
FROM orders
GROUP BY month
ORDER BY month;


-- ─────────────────────────────────────────────
--  QUERY 3: Revenue by Category & Sub-Category
--  Concept: Multi-level GROUP BY
-- ─────────────────────────────────────────────
SELECT
    p.category,
    p.sub_category,
    COUNT(DISTINCT o.order_id)      AS orders,
    ROUND(SUM(o.revenue), 2)        AS revenue,
    ROUND(SUM(o.profit), 2)         AS profit,
    ROUND(AVG(o.discount)*100, 1)   AS avg_discount_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category, p.sub_category
ORDER BY revenue DESC;


-- ─────────────────────────────────────────────
--  QUERY 4: Top 10 Customers by Revenue
--  Concept: JOIN + ORDER BY + LIMIT
-- ─────────────────────────────────────────────
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    c.city,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(o.revenue), 2)   AS total_revenue,
    ROUND(SUM(o.profit), 2)    AS total_profit
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment, c.city
ORDER BY total_revenue DESC
LIMIT 10;


-- ─────────────────────────────────────────────
--  QUERY 5: Customer Segmentation by Revenue
--  Concept: CASE + aggregation
-- ─────────────────────────────────────────────
SELECT
    CASE
        WHEN SUM(o.revenue) >= 10000 THEN 'High Value'
        WHEN SUM(o.revenue) >= 3000  THEN 'Mid Value'
        ELSE 'Low Value'
    END AS customer_tier,
    COUNT(DISTINCT c.customer_id) AS customers,
    ROUND(SUM(o.revenue), 2)      AS total_revenue
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id
ORDER BY total_revenue DESC;


-- ─────────────────────────────────────────────
--  QUERY 6: Year-over-Year Revenue Growth
--  Concept: Subquery + LAG window function
-- ─────────────────────────────────────────────
WITH yearly AS (
    SELECT
        YEAR(order_date)       AS yr,
        ROUND(SUM(revenue), 2) AS revenue
    FROM orders
    GROUP BY yr
)
SELECT
    yr,
    revenue,
    LAG(revenue) OVER (ORDER BY yr)  AS prev_year_revenue,
    ROUND((revenue - LAG(revenue) OVER (ORDER BY yr))
          / LAG(revenue) OVER (ORDER BY yr) * 100, 2) AS yoy_growth_pct
FROM yearly;


-- ─────────────────────────────────────────────
--  QUERY 7: Running Total Revenue (Cumulative)
--  Concept: Window function — SUM OVER
-- ─────────────────────────────────────────────
SELECT
    DATE_FORMAT(order_date, '%Y-%m')       AS month,
    ROUND(SUM(revenue), 2)                 AS monthly_revenue,
    ROUND(SUM(SUM(revenue)) OVER
          (ORDER BY DATE_FORMAT(order_date,'%Y-%m')), 2) AS cumulative_revenue
FROM orders
GROUP BY month
ORDER BY month;


-- ─────────────────────────────────────────────
--  QUERY 8: Rank Products by Revenue
--  Concept: DENSE_RANK window function
-- ─────────────────────────────────────────────
SELECT
    p.product_name,
    p.category,
    ROUND(SUM(o.revenue), 2)  AS revenue,
    DENSE_RANK() OVER (PARTITION BY p.category
                       ORDER BY SUM(o.revenue) DESC) AS rank_in_category
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY p.category, rank_in_category;


-- ─────────────────────────────────────────────
--  QUERY 9: Products with Negative Profit
--  Concept: HAVING + business logic
-- ─────────────────────────────────────────────
SELECT
    p.product_name,
    p.category,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(SUM(o.revenue), 2)   AS revenue,
    ROUND(SUM(o.profit), 2)    AS total_profit,
    ROUND(AVG(o.discount)*100, 1) AS avg_discount_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category
HAVING total_profit < 0
ORDER BY total_profit ASC;


-- ─────────────────────────────────────────────
--  QUERY 10: Return Rate by Category
--  Concept: LEFT JOIN + NULL handling
-- ─────────────────────────────────────────────
SELECT
    p.category,
    COUNT(DISTINCT o.order_id)                    AS total_orders,
    COUNT(DISTINCT r.order_id)                    AS returned_orders,
    ROUND(COUNT(DISTINCT r.order_id) /
          COUNT(DISTINCT o.order_id) * 100, 2)    AS return_rate_pct
FROM orders o
JOIN products p  ON o.product_id  = p.product_id
LEFT JOIN returns r ON o.order_id = r.order_id
GROUP BY p.category
ORDER BY return_rate_pct DESC;


-- ─────────────────────────────────────────────
--  QUERY 11: Average Order Value by Segment
--  Concept: Nested aggregation
-- ─────────────────────────────────────────────
SELECT
    c.segment,
    COUNT(DISTINCT o.order_id)       AS orders,
    ROUND(SUM(o.revenue), 2)         AS revenue,
    ROUND(SUM(o.revenue) /
          COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY avg_order_value DESC;


-- ─────────────────────────────────────────────
--  QUERY 12: Customers with No Orders in Last 6 Months
--  Concept: NOT IN + subquery (churn detection)
-- ─────────────────────────────────────────────
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.city
HAVING last_order_date < DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
    OR last_order_date IS NULL
ORDER BY last_order_date;


-- ─────────────────────────────────────────────
--  QUERY 13: Day-of-Week Revenue Pattern
--  Concept: DAYNAME + aggregation
-- ─────────────────────────────────────────────
SELECT
    DAYNAME(order_date)            AS day_of_week,
    COUNT(DISTINCT order_id)       AS orders,
    ROUND(SUM(revenue), 2)         AS revenue,
    ROUND(AVG(revenue), 2)         AS avg_revenue_per_order
FROM orders
GROUP BY DAYNAME(order_date), DAYOFWEEK(order_date)
ORDER BY DAYOFWEEK(order_date);


-- ─────────────────────────────────────────────
--  QUERY 14: Impact of Discount on Profit
--  Concept: CASE bucketing + analysis
-- ─────────────────────────────────────────────
SELECT
    CASE
        WHEN discount = 0          THEN 'No Discount'
        WHEN discount BETWEEN 0.01 AND 0.10 THEN '1–10%'
        WHEN discount BETWEEN 0.11 AND 0.20 THEN '11–20%'
        ELSE 'Above 20%'
    END AS discount_bucket,
    COUNT(*)                        AS transactions,
    ROUND(AVG(profit), 2)           AS avg_profit,
    ROUND(AVG(profit/revenue)*100, 2) AS avg_margin_pct
FROM orders
WHERE revenue > 0
GROUP BY discount_bucket
ORDER BY avg_margin_pct DESC;


-- ─────────────────────────────────────────────
--  QUERY 15: State-wise Revenue & Profit Rank
--  Concept: RANK() over geography
-- ─────────────────────────────────────────────
SELECT
    c.state,
    ROUND(SUM(o.revenue), 2)  AS revenue,
    ROUND(SUM(o.profit), 2)   AS profit,
    RANK() OVER (ORDER BY SUM(o.revenue) DESC) AS revenue_rank
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.state
ORDER BY revenue_rank;


-- ─────────────────────────────────────────────
--  QUERY 16: Customer Retention — Repeat Buyers
--  Concept: HAVING + COUNT DISTINCT
-- ─────────────────────────────────────────────
SELECT
    COUNT(*) AS repeat_customers
FROM (
    SELECT customer_id
    FROM orders
    GROUP BY customer_id
    HAVING COUNT(DISTINCT order_id) > 1
) AS repeat_buyers;


-- ─────────────────────────────────────────────
--  QUERY 17: First vs Latest Order per Customer
--  Concept: MIN/MAX + window functions
-- ─────────────────────────────────────────────
SELECT
    c.customer_name,
    MIN(o.order_date)  AS first_order,
    MAX(o.order_date)  AS latest_order,
    DATEDIFF(MAX(o.order_date), MIN(o.order_date)) AS customer_lifespan_days,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY customer_lifespan_days DESC;


-- ─────────────────────────────────────────────
--  QUERY 18: Moving Average (3-Month) Revenue
--  Concept: Window frame clause
-- ─────────────────────────────────────────────
WITH monthly AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS month,
        ROUND(SUM(revenue), 2)           AS revenue
    FROM orders
    GROUP BY month
)
SELECT
    month,
    revenue,
    ROUND(AVG(revenue) OVER (
        ORDER BY month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_3m
FROM monthly;


-- ─────────────────────────────────────────────
--  QUERY 19: Shipping Delay Analysis
--  Concept: DATEDIFF + CASE
-- ─────────────────────────────────────────────
SELECT
    CASE
        WHEN DATEDIFF(ship_date, order_date) <= 2 THEN 'Fast (<= 2 days)'
        WHEN DATEDIFF(ship_date, order_date) <= 5 THEN 'Standard (3–5 days)'
        ELSE 'Delayed (> 5 days)'
    END AS shipping_speed,
    COUNT(DISTINCT order_id)   AS orders,
    ROUND(AVG(revenue), 2)     AS avg_order_value,
    ROUND(SUM(revenue), 2)     AS total_revenue
FROM orders
WHERE ship_date IS NOT NULL
GROUP BY shipping_speed
ORDER BY orders DESC;


-- ─────────────────────────────────────────────
--  QUERY 20: Executive Summary KPI View
--  Concept: Multi-metric CTE for reporting
-- ─────────────────────────────────────────────
WITH kpis AS (
    SELECT
        ROUND(SUM(revenue), 0)                           AS total_revenue,
        ROUND(SUM(profit), 0)                            AS total_profit,
        ROUND(SUM(profit)/SUM(revenue)*100, 1)           AS profit_margin,
        COUNT(DISTINCT order_id)                         AS total_orders,
        COUNT(DISTINCT customer_id)                      AS unique_customers,
        ROUND(SUM(revenue)/COUNT(DISTINCT order_id), 0)  AS avg_order_value,
        ROUND(SUM(revenue)/COUNT(DISTINCT customer_id),0) AS revenue_per_customer
    FROM orders
)
SELECT
    CONCAT('₹', FORMAT(total_revenue, 0))        AS "Total Revenue",
    CONCAT('₹', FORMAT(total_profit, 0))         AS "Total Profit",
    CONCAT(profit_margin, '%')                   AS "Profit Margin",
    total_orders                                 AS "Total Orders",
    unique_customers                             AS "Unique Customers",
    CONCAT('₹', FORMAT(avg_order_value, 0))      AS "Avg Order Value",
    CONCAT('₹', FORMAT(revenue_per_customer, 0)) AS "Revenue / Customer"
FROM kpis;
