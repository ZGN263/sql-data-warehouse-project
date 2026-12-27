/*
===============================================================================
Exploratory Data Analysis
===============================================================================
Script Purpose:
    This script gives a first overview of the Gold layer:
    - The values available in the dimensions.
    - The time range covered by the sales data.
    - The key business metrics.
    - How customers, products, and revenue are distributed.

Usage:
    - Run after the Gold views have been created.
===============================================================================
*/

-- ====================================================================
-- Dimensions Exploration
-- ====================================================================
-- Countries the customers come from
SELECT DISTINCT
    country
FROM gold.dim_customers
ORDER BY country;

-- Product hierarchy: category > subcategory > product
SELECT DISTINCT
    category,
    subcategory,
    product_name
FROM gold.dim_products
ORDER BY category, subcategory, product_name;

-- ====================================================================
-- Date Range Exploration
-- ====================================================================
-- First and last order date, and the number of months between them
SELECT
    MIN(order_date)                                   AS first_order_date,
    MAX(order_date)                                   AS last_order_date,
    DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS order_range_months
FROM gold.fact_sales;

-- Oldest and youngest customer birthdates
SELECT
    MIN(birthdate) AS oldest_birthdate,
    MAX(birthdate) AS youngest_birthdate
FROM gold.dim_customers;

-- ====================================================================
-- Key Metrics
-- ====================================================================
-- All key metrics of the business in a single result
SELECT 'Total Sales' AS measure_name, CAST(SUM(sales_amount) AS DECIMAL(18, 2)) AS measure_value FROM gold.fact_sales
UNION ALL
SELECT 'Total Quantity', CAST(SUM(quantity) AS DECIMAL(18, 2)) FROM gold.fact_sales
UNION ALL
SELECT 'Average Selling Price', CAST(SUM(sales_amount) * 1.0 / NULLIF(SUM(quantity), 0) AS DECIMAL(18, 2)) FROM gold.fact_sales
UNION ALL
SELECT 'Total Orders', CAST(COUNT(DISTINCT order_number) AS DECIMAL(18, 2)) FROM gold.fact_sales
UNION ALL
SELECT 'Total Products', CAST(COUNT(*) AS DECIMAL(18, 2)) FROM gold.dim_products
UNION ALL
SELECT 'Total Customers', CAST(COUNT(*) AS DECIMAL(18, 2)) FROM gold.dim_customers
UNION ALL
SELECT 'Customers With Orders', CAST(COUNT(DISTINCT customer_key) AS DECIMAL(18, 2)) FROM gold.fact_sales;

-- ====================================================================
-- Magnitude Analysis
-- ====================================================================
-- Customers by country
SELECT
    country,
    COUNT(*) AS total_customers
FROM gold.dim_customers
GROUP BY country
ORDER BY total_customers DESC;

-- Customers by gender
SELECT
    gender,
    COUNT(*) AS total_customers
FROM gold.dim_customers
GROUP BY gender
ORDER BY total_customers DESC;

-- Products and average cost by category
SELECT
    category,
    COUNT(*)                                     AS total_products,
    CAST(AVG(cost * 1.0) AS DECIMAL(18, 2))      AS average_cost
FROM gold.dim_products
GROUP BY category
ORDER BY total_products DESC;

-- Revenue by category
SELECT
    p.category,
    SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
    ON p.product_key = f.product_key
GROUP BY p.category
ORDER BY total_sales DESC;

-- Revenue and items sold by country
SELECT
    c.country,
    SUM(f.sales_amount) AS total_sales,
    SUM(f.quantity)     AS total_quantity
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
    ON c.customer_key = f.customer_key
GROUP BY c.country
ORDER BY total_sales DESC;
