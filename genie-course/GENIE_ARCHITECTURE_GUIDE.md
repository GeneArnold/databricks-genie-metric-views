# Genie Architecture Guide: Multi-Layer Analytics Design

## Overview

This guide explains the architectural principles behind effective Genie spaces, focusing on when to leverage Genie's auto-join capabilities versus when to provide semantic support through metric views.

## The Three-Layer Architecture

### Layer 1: Unity Catalog Foundation

Unity Catalog provides the metadata foundation that Genie uses for intelligent query generation.

**What Genie Extracts from Unity Catalog:**
- Table and column names
- Data types
- Primary/foreign key relationships (when defined)
- Table comments and descriptions
- Column-level lineage
- Access controls and permissions

**Best Practices:**
```sql
-- Descriptive table names
CREATE TABLE sales_transactions  -- Good
CREATE TABLE tbl_001             -- Bad

-- Meaningful column names
CREATE TABLE sales_transactions (
  transaction_date DATE,         -- Good: Genie understands temporal
  customer_id BIGINT,            -- Good: Genie infers relationships
  revenue_usd DECIMAL(10,2),     -- Good: Units are clear
  amt DECIMAL(10,2)              -- Bad: Ambiguous
);

-- Add table comments
COMMENT ON TABLE sales_transactions IS
  'Daily sales transactions from all channels including online, retail, and wholesale';

-- Add column comments
COMMENT ON COLUMN sales_transactions.revenue_usd IS
  'Total revenue in USD before returns and discounts';
```

**Why This Matters:**
Genie uses these metadata signals to understand:
- Which tables contain what information
- How tables relate to each other
- What questions it can answer
- How to generate accurate SQL

### Layer 2: Raw Tables (Auto-Join Territory)

Raw tables are your dimensional and fact tables that Genie can automatically join.

**When Auto-Join Works Well:**

1. **Straightforward Relationships**
```sql
-- Genie can auto-join these tables based on shared columns
sales_transactions
  ├─ customer_id → customers.customer_id
  ├─ product_id → products.product_id
  └─ store_id → stores.store_id

-- Question: "Show me revenue by brand and region"
-- Genie generates:
SELECT
  p.brand,
  s.region,
  SUM(t.revenue_usd) as total_revenue
FROM sales_transactions t
JOIN products p ON t.product_id = p.product_id
JOIN stores s ON t.store_id = s.store_id
GROUP BY p.brand, s.region
```

2. **Standard Aggregations**
```sql
-- Question: "What were total sales last month?"
-- Genie generates:
SELECT SUM(revenue_usd) as total_sales
FROM sales_transactions
WHERE transaction_date >= DATE_TRUNC('month', CURRENT_DATE - INTERVAL 1 MONTH)
  AND transaction_date < DATE_TRUNC('month', CURRENT_DATE)
```

3. **Simple Filters and Comparisons**
```sql
-- Question: "Which products had sales over $10,000 yesterday?"
-- Genie generates:
SELECT
  p.product_name,
  SUM(t.revenue_usd) as daily_sales
FROM sales_transactions t
JOIN products p ON t.product_id = p.product_id
WHERE t.transaction_date = CURRENT_DATE - INTERVAL 1 DAY
GROUP BY p.product_name
HAVING SUM(t.revenue_usd) > 10000
```

**What Genie Infers:**
- Column name matches indicate relationships (customer_id matches customer_id)
- Date columns enable temporal filtering
- Numeric columns can be summed, averaged, etc.
- String columns are for grouping and filtering
- Table names suggest domain (sales, products, customers)

### Layer 3: Metric Views (Business Logic Layer)

Metric views encode business knowledge that AI cannot infer from data alone.

**When You Need Metric Views:**

1. **Custom Business Calendars**

**The Problem:**
```sql
-- User asks: "What was Q4 revenue?"
-- Which Q4? Fiscal or calendar? When does your fiscal year start?
```

**The Solution:**
```sql
CREATE METRIC VIEW sales_by_fiscal_period AS
SELECT
  transaction_date,
  revenue_usd,
  -- Fiscal calendar logic (starts in February)
  CASE
    WHEN MONTH(transaction_date) IN (2,3,4) THEN 1
    WHEN MONTH(transaction_date) IN (5,6,7) THEN 2
    WHEN MONTH(transaction_date) IN (8,9,10) THEN 3
    WHEN MONTH(transaction_date) IN (11,12,1) THEN 4
  END as fiscal_quarter,
  CASE
    WHEN MONTH(transaction_date) >= 2 THEN YEAR(transaction_date)
    ELSE YEAR(transaction_date) - 1
  END as fiscal_year
FROM sales_transactions;

-- Now Genie understands: "What was Q4 revenue?"
SELECT SUM(revenue_usd)
FROM sales_by_fiscal_period
WHERE fiscal_quarter = 4
  AND fiscal_year = 2024;
```

2. **Calculated Business Metrics**

**The Problem:**
```sql
-- User asks: "Show me net revenue after returns"
-- Genie doesn't know your return calculation logic
```

**The Solution:**
```sql
CREATE METRIC VIEW sales_metrics AS
SELECT
  transaction_date,
  product_id,
  store_id,
  gross_revenue,
  returns,
  discounts,
  -- Business logic encoded
  gross_revenue - returns - discounts as net_revenue,
  -- More complex calculations
  CASE
    WHEN gross_revenue > 0
    THEN (gross_revenue - returns - discounts) / gross_revenue
    ELSE 0
  END as net_revenue_rate,
  -- Categorization
  CASE
    WHEN net_revenue >= 1000 THEN 'High Value'
    WHEN net_revenue >= 100 THEN 'Medium Value'
    ELSE 'Low Value'
  END as transaction_tier
FROM sales_transactions;
```

3. **Rolling Windows and Time-Based Calculations**

**The Problem:**
```sql
-- User asks: "Show me 30-day average revenue"
-- Genie needs to know: trailing? centered? per-entity?
```

**The Solution:**
```sql
CREATE METRIC VIEW sales_with_rolling_metrics AS
SELECT
  transaction_date,
  product_id,
  revenue_usd,
  -- 30-day trailing average
  AVG(revenue_usd) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
    ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
  ) as revenue_30day_avg,
  -- Year-over-year comparison
  LAG(revenue_usd, 365) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
  ) as revenue_same_day_last_year
FROM sales_transactions;
```

4. **Business Rules and Classifications**

**The Problem:**
```sql
-- User asks: "Show me performance by customer segment"
-- Genie doesn't know your segmentation rules
```

**The Solution:**
```sql
CREATE METRIC VIEW customer_segmentation AS
SELECT
  c.customer_id,
  c.customer_name,
  c.lifetime_value,
  c.days_since_first_purchase,
  -- Business segmentation logic
  CASE
    WHEN lifetime_value > 10000 AND days_since_first_purchase > 365
      THEN 'VIP Loyal'
    WHEN lifetime_value > 10000
      THEN 'High Value'
    WHEN lifetime_value > 1000 AND days_since_first_purchase > 365
      THEN 'Steady Customer'
    WHEN days_since_first_purchase < 90
      THEN 'New Customer'
    ELSE 'Standard'
  END as customer_segment,
  -- Churn risk scoring
  CASE
    WHEN days_since_last_purchase > 180 THEN 'High Risk'
    WHEN days_since_last_purchase > 90 THEN 'Medium Risk'
    ELSE 'Active'
  END as churn_risk
FROM customers c;
```

## Multi-Source Architecture in Practice

The most powerful pattern: **Combining raw tables and metric views in one Genie space**.

### Example Architecture

```
Genie Space: "Sales Analytics"
│
├─ Raw Tables (Auto-Join)
│  ├─ sales_transactions      -- Fact table
│  ├─ products                -- Dimension
│  ├─ customers               -- Dimension
│  └─ stores                  -- Dimension
│
└─ Metric Views (Business Logic)
   ├─ sales_by_fiscal_period  -- Fiscal calendar
   ├─ sales_metrics           -- Calculated metrics
   └─ customer_segmentation   -- Business rules
```

### How Genie Uses Both Layers

**Query 1: "Show me revenue by brand and region"**
```sql
-- Genie uses RAW TABLES (auto-join)
SELECT
  p.brand,
  s.region,
  SUM(t.revenue_usd) as total_revenue
FROM sales_transactions t
JOIN products p ON t.product_id = p.product_id
JOIN stores s ON t.store_id = s.store_id
GROUP BY p.brand, s.region;
```

**Query 2: "What was Q4 revenue by brand?"**
```sql
-- Genie uses METRIC VIEW for fiscal logic + raw table for dimensions
SELECT
  p.brand,
  SUM(m.revenue_usd) as q4_revenue
FROM sales_by_fiscal_period m
JOIN products p ON m.product_id = p.product_id
WHERE m.fiscal_quarter = 4
  AND m.fiscal_year = 2024
GROUP BY p.brand;
```

**Query 3: "Which VIP customers had declining 30-day average revenue?"**
```sql
-- Genie uses MULTIPLE METRIC VIEWS
SELECT
  cs.customer_name,
  cs.customer_segment,
  sr.revenue_30day_avg as current_avg,
  sr.revenue_same_day_last_year as prior_avg
FROM sales_with_rolling_metrics sr
JOIN customer_segmentation cs ON sr.customer_id = cs.customer_id
WHERE cs.customer_segment = 'VIP Loyal'
  AND sr.revenue_30day_avg < sr.revenue_same_day_last_year;
```

## Performance Considerations

### When Auto-Join is Efficient

**Good: Star Schema Queries**
```sql
-- One fact table, multiple dimension tables
-- Genie generates efficient joins
SELECT
  d.dimension1,
  d.dimension2,
  SUM(f.metric)
FROM fact_table f
JOIN dim1 d1 ON f.dim1_id = d1.dim1_id
JOIN dim2 d2 ON f.dim2_id = d2.dim2_id
GROUP BY d.dimension1, d.dimension2;
```

**Problematic: Complex Multi-Hop Joins**
```sql
-- Genie might generate inefficient join paths
-- Better to encode in metric view
SELECT ...
FROM table_a a
JOIN table_b b ON a.id = b.a_id
JOIN table_c c ON b.id = c.b_id
JOIN table_d d ON c.id = d.c_id;
```

### When Metric Views Improve Performance

1. **Pre-Aggregated Data**
```sql
-- Instead of scanning billions of transactions every time
CREATE METRIC VIEW daily_sales_summary AS
SELECT
  transaction_date,
  product_id,
  store_id,
  SUM(revenue_usd) as daily_revenue,
  COUNT(*) as transaction_count,
  AVG(revenue_usd) as avg_transaction_value
FROM sales_transactions
GROUP BY transaction_date, product_id, store_id;

-- Queries against summary are much faster
```

2. **Complex Calculations Done Once**
```sql
-- Expensive calculation materialized in metric view
CREATE METRIC VIEW customer_lifetime_metrics AS
SELECT
  customer_id,
  -- Expensive window functions
  SUM(revenue) OVER (PARTITION BY customer_id) as lifetime_value,
  COUNT(*) OVER (PARTITION BY customer_id) as lifetime_transactions,
  -- Complex date math
  DATEDIFF(CURRENT_DATE, MIN(transaction_date) OVER (PARTITION BY customer_id))
    as days_since_first_purchase
FROM sales_transactions;
```

3. **Filtered Subsets**
```sql
-- Create focused views for specific use cases
CREATE METRIC VIEW recent_high_value_sales AS
SELECT *
FROM sales_transactions
WHERE transaction_date >= CURRENT_DATE - INTERVAL 90 DAYS
  AND revenue_usd >= 100;
-- Much faster for "show me recent high-value trends"
```

## Unity Catalog Metadata Best Practices

### Optimization Checklist

1. **Define Constraints**
```sql
-- Primary keys help Genie understand entities
ALTER TABLE products ADD CONSTRAINT pk_products PRIMARY KEY (product_id);

-- Foreign keys help Genie understand relationships
ALTER TABLE sales_transactions
  ADD CONSTRAINT fk_product
  FOREIGN KEY (product_id) REFERENCES products(product_id);
```

2. **Use Descriptive Names**
```sql
-- Bad
CREATE TABLE t1 (id BIGINT, amt DECIMAL, dt DATE);

-- Good
CREATE TABLE sales_transactions (
  transaction_id BIGINT,
  revenue_usd DECIMAL(10,2),
  transaction_date DATE
);
```

3. **Add Rich Comments**
```sql
COMMENT ON TABLE sales_transactions IS
  'Daily sales transactions from all channels. Includes online, retail, and wholesale.
   Revenue is recorded at transaction time in USD. Returns are tracked separately.';

COMMENT ON COLUMN sales_transactions.revenue_usd IS
  'Gross revenue in USD before any returns or discounts. Does not include tax.';
```

4. **Use Consistent Naming Conventions**
```sql
-- Consistent ID columns
customer_id (not cust_id, customer_key, c_id)
product_id (not prod_id, product_key, p_id)

-- Consistent date columns
transaction_date (not trans_dt, txn_date, date)
created_date (not create_dt, creation_date)

-- Consistent amount columns
revenue_usd (not amount, revenue, rev_usd)
cost_usd (not cost, expense)
```

5. **Tag Tables by Domain**
```sql
-- Use Unity Catalog tags
ALTER TABLE sales_transactions SET TAGS ('domain' = 'sales', 'grain' = 'transaction');
ALTER TABLE products SET TAGS ('domain' = 'product', 'type' = 'dimension');
ALTER TABLE sales_by_fiscal_period SET TAGS ('domain' = 'sales', 'type' = 'metric_view');
```

## Decision Framework: Auto-Join vs Metric View

Use this flowchart to decide:

```
Question from user
      ↓
Can be answered with:
- Standard aggregations (SUM, AVG, COUNT)?
- Simple date filters (last month, yesterday)?
- Direct table relationships?
      ↓
     YES → Use Auto-Join (Raw Tables)
      ↓
     NO
      ↓
Does it require:
- Custom business calendar?
- Calculated metrics with business rules?
- Complex window functions?
- Specific categorizations?
- Pre-aggregation for performance?
      ↓
     YES → Create Metric View
      ↓
Add metric view to Genie space
```

## Common Patterns

### Pattern 1: Temporal Intelligence
```sql
-- Raw table: Just the transaction date
sales_transactions (transaction_date, ...)

-- Metric view: Rich temporal context
CREATE METRIC VIEW sales_temporal AS
SELECT
  *,
  fiscal_quarter,
  fiscal_year,
  week_of_year,
  is_holiday,
  is_weekend,
  season
FROM sales_transactions;
```

### Pattern 2: Hierarchical Rollups
```sql
-- Raw tables: Granular data
sales_transactions (transaction_id, product_id, ...)
products (product_id, subcategory_id, ...)
subcategories (subcategory_id, category_id, ...)

-- Metric view: Flattened hierarchy
CREATE METRIC VIEW sales_with_hierarchy AS
SELECT
  t.*,
  c.category_name,
  sc.subcategory_name,
  p.product_name
FROM sales_transactions t
JOIN products p ON t.product_id = p.product_id
JOIN subcategories sc ON p.subcategory_id = sc.subcategory_id
JOIN categories c ON sc.category_id = c.category_id;
```

### Pattern 3: Metric Bundles
```sql
-- Group related metrics together
CREATE METRIC VIEW sales_kpis AS
SELECT
  transaction_date,
  product_id,
  -- Revenue metrics
  gross_revenue,
  net_revenue,
  revenue_growth_rate,
  -- Volume metrics
  units_sold,
  transactions_count,
  avg_units_per_transaction,
  -- Efficiency metrics
  cost_per_acquisition,
  revenue_per_customer,
  margin_percentage
FROM sales_transactions;
```

## Knowledge Store Integration

The Knowledge Store provides additional context through instructional examples.

**What to Add to Knowledge Store:**

1. **Business Definitions**
```
Q: What is net revenue?
A: Net revenue is gross revenue minus returns and discounts. Use the net_revenue
   column from the sales_metrics view.
```

2. **Metric Interpretations**
```
Q: How do you calculate customer lifetime value?
A: Customer lifetime value (LTV) is the total revenue from a customer across all
   transactions. Use the lifetime_value column from customer_segmentation view.
```

3. **Query Patterns**
```
Q: How do I compare this quarter to last quarter?
A: Use the fiscal_quarter and fiscal_year columns from sales_by_fiscal_period view.
   Example: WHERE fiscal_quarter = 4 AND fiscal_year IN (2023, 2024)
```

4. **Domain-Specific Context**
```
Q: What is a "VIP Loyal" customer?
A: VIP Loyal customers have lifetime value over $10,000 and have been customers
   for over a year. This segment is defined in the customer_segmentation view.
```

## Monitoring and Optimization

### Track What Genie Uses

Monitor which objects Genie queries:
```sql
-- Query history to see what Genie generates
SELECT
  query_text,
  tables_accessed,
  execution_time_ms
FROM system.access.query_history
WHERE user_name = 'genie'
ORDER BY start_time DESC;
```

### Optimize Based on Usage

1. If Genie frequently joins the same tables → Consider a metric view
2. If queries are slow → Add indexes or pre-aggregate
3. If Genie generates incorrect SQL → Improve metadata or add to Knowledge Store
4. If users rephrase questions → Add synonyms to Knowledge Store

## Summary

**The Three-Layer Architecture:**
1. Unity Catalog: Metadata foundation
2. Raw Tables: Auto-join for straightforward queries
3. Metric Views: Business logic and performance

**Key Principle:**
Let Genie auto-join when it can, provide metric views when it can't.

**Next Steps:**
- Review GENIE_COURSE_README.md for hands-on implementation
- See GENIE_LESSON_PLAN.md for structured exercises
- Reference existing notebooks for working examples

---

*Remember: The goal is to enable natural language analytics. Architect your data layer to support both Genie's AI capabilities and your organization's business logic.*
