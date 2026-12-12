# TXON_02 - SQL Business Querying & Customer Cohort Metrics

Week 02 task of the TXON Business Analytics Internship.
Made by: **[Your Name]**

## What this project is
I put the cleaned sales data from my Week 01 task into a small SQL database (SQLite) and wrote queries to answer business questions about sales, products, customers and repeat buying.

## Files
| File | What it does |
|---|---|
| `01_create_schema.sql` | Creates the tables (orders, customers, products, regions, channels) and a view with the order value rules |
| `02_load_data.sql` | Loads the data (179 orders) |
| `03_business_queries.sql` | 10 commented queries |
| `query_results_summary.xlsx` | Output of every query plus a summary of KPIs and findings |
| `txon_week02.db` | The finished SQLite database |

## How to run it
1. Open a free tool like DB Browser for SQLite, or use the `sqlite3` command line.
2. Run `01_create_schema.sql`, then `02_load_data.sql`, then `03_business_queries.sql`.

## What the queries cover
- `JOIN`, `GROUP BY` and `HAVING` (queries 2, 3, 4, 9, 10)
- Average order value, repeat customer rate and top 10 products (queries 5 and 6)
- Month-over-month sales change using a CTE and `LAG` (query 7)
- Customer cohorts by first-order month (query 8)

## Main results
- 174 valid orders, net order value USD 21,409 (same as Week 01)
- Average order value: USD 123.04
- Repeat customer rate: 85.7% (42 of 49 customers ordered more than once)
- Top products: Hoodie, Jeans, Dumbbell Set
- Refunded orders are about 29% of net value

## Rules and assumptions
- Net value = quantity x price x (1 - discount)
- Orders with zero quantity, a missing price or discount, or a discount over 100% are left out of the results
- The repeated order ORD-1026 was not loaded
- Orders without a customer ID are left out of customer measures
- Refunded orders are included in net value, as in Week 01 (query 10 shows their share)
- The data has no orders in November or December 2025

## Summary of query outputs

The full results for all 10 queries are in `query_results_summary.xlsx`. These are the main ones.

**Query 05 - KPIs**

| total_orders | net_value_usd | avg_order_value_usd | customers_with_orders | repeat_customers | repeat_customer_rate_pct | avg_orders_per_customer |
|---|---|---|---|---|---|---|
| 174 | 21409.05 | 123.04 | 49 | 42 | 85.7 | 3.53 |

**Query 06 - Top 10 products**

| product_name | category | units_sold | net_value_usd | gross_profit_usd |
|---|---|---|---|---|
| Hoodie | Clothing | 95 | 3364.9 | 1559.9 |
| Jeans | Clothing | 59 | 2937.0 | 1179.5 |
| Dumbbell Set | Sports | 51 | 2850.0 | 1065.0 |
| Coffee Maker | Home & Kitchen | 43 | 2800.8 | 951.8 |
| Headphones | Electronics | 50 | 2020.5 | 820.5 |
| Yoga Mat | Sports | 67 | 1914.0 | 976.0 |
| Water Bottle | Home & Kitchen | 90 | 1323.2 | 783.2 |
| Storage Box | Home & Kitchen | 63 | 1301.3 | 671.3 |
| USB Hub | Electronics | 39 | 903.75 | 435.75 |
| Wireless Mouse | Electronics | 43 | 777.6 | 401.6 |

**Query 03 - Category performance**

| category | orders | net_value_usd | gross_profit_usd | margin_pct |
|---|---|---|---|---|
| Clothing | 48 | 7007.9 | 3133.4 | 45.4 |
| Home & Kitchen | 46 | 5425.3 | 2406.3 | 44.4 |
| Sports | 43 | 5274.0 | 2367.0 | 44.9 |
| Electronics | 37 | 3701.85 | 1657.85 | 44.8 |

**Query 07 - Month-over-month change**

| order_month | orders | net_value_usd | previous_month_usd | change_usd | change_pct |
|---|---|---|---|---|---|
| 2025-01 | 17 | 2712.75 |  |  |  |
| 2025-02 | 10 | 948.4 | 2712.75 | -1764.35 | -65.0 |
| 2025-03 | 16 | 2298.4 | 948.4 | 1350.0 | 142.3 |
| 2025-04 | 24 | 2392.6 | 2298.4 | 94.2 | 4.1 |
| 2025-05 | 16 | 1440.15 | 2392.6 | -952.45 | -39.8 |
| 2025-06 | 22 | 3077.7 | 1440.15 | 1637.55 | 113.7 |
| 2025-07 | 13 | 1890.1 | 3077.7 | -1187.6 | -38.6 |
| 2025-08 | 21 | 2721.1 | 1890.1 | 831.0 | 44.0 |
| 2025-09 | 20 | 2436.25 | 2721.1 | -284.85 | -10.5 |
| 2025-10 | 15 | 1491.6 | 2436.25 | -944.65 | -38.8 |

**Query 08 - Customer cohorts**

| cohort_month | cohort_customers | month_0 | month_1 | month_2 | month_3 | month_1_retention_pct |
|---|---|---|---|---|---|---|
| 2025-01 | 16 | 16 | 2 | 4 | 6 | 12.5 |
| 2025-02 | 7 | 7 | 2 | 4 | 1 | 28.6 |
| 2025-03 | 5 | 5 | 1 | 3 | 2 | 20.0 |
| 2025-04 | 8 | 8 | 3 | 1 | 3 | 37.5 |
| 2025-05 | 4 | 4 | 1 | 1 | 1 | 25.0 |
| 2025-06 | 3 | 3 | 0 | 1 | 0 | 0.0 |
| 2025-07 | 3 | 3 | 0 | 0 | 0 | 0.0 |
| 2025-08 | 3 | 3 | 0 | 1 | 0 | 0.0 |
