-- Databricks notebook source
-- MAGIC %md
-- MAGIC # Quick Test: Verify Your Metric View
-- MAGIC
-- MAGIC Run this after creating the metric view to ensure everything is set up correctly.
-- MAGIC
-- MAGIC **IMPORTANT:** Use `MEASURE()` function to query metric view measures!
-- MAGIC
-- MAGIC Each test is in its own cell - run them one at a time.

-- COMMAND ----------

USE CATALOG demo_catalog;
USE SCHEMA metric_view_demo;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Test 1: Describe Metric View Columns
-- MAGIC
-- MAGIC This shows all available dimensions and measures in your metric view.

-- COMMAND ----------

SELECT 'Test 1: Describing metric view columns' AS test_name;

-- COMMAND ----------

DESCRIBE sales_metrics;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Test 2: Revenue by Product Category
-- MAGIC
-- MAGIC Simple aggregation to verify basic querying works.

-- COMMAND ----------

SELECT 'Test 2: Revenue by product category' AS test_name;

-- COMMAND ----------

SELECT
  `Product Category`,
  MEASURE(`Total Revenue`) AS total_revenue
FROM sales_metrics
GROUP BY `Product Category`
ORDER BY total_revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Test 3: Monthly Revenue Trend
-- MAGIC
-- MAGIC Time-series aggregation to verify date dimensions work.

-- COMMAND ----------

SELECT 'Test 3: Monthly revenue trend' AS test_name;

-- COMMAND ----------

SELECT
  `Month`,
  MEASURE(`Total Revenue`) AS monthly_revenue
FROM sales_metrics
GROUP BY `Month`
ORDER BY `Month`;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Test 4: Revenue by Region
-- MAGIC
-- MAGIC Regional breakdown to verify multi-dimensional queries work.

-- COMMAND ----------

SELECT 'Test 4: Revenue by region' AS test_name;

-- COMMAND ----------

SELECT
  `Region`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Profit`) AS profit
FROM sales_metrics
GROUP BY `Region`
ORDER BY revenue DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## ✅ All Tests Complete!
-- MAGIC
-- MAGIC If all 4 tests ran successfully, your metric view is ready for Genie!

-- COMMAND ----------

SELECT '✅ All tests passed! Your metric view is ready for Genie.' AS final_status;
