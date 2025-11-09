# Metric Views Quick Reference

## Basic Syntax (YAML-Based)

**IMPORTANT:** Databricks metric views use YAML definitions, not SQL SELECT!

```sql
CREATE OR REPLACE VIEW view_name
WITH METRICS
LANGUAGE YAML
AS $$
version: 1.1
comment: "Description of your metrics"
source: schema_name.table_name

dimensions:
  - name: Dimension Name
    expr: column_name
  - name: Month
    expr: DATE_TRUNC('MONTH', date_column)

measures:
  - name: Total Revenue
    expr: SUM(revenue)
  - name: Transaction Count
    expr: COUNT(DISTINCT transaction_id)
$$;
```

**Key Points:**
- Use `WITH METRICS` and `LANGUAGE YAML`
- Column names = exactly what you put in `name:` field
- Use backticks when querying: `` `Total Revenue` ``
- **CRITICAL:** Use `MEASURE()` function when querying measures!

## Querying Metric Views

**IMPORTANT:** You MUST wrap measure columns in the `MEASURE()` function:

```sql
-- ✅ CORRECT
SELECT
  `Product Category`,
  MEASURE(`Total Revenue`) AS revenue
FROM sales_metrics
GROUP BY `Product Category`;

-- ❌ WRONG - Will cause error!
SELECT
  `Product Category`,
  SUM(`Total Revenue`) AS revenue  -- Don't use SUM/AVG/etc
FROM sales_metrics
GROUP BY `Product Category`;
```

**Key Rules:**
- Dimensions: Use directly with backticks
- Measures: MUST use `MEASURE()` function
- No SUM, AVG, or other aggregation functions needed

## Joins Syntax (Star Schema)

```sql
CREATE OR REPLACE VIEW view_name
WITH METRICS
LANGUAGE YAML
AS $$
version: 1.1
source: fact_table

joins:
  - name: dim_products
    source: dim_products
    on: source.product_id = dim_products.product_id  # Use 'source' not table name!
  - name: dim_customers
    source: dim_customers
    on: source.customer_id = dim_customers.customer_id

dimensions:
  # From fact table - use 'source' keyword
  - name: Product Category
    expr: source.product_category

  # From joined dim_products - use join name
  - name: Brand
    expr: dim_products.brand

  # From joined dim_customers - use join name
  - name: Industry
    expr: dim_customers.industry

measures:
  - name: Total Revenue
    expr: SUM(fact_table.revenue)
$$;
```

**Join Types:**
- `left` - Keep all fact records (most common)
- `inner` - Only matching records
- `right` - All dimension records

## Common Aggregations

| Function | Use Case | Example |
|----------|----------|---------|
| `SUM()` | Total amounts | `SUM(revenue) AS total_revenue` |
| `COUNT()` | Count records | `COUNT(*) AS record_count` |
| `COUNT(DISTINCT)` | Unique values | `COUNT(DISTINCT customer_id) AS unique_customers` |
| `AVG()` | Average values | `AVG(price) AS avg_price` |
| `MIN()` | Minimum value | `MIN(date) AS first_date` |
| `MAX()` | Maximum value | `MAX(date) AS last_date` |

## Time Functions

```sql
-- Monthly aggregation
DATE_TRUNC('month', metric_time) AS month

-- Weekly aggregation
DATE_TRUNC('week', metric_time) AS week

-- Quarterly aggregation
DATE_TRUNC('quarter', metric_time) AS quarter

-- Yearly aggregation
DATE_TRUNC('year', metric_time) AS year
```

## Common Query Patterns

### Time-Series Analysis
```sql
SELECT
  `Month`,
  MEASURE(`Total Revenue`) AS monthly_revenue
FROM sales_metrics
GROUP BY `Month`
ORDER BY `Month`;
```

### Dimensional Analysis
```sql
SELECT
  `Product Category`,
  `Region`,
  MEASURE(`Total Revenue`) AS total
FROM sales_metrics
GROUP BY `Product Category`, `Region`
ORDER BY total DESC;
```

### Cross-Table Analysis (with Joins)
```sql
-- Query dimensions from multiple joined tables
SELECT
  `Brand`,                -- from dim_products
  `Industry`,             -- from dim_customers
  MEASURE(`Total Revenue`) AS revenue
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
  AND `Industry` IS NOT NULL
GROUP BY `Brand`, `Industry`;
```

### Growth Calculation
```sql
WITH monthly AS (
  SELECT
    DATE_TRUNC('month', metric_time) AS month,
    SUM(metric) AS value
  FROM metric_view
  GROUP BY DATE_TRUNC('month', metric_time)
)
SELECT
  month,
  value,
  LAG(value) OVER (ORDER BY month) AS prev_value,
  ((value - LAG(value) OVER (ORDER BY month)) /
   LAG(value) OVER (ORDER BY month)) * 100 AS growth_pct
FROM monthly;
```

### Top N Analysis
```sql
SELECT
  dimension,
  SUM(metric) AS total
FROM metric_view
GROUP BY dimension
ORDER BY total DESC
LIMIT 10;
```

## Genie Question Templates

### Basic Questions
- "What is the total [metric] by [dimension]?"
- "Show me [metric] trends over time"
- "Compare [metric] across [dimension]"

### Ranking Questions
- "What are the top [N] [dimension] by [metric]?"
- "Which [dimension] has the highest [metric]?"
- "Rank [dimension] by [metric]"

### Comparison Questions
- "Compare [dimension1] vs [dimension2]"
- "Show the difference between [value1] and [value2]"
- "How does [dimension] perform across [another_dimension]?"

### Trend Questions
- "Show [metric] growth over time"
- "What's the trend in [metric]?"
- "Has [metric] been increasing or decreasing?"

### Advanced Questions (with Joins)
- "What is revenue by brand?" (brand from dim_products)
- "Show me performance by account manager" (from dim_customers)
- "Which industry generates most revenue?" (from dim_customers)
- "Compare brand performance across industries" (cross-table)
- "What's revenue by supplier and region?" (multi-table)

## Management Commands

```sql
-- View metric view definition
DESCRIBE TABLE EXTENDED view_name;

-- Show columns in metric view
DESCRIBE view_name;

-- Drop metric view
DROP VIEW view_name;

-- List all views (including metric views)
SHOW VIEWS IN schema_name;

-- Check view properties
SHOW TBLPROPERTIES view_name;
```

## Best Practices Checklist

- [ ] Use YAML syntax (`WITH METRICS LANGUAGE YAML`)
- [ ] Include time dimensions (date, month, quarter, year)
- [ ] Use descriptive dimension and measure names
- [ ] Add `comment:` field to document your view
- [ ] Qualify column references in joins (table.column)
- [ ] Use LEFT JOIN for most dimension tables
- [ ] Filter NULL values in joined dimensions
- [ ] Use backticks for column names with spaces in queries
- [ ] Test all dimensions and measures work
- [ ] Consider Genie when naming (use human-readable names)
- [ ] Version control your YAML definitions

## Additional Resources

- **METRIC_VIEWS_EXPLAINED.md** - Basics deep dive
- **JOINS_EXPLAINED.md** - Complete joins guide
- **TROUBLESHOOTING.md** - Common errors and solutions
