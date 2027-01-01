/*
================================
Product Report
================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category subcategory ,cost from gold.dim_product.
    - order number, order date, customer key, sales amount and quantity from gold.sales_fact.
    - left join product key of dim_product to sales_fact.
    - filter the data for null.
    2. Aggregate the product level matrics 
    - total orders
    - total sales
    - total quantity sold
    - total customers (unique)
    - lifespan (in months)
*/
-- ====================================
-- Create Report: gold.report_products
-- ====================================
IF OBJECT_ID('gold.report_products', 'V') IS NOT NULL
    DROP VIEW gold.report_products;
GO
CREATE VIEW gold.report_products AS

WITH base_query AS (
/*---------------------------------------------------------------------------
1) Base Query: Retrieves core columns from fact_sales and dim_products
---------------------------------------------------------------------------*/
SELECT
f.order_numer,
f.order_date,
f.customer_key,
f.sales_amount,
f.quantity,
p.product_key,
p.product_name,
p.category,
p.subcategory,
p.cost
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON f.product_key = p.product_key
WHERE order_date  IS NOT NULL
),
product_aggregations AS (
/*---------------------------------------------------------------------------
2) Product Aggregations: Summarizes key metrics at the product level
---------------------------------------------------------------------------*/
SELECT
    product_key,
    product_name,
    category,
    subcategory,
    cost,
    DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS life_span,
    MAX(order_date) AS last_sales_Date,
    COUNT(DISTINCT order_numer) AS total_order,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(sales_amount) AS total_sales,
    SUM(quantity) AS total_quantity,
    ROUND(AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity, 0)),1) AS avg_selling_price
    FROM base_query
    GROUP BY
    product_key,
    product_name,
    category,
    subcategory,
    cost
 )
 /*---------------------------------------------------------------------------
  3) Final Query: Combines all product results into one output
---------------------------------------------------------------------------*/
 SELECT
    product_key,
    product_name,
    category,
    subcategory,
    cost,
    last_sales_date,
    DATEDIFF(MONTH,last_sales_date, GETDATE()) AS recency_in_month,
    CASE
        WHEN total_sales > 50000 THEN 'high performer'
        WHEN total_Sales >= 10000 THEN 'mid performer'
        ELSE 'low performer'
        END AS customer_segment,
    life_span,
    total_order,
    total_customers,
    total_sales,
    total_quantity,
    avg_selling_price,
    CASE
        WHEN total_order = 0 THEN 0
        ELSE total_sales/total_order
        END AS avg_order_revenue,
    CASE
		WHEN life_span = 0 THEN total_sales
		ELSE total_sales / life_span
	END AS avg_monthly_revenue
FROM product_aggregations
