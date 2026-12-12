-- =====================================================
-- TXON Business Analytics Internship - Week 02
-- File 03: Business queries
-- Run order: 01_create_schema.sql, 02_load_data.sql, then this file
-- All money is in USD. "Net value" = quantity x price x (1 - discount).
-- Every query uses the view v_order_values, which leaves out
-- orders with a zero quantity, missing price/discount or a discount over 100%.
-- =====================================================


-- QUERY 01: Row counts - quick check that the data loaded correctly
-- Expected: 179 orders, 49 customers, 4 regions, 3 channels, 12 products
SELECT 'orders'    AS table_name, COUNT(*) AS row_count FROM orders
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'regions',   COUNT(*) FROM regions
UNION ALL SELECT 'channels',  COUNT(*) FROM channels
UNION ALL SELECT 'products',  COUNT(*) FROM products
UNION ALL SELECT 'valid orders (in view)', COUNT(*) FROM v_order_values;


-- QUERY 02: Net value, profit and margin by region (JOIN + GROUP BY)
-- LEFT JOIN keeps the one order that has no region (shown as 'Unknown')
SELECT
    COALESCE(r.region_name, 'Unknown')            AS region,
    COUNT(*)                                      AS orders,
    ROUND(SUM(v.net_value), 2)                    AS net_value_usd,
    ROUND(SUM(v.gross_profit), 2)                 AS gross_profit_usd,
    ROUND(AVG(v.net_value), 2)                    AS avg_order_value_usd
FROM v_order_values v
LEFT JOIN regions r ON r.region_id = v.region_id
GROUP BY COALESCE(r.region_name, 'Unknown')
ORDER BY net_value_usd DESC;


-- QUERY 03: Net value and margin by product category (JOIN + GROUP BY)
-- Margin only uses orders that have a unit cost, so profit and value match
SELECT
    p.category,
    COUNT(*)                                                   AS orders,
    ROUND(SUM(v.net_value), 2)                                 AS net_value_usd,
    ROUND(SUM(v.gross_profit), 2)                              AS gross_profit_usd,
    ROUND(100.0 * SUM(v.gross_profit)
          / SUM(CASE WHEN v.gross_profit IS NOT NULL THEN v.net_value END), 1) AS margin_pct
FROM v_order_values v
JOIN products p ON p.product_id = v.product_id
GROUP BY p.category
ORDER BY net_value_usd DESC;


-- QUERY 04: Sales channels and payment status (JOIN + GROUP BY + HAVING)
-- HAVING keeps only combinations with at least 10 orders
SELECT
    c.channel_name                  AS channel,
    v.payment_status,
    COUNT(*)                        AS orders,
    ROUND(SUM(v.net_value), 2)      AS net_value_usd
FROM v_order_values v
JOIN channels c ON c.channel_id = v.channel_id
GROUP BY c.channel_name, v.payment_status
HAVING COUNT(*) >= 10
ORDER BY c.channel_name, net_value_usd DESC;


-- QUERY 05: Key KPIs - average order value (AOV) and repeat customer rate
-- A repeat customer is a customer with 2 or more valid orders.
-- Orders with no customer ID are left out of the customer measures.
WITH customer_orders AS (
    SELECT customer_id, COUNT(*) AS orders
    FROM v_order_values
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT
    (SELECT COUNT(*) FROM v_order_values)                               AS total_orders,
    (SELECT ROUND(SUM(net_value), 2) FROM v_order_values)               AS net_value_usd,
    (SELECT ROUND(AVG(net_value), 2) FROM v_order_values)               AS avg_order_value_usd,
    COUNT(*)                                                            AS customers_with_orders,
    SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END)                        AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END) / COUNT(*), 1) AS repeat_customer_rate_pct,
    ROUND(AVG(orders), 2)                                               AS avg_orders_per_customer
FROM customer_orders;


-- QUERY 06: Top 10 products by net value (JOIN + GROUP BY + LIMIT)
SELECT
    p.product_name,
    p.category,
    SUM(v.quantity)                 AS units_sold,
    ROUND(SUM(v.net_value), 2)      AS net_value_usd,
    ROUND(SUM(v.gross_profit), 2)   AS gross_profit_usd
FROM v_order_values v
JOIN products p ON p.product_id = v.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY net_value_usd DESC
LIMIT 10;


-- QUERY 07: Month-over-month sales change (CTE + LAG window function)
-- The data has no orders in Nov or Dec 2025, so the last month is October.
WITH monthly AS (
    SELECT order_month, ROUND(SUM(net_value), 2) AS net_value_usd, COUNT(*) AS orders
    FROM v_order_values
    GROUP BY order_month
)
SELECT
    order_month,
    orders,
    net_value_usd,
    LAG(net_value_usd) OVER (ORDER BY order_month)   AS previous_month_usd,
    ROUND(net_value_usd - LAG(net_value_usd) OVER (ORDER BY order_month), 2) AS change_usd,
    ROUND(100.0 * (net_value_usd - LAG(net_value_usd) OVER (ORDER BY order_month))
          / LAG(net_value_usd) OVER (ORDER BY order_month), 1)              AS change_pct
FROM monthly
ORDER BY order_month;


-- QUERY 08: Customer cohorts - how many customers from each first-order month
-- came back in later months (CTEs + window function)
-- cohort_month = month of the customer's first valid order
-- months_since_first = how many months later the order happened
-- month_N = customers from the cohort who ordered again N months after their first order
-- (only months 0 to 3 are shown to keep the table readable)
WITH first_order AS (
    SELECT customer_id, MIN(order_month) AS cohort_month
    FROM v_order_values
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
activity AS (
    SELECT DISTINCT
        v.customer_id,
        f.cohort_month,
        (CAST(substr(v.order_month,1,4) AS INTEGER) - CAST(substr(f.cohort_month,1,4) AS INTEGER)) * 12
        + (CAST(substr(v.order_month,6,2) AS INTEGER) - CAST(substr(f.cohort_month,6,2) AS INTEGER)) AS months_since_first
    FROM v_order_values v
    JOIN first_order f ON f.customer_id = v.customer_id
),
cohort_size AS (
    SELECT cohort_month, COUNT(*) AS customers FROM first_order GROUP BY cohort_month
)
SELECT
    a.cohort_month,
    s.customers                               AS cohort_customers,
    SUM(CASE WHEN a.months_since_first = 0 THEN 1 ELSE 0 END) AS month_0,
    SUM(CASE WHEN a.months_since_first = 1 THEN 1 ELSE 0 END) AS month_1,
    SUM(CASE WHEN a.months_since_first = 2 THEN 1 ELSE 0 END) AS month_2,
    SUM(CASE WHEN a.months_since_first = 3 THEN 1 ELSE 0 END) AS month_3,
    ROUND(100.0 * SUM(CASE WHEN a.months_since_first = 1 THEN 1 ELSE 0 END) / s.customers, 1) AS month_1_retention_pct
FROM activity a
JOIN cohort_size s ON s.cohort_month = a.cohort_month
GROUP BY a.cohort_month, s.customers
ORDER BY a.cohort_month;


-- QUERY 09: Best customers (JOIN + GROUP BY + HAVING)
-- HAVING keeps only customers with 4 or more valid orders
SELECT
    v.customer_id,
    COUNT(*)                        AS orders,
    ROUND(SUM(v.net_value), 2)      AS net_value_usd,
    ROUND(AVG(v.net_value), 2)      AS avg_order_value_usd,
    MIN(v.order_date)               AS first_order,
    MAX(v.order_date)               AS last_order
FROM v_order_values v
WHERE v.customer_id IS NOT NULL
GROUP BY v.customer_id
HAVING COUNT(*) >= 4
ORDER BY net_value_usd DESC, orders DESC;


-- QUERY 10: Refunded orders by product category (JOIN + GROUP BY)
-- Shows how much of each category's net value comes from refunded orders
SELECT
    p.category,
    ROUND(SUM(v.net_value), 2)                                                        AS net_value_usd,
    ROUND(SUM(CASE WHEN v.payment_status = 'Refunded' THEN v.net_value ELSE 0 END), 2) AS refunded_usd,
    ROUND(100.0 * SUM(CASE WHEN v.payment_status = 'Refunded' THEN v.net_value ELSE 0 END)
          / SUM(v.net_value), 1)                                                      AS refunded_pct
FROM v_order_values v
JOIN products p ON p.product_id = v.product_id
GROUP BY p.category
ORDER BY refunded_pct DESC;
