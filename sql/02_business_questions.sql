-- ============================================================
-- Business questions answered with SQL
-- ============================================================

-- Q1. Revenue and order volume by product category
SELECT
    category,
    COUNT(DISTINCT order_id)      AS orders,
    SUM(quantity)                 AS units_sold,
    ROUND(SUM(line_total), 2)     AS revenue,
    ROUND(AVG(line_total), 2)     AS avg_order_value
FROM transactions
GROUP BY category
ORDER BY revenue DESC;

-- Q2. Which sales channel drives the most revenue?
SELECT
    channel,
    COUNT(DISTINCT order_id)      AS orders,
    ROUND(SUM(line_total), 2)     AS revenue,
    ROUND(100.0 * SUM(line_total) / (SELECT SUM(line_total) FROM transactions), 1) AS pct_of_revenue
FROM transactions
GROUP BY channel
ORDER BY revenue DESC;

-- Q3. Monthly revenue trend (seasonality)
SELECT
    strftime('%Y-%m', order_date)  AS month,
    COUNT(DISTINCT order_id)       AS orders,
    ROUND(SUM(line_total), 2)      AS revenue
FROM transactions
GROUP BY month
ORDER BY month;

-- Q4. Repeat vs one-time customers (a core retention metric)
WITH orders_per_customer AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS n_orders
    FROM transactions
    GROUP BY customer_id
)
SELECT
    CASE WHEN n_orders = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
    COUNT(*)                                                 AS customers,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders_per_customer), 1) AS pct_of_customers
FROM orders_per_customer
GROUP BY customer_type;

-- Q5. Top 10 customers by lifetime spend
SELECT
    customer_id,
    customer_name,
    COUNT(DISTINCT order_id)   AS orders,
    ROUND(SUM(line_total), 2)  AS lifetime_value
FROM transactions
GROUP BY customer_id, customer_name
ORDER BY lifetime_value DESC
LIMIT 10;
