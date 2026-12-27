/*
===============================================================================
Customer Report: gold.report_customers
===============================================================================
Script Purpose:
    This view consolidates key customer metrics and behaviors, with one row
    per customer who has placed at least one order.

Highlights:
    - Customer details with age and age group.
    - Customer segment (VIP, Regular, New).
    - Total orders, sales, quantity, products, and lifespan in months.
    - KPIs: recency, average order value, and average monthly spend.

Notes:
    - Orders without a valid order date are excluded.
    - Age and recency are calculated as of the latest order date in the data,
      not today's date, because the dataset is a historical snapshot.

Usage Example:
    SELECT * FROM gold.report_customers;
===============================================================================
*/

IF OBJECT_ID('gold.report_customers', 'V') IS NOT NULL
    DROP VIEW gold.report_customers;
GO

CREATE VIEW gold.report_customers AS
WITH snapshot_date AS (
    -- Reference date for age and recency
    SELECT MAX(order_date) AS report_date
    FROM gold.fact_sales
),
customer_sales AS (
    -- Aggregate sales to one row per customer
    SELECT
        customer_key,
        COUNT(DISTINCT order_number)                      AS total_orders,
        SUM(sales_amount)                                 AS total_sales,
        SUM(quantity)                                     AS total_quantity,
        COUNT(DISTINCT product_key)                       AS total_products,
        MIN(order_date)                                   AS first_order_date,
        MAX(order_date)                                   AS last_order_date,
        DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan_months
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY customer_key
),
customer_details AS (
    -- Add customer attributes and calculate age and recency
    SELECT
        c.customer_key,
        c.customer_number,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.country,
        c.gender,
        DATEDIFF(YEAR, c.birthdate, d.report_date)
            - CASE
                WHEN DATEADD(YEAR, DATEDIFF(YEAR, c.birthdate, d.report_date), c.birthdate) > d.report_date THEN 1
                ELSE 0
              END AS age, -- Subtract 1 if the birthday has not been reached yet
        s.total_orders,
        s.total_sales,
        s.total_quantity,
        s.total_products,
        s.first_order_date,
        s.last_order_date,
        s.lifespan_months,
        DATEDIFF(MONTH, s.last_order_date, d.report_date) AS recency_months
    FROM customer_sales s
    INNER JOIN gold.dim_customers c
        ON c.customer_key = s.customer_key
    CROSS JOIN snapshot_date d
)
SELECT
    customer_key,
    customer_number,
    customer_name,
    country,
    gender,
    age,
    CASE
        WHEN age IS NULL THEN 'n/a'
        WHEN age < 20 THEN 'Under 20'
        WHEN age < 30 THEN '20-29'
        WHEN age < 40 THEN '30-39'
        WHEN age < 50 THEN '40-49'
        ELSE '50 and Above'
    END AS age_group,
    CASE
        WHEN lifespan_months >= 12 AND total_sales > 5000 THEN 'VIP'
        WHEN lifespan_months >= 12 THEN 'Regular'
        ELSE 'New'
    END AS customer_segment,
    first_order_date,
    last_order_date,
    recency_months,
    lifespan_months,
    total_orders,
    total_sales,
    total_quantity,
    total_products,
    CAST(total_sales * 1.0 / NULLIF(total_orders, 0) AS DECIMAL(18, 2)) AS average_order_value,
    CAST(total_sales * 1.0 / (lifespan_months + 1) AS DECIMAL(18, 2))   AS average_monthly_spend -- First and last month included
FROM customer_details;
GO
