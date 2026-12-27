/*
===============================================================================
Ranking Analysis
===============================================================================
Script Purpose:
    This script ranks products and customers by their performance to find the
    top and bottom performers.

SQL Techniques Used:
    - TOP, RANK(), ROW_NUMBER(), GROUP BY, ORDER BY
===============================================================================
*/

-- Top 5 products by revenue
SELECT TOP 5
    p.product_name,
    SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales f
INNER JOIN gold.dim_products p
    ON p.product_key = f.product_key
GROUP BY p.product_name
ORDER BY total_sales DESC;

-- Bottom 5 products by revenue (only products that were sold at least once)
SELECT TOP 5
    p.product_name,
    SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales f
INNER JOIN gold.dim_products p
    ON p.product_key = f.product_key
GROUP BY p.product_name
ORDER BY total_sales ASC;

-- Top 3 products within each category
-- RANK() keeps ties, so a category can return more than 3 rows
WITH product_sales AS (
    SELECT
        p.category,
        p.product_name,
        SUM(f.sales_amount) AS total_sales
    FROM gold.fact_sales f
    INNER JOIN gold.dim_products p
        ON p.product_key = f.product_key
    GROUP BY p.category, p.product_name
),
ranked_products AS (
    SELECT
        category,
        product_name,
        total_sales,
        RANK() OVER (PARTITION BY category ORDER BY total_sales DESC) AS category_rank
    FROM product_sales
)
SELECT
    category,
    category_rank,
    product_name,
    total_sales
FROM ranked_products
WHERE category_rank <= 3
ORDER BY category, category_rank;

-- Top 10 customers by revenue
SELECT TOP 10
    c.customer_key,
    c.first_name,
    c.last_name,
    SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales f
INNER JOIN gold.dim_customers c
    ON c.customer_key = f.customer_key
GROUP BY c.customer_key, c.first_name, c.last_name
ORDER BY total_sales DESC;

-- Best-selling product in each country (by quantity)
-- ROW_NUMBER() returns exactly one row per country; revenue breaks ties
WITH country_products AS (
    SELECT
        c.country,
        p.product_name,
        SUM(f.quantity)     AS total_quantity,
        SUM(f.sales_amount) AS total_sales
    FROM gold.fact_sales f
    INNER JOIN gold.dim_customers c
        ON c.customer_key = f.customer_key
    INNER JOIN gold.dim_products p
        ON p.product_key = f.product_key
    GROUP BY c.country, p.product_name
),
ranked_products AS (
    SELECT
        country,
        product_name,
        total_quantity,
        ROW_NUMBER() OVER (
            PARTITION BY country
            ORDER BY total_quantity DESC, total_sales DESC, product_name
        ) AS row_num
    FROM country_products
)
SELECT
    country,
    product_name,
    total_quantity
FROM ranked_products
WHERE row_num = 1
ORDER BY country;
