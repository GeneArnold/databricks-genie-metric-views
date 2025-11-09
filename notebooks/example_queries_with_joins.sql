-- Databricks notebook source
-- MAGIC %md
-- MAGIC # Metric Views with Joins: Example Queries
-- MAGIC
-- MAGIC This notebook demonstrates the power of joins in metric views - analyze data across multiple tables seamlessly!
-- MAGIC
-- MAGIC **IMPORTANT:** Use `MEASURE()` function to query metric view measures!
-- MAGIC
-- MAGIC Each example is in its own cell - run them one at a time to see the results.

-- COMMAND ----------

USE CATALOG demo_catalog;
USE SCHEMA metric_view_demo;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Understanding Joined Metric Views
-- MAGIC
-- MAGIC The `sales_metrics_enriched` view joins:
-- MAGIC 1. **sales_transactions** (fact table)
-- MAGIC 2. **dim_products** (product details)
-- MAGIC 3. **dim_customers** (customer details)
-- MAGIC 4. **dim_regions** (regional details)
-- MAGIC
-- MAGIC This means you can now group/filter by ANY dimension from ANY table!

-- COMMAND ----------

-- See all available columns
DESCRIBE sales_metrics_enriched;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Product Analysis (from dim_products)
-- MAGIC
-- MAGIC Analyze by attributes not in the fact table!

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Revenue by Brand

-- COMMAND ----------

SELECT
  `Brand`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Profit`) AS profit,
  MEASURE(`Profit Margin`) AS profit_margin_pct,
  MEASURE(`Transaction Count`) AS transactions
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
GROUP BY `Brand`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Revenue by Supplier

-- COMMAND ----------

SELECT
  `Supplier`,
  `Product Subcategory`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Quantity`) AS units_sold
FROM sales_metrics_enriched
WHERE `Supplier` IS NOT NULL
GROUP BY `Supplier`, `Product Subcategory`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Customer Analysis (from dim_customers)
-- MAGIC
-- MAGIC Analyze by customer attributes!

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Revenue by Industry

-- COMMAND ----------

SELECT
  `Industry`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Unique Customers`) AS customer_count,
  MEASURE(`Average Transaction Value`) AS avg_deal_size
FROM sales_metrics_enriched
WHERE `Industry` IS NOT NULL
GROUP BY `Industry`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Revenue by Company Size

-- COMMAND ----------

SELECT
  `Company Size`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Transaction Count`) AS transactions,
  MEASURE(`Unique Customers`) AS customers,
  MEASURE(`Revenue Per Customer`) AS revenue_per_customer
FROM sales_metrics_enriched
WHERE `Company Size` IS NOT NULL
GROUP BY `Company Size`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Performance by Account Manager

-- COMMAND ----------

SELECT
  `Account Manager`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Profit`) AS profit,
  MEASURE(`Unique Customers`) AS customers_managed,
  MEASURE(`Average Transaction Value`) AS avg_deal_value
FROM sales_metrics_enriched
WHERE `Account Manager` IS NOT NULL
GROUP BY `Account Manager`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Regional Analysis (from dim_regions)
-- MAGIC
-- MAGIC Analyze with enriched regional data!

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Performance by Region Manager

-- COMMAND ----------

SELECT
  `Region Manager`,
  `Territory`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Revenue vs Regional Target`) AS pct_of_target,
  MEASURE(`Transaction Count`) AS transactions
FROM sales_metrics_enriched
WHERE `Region Manager` IS NOT NULL
GROUP BY `Region Manager`, `Territory`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Cross-Table Multi-Dimensional Analysis
-- MAGIC
-- MAGIC This is where joins really shine!

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Brand Performance by Industry

-- COMMAND ----------

SELECT
  `Brand`,
  `Industry`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Profit`) AS profit,
  MEASURE(`Total Quantity`) AS units_sold
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
  AND `Industry` IS NOT NULL
GROUP BY `Brand`, `Industry`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Account Manager Performance by Product Category

-- COMMAND ----------

SELECT
  `Account Manager`,
  `Product Category`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Transaction Count`) AS deals_closed
FROM sales_metrics_enriched
WHERE `Account Manager` IS NOT NULL
GROUP BY `Account Manager`, `Product Category`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Supplier Performance Across Customer Segments

-- COMMAND ----------

SELECT
  `Supplier`,
  `Customer Segment`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Profit Margin`) AS profit_margin_pct
FROM sales_metrics_enriched
WHERE `Supplier` IS NOT NULL
GROUP BY `Supplier`, `Customer Segment`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Time-Based Analysis with Joins
-- MAGIC
-- MAGIC Combine time dimensions with joined attributes

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Monthly Revenue by Industry

-- COMMAND ----------

SELECT
  `Month`,
  `Industry`,
  MEASURE(`Total Revenue`) AS monthly_revenue,
  MEASURE(`Transaction Count`) AS transactions
FROM sales_metrics_enriched
WHERE `Industry` IS NOT NULL
GROUP BY `Month`, `Industry`
ORDER BY `Month`, monthly_revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Quarterly Performance by Brand

-- COMMAND ----------

SELECT
  `Quarter`,
  `Brand`,
  MEASURE(`Total Revenue`) AS quarterly_revenue,
  MEASURE(`Total Quantity`) AS units_sold
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
GROUP BY `Quarter`, `Brand`
ORDER BY `Quarter`, quarterly_revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Customer Segmentation Analysis
-- MAGIC
-- MAGIC Complex analysis across multiple dimensions

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Enterprise vs SMB by Industry and Brand

-- COMMAND ----------

SELECT
  `Customer Segment`,
  `Industry`,
  `Brand`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Average Transaction Value`) AS avg_order_value,
  MEASURE(`Unique Customers`) AS customers
FROM sales_metrics_enriched
WHERE `Industry` IS NOT NULL
  AND `Brand` IS NOT NULL
GROUP BY `Customer Segment`, `Industry`, `Brand`
ORDER BY revenue DESC
LIMIT 20;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Account Manager Dashboard
-- MAGIC
-- MAGIC Complete view for account managers

-- COMMAND ----------

SELECT
  `Account Manager`,
  `Customer Name`,
  `Industry`,
  `Company Size`,
  MEASURE(`Total Revenue`) AS customer_revenue,
  MEASURE(`Transaction Count`) AS transactions,
  MEASURE(`Average Transaction Value`) AS avg_deal_size,
  MEASURE(`Profit Margin`) AS profit_margin_pct
FROM sales_metrics_enriched
WHERE `Account Manager` IS NOT NULL
GROUP BY `Account Manager`, `Customer Name`, `Industry`, `Company Size`
ORDER BY `Account Manager`, customer_revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Product Portfolio Analysis
-- MAGIC
-- MAGIC Deep dive into product performance

-- COMMAND ----------

SELECT
  `Product Category`,
  `Product Subcategory`,
  `Brand`,
  `Supplier`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Profit`) AS profit,
  MEASURE(`Total Quantity`) AS units_sold,
  MEASURE(`Profit Margin`) AS profit_margin_pct,
  MEASURE(`Unique Customers`) AS customers_reached
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
GROUP BY `Product Category`, `Product Subcategory`, `Brand`, `Supplier`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Regional Performance Dashboard
-- MAGIC
-- MAGIC Territory-level analysis

-- COMMAND ----------

SELECT
  `Territory`,
  `Region Manager`,
  `Month`,
  MEASURE(`Total Revenue`) AS monthly_revenue,
  MEASURE(`Revenue vs Regional Target`) AS pct_of_target,
  MEASURE(`Unique Customers`) AS active_customers,
  MEASURE(`Transaction Count`) AS transactions
FROM sales_metrics_enriched
WHERE `Territory` IS NOT NULL
GROUP BY `Territory`, `Region Manager`, `Month`
ORDER BY `Territory`, `Month`;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Top Performers Across Dimensions

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Top 5 Brands

-- COMMAND ----------

SELECT 'Top Brands' AS category, `Brand` AS name, MEASURE(`Total Revenue`) AS revenue
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
GROUP BY `Brand`
ORDER BY revenue DESC
LIMIT 5;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Top Account Managers

-- COMMAND ----------

SELECT 'Top Account Managers' AS category, `Account Manager` AS name, MEASURE(`Total Revenue`) AS revenue
FROM sales_metrics_enriched
WHERE `Account Manager` IS NOT NULL
GROUP BY `Account Manager`
ORDER BY revenue DESC
LIMIT 5;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Top Industries

-- COMMAND ----------

SELECT 'Top Industries' AS category, `Industry` AS name, MEASURE(`Total Revenue`) AS revenue
FROM sales_metrics_enriched
WHERE `Industry` IS NOT NULL
GROUP BY `Industry`
ORDER BY revenue DESC
LIMIT 5;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Natural Language Questions for Genie
-- MAGIC
-- MAGIC Now with joins, you can ask much richer questions!
-- MAGIC
-- MAGIC **Product Questions:**
-- MAGIC - "What is the total revenue by brand?"
-- MAGIC - "Show me revenue by supplier"
-- MAGIC - "Which product subcategories are most profitable?"
-- MAGIC
-- MAGIC **Customer Questions:**
-- MAGIC - "What is revenue by industry?"
-- MAGIC - "Compare revenue across different company sizes"
-- MAGIC - "Show me performance by account manager"
-- MAGIC - "Which customers generate the most revenue?"
-- MAGIC
-- MAGIC **Cross-Dimensional:**
-- MAGIC - "Show me brand performance by industry"
-- MAGIC - "Compare suppliers across customer segments"
-- MAGIC - "What's the revenue by account manager and product category?"
-- MAGIC - "Show monthly revenue by industry"
-- MAGIC
-- MAGIC **Regional:**
-- MAGIC - "What is revenue by region manager?"
-- MAGIC - "Show territory performance vs target"
-- MAGIC - "Compare regions by their managers"
-- MAGIC
-- MAGIC **Complex:**
-- MAGIC - "Which account manager sells the most of each brand?"
-- MAGIC - "Show me technology industry revenue by brand"
-- MAGIC - "What's the average deal size by company size and product category?"
