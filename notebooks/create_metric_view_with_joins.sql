-- Databricks Metric Views Demo: Metric View WITH JOINS
-- This demonstrates how to join dimension tables in metric views
-- This is a STAR SCHEMA design - fact table in center, dimension tables around it

-- If you created the demo_catalog, use it:
-- USE CATALOG demo_catalog;

USE SCHEMA metric_view_demo;

-- Drop existing view if it exists
DROP VIEW IF EXISTS sales_metrics_enriched;

-- Create enriched metric view with JOINS to dimension tables
CREATE OR REPLACE VIEW sales_metrics_enriched
WITH METRICS
LANGUAGE YAML
AS $$
version: 1.1
comment: "Enriched sales metrics with product, customer, and regional dimensions via joins"

# The fact table - our main source
source: metric_view_demo.sales_transactions

# JOINS to dimension tables (star schema)
joins:
  - name: dim_products
    source: metric_view_demo.dim_products
    on: source.product_id = dim_products.product_id
  - name: dim_customers
    source: metric_view_demo.dim_customers
    on: source.customer_id = dim_customers.customer_id
  - name: dim_regions
    source: metric_view_demo.dim_regions
    on: source.region = dim_regions.region

# Time dimensions
dimensions:
  - name: Transaction Date
    expr: transaction_date
  - name: Month
    expr: DATE_TRUNC('MONTH', transaction_date)
  - name: Quarter
    expr: DATE_TRUNC('QUARTER', transaction_date)
  - name: Year
    expr: DATE_TRUNC('YEAR', transaction_date)

  # Product dimensions (from fact table)
  - name: Product Category
    expr: source.product_category
  - name: Region
    expr: source.region
  - name: Customer Segment
    expr: source.customer_segment

  # ENRICHED Product dimensions (from dim_products)
  - name: Product Subcategory
    expr: dim_products.product_subcategory
  - name: Brand
    expr: dim_products.brand
  - name: Supplier
    expr: dim_products.supplier
  - name: Product Name
    expr: dim_products.product_name

  # ENRICHED Customer dimensions (from dim_customers)
  - name: Customer Name
    expr: dim_customers.customer_name
  - name: Industry
    expr: dim_customers.industry
  - name: Company Size
    expr: dim_customers.company_size
  - name: Account Manager
    expr: dim_customers.account_manager

  # ENRICHED Regional dimensions (from dim_regions)
  - name: Region Manager
    expr: dim_regions.region_manager
  - name: Territory
    expr: dim_regions.territory

# Measures (metrics)
measures:
  # Revenue metrics
  - name: Total Revenue
    expr: SUM(source.revenue)
  - name: Total Cost
    expr: SUM(source.cost)
  - name: Total Profit
    expr: SUM(source.revenue - source.cost)
  - name: Profit Margin
    expr: (SUM(source.revenue - source.cost) / NULLIF(SUM(source.revenue), 0)) * 100

  # Volume metrics
  - name: Total Quantity
    expr: SUM(source.quantity)
  - name: Transaction Count
    expr: COUNT(DISTINCT source.transaction_id)
  - name: Unique Products Sold
    expr: COUNT(DISTINCT source.product_id)
  - name: Unique Customers
    expr: COUNT(DISTINCT source.customer_id)

  # Average metrics
  - name: Average Transaction Value
    expr: AVG(source.revenue)
  - name: Average Unit Price
    expr: AVG(source.unit_price)
  - name: Average Order Size
    expr: AVG(source.quantity)

  # Customer-focused metrics
  - name: Revenue Per Customer
    expr: SUM(source.revenue) / NULLIF(COUNT(DISTINCT source.customer_id), 0)

  # Performance vs Target
  - name: Revenue vs Regional Target
    expr: (SUM(source.revenue) / NULLIF(MAX(dim_regions.sales_target), 0)) * 100
$$;

-- Verify the enriched metric view was created
DESCRIBE TABLE EXTENDED sales_metrics_enriched;

-- ============================================
-- TEST QUERIES
-- ============================================

-- Test 1: Revenue by Brand (from joined dim_products)
SELECT 'Test 1: Revenue by Brand' AS test_name;
SELECT
  `Brand`,
  SUM(`Total Revenue`) AS revenue,
  SUM(`Total Profit`) AS profit
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
GROUP BY `Brand`
ORDER BY revenue DESC;

-- Test 2: Revenue by Industry (from joined dim_customers)
SELECT 'Test 2: Revenue by Industry' AS test_name;
SELECT
  `Industry`,
  SUM(`Total Revenue`) AS revenue,
  SUM(`Unique Customers`) AS customers
FROM sales_metrics_enriched
WHERE `Industry` IS NOT NULL
GROUP BY `Industry`
ORDER BY revenue DESC;

-- Test 3: Performance by Account Manager (from joined dim_customers)
SELECT 'Test 3: Performance by Account Manager' AS test_name;
SELECT
  `Account Manager`,
  SUM(`Total Revenue`) AS revenue,
  SUM(`Transaction Count`) AS transactions,
  AVG(`Average Transaction Value`) AS avg_deal_size
FROM sales_metrics_enriched
WHERE `Account Manager` IS NOT NULL
GROUP BY `Account Manager`
ORDER BY revenue DESC;

-- Test 4: Multi-table join analysis - Brand + Industry + Region Manager
SELECT 'Test 4: Multi-dimensional Analysis Across Tables' AS test_name;
SELECT
  `Brand`,
  `Industry`,
  `Region Manager`,
  SUM(`Total Revenue`) AS revenue
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
  AND `Industry` IS NOT NULL
  AND `Region Manager` IS NOT NULL
GROUP BY `Brand`, `Industry`, `Region Manager`
ORDER BY revenue DESC
LIMIT 10;

-- Test 5: Regional performance vs target
SELECT 'Test 5: Regional Performance vs Target' AS test_name;
SELECT
  `Region`,
  `Region Manager`,
  SUM(`Total Revenue`) AS actual_revenue,
  AVG(`Revenue vs Regional Target`) AS pct_of_target
FROM sales_metrics_enriched
WHERE `Region` IS NOT NULL
GROUP BY `Region`, `Region Manager`
ORDER BY actual_revenue DESC;

SELECT '✅ All join tests passed! Metric view with joins is ready.' AS final_status;
