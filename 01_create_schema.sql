-- =====================================================
-- TXON Business Analytics Internship - Week 02
-- File 01: Create the database tables
-- Database: SQLite
-- Source: the cleaned sales data from my Week 01 workbook
-- =====================================================

DROP VIEW  IF EXISTS v_order_values;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS regions;
DROP TABLE IF EXISTS channels;

CREATE TABLE customers (
    customer_id   TEXT PRIMARY KEY
);

CREATE TABLE regions (
    region_id     INTEGER PRIMARY KEY,
    region_name   TEXT NOT NULL UNIQUE
);

CREATE TABLE channels (
    channel_id    INTEGER PRIMARY KEY,
    channel_name  TEXT NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id    INTEGER PRIMARY KEY,
    product_name  TEXT NOT NULL UNIQUE,
    category      TEXT NOT NULL
);

CREATE TABLE orders (
    order_id        TEXT PRIMARY KEY,
    order_date      TEXT NOT NULL,          -- format YYYY-MM-DD
    customer_id     TEXT REFERENCES customers(customer_id),   -- blank for 1 order
    region_id       INTEGER REFERENCES regions(region_id),    -- blank for 1 order
    product_id      INTEGER NOT NULL REFERENCES products(product_id),
    channel_id      INTEGER NOT NULL REFERENCES channels(channel_id),
    quantity        INTEGER,                -- blank for 1 order
    unit_price_usd  REAL,                   -- blank for 1 order
    unit_cost_usd   REAL,                   -- blank for 1 order
    discount_rate   REAL,                   -- blank for 1 order
    payment_status  TEXT NOT NULL
);

-- A view that applies the same rules I used in Week 01.
-- An order is only counted if quantity > 0, price is present,
-- and the discount is between 0% and 100%.
-- Net value = quantity x price x (1 - discount)
CREATE VIEW v_order_values AS
SELECT
    o.order_id,
    o.order_date,
    strftime('%Y-%m', o.order_date)                         AS order_month,
    o.customer_id,
    o.region_id,
    o.product_id,
    o.channel_id,
    o.payment_status,
    o.quantity,
    ROUND(o.quantity * o.unit_price_usd * (1 - o.discount_rate), 2) AS net_value,
    CASE WHEN o.unit_cost_usd IS NOT NULL
         THEN ROUND(o.quantity * o.unit_price_usd * (1 - o.discount_rate)
                    - o.quantity * o.unit_cost_usd, 2)
    END                                                     AS gross_profit
FROM orders o
WHERE o.quantity > 0
  AND o.unit_price_usd IS NOT NULL
  AND o.discount_rate IS NOT NULL
  AND o.discount_rate BETWEEN 0 AND 1;
