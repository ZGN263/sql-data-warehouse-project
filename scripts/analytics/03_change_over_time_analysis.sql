/*
===============================================================================
Change-Over-Time Analysis
===============================================================================
Script Purpose:
    This script tracks sales over time to identify trends and seasonality.

Note:
    - Orders without a valid order date are excluded.

SQL Techniques Used:
    - YEAR(), MONTH(), DATEFROMPARTS(), GROUP BY
===============================================================================
*/

-- Yearly performance
-- The first and last years may be incomplete, so compare them with care
SELECT
    YEAR(order_date)             AS order_year,
    SUM(sales_amount)            AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    COUNT(DISTINCT order_number) AS total_orders,
    SUM(quantity)                AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date)
ORDER BY order_year;

-- Monthly trend
SELECT
    DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS order_month,
    SUM(sales_amount)                                     AS total_sales,
    COUNT(DISTINCT customer_key)                          AS total_customers,
    COUNT(DISTINCT order_number)                          AS total_orders,
    SUM(quantity)                                         AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
ORDER BY order_month;

-- Seasonality: average monthly sales for each calendar month across all years
WITH monthly_sales AS (
    SELECT
        YEAR(order_date)  AS order_year,
        MONTH(order_date) AS month_number,
        SUM(sales_amount) AS total_sales
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY YEAR(order_date), MONTH(order_date)
)
SELECT
    month_number,
    COUNT(*)                                       AS years_included,
    CAST(AVG(total_sales * 1.0) AS DECIMAL(18, 2)) AS average_monthly_sales
FROM monthly_sales
GROUP BY month_number
ORDER BY month_number;
