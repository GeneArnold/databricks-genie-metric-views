-- Databricks Metric Views Demo: CORRECT Syntax
-- Metric views use YAML definitions, not SQL!

-- If you created the demo_catalog, use it:
-- USE CATALOG demo_catalog;

USE SCHEMA metric_view_demo;

-- Drop existing view if it exists
DROP VIEW IF EXISTS sales_metrics;

-- Create metric view with CORRECT YAML syntax
CREATE OR REPLACE VIEW sales_metrics
WITH METRICS
LANGUAGE YAML
AS $$
version: 1.1
comment: "Sales metrics for revenue and performance analysis"
source: metric_view_demo.sales_transactions
dimensions:
  - name: Transaction Date
    expr: transaction_date
  - name: Product Category
    expr: product_category
  - name: Region
    expr: region
  - name: Customer Segment
    expr: customer_segment
  - name: Product Name
    expr: product_name
  - name: Month
    expr: DATE_TRUNC('MONTH', transaction_date)
measures:
  - name: Total Revenue
    expr: SUM(revenue)
  - name: Total Quantity
    expr: SUM(quantity)
  - name: Total Cost
    expr: SUM(cost)
  - name: Total Profit
    expr: SUM(revenue - cost)
  - name: Transaction Count
    expr: COUNT(DISTINCT transaction_id)
  - name: Unique Products
    expr: COUNT(DISTINCT product_id)
  - name: Average Transaction Value
    expr: AVG(revenue)
  - name: Average Unit Price
    expr: AVG(unit_price)
  - name: Profit Margin
    expr: (SUM(revenue - cost) / NULLIF(SUM(revenue), 0)) * 100
$$;

-- Verify the metric view was created
DESCRIBE TABLE EXTENDED sales_metrics;

-- Test Query 1: Total revenue by product category
SELECT * FROM sales_metrics
WHERE dimension_product_category IS NOT NULL
GROUP BY dimension_product_category;

-- Test Query 2: Monthly revenue trend
SELECT * FROM sales_metrics
WHERE dimension_month IS NOT NULL
GROUP BY dimension_month
ORDER BY dimension_month;

-- Test Query 3: Revenue by region and customer segment
SELECT * FROM sales_metrics
WHERE dimension_region IS NOT NULL
  AND dimension_customer_segment IS NOT NULL
GROUP BY dimension_region, dimension_customer_segment;
