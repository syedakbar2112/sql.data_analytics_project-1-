/*
===============================================================================
Part-to-Whole Analysis
===============================================================================
Purpose:
    - To compare performance or metrics across dimensions or time periods.
    - To evaluate differences between categories.
    - Useful for A/B testing or regional comparisons.
    - Measure/total measure x100 by dimension.
    - e.g sales/total sales x100 by category or country

SQL Functions Used:
    - SUM(), AVG(): Aggregates values for comparison.
    - Window Functions: SUM() OVER() for total calculations.
===============================================================================
*/
-- contribution of each category for overall sales
WITH category_sales AS(
SELECT
p.category,
SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON p.product_key = f.product_key
GROUP BY p.category)
    SELECT
    category,
    total_sales,
    SUM( total_sales) OVER() overall_sales,
    CONCAT (ROUND ((CAST (total_sales AS FLOAT) / SUM(total_sales) OVER()) *100,2),'%') AS percentage_of_total
    FROM category_sales
    ORDER BY total_sales DESC

    -- contribution of each category for overall sales
WITH category_customer AS(
SELECT
p.category,
SUM(c.customer_number) AS total_customers
FROM gold.dim_customers c
LEFT JOIN gold.dim_products p
ON p.product_key = c.customer_key
GROUP BY p.category)
    SELECT
    category,
    total_customers,
    SUM( total_customers) OVER() overall_customers,
    CONCAT (ROUND ((CAST (total_customers AS FLOAT) / SUM(total_customers) OVER()) *100,2),'%') AS percentage_of_total
    FROM category_customer
    ORDER BY total_customers DESC
