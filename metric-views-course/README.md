# Databricks Metric Views Tutorial

Welcome to this hands-on tutorial on Databricks Metric Views! This guide will walk you through creating and using metric views, and integrating them with Genie for natural language analytics.

> **🆕 Alternative Learning Path Available!**
> This course teaches metric views from a bottom-up perspective (building semantic layers first). We've also created **[GENIE_COURSE_README.md](./GENIE_COURSE_README.md)** which teaches from a top-down Genie-first approach, showing how Genie can auto-join raw tables and when you need metric views for business logic. Choose the path that fits your learning style!

## What are Metric Views?

Metric Views in Databricks are a powerful way to define business metrics once and query them flexibly across any dimension at runtime. Unlike traditional views that lock in specific aggregations, metric views separate the **definition** of metrics (what to measure) from the **analysis** (how to group and filter).

**Key benefits:**
- **Reusability:** Define metrics once (e.g., "Total Revenue"), use everywhere
- **Consistency:** Everyone uses the same calculation logic
- **Flexibility:** Query the same metric across different dimensions without rewriting SQL
- **Performance:** Optimized for analytical queries
- **Self-Service:** Works seamlessly with Genie for natural language queries
- **Governance:** Centralized metric definitions with version control

**Think of it this way:**
- Traditional View: "Show me revenue by product category" (locked grouping)
- Metric View: Define "Total Revenue" once, then ask "by product category", "by region", "by month", etc.

**How they work:**
1. You define **dimensions** (attributes to group by: product, region, time, etc.)
2. You define **measures** (metrics to calculate: SUM, AVG, COUNT, etc.)
3. At query time, you pick which dimensions to group by
4. Databricks optimizes the query execution

## Tutorial Overview

This tutorial is divided into two parts:

### Part 1: Basics (Start Here)
1. **01_create_demo_data** - Creates sample sales transaction data
2. **02_create_metric_view_CORRECT** - Builds a metric view with sales KPIs (YAML syntax)
3. **00_quick_test** - Quick validation that everything works
4. **03_example_queries_FIXED** - Demonstrates various analytical queries

### Part 2: Advanced with Joins
5. **04_create_dimension_tables** - Creates dimension tables (products, customers, regions)
6. **05_create_metric_view_with_joins** - Builds enriched metric view with star schema
7. **06_example_queries_with_joins** - Demonstrates cross-table analysis

## Step-by-Step Instructions

### Step 1: Access Your Notebooks

All notebooks have been uploaded to your Databricks workspace at:
```
/Users/gene.arnold@gmail.com/metric_view_demo/
```

1. Open your Databricks workspace: https://dbc-7e7b0d7d-cf46.cloud.databricks.com
2. Navigate to the `metric_view_demo` folder in your workspace
3. You should see three SQL notebooks

### Step 2: Create Demo Data

1. Open the **01_create_demo_data** notebook
2. Attach it to your SQL Warehouse: **Serverless Starter Warehouse**
3. Run all cells to create:
   - A new schema: `metric_view_demo`
   - A table: `sales_transactions` with 21 sample transactions
   - Data spanning 3 months (Jan-Mar 2024)
   - Multiple product categories, regions, and customer segments

**What the data includes:**
- Product categories: Electronics, Office Supplies
- Regions: West, East, Central
- Customer segments: Enterprise, SMB
- Metrics: revenue, quantity, cost, unit_price

### Step 3: Create the Metric View

1. Open the **02_create_metric_view** notebook
2. Run all cells to create the `sales_metrics` metric view

**IMPORTANT:** Metric views use YAML syntax, not standard SQL!

**The metric view includes:**

**Dimensions** (for grouping and filtering):
- `Transaction Date` - Individual transaction dates
- `Month` - Monthly aggregation (using DATE_TRUNC)
- `Product Category` - Product type (Electronics, Office Supplies)
- `Product Name` - Specific product names
- `Region` - Geographic region (West, East, Central)
- `Customer Segment` - Customer type (Enterprise, SMB)

**Measures** (aggregated metrics):
- `Total Revenue` - Sum of all revenue
- `Total Quantity` - Sum of units sold
- `Total Cost` - Sum of costs
- `Total Profit` - Calculated as revenue - cost
- `Transaction Count` - Number of distinct transactions
- `Unique Products` - Distinct product count
- `Average Transaction Value` - Average revenue per transaction
- `Average Unit Price` - Average price per unit
- `Profit Margin` - Profit as percentage of revenue

**Note:** Column names use spaces and require backticks `` ` `` when querying!

### Step 4: Validate and Test

1. Open the **00_quick_test** notebook
2. Run it to verify your metric view is working correctly
3. This will show you the column names and run basic queries

### Step 5: Explore Query Patterns

1. Open the **03_example_queries** notebook
2. Run the example queries to see different analytical patterns:
   - Time-series analysis (monthly trends)
   - Top performers by category
   - Regional analysis
   - Customer segment comparison
   - Multi-dimensional analysis
   - Product-level analysis
   - KPI dashboards

**Key syntax note:** Use backticks for column names with spaces:
```sql
SELECT `Product Category`, SUM(`Total Revenue`)
FROM sales_metrics
GROUP BY `Product Category`;
```

---

## Part 2: Advanced with Joins

### Step 6: Learn About Joins (Recommended Reading)

Before creating dimension tables, read **JOINS_EXPLAINED.md** to understand:
- Why joins are needed for metric views
- Star schema design patterns
- How to query across multiple tables
- Benefits for Genie natural language queries

**Reading time:** ~20 minutes

### Step 7: Create Dimension Tables

1. Open the **04_create_dimension_tables** notebook
2. Run all cells to create three dimension tables:
   - **dim_products** - Product details (brand, subcategory, supplier, list_price)
   - **dim_customers** - Customer info (industry, company_size, account_manager)
   - **dim_regions** - Regional data (region_manager, territory, sales_target)

**What this adds:**
- Product hierarchies (brand, supplier)
- Customer intelligence (industry, account manager)
- Regional management (managers, territories, targets)

### Step 8: Create Enriched Metric View with Joins

1. Open the **05_create_metric_view_with_joins** notebook
2. Run all cells to create `sales_metrics_enriched`

**This metric view includes:**

**All dimensions from Part 1, PLUS:**
- `Brand` - Product brand (from dim_products)
- `Product Subcategory` - Product subcategory (from dim_products)
- `Supplier` - Product supplier (from dim_products)
- `Customer Name` - Customer name (from dim_customers)
- `Industry` - Customer industry (from dim_customers)
- `Company Size` - Customer company size (from dim_customers)
- `Account Manager` - Sales rep managing account (from dim_customers)
- `Region Manager` - Regional manager (from dim_regions)
- `Territory` - Sales territory (from dim_regions)

**Plus enriched measures:**
- `Average List Price` - Average product list price
- `Revenue vs List Price` - Actual vs list price comparison
- All measures from Part 1

**Star Schema Design:**
```
         dim_products
                |
                |
dim_customers --+-- sales_transactions (fact) --+-- dim_regions
```

### Step 9: Explore Cross-Table Queries

1. Open the **06_example_queries_with_joins** notebook
2. Run the example queries to see advanced patterns:
   - Revenue by Brand (product dimension)
   - Performance by Account Manager (customer dimension)
   - Regional Manager performance (region dimension)
   - Cross-table analysis (Brand × Industry)
   - Multi-dimensional insights

**Example cross-table query:**
```sql
-- Analyze brand performance by industry
SELECT
  `Brand`,
  `Industry`,
  SUM(`Total Revenue`) AS revenue
FROM sales_metrics_enriched
WHERE `Brand` IS NOT NULL
  AND `Industry` IS NOT NULL
GROUP BY `Brand`, `Industry`;
```

---

### Step 10: Create a Genie Space

Now let's use your metric view with Genie for natural language analytics!

1. In your Databricks workspace, click on **"Genie"** in the left sidebar
2. Click **"Create Genie space"**
3. Configure the space:
   - **Name:** "Sales Metrics Analysis"
   - **Description:** "Natural language queries for sales performance metrics"
   - **Select data source:**
     - For **Part 1 only**: Choose `metric_view_demo.sales_metrics`
     - For **Part 2 (recommended)**: Choose `metric_view_demo.sales_metrics_enriched`
4. Click **"Create"**

**Tip:** Use `sales_metrics_enriched` if you completed Part 2 - it includes all dimensions from joined tables!

### Step 11: Ask Questions with Genie

Try these natural language questions in your Genie space:

#### Basic Questions (Part 1 - works with sales_metrics)

**Revenue Analysis:**
- "What was the total revenue by month?"
- "Show me revenue trends over time"
- "Which month had the highest revenue?"

**Product Performance:**
- "Compare revenue by product category"
- "Which product category is most profitable?"
- "Show me profit margins by category"

**Regional Insights:**
- "What are the top performing regions?"
- "Compare revenue across all regions"
- "Show me regional profit breakdown"

**Customer Segmentation:**
- "Compare Enterprise vs SMB performance"
- "What's the average order value by customer segment?"
- "Which customer segment generates more revenue?"

**Multi-Dimensional:**
- "Show revenue by region and product category"
- "Compare Enterprise vs SMB across different regions"
- "What's the profit margin by region and category?"

**Growth & Trends:**
- "Show month over month revenue growth"
- "What's the trend in transaction count?"
- "Compare Q1 performance across categories"

#### Advanced Questions (Part 2 - requires sales_metrics_enriched)

**Product Intelligence:**
- "What is revenue by brand?"
- "Show me the top performing brands"
- "Compare revenue by supplier"
- "Which brand has the highest profit margin?"

**Customer Intelligence:**
- "What is revenue by industry?"
- "Show me performance by account manager"
- "Which industry generates the most revenue?"
- "Compare company sizes by revenue"

**Regional Management:**
- "Show revenue by region manager"
- "Which territory is performing best?"
- "Compare region manager performance"

**Cross-Table Analysis:**
- "Compare brand performance across industries"
- "Show revenue by brand and region"
- "Which account manager sells which brands best?"
- "What industries buy from each supplier?"
- "Show brand performance by customer segment and region"

## Key Concepts

### Why Use Metric Views?

1. **Consistency:** Metrics are defined once and used everywhere
2. **Performance:** Pre-aggregated data for faster queries
3. **Governance:** Centralized metric definitions
4. **Self-Service:** Business users can query without SQL knowledge
5. **Time-Series:** Built-in support for temporal analysis

### Joins in Metric Views

Metric views support **star schema** designs by joining fact tables to dimension tables:

```yaml
source: sales_transactions

joins:
  - name: dim_products
    source: dim_products
    on: source.product_id = dim_products.product_id  # Use 'source' keyword!
  - name: dim_customers
    source: dim_customers
    on: source.customer_id = dim_customers.customer_id

dimensions:
  - name: Brand
    expr: dim_products.brand  # Reference by join name
  - name: Revenue
    expr: SUM(source.revenue)  # Reference fact table as 'source'
```

**Critical:** Reference the fact table as `source` (not by table name) in all expressions.

**Benefits:**
- Query dimensions from ANY joined table
- No JOIN syntax needed in queries
- Single source of truth for all dimensions
- Perfect for Genie natural language queries

**Learn more:** See JOINS_EXPLAINED.md for complete guide

### Metric View Syntax (YAML-Based)

**IMPORTANT:** Databricks metric views use YAML definitions, not SQL SELECT statements!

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
  - name: Time Period
    expr: DATE_TRUNC('MONTH', date_column)
measures:
  - name: Total Sales
    expr: SUM(sales_column)
  - name: Average Price
    expr: AVG(price_column)
  - name: Transaction Count
    expr: COUNT(DISTINCT transaction_id)
$$;
```

**Key points:**
- Use `WITH METRICS` and `LANGUAGE YAML`
- Column names = exactly what you put in `name:` field
- No automatic prefixing (no `dimension_` or `measure_`)
- Use backticks when querying: `` `Total Sales` ``

### Querying Metric Views

**CRITICAL:** When querying YAML-based metric views, you MUST use the `MEASURE()` function:

1. **Use backticks for column names with spaces**
2. **Column names match your YAML exactly**
3. **Use MEASURE() function for all measures** (not SUM, AVG, etc.)

```sql
SELECT
  `Product Category`,                    -- Dimension from YAML
  MEASURE(`Total Revenue`) AS revenue    -- Measure from YAML - MUST use MEASURE()
FROM sales_metrics
WHERE `Transaction Date` >= '2024-01-01'
GROUP BY `Product Category`
ORDER BY revenue DESC;
```

**Common patterns:**

```sql
-- Monthly trends
SELECT
  `Month`,
  MEASURE(`Total Revenue`) AS monthly_revenue
FROM sales_metrics
GROUP BY `Month`
ORDER BY `Month`;

-- Multi-dimensional
SELECT
  `Region`,
  `Customer Segment`,
  MEASURE(`Total Profit`) AS profit
FROM sales_metrics
GROUP BY `Region`, `Customer Segment`;
```

**Why MEASURE()?**
- Databricks metric views require the `MEASURE()` function to query measures
- Do NOT use `SUM()`, `AVG()`, or other aggregation functions
- Dimensions use backticks directly, measures use `MEASURE()`

## Best Practices

1. **Use YAML syntax** - `WITH METRICS LANGUAGE YAML` is the correct approach
2. **Choose descriptive names** - Column names should be human-readable (e.g., "Total Revenue")
3. **Include time dimensions** - Add both granular dates and pre-aggregated periods (Month, Quarter)
4. **Pre-calculate metrics** - Define measures as SUM(), AVG(), COUNT() in YAML
5. **Use backticks in queries** - Required for column names with spaces
6. **Document your view** - Use the `comment:` field in YAML
7. **Think about Genie** - Descriptive names help with natural language queries

## Next Steps

Now that you've completed the tutorial:

1. **Complete both parts** - If you only did Part 1, continue with Part 2 (joins)
2. **Read the deep dives** - METRIC_VIEWS_EXPLAINED.md and JOINS_EXPLAINED.md
3. **Create Genie space** - Use `sales_metrics_enriched` for full capabilities
4. **Try your own data** - Create metric views on your actual datasets
5. **Explore visualizations** - Build dashboards using your metric views
6. **Share with team** - Share your Genie space with team members
7. **Experiment** - Try complex metrics (ratios, percentiles, window functions)

## Additional Resources

### Tutorial Documentation
- **METRIC_VIEWS_EXPLAINED.md** - Deep dive on metric views basics
- **JOINS_EXPLAINED.md** - Complete guide to joins in metric views
- **LESSON_PLAN.md** - Structured learning path with timelines
- **QUICK_REFERENCE.md** - Syntax cheat sheet
- **TROUBLESHOOTING.md** - Common errors and solutions

### Databricks Documentation
- [Databricks Metric Views Documentation](https://docs.databricks.com/)
- [Genie User Guide](https://docs.databricks.com/)
- [SQL Analytics Best Practices](https://docs.databricks.com/)

## Troubleshooting

**Issue:** Syntax error on "METRIC"
- **Solution:** Use `CREATE OR REPLACE VIEW ... WITH METRICS LANGUAGE YAML` (not `CREATE METRIC VIEW`)
- See: `TROUBLESHOOTING.md` for details

**Issue:** Column not found errors like `dimension_product_category`
- **Solution:** Column names match your YAML exactly. Use backticks: `` `Product Category` ``
- Run `DESCRIBE sales_metrics` to see actual column names

**Issue:** Can't see the metric view in Genie
- **Solution:** Ensure the view was created successfully with `DESCRIBE TABLE EXTENDED sales_metrics`

**Issue:** Queries are slow
- **Solution:** Metric views are already optimized; avoid adding unnecessary re-aggregations

**Issue:** Genie doesn't understand my question
- **Solution:** Use the exact dimension/measure names from your YAML (e.g., "Total Revenue", "Product Category")

## Summary

### Part 1: Basics
You've learned:
- How to create sample data for analytics
- The structure and syntax of metric views (YAML)
- Dimensions vs measures
- Different query patterns for metric analysis
- How to integrate metric views with Genie
- Best practices for metric view design

### Part 2: Advanced with Joins
You've also learned:
- Star schema design patterns
- How to join dimension tables in metric views
- Cross-table dimensional analysis
- Enriching metrics with product, customer, and regional data
- Advanced Genie queries across multiple tables
- Performance and best practices for joins

**You're now ready to build production metric views!**

Happy analyzing!
