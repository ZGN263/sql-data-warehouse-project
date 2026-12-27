/*
===============================================================================
Product Report: gold.report_products
===============================================================================
Script Purpose:
    This view consolidates key product metrics, with one row per product that
    has been sold at least once.

Highlights:
    - Product details with category, subcategory, and cost.
    - Product segment by revenue (High Performer, Mid Range, Low Performer).
    - Total orders, sales, quantity, customers, and lifespan in months.
    - KPIs: recency, average selling price, average order revenue, and
      average monthly revenue.

Notes:
    - Orders without a valid order date are excluded.
    - Recency is calculated as of the latest order date in the data, not
      today's date, because the dataset is a historical snapshot.

Usage Example:
    SELECT * FROM gold.report_products;
===============================================================================
*/

IF OBJECT_ID('gold.report_products', 'V') IS NOT NULL
    DROP VIEW gold.report_products;
GO

CREATE VIEW gold.report_products AS
WITH snapshot_date AS (
    -- Reference date for recency
    SELECT MAX(order_date) AS report_date
    FROM gold.fact_sales
),
product_sales AS (
    -- Aggregate sales to one row per product
    SELECT
        product_key,
        COUNT(DISTINCT order_number)                      AS total_orders,
        SUM(sales_amount)                                 AS total_sales,
        SUM(quantity)                                     AS total_quantity,
        COUNT(DISTINCT customer_key)                      AS total_customers,
        MIN(order_date)                                   AS first_sale_date,
        MAX(order_date)                                   AS last_sale_date,
        DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan_months
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY product_key
)
SELECT
    p.product_key,
    p.product_number,
    p.product_name,
    p.category,
    p.subcategory,
    p.cost,
    CASE
        WHEN s.total_sales > 50000 THEN 'High Performer'
        WHEN s.total_sales >= 10000 THEN 'Mid Range'
        ELSE 'Low Performer'
    END AS product_segment,
    s.first_sale_date,
    s.last_sale_date,
    DATEDIFF(MONTH, s.last_sale_date, d.report_date) AS recency_months,
    s.lifespan_months,
    s.total_orders,
    s.total_sales,
    s.total_quantity,
    s.total_customers,
    CAST(s.total_sales * 1.0 / NULLIF(s.total_quantity, 0) AS DECIMAL(18, 2)) AS average_selling_price,
    CAST(s.total_sales * 1.0 / NULLIF(s.total_orders, 0) AS DECIMAL(18, 2))   AS average_order_revenue,
    CAST(s.total_sales * 1.0 / (s.lifespan_months + 1) AS DECIMAL(18, 2))     AS average_monthly_revenue -- First and last month included
FROM product_sales s
INNER JOIN gold.dim_products p
    ON p.product_key = s.product_key
CROSS JOIN snapshot_date d;
GO
