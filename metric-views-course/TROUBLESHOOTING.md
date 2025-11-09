# Troubleshooting Guide

## Issue 1: Query Error - Must Use MEASURE() Function

### Error Message
```
You must wrap all measure columns in the MEASURE() function when querying a metric view
```

### Root Cause
When querying Databricks metric views, you **cannot** use `SUM()`, `AVG()`, or other aggregation functions directly. You MUST use the `MEASURE()` function instead.

### ❌ WRONG Syntax
```sql
SELECT
  `Product Category`,
  SUM(`Total Revenue`) AS revenue    -- This will ERROR!
FROM sales_metrics
GROUP BY `Product Category`;
```

### ✅ CORRECT Syntax
```sql
SELECT
  `Product Category`,
  MEASURE(`Total Revenue`) AS revenue  -- Use MEASURE()!
FROM sales_metrics
GROUP BY `Product Category`;
```

### Solution
Replace all `SUM(`, `AVG(`, `COUNT(`, etc. with `MEASURE(` when querying measure columns.

**Key Rules:**
- **Dimensions** (like `Product Category`, `Region`): Use with backticks directly
- **Measures** (like `Total Revenue`, `Total Profit`): Use with `MEASURE()` function
- Do NOT use `SUM()`, `AVG()`, or other aggregation functions on measures

---

## Issue 2: Syntax Error on "METRIC"

### Error Message
```
Syntax error on "METRIC" DBSQL(4328)
```

### Root Cause
Databricks metric views don't use SQL syntax like:
```sql
CREATE METRIC VIEW view_name AS SELECT ...  -- ❌ WRONG
```

Instead, metric views use **YAML definitions**:

### ✅ CORRECT Syntax
```sql
CREATE OR REPLACE VIEW view_name
WITH METRICS
LANGUAGE YAML
AS $$
version: 1.1
source: schema.table_name
dimensions:
  - name: Dimension Name
    expr: column_name
measures:
  - name: Total Revenue
    expr: SUM(revenue)
$$;
```

### Solution
Use the correct YAML-based syntax with `WITH METRICS LANGUAGE YAML`.

---

## Issue 3: Column Not Found Error

### Error Message
```
[UNRESOLVED_COLUMN.WITH_SUGGESTION] A column, variable, or function parameter with name dimension_product_category cannot be resolved
```

### Root Cause
Column names in queries must match EXACTLY what you defined in the YAML `name:` field, including spaces.

### Example
If your YAML has:
```yaml
dimensions:
  - name: Product Category    # Note the space!
    expr: product_category
```

Then query with:
```sql
SELECT `Product Category`  -- Use backticks and exact name!
```

### Common Mistakes
❌ `SELECT dimension_product_category` (No automatic prefixing!)
❌ `SELECT Product_Category` (Underscore instead of space)
❌ `SELECT product_category` (This is the source column, not the metric view column)

### Solution
1. Run `DESCRIBE your_metric_view` to see exact column names
2. Use backticks for names with spaces: `` `Product Category` ``
3. Match the YAML `name:` field exactly

---

## Issue 4: Joins Error - Missing Required Property 'name'

### Error Message
```
[METRIC_VIEW_INVALID_VIEW_DEFINITION] The metric view definition is invalid.
Reason: Failed to parse YAML: Missing required creator property 'name' (index 0)
```

### Root Cause
Each join in a metric view requires a `name` property and must use `source` (not `table`) for the dimension table.

### ❌ WRONG Syntax
```yaml
joins:
  - table: dim_products
    on: sales.product_id = dim_products.product_id
    type: left
```

### ✅ CORRECT Syntax
```yaml
source: schema.sales_transactions

joins:
  - name: dim_products
    source: dim_products
    on: source.product_id = dim_products.product_id  # Use 'source' not table name!
```

**Note:** `type: left` is optional (LEFT JOIN is the default)

### Solution
Update your joins section to include:
1. **`name:`** - Identifier for the join
2. **`source:`** - The dimension table (NOT `table:`)
3. **`on:`** - The join condition
4. **Use `source` to reference the fact table** - NOT the table name!

**Key Rule:** In all YAML expressions:
- Fact table columns: `source.column_name`
- Joined table columns: `join_name.column_name`

---

## Issue 5: Unresolved Column Error in Joins

### Error Message
```
[UNRESOLVED_COLUMN.WITH_SUGGESTION] A column, variable, or function parameter
with name `sales_transactions`.`product_id` cannot be resolved.
```

### Root Cause
In metric view YAML, you **cannot** reference the source table by its name. You must use the keyword **`source`**.

### ❌ WRONG Syntax
```yaml
source: sales_transactions

joins:
  - name: dim_products
    source: dim_products
    on: sales_transactions.product_id = dim_products.product_id  # WRONG!

dimensions:
  - name: Revenue
    expr: SUM(sales_transactions.revenue)  # WRONG!
```

### ✅ CORRECT Syntax
```yaml
source: sales_transactions

joins:
  - name: dim_products
    source: dim_products
    on: source.product_id = dim_products.product_id  # Use 'source'!

dimensions:
  - name: Revenue
    expr: SUM(source.revenue)  # Use 'source'!
```

### Solution
Replace all references to your fact table name with the keyword `source`:
- In join conditions: `source.column_name = dim_table.column_name`
- In dimensions: `source.column_name`
- In measures: `SUM(source.column_name)`

**The rule:**
- Fact table columns → `source.column_name`
- Joined table columns → `join_name.column_name` (from the `name:` property)

---

## Issue 6: Can't See Metric View in Genie

### Solution
1. Verify the view was created:
   ```sql
   DESCRIBE TABLE EXTENDED your_metric_view;
   ```
2. Check the view has the metric properties:
   ```sql
   SHOW TBLPROPERTIES your_metric_view;
   ```
3. Ensure Unity Catalog is enabled
4. Try refreshing your Genie space

---

## Issue 7: Queries Are Slow

### Solution
- Metric views are already optimized for aggregation queries
- Avoid adding unnecessary re-aggregations
- Use appropriate WHERE clauses to filter data
- Ensure your source table has appropriate indexes
- Check your SQL warehouse size/configuration

---

## Issue 6: NULL Values in Joined Dimensions

### Problem
When using metric views with joins, you may see NULL values for dimensions from joined tables.

### Solution
Always filter out NULLs when grouping by joined dimensions:
```sql
SELECT
  `Brand`,                      -- From joined dim_products table
  MEASURE(`Total Revenue`) AS revenue
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL      -- Filter NULLs!
GROUP BY `Brand`;
```

---

## Quick Reference

### Correct Query Pattern
```sql
USE CATALOG demo_catalog;
USE SCHEMA metric_view_demo;

-- Query a metric view
SELECT
  `Dimension Column`,                     -- Use backticks
  MEASURE(`Measure Column`) AS alias      -- Use MEASURE()
FROM metric_view_name
WHERE `Dimension Column` IS NOT NULL      -- Filter as needed
GROUP BY `Dimension Column`
ORDER BY alias DESC;
```

### Creating a Metric View
```sql
CREATE OR REPLACE VIEW view_name
WITH METRICS
LANGUAGE YAML
AS $$
version: 1.1
comment: "Description"
source: schema.table_name

dimensions:
  - name: Dimension Name
    expr: source_column

measures:
  - name: Measure Name
    expr: SUM(source_column)
$$;
```

---

## Need More Help?

1. Check `QUICK_REFERENCE.md` for syntax examples
2. Review `METRIC_VIEWS_EXPLAINED.md` for concepts
3. Look at `example_queries.sql` for working examples
4. Verify your SQL warehouse supports metric views (Unity Catalog required)
