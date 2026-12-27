/*
===============================================================================
Data Segmentation
===============================================================================
Script Purpose:
    This script groups products and customers into meaningful segments.

Customer Segments:
    - VIP:     at least 12 months of history and more than 5,000 in sales.
    - Regular: at least 12 months of history and 5,000 or less in sales.
    - New:     less than 12 months of history.
    History is the number of months between the first and the last order.

SQL Techniques Used:
    - CTEs, CASE, DATEDIFF(), GROUP BY
===============================================================================
*/

-- Products by cost range
WITH product_segments AS (
    SELECT
        product_key,
        CASE
            WHEN cost < 100   THEN 'Below 100'
            WHEN cost < 500   THEN '100-499'
            WHEN cost < 1000  THEN '500-999'
            WHEN cost >= 1000 THEN '1000 and Above'
            ELSE 'n/a'
        END AS cost_range
    FROM gold.dim_products
)
SELECT
    cost_range,
    COUNT(*) AS total_products
FROM product_segments
GROUP BY cost_range
ORDER BY total_products DESC;

-- Customers by spending behavior
WITH customer_spending AS (
    SELECT
        customer_key,
        SUM(sales_amount)                                 AS total_sales,
        DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan_months
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
      AND customer_key IS NOT NULL
    GROUP BY customer_key
),
customer_segments AS (
    SELECT
        customer_key,
        total_sales,
        CASE
            WHEN lifespan_months >= 12 AND total_sales > 5000 THEN 'VIP'
            WHEN lifespan_months >= 12 THEN 'Regular'
            ELSE 'New'
        END AS customer_segment
    FROM customer_spending
)
SELECT
    customer_segment,
    COUNT(*)                                       AS total_customers,
    SUM(total_sales)                               AS total_sales,
    CAST(AVG(total_sales * 1.0) AS DECIMAL(18, 2)) AS average_sales_per_customer
FROM customer_segments
GROUP BY customer_segment
ORDER BY total_customers DESC;
