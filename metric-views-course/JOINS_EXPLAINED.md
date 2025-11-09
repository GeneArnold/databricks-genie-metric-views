# Metric Views with Joins: Complete Guide

## Why Joins in Metric Views?

**The Problem:** Real-world analytics requires data from multiple tables
- Sales transactions (fact table)
- Product details (dimension table)
- Customer information (dimension table)
- Regional data (dimension table)

**Traditional Solution:** Write complex JOINs in every query
**Metric View Solution:** Define joins ONCE, query ANY dimension from ANY table

## Star Schema Design

Most data warehouses use a **star schema**:
```
         dim_products
                |
                |
dim_customers --+-- sales_transactions (fact) --+-- dim_regions
                |
                |
         dim_dates
```

**Metric views make this transparent to users!**

## Basic Join Syntax

```yaml
version: 1.1
source: fact_table

joins:
  - table: dim_table_1
    on: fact_table.key = dim_table_1.key
    type: left
  - table: dim_table_2
    on: fact_table.key2 = dim_table_2.key2
    type: left

dimensions:
  # Can reference columns from ANY joined table!
  - name: Dimension From Fact
    expr: fact_table.column_name
  - name: Dimension From Dim1
    expr: dim_table_1.column_name
  - name: Dimension From Dim2
    expr: dim_table_2.column_name
```

## Our Example: Sales Analytics

### The Tables

**Fact Table:** `sales_transactions`
- transaction_id, date, product_id, customer_id
- region, revenue, cost, quantity

**Dimension Tables:**
- `dim_products` - Brand, subcategory, supplier, list_price
- `dim_customers` - Customer name, industry, company_size, account_manager
- `dim_regions` - Region manager, territory, sales_target

### The Joins

```yaml
joins:
  - name: dim_products
    source: dim_products
    on: source.product_id = dim_products.product_id
  - name: dim_customers
    source: dim_customers
    on: source.customer_id = dim_customers.customer_id
  - name: dim_regions
    source: dim_regions
    on: source.region = dim_regions.region
```

**Key Properties:**
- `name:` - Identifier for the join (use this to reference columns in expressions)
- `source:` - The dimension table to join
- `on:` - The join condition (boolean expression)

**CRITICAL:** In all expressions (joins, dimensions, measures):
- Reference the fact table as **`source`** (not the table name!)
- Reference joined tables by their **`name`** from the joins section

Example:
```yaml
source: schema.sales_transactions  # ← The fact table

joins:
  - name: dim_products              # ← Use this name in expressions
    source: schema.dim_products
    on: source.product_id = dim_products.product_id  # ← source, not sales_transactions!

dimensions:
  - name: Product Category
    expr: source.product_category    # ← source, not sales_transactions
  - name: Brand
    expr: dim_products.brand         # ← Use join name
```

### The Result

Now you can group/filter by:
- ✅ `Brand` (from dim_products)
- ✅ `Industry` (from dim_customers)
- ✅ `Account Manager` (from dim_customers)
- ✅ `Region Manager` (from dim_regions)
- ✅ All original dimensions from fact table

**In a single metric view!**

## Join Types

Joins in metric views **default to LEFT JOIN**. You can optionally specify other types.

### LEFT JOIN (Default)
```yaml
joins:
  - name: dim_products
    source: dim_products
    on: sales.product_id = dim_products.product_id
    # type: left is the default - can be omitted
```
**Use when:** You want ALL records from fact table, even if no match in dimension
**Example:** Keep all transactions even if customer info is missing

### INNER JOIN
```yaml
joins:
  - name: dim_products
    source: dim_products
    on: sales.product_id = dim_products.product_id
    type: inner
```
**Use when:** You only want records that have matches in both tables
**Example:** Only show transactions with valid product references

### RIGHT JOIN (Rare)
```yaml
joins:
  - name: dim_products
    source: dim_products
    on: sales.product_id = dim_products.product_id
    type: right
```
**Use when:** You want all records from dimension table
**Example:** Show all products, even those never sold

## Real-World Examples

### Example 1: Product Hierarchy

```yaml
joins:
  - name: dim_products
    source: dim_products
    on: sales.product_id = dim_products.product_id

dimensions:
  # From fact table
  - name: Product Category
    expr: sales.product_category

  # From dimension table - adds detail!
  - name: Product Subcategory
    expr: dim_products.subcategory
  - name: Brand
    expr: dim_products.brand
  - name: Supplier
    expr: dim_products.supplier
```

**Now you can analyze:**
- Revenue by Brand
- Revenue by Supplier
- Revenue by Subcategory
- Brand performance by Supplier

### Example 2: Customer Intelligence

```yaml
joins:
  - name: dim_customers
    source: dim_customers
    on: sales.customer_id = dim_customers.customer_id

dimensions:
  # From dimension table
  - name: Customer Name
    expr: dim_customers.customer_name
  - name: Industry
    expr: dim_customers.industry
  - name: Company Size
    expr: dim_customers.company_size
  - name: Account Manager
    expr: dim_customers.account_manager
```

**Now you can analyze:**
- Revenue by Industry
- Performance by Account Manager
- Deal size by Company Size
- Customer lifetime value by segment

### Example 3: Regional Management

```yaml
joins:
  - name: dim_regions
    source: dim_regions
    on: sales.region = dim_regions.region

dimensions:
  - name: Region Manager
    expr: dim_regions.region_manager
  - name: Territory
    expr: dim_regions.territory

measures:
  # Can reference joined table in measures too!
  - name: Revenue vs Target
    expr: (SUM(sales.revenue) / NULLIF(MAX(dim_regions.sales_target), 0)) * 100
```

**Now you can analyze:**
- Performance by Region Manager
- Actual vs Target by Territory
- Manager effectiveness

## Advanced: Snowflake Schema

You can join dimension tables to OTHER dimension tables:

```yaml
joins:
  # First level - fact to dimension
  - name: dim_products
    source: dim_products
    on: sales.product_id = dim_products.product_id

  # Second level - dimension to dimension
  - name: dim_product_categories
    source: dim_product_categories
    on: dim_products.category_id = dim_product_categories.category_id

dimensions:
  - name: Product Name
    expr: dim_products.product_name
  - name: Category Description
    expr: dim_product_categories.description
```

**Note:** Snowflake joins require Databricks Runtime 17.1+

## Querying Joined Metric Views

### Single Dimension from Joined Table

```sql
-- Revenue by Brand (Brand comes from dim_products)
SELECT
  `Brand`,
  MEASURE(`Total Revenue`) AS revenue
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
GROUP BY `Brand`;
```

### Cross-Table Analysis

```sql
-- Brand performance by Industry
-- Brand from dim_products, Industry from dim_customers!
SELECT
  `Brand`,
  `Industry`,
  MEASURE(`Total Revenue`) AS revenue
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
  AND `Industry` IS NOT NULL
GROUP BY `Brand`, `Industry`;
```

### Filtering on Joined Dimensions

```sql
-- Technology companies buying TechBrand products
SELECT
  `Product Name`,
  MEASURE(`Total Revenue`) AS revenue
FROM sales_metrics_enriched
WHERE `Industry` = 'Technology'
  AND `Brand` = 'TechBrand'
GROUP BY `Product Name`;
```

## Benefits for Genie

### Before Joins:
**User Question:** "What's the revenue by brand?"
**Genie:** ❌ Can't answer - "brand" not in sales table

### With Joins:
**User Question:** "What's the revenue by brand?"
**Genie:** ✅ "TechBrand: $12,449.90, ErgoTech: $899.70..."

**More Natural Questions:**
- "Show me technology industry revenue" ✅
- "Which account manager has the best performance?" ✅
- "What's the revenue by supplier?" ✅
- "Compare brand performance across industries" ✅

All without users knowing about JOINs!

## Best Practices

### 1. Use LEFT JOIN by Default
Preserves all fact records even if dimension data is missing

### 2. Name Dimensions Clearly
```yaml
# Good - clear what table it's from
- name: Customer Industry
  expr: dim_customers.industry

# Also good if context is clear
- name: Industry
  expr: dim_customers.industry
```

### 3. Qualify Column References
```yaml
# Good - explicit table reference
expr: dim_products.brand

# Bad - ambiguous if multiple tables have same column
expr: brand
```

### 4. Consider Performance
- More joins = potentially slower queries
- Use only necessary dimension tables
- Ensure join keys are properly indexed

### 5. Document Your Schema
```yaml
comment: "Sales metrics with product, customer, and regional dimensions.
          Star schema: sales_transactions joined to dim_products,
          dim_customers, and dim_regions"
```

## Common Patterns

### Pattern 1: Product Hierarchy
```yaml
joins:
  - name: dim_products
    source: dim_products
    on: sales.product_id = dim_products.product_id
```
**Use for:** Product attributes, brands, categories, suppliers

### Pattern 2: Customer Attributes
```yaml
joins:
  - name: dim_customers
    source: dim_customers
    on: sales.customer_id = dim_customers.customer_id
```
**Use for:** Customer demographics, segments, account managers

### Pattern 3: Geographic Hierarchy
```yaml
joins:
  - name: dim_geography
    source: dim_geography
    on: sales.location_id = dim_geography.location_id
```
**Use for:** City, state, country, region, territory

### Pattern 4: Time Intelligence
```yaml
joins:
  - name: dim_date
    source: dim_date
    on: sales.date = dim_date.date
```
**Use for:** Fiscal periods, holidays, business days, seasons

## Troubleshooting

### Issue: NULL Values in Joined Dimensions
```sql
-- Always filter out NULLs when grouping by joined dimensions
WHERE `Brand` IS NOT NULL
```

### Issue: Duplicate Rows
- Check your join keys are correct
- Ensure one-to-many relationships are intentional
- Use COUNT(DISTINCT) in measures if needed

### Issue: Performance Problems
- Verify join keys have indexes in source tables
- Consider pre-aggregating some dimensions
- Use appropriate join type (INNER vs LEFT)

## Complete Working Example

```yaml
CREATE OR REPLACE VIEW sales_metrics_enriched
WITH METRICS LANGUAGE YAML AS $$
version: 1.1
comment: "Sales metrics with enriched product and customer dimensions"

source: sales_transactions

joins:
  - name: dim_products
    source: dim_products
    on: sales_transactions.product_id = dim_products.product_id
  - name: dim_customers
    source: dim_customers
    on: sales_transactions.customer_id = dim_customers.customer_id

dimensions:
  # Time
  - name: Month
    expr: DATE_TRUNC('MONTH', sales_transactions.transaction_date)

  # From fact table
  - name: Product Category
    expr: sales_transactions.product_category
  - name: Region
    expr: sales_transactions.region

  # From dim_products (ENRICHED!)
  - name: Brand
    expr: dim_products.brand
  - name: Supplier
    expr: dim_products.supplier

  # From dim_customers (ENRICHED!)
  - name: Industry
    expr: dim_customers.industry
  - name: Account Manager
    expr: dim_customers.account_manager

measures:
  - name: Total Revenue
    expr: SUM(sales_transactions.revenue)
  - name: Unique Customers
    expr: COUNT(DISTINCT sales_transactions.customer_id)
$$;
```

## Summary

**Joins in metric views enable:**
✅ **Single source of truth** - One view, all dimensions
✅ **Simplified queries** - No JOIN syntax needed
✅ **Richer analysis** - Combine data from multiple tables
✅ **Better Genie** - Ask questions about any dimension
✅ **Maintainability** - Change joins once, affects all queries
✅ **Self-service** - Users don't need to understand schema

**Key syntax:**
```yaml
joins:
  - table: dimension_table
    on: fact.key = dimension.key
    type: left
```

Now you can analyze across your entire data warehouse with simple queries and natural language!
