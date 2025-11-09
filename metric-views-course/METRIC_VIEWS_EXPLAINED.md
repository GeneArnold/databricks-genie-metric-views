# Understanding Metric Views vs Regular Views

## The Big Difference

### Regular View (Traditional SQL)
You define **both** the metrics AND how to group them:

```sql
CREATE VIEW revenue_by_category AS
SELECT
  product_category,
  SUM(revenue) AS total_revenue
FROM sales_transactions
GROUP BY product_category;
```

**Problem:** If you want revenue by region instead, you need a new view!

### Metric View (YAML-Based)
You define metrics **separately** from how to analyze them:

```yaml
dimensions:
  - name: Product Category
    expr: product_category
  - name: Region
    expr: region
measures:
  - name: Total Revenue
    expr: SUM(revenue)
```

**Benefit:** Same metric, query by ANY dimension at runtime!

## Real-World Example

### Scenario: You want to analyze sales revenue

**With Regular Views:**
```sql
-- Need separate views for each analysis
CREATE VIEW revenue_by_product AS
  SELECT product_category, SUM(revenue) FROM sales GROUP BY product_category;

CREATE VIEW revenue_by_region AS
  SELECT region, SUM(revenue) FROM sales GROUP BY region;

CREATE VIEW revenue_by_month AS
  SELECT DATE_TRUNC('month', date), SUM(revenue) FROM sales GROUP BY DATE_TRUNC('month', date);
```

You'd need 3+ views for different analyses!

**With Metric Views:**
```sql
-- Define once
CREATE OR REPLACE VIEW sales_metrics
WITH METRICS LANGUAGE YAML AS $$
dimensions:
  - name: Product Category
    expr: product_category
  - name: Region
    expr: region
  - name: Month
    expr: DATE_TRUNC('month', transaction_date)
measures:
  - name: Total Revenue
    expr: SUM(revenue)
$$;

-- Query by any dimension!
SELECT `Product Category`, SUM(`Total Revenue`) FROM sales_metrics GROUP BY `Product Category`;
SELECT `Region`, SUM(`Total Revenue`) FROM sales_metrics GROUP BY `Region`;
SELECT `Month`, SUM(`Total Revenue`) FROM sales_metrics GROUP BY `Month`;
```

One view, infinite analyses!

## Key Concepts

### Dimensions
**What:** Attributes you want to group or filter by
**Examples:**
- Product Category
- Region
- Customer Segment
- Time periods (Month, Quarter, Year)

**Think of dimensions as:** "The different ways you want to slice your data"

### Measures
**What:** Calculations/aggregations you want to perform
**Examples:**
- Total Revenue (SUM)
- Average Order Value (AVG)
- Transaction Count (COUNT)
- Profit Margin (calculated ratio)

**Think of measures as:** "The numbers you want to calculate"

## Querying Flexibility

### Metric View Power

Once defined, you can mix and match dimensions:

```sql
-- Single dimension
SELECT `Product Category`, SUM(`Total Revenue`)
FROM sales_metrics
GROUP BY `Product Category`;

-- Two dimensions
SELECT `Product Category`, `Region`, SUM(`Total Revenue`)
FROM sales_metrics
GROUP BY `Product Category`, `Region`;

-- Three dimensions
SELECT `Product Category`, `Region`, `Month`, SUM(`Total Revenue`)
FROM sales_metrics
GROUP BY `Product Category`, `Region`, `Month`;

-- Filter on any dimension
SELECT `Product Category`, SUM(`Total Revenue`)
FROM sales_metrics
WHERE `Region` = 'West'
GROUP BY `Product Category`;
```

Same view, different questions!

## When to Use Each

### Use Regular Views when:
- Simple, fixed analysis
- One specific aggregation needed
- Learning SQL basics
- Quick one-off queries

### Use Metric Views when:
- Multiple people analyzing the same metrics
- Need consistent metric definitions
- Want flexible dimensional analysis
- Building dashboards or self-service analytics
- Using Genie for natural language queries
- Need governance over metric definitions

## Genie Integration

### Why Metric Views + Genie = Magic

Metric views are perfect for Genie because:

1. **Descriptive names:** "Total Revenue" is clear for natural language
2. **Flexible grouping:** Genie can ask the same metric different ways
3. **Consistent definitions:** Everyone gets the same answer

**Example Genie questions:**
- "What is total revenue by product category?"
- "Show me total revenue by region"
- "Compare total revenue across customer segments"

All using the same `Total Revenue` measure, just grouped differently!

## YAML Syntax Breakdown

```yaml
version: 1.1                          # Version of metric view spec
comment: "Sales metrics"              # Description (optional but recommended)
source: schema.table_name             # Source table or view

dimensions:                           # What you can group/filter by
  - name: Product Category            # Column name (used in queries)
    expr: product_category            # SQL expression from source table

  - name: Month                       # You can create calculated dimensions
    expr: DATE_TRUNC('MONTH', date)   # Any valid SQL expression

measures:                             # What you want to calculate
  - name: Total Revenue               # Column name (used in queries)
    expr: SUM(revenue)                # Aggregation expression

  - name: Average Price               # Another measure
    expr: AVG(unit_price)             # Different aggregation

  - name: Profit Margin               # Calculated measure
    expr: (SUM(revenue - cost) / NULLIF(SUM(revenue), 0)) * 100
```

## Common Patterns

### Time Dimensions
```yaml
dimensions:
  - name: Transaction Date    # Granular
    expr: transaction_date
  - name: Month              # Rolled up
    expr: DATE_TRUNC('MONTH', transaction_date)
  - name: Quarter            # Higher level
    expr: DATE_TRUNC('QUARTER', transaction_date)
  - name: Year
    expr: DATE_TRUNC('YEAR', transaction_date)
```

### Calculated Measures
```yaml
measures:
  - name: Total Profit
    expr: SUM(revenue - cost)

  - name: Profit Margin Percent
    expr: (SUM(revenue - cost) / NULLIF(SUM(revenue), 0)) * 100

  - name: Average Order Value
    expr: SUM(revenue) / COUNT(DISTINCT order_id)
```

### Conditional Measures
```yaml
measures:
  - name: High Value Orders
    expr: SUM(revenue) FILTER (WHERE revenue > 1000)

  - name: Enterprise Revenue
    expr: SUM(revenue) FILTER (WHERE customer_segment = 'Enterprise')
```

## Query Tips

### CRITICAL: Use MEASURE() Function
**You MUST wrap measures in the MEASURE() function:**

```sql
-- ✅ CORRECT
SELECT `Product Category`, MEASURE(`Total Revenue`)

-- ❌ WRONG (will error)
SELECT `Product Category`, SUM(`Total Revenue`)
```

### Use Backticks for Column Names
```sql
-- ✅ Correct
SELECT `Product Category`, MEASURE(`Total Revenue`)

-- ❌ Wrong (will error)
SELECT Product Category, MEASURE(Total Revenue)
```

### Query Measures
All measure columns must use `MEASURE()`:

```sql
-- Correct syntax for querying measures
SELECT
  `Region`,
  MEASURE(`Total Revenue`) AS revenue,
  MEASURE(`Total Profit`) AS profit
FROM sales_metrics
GROUP BY `Region`;
```

**Key Rules:**
- **Dimensions:** Use with backticks (e.g., `` `Product Category` ``)
- **Measures:** Use with `MEASURE()` function (e.g., `MEASURE(\`Total Revenue\`)`)
- **Do NOT use** `SUM()`, `AVG()`, or other aggregation functions

### Filter Before or After
```sql
-- Filter dimensions in WHERE
SELECT `Product Category`, MEASURE(`Total Revenue`)
FROM sales_metrics
WHERE `Region` = 'West'
GROUP BY `Product Category`;

-- Or use HAVING for measure filters
SELECT `Product Category`, MEASURE(`Total Revenue`) as revenue
FROM sales_metrics
GROUP BY `Product Category`
HAVING revenue > 5000;
```

## Summary

**Metric Views provide:**
✅ Consistent metric definitions
✅ Flexible analysis at query time
✅ Better governance
✅ Self-service analytics
✅ Natural language query support

**Key syntax:**
✅ `CREATE OR REPLACE VIEW ... WITH METRICS LANGUAGE YAML`
✅ Define dimensions and measures separately
✅ Column names = exact YAML `name:` values
✅ Use backticks for names with spaces

**When querying:**
✅ Choose which dimensions to GROUP BY
✅ Use MEASURE() function for all measures
✅ Mix and match dimensions flexibly
✅ Filter on any dimension
✅ Do NOT use SUM(), AVG(), etc. - use MEASURE() instead!

## Next Steps

### Ready for Advanced Topics?

Once you're comfortable with basic metric views, learn how to **enrich your metrics with joins**:

**Read:** [JOINS_EXPLAINED.md](JOINS_EXPLAINED.md)

**You'll learn:**
- How to join dimension tables to your fact table
- Star schema design patterns
- Querying across multiple tables without JOIN syntax
- Enriching metrics with product, customer, and regional dimensions
- Advanced natural language queries in Genie

**Why joins matter:**
- Query "revenue by brand" even if brand isn't in your sales table
- Analyze "performance by account manager" when customer data is separate
- Cross-table analysis like "brand performance by industry"
- No JOIN syntax needed in queries - metric view handles it!

### Continue the Tutorial

Now go explore the example queries and try building your Genie space!
