/*
===============================================================================
Part-to-Whole Analysis
===============================================================================
Script Purpose:
    This script shows how much each category, subcategory, and country
    contributes to total sales.

SQL Techniques Used:
    - CTEs, SUM() OVER(), window functions with PARTITION BY
===============================================================================
*/

-- Contribution of each category to total sales
WITH category_sales AS (
    SELECT
        p.category,
        SUM(f.sales_amount) AS total_sales
    FROM gold.fact_sales f
    INNER JOIN gold.dim_products p
        ON p.product_key = f.product_key
    GROUP BY p.category
)
SELECT
    category,
    total_sales,
    SUM(total_sales) OVER () AS overall_sales,
    CAST(total_sales * 100.0 / NULLIF(SUM(total_sales) OVER (), 0) AS DECIMAL(5, 2)) AS percentage_of_total
FROM category_sales
ORDER BY total_sales DESC;

-- Contribution of each subcategory to its category and to total sales
WITH subcategory_sales AS (
    SELECT
        p.category,
        p.subcategory,
        SUM(f.sales_amount) AS total_sales
    FROM gold.fact_sales f
    INNER JOIN gold.dim_products p
        ON p.product_key = f.product_key
    GROUP BY p.category, p.subcategory
)
SELECT
    category,
    subcategory,
    total_sales,
    CAST(total_sales * 100.0 / NULLIF(SUM(total_sales) OVER (PARTITION BY category), 0) AS DECIMAL(5, 2)) AS percentage_of_category,
    CAST(total_sales * 100.0 / NULLIF(SUM(total_sales) OVER (), 0) AS DECIMAL(5, 2))                      AS percentage_of_total
FROM subcategory_sales
ORDER BY category, total_sales DESC;

-- Contribution of each country to total sales
WITH country_sales AS (
    SELECT
        c.country,
        SUM(f.sales_amount) AS total_sales
    FROM gold.fact_sales f
    INNER JOIN gold.dim_customers c
        ON c.customer_key = f.customer_key
    GROUP BY c.country
)
SELECT
    country,
    total_sales,
    CAST(total_sales * 100.0 / NULLIF(SUM(total_sales) OVER (), 0) AS DECIMAL(5, 2)) AS percentage_of_total
FROM country_sales
ORDER BY total_sales DESC;
