/*
===============================================================================
Year-Over-Year Performance Analysis
===============================================================================
Script Purpose:
    This script compares the yearly sales of each product with:
    - The product's own average yearly sales.
    - The product's sales in the previous calendar year.

Note:
    - Orders without a valid order date are excluded.
    - The first and last years may be incomplete, which affects the comparison.
    - The previous year is matched by calendar year. If a product had no sales
      in the previous year, the comparison is NULL ('No Previous Year').

SQL Techniques Used:
    - CTEs, AVG() OVER(), self join, CASE
===============================================================================
*/

WITH yearly_product_sales AS (
    SELECT
        YEAR(f.order_date)  AS order_year,
        p.product_key,
        p.product_name,
        SUM(f.sales_amount) AS current_sales
    FROM gold.fact_sales f
    INNER JOIN gold.dim_products p
        ON p.product_key = f.product_key
    WHERE f.order_date IS NOT NULL
    GROUP BY YEAR(f.order_date), p.product_key, p.product_name
),
sales_with_average AS (
    SELECT
        order_year,
        product_key,
        product_name,
        current_sales,
        CAST(AVG(current_sales * 1.0) OVER (PARTITION BY product_key) AS DECIMAL(18, 2)) AS average_sales
    FROM yearly_product_sales
)
SELECT
    cy.order_year,
    cy.product_name,
    cy.current_sales,
    cy.average_sales,
    cy.current_sales - cy.average_sales AS difference_from_average,
    CASE
        WHEN cy.current_sales > cy.average_sales THEN 'Above Average'
        WHEN cy.current_sales < cy.average_sales THEN 'Below Average'
        ELSE 'Average'
    END AS average_comparison,
    py.current_sales                    AS previous_year_sales,
    cy.current_sales - py.current_sales AS difference_from_previous_year,
    CAST(
        (cy.current_sales - py.current_sales) * 100.0 / NULLIF(py.current_sales, 0)
        AS DECIMAL(18, 2)
    ) AS growth_percentage,
    CASE
        WHEN py.current_sales IS NULL THEN 'No Previous Year'
        WHEN cy.current_sales > py.current_sales THEN 'Increase'
        WHEN cy.current_sales < py.current_sales THEN 'Decrease'
        ELSE 'No Change'
    END AS previous_year_comparison
FROM sales_with_average cy
LEFT JOIN yearly_product_sales py
    ON  py.product_key = cy.product_key
    AND py.order_year  = cy.order_year - 1
ORDER BY cy.product_name, cy.product_key, cy.order_year;
