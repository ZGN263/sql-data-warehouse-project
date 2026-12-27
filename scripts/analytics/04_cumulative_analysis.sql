/*
===============================================================================
Cumulative Analysis
===============================================================================
Script Purpose:
    This script calculates running totals and a moving average to show how
    sales build up over time.

Note:
    - Orders without a valid order date are excluded.

SQL Techniques Used:
    - SUM() OVER(), AVG() OVER(), window frames (ROWS BETWEEN)
===============================================================================
*/

-- Monthly sales with an overall running total, a running total that restarts
-- every year, and a 3-month moving average
WITH monthly_sales AS (
    SELECT
        DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS order_month,
        SUM(sales_amount)                                     AS total_sales
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
)
SELECT
    order_month,
    total_sales,
    SUM(total_sales) OVER (
        ORDER BY order_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_sales,
    SUM(total_sales) OVER (
        PARTITION BY YEAR(order_month)
        ORDER BY order_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS year_to_date_sales,
    CAST(AVG(total_sales * 1.0) OVER (
        ORDER BY order_month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS DECIMAL(18, 2)) AS moving_average_3_months
FROM monthly_sales
ORDER BY order_month;

-- Customer growth: new customers per month and the running total of customers
WITH first_orders AS (
    SELECT
        customer_key,
        MIN(order_date) AS first_order_date
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
      AND customer_key IS NOT NULL
    GROUP BY customer_key
),
monthly_new_customers AS (
    SELECT
        DATEFROMPARTS(YEAR(first_order_date), MONTH(first_order_date), 1) AS first_order_month,
        COUNT(*)                                                          AS new_customers
    FROM first_orders
    GROUP BY DATEFROMPARTS(YEAR(first_order_date), MONTH(first_order_date), 1)
)
SELECT
    first_order_month,
    new_customers,
    SUM(new_customers) OVER (
        ORDER BY first_order_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_customers
FROM monthly_new_customers
ORDER BY first_order_month;
