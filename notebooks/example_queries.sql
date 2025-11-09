-- Databricks notebook source
-- MAGIC %md
-- MAGIC # Metric Views Example Queries
-- MAGIC
-- MAGIC This notebook demonstrates various query patterns for Databricks metric views.
-- MAGIC
-- MAGIC **IMPORTANT:** Use `MEASURE()` function to query metric view measures!
-- MAGIC
-- MAGIC Each example is in its own cell - run them one at a time to see the results.

-- COMMAND ----------

USE CATALOG demo_catalog;
USE SCHEMA metric_view_demo;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Understanding Metric View Columns
-- MAGIC
-- MAGIC Column names are EXACTLY as you named them in YAML (with spaces!)
-- MAGIC - Use backticks for names with spaces
-- MAGIC - Use MEASURE() function for all measure columns

-- COMMAND ----------

-- See all available columns
DESCRIBE sales_metrics;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## EXAMPLE 1: Basic Revenue by Category

-- COMMAND ----------

SELECT
  `Product Category`,
  MEASURE(`Total Revenue`) AS total_revenue,
  MEASURE(`Total Profit`) AS total_profit,
  MEASURE(`Transaction Count`) AS transactions
FROM sales_metrics
GROUP BY `Product Category`
ORDER BY total_revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## EXAMPLE 2: Monthly Revenue Trends

-- COMMAND ----------

SELECT
  `Month`,
  MEASURE(`Total Revenue`) AS monthly_revenue,
  MEASURE(`Total Profit`) AS monthly_profit,
  MEASURE(`Profit Margin`) AS avg_profit_margin_pct
FROM sales_metrics
GROUP BY `Month`
ORDER BY `Month`;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## EXAMPLE 3: Regional Performance

-- COMMAND ----------

SELECT
  `Region`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Profit`) AS profit,
  MEASURE(`Transaction Count`) AS transactions,
  MEASURE(`Average Transaction Value`) AS avg_order_value
FROM sales_metrics
GROUP BY `Region`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## EXAMPLE 4: Customer Segment Analysis

-- COMMAND ----------

SELECT
  `Customer Segment`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Profit`) AS profit,
  MEASURE(`Average Transaction Value`) AS avg_order_value,
  MEASURE(`Transaction Count`) AS total_transactions
FROM sales_metrics
GROUP BY `Customer Segment`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## EXAMPLE 5: Multi-Dimensional Analysis

-- COMMAND ----------

SELECT
  `Product Category`,
  `Region`,
  `Customer Segment`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Profit`) AS profit,
  MEASURE(`Total Quantity`) AS quantity
FROM sales_metrics
GROUP BY `Product Category`, `Region`, `Customer Segment`
ORDER BY revenue DESC
LIMIT 20;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## EXAMPLE 6: Daily Transaction Details

-- COMMAND ----------

SELECT
  `Transaction Date`,
  `Product Category`,
  MEASURE(`Total Revenue`) AS daily_revenue,
  MEASURE(`Transaction Count`) AS num_transactions
FROM sales_metrics
GROUP BY `Transaction Date`, `Product Category`
ORDER BY `Transaction Date`, daily_revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## EXAMPLE 7: Product-Level Analysis

-- COMMAND ----------

SELECT
  `Product Name`,
  `Product Category`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Quantity`) AS units_sold,
  MEASURE(`Average Unit Price`) AS avg_price
FROM sales_metrics
GROUP BY `Product Name`, `Product Category`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## EXAMPLE 8: KPI Summary Dashboard

-- COMMAND ----------

SELECT
  'Total Revenue' AS kpi,
  CONCAT('$', FORMAT_NUMBER(MEASURE(`Total Revenue`), 2)) AS value
FROM sales_metrics
UNION ALL
SELECT
  'Total Profit' AS kpi,
  CONCAT('$', FORMAT_NUMBER(MEASURE(`Total Profit`), 2)) AS value
FROM sales_metrics
UNION ALL
SELECT
  'Total Transactions' AS kpi,
  FORMAT_NUMBER(MEASURE(`Transaction Count`), 0) AS value
FROM sales_metrics
UNION ALL
SELECT
  'Average Transaction Value' AS kpi,
  CONCAT('$', FORMAT_NUMBER(MEASURE(`Average Transaction Value`), 2)) AS value
FROM sales_metrics
UNION ALL
SELECT
  'Overall Profit Margin' AS kpi,
  CONCAT(FORMAT_NUMBER(MEASURE(`Profit Margin`), 2), '%') AS value
FROM sales_metrics;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## EXAMPLE 9: Compare Regions and Segments

-- COMMAND ----------

SELECT
  `Region`,
  `Customer Segment`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Profit`) AS profit,
  MEASURE(`Profit Margin`) AS profit_margin_pct
FROM sales_metrics
GROUP BY `Region`, `Customer Segment`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## EXAMPLE 10: Top Products by Category

-- COMMAND ----------

SELECT
  `Product Category`,
  `Product Name`,
  MEASURE(`Total Revenue`) AS product_revenue,
  MEASURE(`Total Quantity`) AS units_sold
FROM sales_metrics
GROUP BY `Product Category`, `Product Name`
ORDER BY `Product Category`, product_revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Natural Language Questions for Genie
-- MAGIC
-- MAGIC Try asking Genie these questions:
-- MAGIC
-- MAGIC 1. "What is the total revenue by product category?"
-- MAGIC 2. "Show me monthly revenue trends"
-- MAGIC 3. "Compare revenue across regions"
-- MAGIC 4. "What's the profit margin by customer segment?"
-- MAGIC 5. "Show me the top performing product categories"
-- MAGIC 6. "Compare Enterprise vs SMB customer segments"
-- MAGIC 7. "What's the average transaction value by region?"
-- MAGIC 8. "Show total profit by month"
-- MAGIC 9. "Which products have the highest revenue?"
-- MAGIC 10. "What's the profit margin trend over time?"
