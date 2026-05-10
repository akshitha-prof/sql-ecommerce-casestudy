# SQL Business Case Study — E-Commerce Analytics

**Author:** Akshitha Deshagouni  
**Tools:** MySQL, SQL Advanced  
**Domain:** E-Commerce / Retail Analytics

---

## Project Overview

This project demonstrates 20 real-world SQL queries on an e-commerce database, covering the full range of analytics tasks a data analyst handles daily — from basic KPIs to advanced window functions and business reporting.

---

## Database Schema

```
customers   → customer_id, name, city, state, segment, join_date
products    → product_id, name, category, sub_category, cost_price
orders      → order_id, date, customer_id, product_id, qty, price, discount, revenue, profit
returns     → order_id, reason, return_date
```

---

## Queries Covered

| # | Query | Concept |
|---|---|---|
| 1 | Total Revenue, Profit & Orders | Basic aggregation |
| 2 | Monthly Revenue Trend | DATE functions |
| 3 | Revenue by Category & Sub-Category | Multi-level GROUP BY |
| 4 | Top 10 Customers by Revenue | JOIN + LIMIT |
| 5 | Customer Segmentation | CASE + aggregation |
| 6 | Year-over-Year Revenue Growth | CTE + LAG |
| 7 | Running Total Revenue | SUM OVER window |
| 8 | Rank Products by Revenue | DENSE_RANK |
| 9 | Products with Negative Profit | HAVING + business logic |
| 10 | Return Rate by Category | LEFT JOIN + NULL handling |
| 11 | Average Order Value by Segment | Nested aggregation |
| 12 | Churned Customers (No Orders 6M) | Subquery + churn detection |
| 13 | Day-of-Week Revenue Pattern | DAYNAME |
| 14 | Discount Impact on Profit | CASE bucketing |
| 15 | State-wise Revenue Rank | RANK() over geography |
| 16 | Repeat Buyer Count | HAVING + COUNT DISTINCT |
| 17 | First vs Latest Order per Customer | MIN/MAX + DATEDIFF |
| 18 | 3-Month Moving Average Revenue | Window frame clause |
| 19 | Shipping Delay Analysis | DATEDIFF + CASE |
| 20 | Executive Summary KPI View | Multi-metric CTE |

---

## Key Business Insights

- **Discount > 20%** consistently leads to negative profit margins — pricing strategy needs a cap
- **Repeat buyers** generate 3× revenue compared to one-time customers
- **Shipping delays > 5 days** correlate with lower average order values
- **Top 10 customers** contribute ~35% of total revenue — high-value retention is critical
- **State-level analysis** reveals untapped markets with high order volume but low profitability

---

## How to Run

```bash
# 1. Start MySQL
mysql -u root -p

# 2. Run the script
source ecommerce_analysis.sql

# 3. Execute individual queries as needed
```

---

## Skills Demonstrated

- Window Functions: `RANK()`, `DENSE_RANK()`, `LAG()`, `SUM() OVER`
- CTEs (Common Table Expressions)
- Multi-table JOINs
- Date/Time functions: `DATE_FORMAT`, `DATEDIFF`, `DAYNAME`
- Business logic with `CASE WHEN`
- Subqueries and HAVING filters
- KPI reporting and executive dashboards
