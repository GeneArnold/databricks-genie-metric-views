# 📚 Databricks Metric Views Tutorial - Start Here

Welcome! This directory contains everything you need to learn about Databricks Metric Views.

> **🆕 NEW! Genie-Focused Course Available!**
> We've created a second course that approaches this from a different angle - focusing on **Databricks Genie** with metric views as supporting actors. If you want to learn about natural language analytics with Genie's auto-join capabilities, check out **[GENIE_COURSE_START_HERE.md](./GENIE_COURSE_START_HERE.md)**.
> Both courses use the same demo data but teach different perspectives!

## 🚀 Quick Start

### Part 1: Basics (You've completed this!)
1. ✅ `01_create_demo_data` - Sales transactions
2. ✅ `02_create_metric_view` - Basic metric view
3. ✅ `00_quick_test` - Validation
4. ⬅️ `03_example_queries` - Query examples **← Try this next!**

### Part 2: Advanced with Joins (New!)
5. 🆕 `04_create_dimension_tables` - Product, customer, region tables
6. 🆕 `05_create_metric_view_with_joins` - Enriched metric view
7. 🆕 `06_example_queries_with_joins` - Cross-table analysis

## 📖 Learning Documents (Read These!)

### 1. **LESSON_PLAN.md** - Complete Learning Path 🆕
**Best overview** with structured lesson plan:
- Part 1: Basics (30-45 min)
- Part 2: Joins (30-45 min)
- Part 3: Genie (15-30 min)
- Timeline and learning paths

### 2. **METRIC_VIEWS_EXPLAINED.md** - Basics Deep Dive
**Read this for Part 1** to understand:
- Metric views vs regular views
- Dimensions vs measures
- YAML syntax breakdown
- Real-world examples

### 3. **JOINS_EXPLAINED.md** - Joins Deep Dive 🆕
**Read this for Part 2** to understand:
- Star schema design
- Joining dimension tables
- Cross-table analysis
- Benefits for Genie

### 4. **README.md** - Complete Tutorial Guide
**Comprehensive reference** for step-by-step instructions

### 5. **QUICK_REFERENCE.md** - Syntax Cheat Sheet
**Bookmark this** for quick lookups

### 6. **TROUBLESHOOTING.md** - Error Solutions
**Check this** if you encounter issues

## 📓 Databricks Notebooks (In Your Workspace)

### Part 1: Basics ✅
1. **01_create_demo_data** - Creates sample sales data ✅
2. **02_create_metric_view** - YAML-based metric view ✅
3. **00_quick_test** - Validates everything works ✅
4. **03_example_queries** - 10+ example queries 👈 **Do this!**

### Part 2: Joins 🆕
5. **04_create_dimension_tables** - Product, customer, region dims
6. **05_create_metric_view_with_joins** - Star schema metric view
7. **06_example_queries_with_joins** - Cross-table analysis

## 🎯 What You've Learned So Far

✅ Created demo sales data (21 transactions, 3 months)
✅ Built a metric view using YAML syntax
✅ Understand column names use exact YAML names with backticks
✅ Verified your metric view works

## 🎓 Next Steps

### 1. Complete Part 1 (Basics)
Open `03_example_queries` and run through the examples:
- Revenue by category
- Monthly trends
- Regional analysis
- Customer segments

### 2. Learn About Joins 🆕
**Read:** `JOINS_EXPLAINED.md` (20 min)
**Then run:**
- `04_create_dimension_tables` - Add dimension tables
- `05_create_metric_view_with_joins` - Create enriched metric view
- `06_example_queries_with_joins` - Try cross-table queries

### 3. Create Your Genie Space
1. Click "Genie" in Databricks sidebar
2. Create space: "Sales Metrics Analysis"
3. Select: `metric_view_demo.sales_metrics_enriched` (the joined version!)
4. Ask natural language questions!

**Basic Questions (Part 1):**
- "What is total revenue by product category?"
- "Show me monthly revenue trends"
- "Compare Enterprise vs SMB performance"

**Advanced Questions (with Joins - Part 2):** 🆕
- "What is revenue by brand?"
- "Show me performance by account manager"
- "Which industry generates the most revenue?"
- "Compare brand performance across industries"

### 4. Experiment!
- Try your own queries
- Combine dimensions from different tables
- Build dashboards in Genie

## 🔑 Key Concepts to Remember

### Syntax
```sql
CREATE OR REPLACE VIEW view_name
WITH METRICS
LANGUAGE YAML
AS $$
  [YAML specification]
$$;
```

### Column Names
Use backticks for names with spaces:
```sql
SELECT `Product Category`, SUM(`Total Revenue`)
FROM sales_metrics
GROUP BY `Product Category`;
```

### Your Metric View Has

**Dimensions:** (What to group by)
- `Transaction Date`, `Month`
- `Product Category`, `Product Name`
- `Region`, `Customer Segment`

**Measures:** (What to calculate)
- `Total Revenue`, `Total Profit`
- `Total Quantity`, `Transaction Count`
- `Average Transaction Value`, `Profit Margin`

## 📚 Documentation Structure

```
databricks_metric_view/
├── START_HERE.md                      ⬅️ You are here!
├── README.md                          📖 Main tutorial
├── METRIC_VIEWS_EXPLAINED.md          🎓 Deep dive explanation
├── QUICK_REFERENCE.md                 📋 Syntax cheat sheet
├── TROUBLESHOOTING.md                 🔧 Error solutions
├── create_demo_data.sql               💾 Demo data script
├── create_metric_view.sql             ⭐ YAML metric view
├── create_metric_view_with_joins.sql  🆕 Metric view with joins
├── create_dimension_tables.sql        🆕 Dimension tables
├── example_queries.sql                📊 Basic query examples
├── example_queries_with_joins.sql     📊 Cross-table queries
└── quick_test.sql                     ✅ Validation queries
```

## 💡 Tips

1. **Column names are case-sensitive** and must match YAML exactly
2. **Always use backticks** for names with spaces
3. **Measures usually need aggregation** in queries (SUM, AVG, etc.)
4. **Dimensions are flexible** - group by any combination
5. **Genie works great** with descriptive column names

## ❓ Need Help?

- Check `TROUBLESHOOTING.md` for common issues
- Review `METRIC_VIEWS_EXPLAINED.md` for concepts
- Look at `03_example_queries` for syntax examples
- Use `QUICK_REFERENCE.md` for quick lookups

## 🎉 You're Ready!

You've successfully:
- ✅ Set up demo data
- ✅ Created a metric view
- ✅ Validated it works
- 📚 Have all the learning resources

**Now:** Run through `03_example_queries` and then create your Genie space!

Happy analyzing! 🚀
