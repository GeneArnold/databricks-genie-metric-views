# Databricks Genie Course: Complete Tutorial

## Course Overview

This hands-on tutorial teaches you to build AI-powered analytics using Databricks Genie, with metric views as intelligent semantic support. You'll progress from basic auto-join queries to sophisticated business logic integration.

**Total Time:** 3-4 hours
**Prerequisites:** Databricks workspace with Unity Catalog, basic SQL knowledge

## Learning Path

```
Part 1: Genie Basics with Auto-Join (45 min)
  → Discover what Genie can do automatically

Part 2: Adding Business Logic (90 min)
  → Learn when and how to use metric views

Part 3: Knowledge Store Configuration (45 min)
  → Provide contextual guidance to Genie

Part 4: Advanced Patterns (60 min)
  → Multi-source architecture and optimization
```

---

## Part 1: Genie Basics with Auto-Join

### Learning Objectives
- Set up a Genie space with raw tables
- Ask natural language questions
- Understand what Genie can infer from Unity Catalog
- Identify auto-join capabilities and limitations

### 1.1 Create Demo Data

First, let's create tables that Genie will query. We'll use existing notebooks but understand them from a Genie perspective.

**Open Notebook:** `/01_create_demo_data.ipynb`

This notebook creates:
- `products` - Product catalog with brands and categories
- `stores` - Store locations with regions
- `customers` - Customer information
- `sales_transactions` - Daily sales fact table

**Why This Structure Works for Genie:**
- Clear, descriptive table names
- Logical column naming (customer_id, product_id, store_id)
- Natural relationships through shared column names
- Date columns for temporal queries

**Run the notebook** to create your demo data.

### 1.2 Set Up Unity Catalog Metadata

Enhance your tables with metadata that Genie will use:

```sql
-- Add table descriptions
COMMENT ON TABLE sales_transactions IS
  'Daily sales transactions from all channels including online, retail, and wholesale. Revenue is recorded in USD at transaction time.';

COMMENT ON TABLE products IS
  'Product catalog including brand, category, and pricing information. Updated daily.';

COMMENT ON TABLE stores IS
  'Physical and online store locations with regional assignments and operational details.';

COMMENT ON TABLE customers IS
  'Customer master data including contact information and account status.';

-- Add column descriptions (key columns)
COMMENT ON COLUMN sales_transactions.revenue_usd IS
  'Gross revenue in USD before returns and discounts';

COMMENT ON COLUMN sales_transactions.transaction_date IS
  'Date of transaction in YYYY-MM-DD format';

COMMENT ON COLUMN products.brand IS
  'Product brand name (e.g., TechPro, HomeEssentials, FashionFirst)';

COMMENT ON COLUMN stores.region IS
  'Geographic region (North, South, East, West)';

-- Define primary keys (helps Genie understand entities)
ALTER TABLE products ADD CONSTRAINT pk_products PRIMARY KEY (product_id);
ALTER TABLE stores ADD CONSTRAINT pk_stores PRIMARY KEY (store_id);
ALTER TABLE customers ADD CONSTRAINT pk_customers PRIMARY KEY (customer_id);
ALTER TABLE sales_transactions ADD CONSTRAINT pk_sales PRIMARY KEY (transaction_id);

-- Define foreign keys (helps Genie understand relationships)
ALTER TABLE sales_transactions
  ADD CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES products(product_id);

ALTER TABLE sales_transactions
  ADD CONSTRAINT fk_store FOREIGN KEY (store_id) REFERENCES stores(store_id);

ALTER TABLE sales_transactions
  ADD CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id);
```

**What Genie Learns:**
- Table purposes from comments
- Column meanings from descriptions
- Entity relationships from primary/foreign keys
- Data types and constraints

### 1.3 Create Your First Genie Space

**In Databricks UI:**
1. Navigate to **Genie** in the left sidebar
2. Click **Create Genie Space**
3. Name it: "Sales Analytics Demo"
4. **Add Data Sources:**
   - Select `sales_transactions` table
   - Select `products` table
   - Select `stores` table
   - Select `customers` table
5. Click **Create**

**Important:** We're starting with ONLY raw tables - no metric views yet!

### 1.4 Test Auto-Join Capabilities

Now the fun begins. Let's see what Genie can figure out on its own.

#### Exercise 1: Simple Aggregation

**Ask Genie:** "What were total sales yesterday?"

**What Genie Does:**
- Identifies `sales_transactions` table
- Finds the `revenue_usd` column
- Understands "yesterday" means `transaction_date = CURRENT_DATE - 1`
- Generates: `SELECT SUM(revenue_usd) FROM sales_transactions WHERE transaction_date = ...`

**Result:** ✅ Works perfectly! Genie handles simple aggregations.

#### Exercise 2: Auto-Join Across Tables

**Ask Genie:** "Show me revenue by brand and region"

**What Genie Does:**
```sql
-- Genie automatically generates this join!
SELECT
  p.brand,
  s.region,
  SUM(t.revenue_usd) as total_revenue
FROM sales_transactions t
JOIN products p ON t.product_id = p.product_id
JOIN stores s ON t.store_id = s.store_id
GROUP BY p.brand, s.region
ORDER BY total_revenue DESC;
```

**Result:** ✅ Amazing! Genie inferred the relationships from column names and foreign keys.

**Key Insight:** When column names match (product_id = product_id), Genie can auto-join.

#### Exercise 3: Filtering and Grouping

**Ask Genie:** "Which products had sales over $5,000 last week?"

**What Genie Does:**
```sql
SELECT
  p.product_name,
  SUM(t.revenue_usd) as weekly_sales
FROM sales_transactions t
JOIN products p ON t.product_id = p.product_id
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL 7 DAYS
GROUP BY p.product_name
HAVING SUM(t.revenue_usd) > 5000
ORDER BY weekly_sales DESC;
```

**Result:** ✅ Perfect! Genie handles temporal filters and HAVING clauses.

#### Exercise 4: Multiple Dimensions

**Ask Genie:** "Show me average transaction value by brand and customer city"

**What Genie Does:**
```sql
SELECT
  p.brand,
  c.city,
  AVG(t.revenue_usd) as avg_transaction
FROM sales_transactions t
JOIN products p ON t.product_id = p.product_id
JOIN customers c ON t.customer_id = c.customer_id
GROUP BY p.brand, c.city
ORDER BY avg_transaction DESC;
```

**Result:** ✅ Excellent! Genie handles multi-way joins across dimensions.

### 1.5 Discover the Limitations

Now let's find where auto-join breaks down.

#### Exercise 5: Business Calendar (First Limitation)

**Ask Genie:** "What was Q4 revenue?"

**What Happens:**
- Genie assumes calendar Q4 (October-December)
- But your business uses a fiscal calendar starting in February!
- Q4 should be November-January, not October-December

**Result:** ❌ Wrong answer! Genie doesn't know your fiscal calendar.

**The Problem:**
```sql
-- What Genie generates (WRONG for your business)
SELECT SUM(revenue_usd)
FROM sales_transactions
WHERE QUARTER(transaction_date) = 4;  -- Calendar quarter

-- What you actually need (fiscal calendar)
SELECT SUM(revenue_usd)
FROM sales_transactions
WHERE MONTH(transaction_date) IN (11, 12, 1)  -- Fiscal Q4
  AND fiscal_year = 2024;
```

**Aha Moment #1:** Genie can't infer business-specific calendar logic!

#### Exercise 6: Calculated Metrics (Second Limitation)

**Ask Genie:** "Show me net revenue after returns and discounts"

**What Happens:**
- Genie sees only `revenue_usd` column
- It doesn't know how to calculate "net revenue"
- Your business defines net revenue as: gross - returns - discounts

**Result:** ❌ Can't answer! The calculated metric doesn't exist.

**The Problem:**
```sql
-- Genie can't generate this because the logic isn't in the data
SELECT
  transaction_date,
  gross_revenue - returns - discounts as net_revenue  -- Columns don't exist!
FROM sales_transactions;
```

**Aha Moment #2:** Genie can't infer calculated business metrics!

#### Exercise 7: Rolling Windows (Third Limitation)

**Ask Genie:** "Show me 30-day rolling average revenue by product"

**What Happens:**
- Genie knows window functions exist
- But it doesn't know YOUR definition of "30-day rolling"
- Trailing? Centered? Per product? Per store?

**Result:** ⚠️  Might work, but might not match your business definition.

**The Problem:**
```sql
-- Genie might generate this
AVG(revenue_usd) OVER (
  PARTITION BY product_id
  ORDER BY transaction_date
  ROWS BETWEEN 30 PRECEDING AND CURRENT ROW  -- Is this what you want?
)

-- But you actually want
AVG(revenue_usd) OVER (
  PARTITION BY product_id, store_id  -- Per product AND store
  ORDER BY transaction_date
  ROWS BETWEEN 29 PRECEDING AND CURRENT ROW  -- Exactly 30 days
)
```

**Aha Moment #3:** Genie can't infer specific business calculation rules!

### 1.6 Summary of Part 1

**What Genie Auto-Join Does Well:**
✅ Joining tables based on column name matching
✅ Standard aggregations (SUM, AVG, COUNT)
✅ Date filtering (yesterday, last week, last month)
✅ Grouping and filtering
✅ Multi-way joins across dimensions

**Where Auto-Join Falls Short:**
❌ Business-specific calendars (fiscal years, custom periods)
❌ Calculated metrics with business rules
❌ Complex window functions with specific parameters
❌ Domain-specific categorizations
❌ Pre-computed aggregations for performance

**Key Takeaway:** Genie is incredibly powerful for straightforward analytics, but needs help with business context.

---

## Part 2: Adding Business Logic via Metric Views

### Learning Objectives
- Create metric views that encode business knowledge
- Integrate metric views into your Genie space
- Understand the multi-source architecture
- See how Genie chooses between raw tables and metric views

### 2.1 Create Your First Metric View: Fiscal Calendar

Let's solve the "Q4 revenue" problem from Part 1.

**Open Notebook:** `/02_create_metric_view.ipynb`

This notebook shows how to create a metric view, but we'll adapt it for fiscal calendar:

```sql
-- Create a view that adds fiscal calendar logic
CREATE OR REPLACE VIEW sales_by_fiscal_period AS
SELECT
  -- All original columns
  transaction_id,
  transaction_date,
  customer_id,
  product_id,
  store_id,
  revenue_usd,
  quantity,

  -- Add fiscal calendar columns
  CASE
    WHEN MONTH(transaction_date) IN (2, 3, 4) THEN 1
    WHEN MONTH(transaction_date) IN (5, 6, 7) THEN 2
    WHEN MONTH(transaction_date) IN (8, 9, 10) THEN 3
    WHEN MONTH(transaction_date) IN (11, 12, 1) THEN 4
  END as fiscal_quarter,

  CASE
    WHEN MONTH(transaction_date) >= 2
      THEN YEAR(transaction_date)
    ELSE YEAR(transaction_date) - 1
  END as fiscal_year,

  -- Add fiscal month (1-12, starting in February)
  CASE
    WHEN MONTH(transaction_date) >= 2
      THEN MONTH(transaction_date) - 1
    ELSE MONTH(transaction_date) + 11
  END as fiscal_month,

  -- Add fiscal period name for clarity
  CONCAT('FY',
    CASE
      WHEN MONTH(transaction_date) >= 2
        THEN YEAR(transaction_date)
      ELSE YEAR(transaction_date) - 1
    END,
    '-Q',
    CASE
      WHEN MONTH(transaction_date) IN (2, 3, 4) THEN 1
      WHEN MONTH(transaction_date) IN (5, 6, 7) THEN 2
      WHEN MONTH(transaction_date) IN (8, 9, 10) THEN 3
      WHEN MONTH(transaction_date) IN (11, 12, 1) THEN 4
    END
  ) as fiscal_period_name

FROM sales_transactions;

-- Add helpful comment
COMMENT ON VIEW sales_by_fiscal_period IS
  'Sales transactions with fiscal calendar columns. Fiscal year starts in February. Q1=Feb-Apr, Q2=May-Jul, Q3=Aug-Oct, Q4=Nov-Jan.';
```

**Why This Works:**
- Encodes your specific fiscal calendar logic
- Provides clear column names (fiscal_quarter, fiscal_year)
- Includes all original columns (can still do auto-joins)
- Adds descriptive period name for readability

### 2.2 Add Metric View to Genie Space

**In Databricks UI:**
1. Go to your "Sales Analytics Demo" Genie space
2. Click **Settings** → **Data Sources**
3. Click **Add Data Source**
4. Select `sales_by_fiscal_period` view
5. Click **Save**

**Your Genie space now has:**
- Raw tables: sales_transactions, products, stores, customers
- Metric view: sales_by_fiscal_period

### 2.3 Test Fiscal Calendar Queries

#### Exercise 8: Q4 Revenue (Retry)

**Ask Genie:** "What was Q4 revenue in fiscal year 2024?"

**What Genie Does Now:**
```sql
SELECT SUM(revenue_usd) as q4_revenue
FROM sales_by_fiscal_period
WHERE fiscal_quarter = 4
  AND fiscal_year = 2024;
```

**Result:** ✅ Correct! Genie now understands your fiscal calendar.

#### Exercise 9: Fiscal Quarter Comparison

**Ask Genie:** "Compare revenue across fiscal quarters in FY2024"

**What Genie Does:**
```sql
SELECT
  fiscal_quarter,
  SUM(revenue_usd) as total_revenue
FROM sales_by_fiscal_period
WHERE fiscal_year = 2024
GROUP BY fiscal_quarter
ORDER BY fiscal_quarter;
```

**Result:** ✅ Perfect! Genie uses the fiscal_quarter column.

#### Exercise 10: Fiscal Quarter by Brand

**Ask Genie:** "Show me Q3 FY2024 revenue by brand"

**What Genie Does:**
```sql
-- Genie combines metric view + raw table!
SELECT
  p.brand,
  SUM(fp.revenue_usd) as q3_revenue
FROM sales_by_fiscal_period fp
JOIN products p ON fp.product_id = p.product_id
WHERE fp.fiscal_quarter = 3
  AND fp.fiscal_year = 2024
GROUP BY p.brand
ORDER BY q3_revenue DESC;
```

**Result:** ✅ Brilliant! Genie mixes metric view and raw table auto-join.

**Key Insight:** Genie intelligently chooses which data source to use based on the question.

### 2.4 Create Calculated Metrics View

Let's solve the "net revenue" problem from Part 1.

```sql
-- Create view with calculated business metrics
CREATE OR REPLACE VIEW sales_metrics AS
SELECT
  -- Original columns
  transaction_id,
  transaction_date,
  customer_id,
  product_id,
  store_id,

  -- Original metrics
  revenue_usd as gross_revenue,
  quantity,

  -- Simulated returns and discounts (in real scenario, join to returns table)
  revenue_usd * 0.05 as estimated_returns,
  revenue_usd * 0.10 as estimated_discounts,

  -- CALCULATED METRICS (business logic)
  revenue_usd * 0.85 as net_revenue,  -- After 5% returns, 10% discounts

  revenue_usd / NULLIF(quantity, 0) as revenue_per_unit,

  -- Profitability tier (business categorization)
  CASE
    WHEN revenue_usd >= 1000 THEN 'High Value'
    WHEN revenue_usd >= 100 THEN 'Medium Value'
    WHEN revenue_usd >= 10 THEN 'Low Value'
    ELSE 'Micro'
  END as transaction_tier,

  -- Performance indicator
  CASE
    WHEN revenue_usd >= 500 THEN 1
    ELSE 0
  END as is_high_performance

FROM sales_transactions;

COMMENT ON VIEW sales_metrics IS
  'Sales transactions with calculated business metrics including net revenue (gross minus 5% returns and 10% discounts), profitability tiers, and performance indicators.';
```

**Add to Genie space** (same process as before)

### 2.5 Test Calculated Metrics

#### Exercise 11: Net Revenue

**Ask Genie:** "What was net revenue last month?"

**What Genie Does:**
```sql
SELECT SUM(net_revenue) as total_net_revenue
FROM sales_metrics
WHERE transaction_date >= DATE_TRUNC('month', CURRENT_DATE - INTERVAL 1 MONTH)
  AND transaction_date < DATE_TRUNC('month', CURRENT_DATE);
```

**Result:** ✅ Correct! Genie uses the calculated net_revenue column.

#### Exercise 12: High-Value Transactions

**Ask Genie:** "Show me high-value transactions by brand last week"

**What Genie Does:**
```sql
SELECT
  p.brand,
  COUNT(*) as high_value_count,
  SUM(m.net_revenue) as total_net_revenue
FROM sales_metrics m
JOIN products p ON m.product_id = p.product_id
WHERE m.transaction_tier = 'High Value'
  AND m.transaction_date >= CURRENT_DATE - INTERVAL 7 DAYS
GROUP BY p.brand
ORDER BY total_net_revenue DESC;
```

**Result:** ✅ Perfect! Genie uses business categorization from metric view.

### 2.6 Create Rolling Metrics View

Let's add time-based calculations with specific business logic.

```sql
-- Create view with rolling window calculations
CREATE OR REPLACE VIEW sales_with_trends AS
SELECT
  transaction_id,
  transaction_date,
  product_id,
  store_id,
  revenue_usd,

  -- 7-day trailing average (per product)
  AVG(revenue_usd) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ) as revenue_7day_avg,

  -- 30-day trailing average (per product)
  AVG(revenue_usd) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
    ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
  ) as revenue_30day_avg,

  -- Month-over-month comparison
  LAG(revenue_usd, 30) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
  ) as revenue_30days_ago,

  -- Year-over-year comparison
  LAG(revenue_usd, 365) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
  ) as revenue_same_day_last_year,

  -- Cumulative revenue (per product, per year)
  SUM(revenue_usd) OVER (
    PARTITION BY product_id, YEAR(transaction_date)
    ORDER BY transaction_date
    ROWS UNBOUNDED PRECEDING
  ) as ytd_revenue

FROM sales_transactions;

COMMENT ON VIEW sales_with_trends IS
  'Sales transactions with rolling averages (7-day, 30-day), month-over-month and year-over-year comparisons, and year-to-date cumulative metrics.';
```

**Add to Genie space**

### 2.7 Test Trending Metrics

#### Exercise 13: Products with Growing Revenue

**Ask Genie:** "Which products have 30-day average revenue higher than 30 days ago?"

**What Genie Does:**
```sql
SELECT
  p.product_name,
  t.revenue_30day_avg as current_avg,
  t.revenue_30days_ago as prior_revenue
FROM sales_with_trends t
JOIN products p ON t.product_id = p.product_id
WHERE t.transaction_date = CURRENT_DATE - INTERVAL 1 DAY
  AND t.revenue_30day_avg > t.revenue_30days_ago
ORDER BY t.revenue_30day_avg DESC;
```

**Result:** ✅ Works! Genie uses the pre-calculated trend columns.

#### Exercise 14: Year-over-Year Growth

**Ask Genie:** "Show me products with positive year-over-year growth"

**What Genie Does:**
```sql
SELECT
  p.product_name,
  t.revenue_usd as current_revenue,
  t.revenue_same_day_last_year as prior_year_revenue,
  ((t.revenue_usd - t.revenue_same_day_last_year) / t.revenue_same_day_last_year * 100) as yoy_growth_pct
FROM sales_with_trends t
JOIN products p ON t.product_id = p.product_id
WHERE t.transaction_date = CURRENT_DATE - INTERVAL 1 DAY
  AND t.revenue_same_day_last_year IS NOT NULL
  AND t.revenue_usd > t.revenue_same_day_last_year
ORDER BY yoy_growth_pct DESC;
```

**Result:** ✅ Excellent! Genie calculates growth using the provided comparison columns.

### 2.8 Understanding Multi-Source Behavior

Let's observe how Genie chooses between raw tables and metric views.

#### Test Case 1: Simple Query (Uses Raw Table)

**Ask:** "What were total sales yesterday?"

**Genie uses:** `sales_transactions` (raw table)

**Why:** Simplest source that can answer the question

#### Test Case 2: Fiscal Query (Uses Metric View)

**Ask:** "What was Q2 revenue?"

**Genie uses:** `sales_by_fiscal_period` (metric view)

**Why:** Only source with fiscal_quarter column

#### Test Case 3: Calculated Metric (Uses Metric View)

**Ask:** "Show me net revenue by brand"

**Genie uses:** `sales_metrics` + `products` (metric view + raw table)

**Why:** Only sales_metrics has net_revenue column

#### Test Case 4: Trend Analysis (Uses Metric View)

**Ask:** "Which products have increasing 30-day averages?"

**Genie uses:** `sales_with_trends` (metric view)

**Why:** Only source with revenue_30day_avg

**Key Insight:** Genie picks the most appropriate source based on column availability!

### 2.9 Summary of Part 2

**What We Accomplished:**
- Created metric views for fiscal calendar, calculated metrics, and trends
- Integrated multiple data sources in one Genie space
- Observed Genie's intelligent source selection
- Enabled complex business questions through semantic layer

**Architecture Pattern:**
```
Genie Space
├─ Raw Tables (for auto-join)
│  ├─ sales_transactions
│  ├─ products
│  ├─ stores
│  └─ customers
│
└─ Metric Views (for business logic)
   ├─ sales_by_fiscal_period
   ├─ sales_metrics
   └─ sales_with_trends
```

**When Genie Uses What:**
- Raw tables: Standard aggregations, simple joins
- Metric views: Business calendars, calculated metrics, trends

---

## Part 3: Knowledge Store Configuration

### Learning Objectives
- Understand the Knowledge Store's role
- Add instructional examples
- Provide business context and definitions
- Improve Genie's domain understanding

### 3.1 What is the Knowledge Store?

The Knowledge Store is where you teach Genie about:
- Business terminology and definitions
- Common query patterns
- Metric interpretations
- Domain-specific context

**Think of it as:** Documentation that Genie actively uses to answer questions.

### 3.2 Add Business Definitions

**In Databricks UI:**
1. Go to your "Sales Analytics Demo" Genie space
2. Click **Knowledge Store** tab
3. Click **Add Instruction**

#### Example 1: Fiscal Calendar Definition

**Question:** What is the fiscal calendar?

**Answer:**
```
Our fiscal year starts in February and ends in January. The fiscal quarters are:
- Q1: February, March, April
- Q2: May, June, July
- Q3: August, September, October
- Q4: November, December, January

When users ask about "Q4" or "fourth quarter", they mean the fiscal quarter,
not the calendar quarter. Use the fiscal_quarter and fiscal_year columns from
the sales_by_fiscal_period view.

Example: Q4 FY2024 = November 2024, December 2024, January 2025
```

#### Example 2: Net Revenue Definition

**Question:** What is net revenue?

**Answer:**
```
Net revenue is gross revenue minus returns and discounts. We estimate returns
at 5% and discounts at 10% of gross revenue.

Formula: Net Revenue = Gross Revenue × 0.85

Use the net_revenue column from the sales_metrics view. Do not calculate it
from the raw sales_transactions table, as the calculation is already done
in the metric view.
```

#### Example 3: Transaction Tiers

**Question:** What are transaction tiers?

**Answer:**
```
We categorize transactions into four tiers based on revenue amount:
- High Value: $1,000 or more
- Medium Value: $100 to $999
- Low Value: $10 to $99
- Micro: Less than $10

Use the transaction_tier column from the sales_metrics view. When users ask
about "high-value transactions" or "top-tier sales", filter where
transaction_tier = 'High Value'.
```

### 3.3 Add Query Patterns

#### Example 4: Quarter Comparison

**Question:** How do I compare quarters?

**Answer:**
```
To compare fiscal quarters, use the sales_by_fiscal_period view.

Example for Q3 vs Q4 comparison:
SELECT
  fiscal_quarter,
  SUM(revenue_usd) as total_revenue
FROM sales_by_fiscal_period
WHERE fiscal_year = 2024
  AND fiscal_quarter IN (3, 4)
GROUP BY fiscal_quarter

Example for year-over-year quarterly comparison:
SELECT
  fiscal_year,
  fiscal_quarter,
  SUM(revenue_usd) as total_revenue
FROM sales_by_fiscal_period
WHERE fiscal_year IN (2023, 2024)
GROUP BY fiscal_year, fiscal_quarter
ORDER BY fiscal_year, fiscal_quarter
```

#### Example 5: Trending Analysis

**Question:** How do I analyze revenue trends?

**Answer:**
```
For trend analysis, use the sales_with_trends view which includes:
- revenue_7day_avg: 7-day trailing average
- revenue_30day_avg: 30-day trailing average
- revenue_30days_ago: Revenue 30 days prior
- revenue_same_day_last_year: Year-over-year comparison

Example for products with growing trends:
SELECT
  product_id,
  revenue_30day_avg,
  revenue_30days_ago
FROM sales_with_trends
WHERE revenue_30day_avg > revenue_30days_ago

Example for year-over-year growth:
SELECT
  product_id,
  revenue_usd as current_revenue,
  revenue_same_day_last_year,
  (revenue_usd - revenue_same_day_last_year) / revenue_same_day_last_year * 100 as yoy_growth_pct
FROM sales_with_trends
WHERE revenue_same_day_last_year IS NOT NULL
```

### 3.4 Add Domain Context

#### Example 6: Brand Information

**Question:** What brands do we carry?

**Answer:**
```
We carry three main brands:
- TechPro: Electronics and technology products
- HomeEssentials: Home goods and appliances
- FashionFirst: Clothing and accessories

Brand information is in the products table. When analyzing by brand, join
sales data to products on product_id.
```

#### Example 7: Regional Structure

**Question:** What regions do we operate in?

**Answer:**
```
We operate in four regions:
- North: Stores in northern states
- South: Stores in southern states
- East: Stores in eastern states
- West: Stores in western states

Regional information is in the stores table. When analyzing by region, join
sales data to stores on store_id.
```

### 3.5 Add Synonym Mappings

Help Genie understand different ways users might ask the same question.

#### Example 8: Revenue Synonyms

**Question:** Revenue synonyms

**Answer:**
```
When users ask about any of these terms, they mean revenue_usd:
- Sales
- Revenue
- Income
- Earnings
- Receipts
- Turnover

Always use the revenue_usd column from the appropriate table/view.
For gross revenue: use sales_transactions.revenue_usd
For net revenue: use sales_metrics.net_revenue
```

#### Example 9: Time Period Synonyms

**Question:** Time period synonyms

**Answer:**
```
Common time period phrases and their meanings:

"Last month" = Previous calendar month
"Last 30 days" = Rolling 30-day window from current date
"Previous quarter" = Previous fiscal quarter (use fiscal_quarter - 1)
"Last quarter" = Most recently completed fiscal quarter
"YTD" = Year-to-date for current fiscal year
"This year" = Current fiscal year

Always use fiscal periods (not calendar) unless specifically asked for calendar.
```

### 3.6 Test Knowledge Store Impact

#### Exercise 15: Using Business Definitions

**Ask Genie:** "Show me high-value transactions"

**Before Knowledge Store:** Might not understand "high-value"

**After Knowledge Store:** Genie knows to filter `transaction_tier = 'High Value'`

```sql
SELECT *
FROM sales_metrics
WHERE transaction_tier = 'High Value'
ORDER BY net_revenue DESC;
```

#### Exercise 16: Using Synonyms

**Ask Genie:** "What were earnings by brand last quarter?"

**Before Knowledge Store:** Might be confused by "earnings" and "last quarter"

**After Knowledge Store:** Genie translates:
- "earnings" → revenue_usd
- "last quarter" → previous fiscal_quarter

```sql
SELECT
  p.brand,
  SUM(fp.revenue_usd) as quarterly_earnings
FROM sales_by_fiscal_period fp
JOIN products p ON fp.product_id = p.product_id
WHERE fp.fiscal_quarter = (SELECT MAX(fiscal_quarter) - 1 FROM sales_by_fiscal_period WHERE fiscal_year = YEAR(CURRENT_DATE))
  AND fp.fiscal_year = YEAR(CURRENT_DATE)
GROUP BY p.brand;
```

### 3.7 Summary of Part 3

**Knowledge Store Purpose:**
- Provides business context AI can't infer
- Defines terminology and synonyms
- Shows query patterns and examples
- Improves Genie's domain understanding

**What to Add:**
✅ Business definitions (fiscal calendar, net revenue)
✅ Metric calculations and formulas
✅ Query patterns and examples
✅ Domain context (brands, regions)
✅ Synonym mappings
✅ Common use cases

**Impact:**
- More accurate query generation
- Better understanding of business terms
- Reduced ambiguity in questions
- Improved user experience

---

## Part 4: Advanced Patterns and Optimization

### Learning Objectives
- Optimize metric view performance
- Handle complex multi-source scenarios
- Implement best practices
- Troubleshoot common issues

### 4.1 Performance Optimization

#### Pattern 1: Pre-Aggregated Metric Views

When users frequently query aggregated data, pre-aggregate in metric views:

```sql
-- Instead of scanning millions of transactions every time
CREATE OR REPLACE VIEW daily_sales_summary AS
SELECT
  transaction_date,
  product_id,
  store_id,
  -- Pre-aggregated metrics
  SUM(revenue_usd) as daily_revenue,
  SUM(quantity) as daily_quantity,
  COUNT(*) as transaction_count,
  AVG(revenue_usd) as avg_transaction_value,
  MIN(revenue_usd) as min_transaction,
  MAX(revenue_usd) as max_transaction,
  STDDEV(revenue_usd) as revenue_stddev
FROM sales_transactions
GROUP BY transaction_date, product_id, store_id;

COMMENT ON VIEW daily_sales_summary IS
  'Pre-aggregated daily sales metrics by product and store. Use this for daily-level analysis instead of scanning individual transactions.';
```

**When to Use:**
- Users frequently ask for daily/weekly/monthly summaries
- Transaction table is very large
- Query performance is slow

**Add to Genie space** and add to Knowledge Store:

**Question:** When should I use daily summaries?

**Answer:**
```
For daily-level analysis, use the daily_sales_summary view instead of
sales_transactions. This view is pre-aggregated and much faster.

Use daily_sales_summary for:
- "Daily revenue by product"
- "Sales per day last month"
- "Average daily transactions"

Use sales_transactions for:
- Individual transaction details
- Specific transaction IDs
- Sub-daily analysis
```

#### Pattern 2: Filtered Subsets for Common Queries

Create focused views for frequently-used filters:

```sql
-- View for recent high-value sales (common analysis)
CREATE OR REPLACE VIEW recent_high_value_sales AS
SELECT
  t.*,
  p.brand,
  p.product_name,
  s.region,
  c.customer_name
FROM sales_transactions t
JOIN products p ON t.product_id = p.product_id
JOIN stores s ON t.store_id = s.store_id
JOIN customers c ON t.customer_id = c.customer_id
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL 90 DAYS
  AND t.revenue_usd >= 500;

COMMENT ON VIEW recent_high_value_sales IS
  'Recent high-value sales (last 90 days, revenue >= $500) with product, store, and customer details pre-joined. Use for executive dashboards and high-value customer analysis.';
```

**Benefit:** Pre-joins common dimensions, filters to relevant subset

#### Pattern 3: Materialized Views for Expensive Calculations

For very expensive queries, use materialized views:

```sql
-- This would be expensive to calculate on every query
CREATE MATERIALIZED VIEW customer_lifetime_metrics AS
SELECT
  c.customer_id,
  c.customer_name,
  c.email,
  COUNT(DISTINCT t.transaction_id) as lifetime_transactions,
  SUM(t.revenue_usd) as lifetime_revenue,
  AVG(t.revenue_usd) as avg_transaction_value,
  MIN(t.transaction_date) as first_purchase_date,
  MAX(t.transaction_date) as last_purchase_date,
  DATEDIFF(MAX(t.transaction_date), MIN(t.transaction_date)) as customer_lifetime_days,
  DATEDIFF(CURRENT_DATE, MAX(t.transaction_date)) as days_since_last_purchase,
  -- Complex calculation
  SUM(t.revenue_usd) / NULLIF(DATEDIFF(MAX(t.transaction_date), MIN(t.transaction_date)), 0) as revenue_per_day
FROM customers c
LEFT JOIN sales_transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.customer_name, c.email;

-- Refresh schedule (adjust based on needs)
ALTER MATERIALIZED VIEW customer_lifetime_metrics SET TBLPROPERTIES (
  'refresh' = 'true',
  'refresh.schedule' = 'CRON 0 2 * * * ?'  -- Refresh daily at 2 AM
);
```

**When to Use:**
- Calculations are very expensive
- Data doesn't need to be real-time
- Users frequently query the same metrics

### 4.2 Complex Multi-Source Scenarios

#### Scenario 1: Combining Multiple Metric Views

Create a unified metric view that combines fiscal calendar + calculated metrics:

```sql
CREATE OR REPLACE VIEW unified_sales_metrics AS
SELECT
  -- From fiscal period view
  fp.transaction_id,
  fp.transaction_date,
  fp.customer_id,
  fp.product_id,
  fp.store_id,
  fp.fiscal_quarter,
  fp.fiscal_year,
  fp.fiscal_month,
  fp.fiscal_period_name,

  -- From metrics view (calculated business metrics)
  m.gross_revenue,
  m.net_revenue,
  m.revenue_per_unit,
  m.transaction_tier,

  -- From trends view
  t.revenue_7day_avg,
  t.revenue_30day_avg,
  t.revenue_same_day_last_year

FROM sales_by_fiscal_period fp
JOIN sales_metrics m ON fp.transaction_id = m.transaction_id
JOIN sales_with_trends t ON fp.transaction_id = t.transaction_id;

COMMENT ON VIEW unified_sales_metrics IS
  'Unified view combining fiscal calendar, calculated business metrics, and trend analysis. Use this for comprehensive sales analysis that needs multiple metric types.';
```

**Benefit:** Single source for complex questions requiring multiple metric types

**Add to Knowledge Store:**

**Question:** What is the unified sales metrics view?

**Answer:**
```
The unified_sales_metrics view combines fiscal calendar, calculated metrics,
and trend analysis in one place. Use this view when your analysis needs:

- Fiscal periods AND calculated metrics
- Net revenue AND trends
- Business tiers AND comparisons

This is more efficient than joining multiple metric views yourself.
```

#### Scenario 2: Hierarchical Product Analysis

Create a view that flattens product hierarchy:

```sql
-- Assuming you have product hierarchy tables
CREATE OR REPLACE VIEW sales_with_product_hierarchy AS
SELECT
  t.transaction_id,
  t.transaction_date,
  t.revenue_usd,
  p.product_id,
  p.product_name,
  p.brand,
  p.category,
  p.subcategory,
  p.price_tier,
  -- Hierarchy levels for easy grouping
  CONCAT(p.brand, ' - ', p.category) as brand_category,
  CONCAT(p.category, ' - ', p.subcategory) as category_subcategory
FROM sales_transactions t
JOIN products p ON t.product_id = p.product_id;
```

**Benefit:** Enables flexible grouping at any hierarchy level

### 4.3 Best Practices Checklist

#### For Metric Views

✅ **Naming Convention**
```sql
-- Good names are descriptive
sales_by_fiscal_period       -- Clear purpose
customer_lifetime_metrics    -- Clear content
sales_with_trends            -- Indicates augmentation

-- Bad names are cryptic
sales_mv                     -- What does it contain?
metrics_1                    -- Meaningless
vw_sales                     -- Doesn't indicate purpose
```

✅ **Always Include Comments**
```sql
COMMENT ON VIEW my_metric_view IS
  'Clear description of what this view contains, when to use it, and any important business logic it implements.';
```

✅ **Include All Necessary Columns**
```sql
-- Include join keys so Genie can still auto-join
CREATE VIEW my_metric_view AS
SELECT
  transaction_id,      -- Primary key
  customer_id,         -- Join key
  product_id,          -- Join key
  store_id,            -- Join key
  -- ... other columns
```

✅ **Document Calculated Fields**
```sql
SELECT
  -- Clear naming and calculation
  gross_revenue - returns - discounts as net_revenue,  -- Documented in comment

  -- Add column comment
  revenue_usd * 0.15 as estimated_tax  -- 15% tax rate per finance policy
```

✅ **Consider Performance**
```sql
-- For large tables, filter early
CREATE VIEW recent_sales_metrics AS
SELECT
  *,
  -- calculations
FROM sales_transactions
WHERE transaction_date >= CURRENT_DATE - INTERVAL 365 DAYS;  -- Filter first
```

#### For Genie Spaces

✅ **Organize Data Sources Logically**
- Group raw tables together
- Group metric views together
- Use clear naming that indicates purpose

✅ **Don't Overload with Too Many Sources**
- Start with 5-10 tables/views
- Add more only as needed
- Remove unused sources

✅ **Use Knowledge Store Effectively**
- Add definitions for business terms
- Provide query examples
- Document relationships between sources

### 4.4 Troubleshooting Common Issues

#### Issue 1: Genie Generates Wrong SQL

**Symptom:** Genie creates syntactically correct but logically wrong queries

**Solutions:**
1. Add more detailed column comments
2. Add example to Knowledge Store
3. Rename columns to be more descriptive
4. Create a metric view with clearer structure

**Example:**
```sql
-- Bad: Ambiguous column name
CREATE TABLE sales (amt DECIMAL);

-- Good: Clear column name
CREATE TABLE sales (revenue_usd DECIMAL);

-- Better: Clear name + comment
CREATE TABLE sales (
  revenue_usd DECIMAL COMMENT 'Gross revenue in USD before returns and discounts'
);
```

#### Issue 2: Genie Uses Wrong Data Source

**Symptom:** Genie uses raw table when metric view is more appropriate

**Solutions:**
1. Add Knowledge Store instruction about when to use each source
2. Rename metric view to be more obviously relevant
3. Add table comment explaining use cases

**Example Knowledge Store Entry:**
```
Question: When should I use sales_by_fiscal_period vs sales_transactions?

Answer: Use sales_by_fiscal_period when the query mentions:
- Fiscal quarters or fiscal years
- "Q1", "Q2", "Q3", "Q4" (these are fiscal, not calendar)
- Fiscal periods

Use sales_transactions for:
- Calendar-based queries
- Individual transaction details
```

#### Issue 3: Slow Query Performance

**Symptom:** Genie queries take too long to execute

**Solutions:**
1. Create pre-aggregated metric views
2. Use materialized views for expensive calculations
3. Add indexes on frequently-joined columns
4. Filter data in metric views (e.g., last 2 years only)

#### Issue 4: Genie Can't Answer Question

**Symptom:** Genie says it can't find the necessary data

**Solutions:**
1. Check if required columns exist
2. Add metric view with needed calculations
3. Add Knowledge Store entry explaining how to answer
4. Verify table is added to Genie space

### 4.5 Advanced Exercise: Build Complete Analytics Stack

**Goal:** Create a comprehensive Genie space for executive analytics

**Requirements:**
1. Answer questions about fiscal performance
2. Provide customer segmentation insights
3. Show trending and growth metrics
4. Enable regional and product analysis

**Implementation:**

```sql
-- Step 1: Create executive KPI view
CREATE OR REPLACE VIEW executive_kpi_dashboard AS
SELECT
  fp.fiscal_year,
  fp.fiscal_quarter,
  fp.transaction_date,

  -- Revenue metrics
  SUM(m.gross_revenue) as gross_revenue,
  SUM(m.net_revenue) as net_revenue,
  SUM(m.net_revenue) / SUM(m.gross_revenue) as net_revenue_margin,

  -- Volume metrics
  COUNT(DISTINCT fp.transaction_id) as transaction_count,
  COUNT(DISTINCT fp.customer_id) as unique_customers,

  -- Performance metrics
  AVG(m.revenue_per_unit) as avg_revenue_per_unit,
  SUM(CASE WHEN m.transaction_tier = 'High Value' THEN 1 ELSE 0 END) as high_value_count,

  -- Regional breakdown
  s.region,

  -- Product breakdown
  p.brand,
  p.category

FROM sales_by_fiscal_period fp
JOIN sales_metrics m ON fp.transaction_id = m.transaction_id
JOIN products p ON fp.product_id = p.product_id
JOIN stores s ON fp.store_id = s.store_id

GROUP BY
  fp.fiscal_year,
  fp.fiscal_quarter,
  fp.transaction_date,
  s.region,
  p.brand,
  p.category;

-- Step 2: Add to Genie space

-- Step 3: Add Knowledge Store entries

-- Step 4: Test with executive questions
```

**Test Questions:**
1. "What was net revenue margin last quarter?"
2. "Which regions had the most high-value transactions?"
3. "Show me Q4 performance by brand"
4. "What's our unique customer count trend?"

### 4.6 Summary of Part 4

**Key Optimization Techniques:**
- Pre-aggregated views for performance
- Filtered subsets for common queries
- Materialized views for expensive calculations
- Unified metric views combining multiple sources

**Best Practices:**
- Clear naming conventions
- Comprehensive comments
- Include join keys in metric views
- Organize Genie space logically
- Use Knowledge Store effectively

**Troubleshooting:**
- Add clearer metadata for wrong SQL
- Use Knowledge Store to guide source selection
- Optimize for performance with pre-aggregation
- Ensure required columns exist

---

## Course Conclusion

### What You've Learned

**Part 1: Auto-Join Capabilities**
- Genie can automatically join tables based on Unity Catalog metadata
- Works excellently for straightforward analytical queries
- Has limitations with business-specific logic

**Part 2: Metric Views as Semantic Layer**
- Encode business calendars (fiscal periods)
- Define calculated metrics (net revenue)
- Implement complex calculations (rolling averages)
- Provide categorizations (transaction tiers)

**Part 3: Knowledge Store**
- Add business definitions and context
- Provide query patterns and examples
- Define synonyms and terminology
- Improve Genie's domain understanding

**Part 4: Advanced Patterns**
- Optimize performance with pre-aggregation
- Combine multiple metric views
- Implement best practices
- Troubleshoot common issues

### The Multi-Layer Architecture

```
User Questions (Natural Language)
          ↓
    Genie AI Layer
          ↓
  Knowledge Store (Context & Guidance)
          ↓
   ┌──────┴──────┐
   ↓             ↓
Raw Tables    Metric Views
(Auto-Join)   (Business Logic)
   ↓             ↓
   └──────┬──────┘
          ↓
   Unity Catalog
(Metadata & Security)
```

### Key Principles

1. **Genie is the Star** - Start with natural language questions
2. **Auto-Join First** - Let Genie handle what it can
3. **Metric Views for Context** - Add business logic only where needed
4. **Knowledge Store for Guidance** - Provide domain-specific context
5. **Optimize Iteratively** - Improve based on usage patterns

### Next Steps

**For Further Learning:**
- Explore GENIE_ARCHITECTURE_GUIDE.md for deeper architectural concepts
- Review GENIE_LESSON_PLAN.md for structured exercises
- Check existing SQL notebooks for more examples
- Reference original metric views course (START_HERE.md) for technical details

**For Your Own Implementation:**
1. Start with your raw tables and Unity Catalog metadata
2. Create a Genie space and test auto-join capabilities
3. Identify where business logic is needed
4. Create focused metric views for specific use cases
5. Build up Knowledge Store over time
6. Iterate based on user feedback

**For Teaching Others:**
- Use GENIE_LESSON_PLAN.md as your curriculum
- Follow the discovery-based approach
- Show the "aha moments" where metric views become necessary
- Emphasize the multi-layer architecture

### Resources

**Course Files:**
- GENIE_COURSE_START_HERE.md - Entry point and navigation
- GENIE_ARCHITECTURE_GUIDE.md - Deep architectural concepts
- GENIE_COURSE_README.md - This tutorial
- GENIE_LESSON_PLAN.md - Structured curriculum

**SQL Notebooks:**
- 01_create_demo_data.ipynb - Demo data setup
- 02_create_metric_view.ipynb - Metric view creation
- example_queries_with_joins.sql - Join examples

**Original Metric Views Course:**
- START_HERE.md - Metric views deep dive
- METRIC_VIEWS_EXPLAINED.md - Technical details
- JOINS_EXPLAINED.md - Join patterns

### Final Thoughts

You've completed a journey from basic auto-join to sophisticated multi-layer analytics. The power of Genie comes from combining AI's ability to generate SQL with your domain expertise encoded in metric views and the Knowledge Store.

**Remember:** The goal isn't to create the perfect data model upfront. Start simple, let users ask questions, and add semantic support where Genie needs help.

Now go build amazing conversational analytics experiences!

---

*This tutorial was created based on real discoveries exploring Databricks Genie's capabilities. Every example reflects actual learnings from hands-on experimentation.*
