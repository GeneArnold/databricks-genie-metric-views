# Databricks Metric Views - Complete Lesson Plan

## Overview

This tutorial teaches you Databricks Metric Views through hands-on examples, progressing from basics to advanced joins.

## Part 1: Metric Views Basics (30-45 minutes)

### Concepts to Learn:
- What metric views are and why they're useful
- YAML syntax (not SQL!)
- Dimensions vs Measures
- Column naming with backticks
- Querying metric views

### Notebooks to Run:
1. **01_create_demo_data** - Create sample sales transactions (5 min)
2. **02_create_metric_view** - Build your first metric view (10 min)
3. **00_quick_test** - Verify it works (5 min)
4. **03_example_queries** - Explore query patterns (15-20 min)

### Documents to Read:
- **START_HERE.md** - Quick orientation (5 min)
- **METRIC_VIEWS_EXPLAINED.md** - Core concepts (15 min)
- **README.md** - Complete tutorial (skim/reference)

### Key Takeaways:
✅ Metric views use YAML, not SQL SELECT
✅ Column names match YAML exactly (use backticks)
✅ Define metrics once, query many ways
✅ Dimensions = what to group by, Measures = what to calculate

---

## Part 2: Metric Views with Joins (30-45 minutes)

### Concepts to Learn:
- Star schema design
- Joining dimension tables to fact tables
- Cross-table dimensional analysis
- Enriching data with joins
- Benefits for Genie

### Notebooks to Run:
4. **04_create_dimension_tables** - Create dimension tables (5 min)
5. **05_create_metric_view_with_joins** - Build enriched metric view (10 min)
6. **06_example_queries_with_joins** - Complex cross-table queries (20-25 min)

### Documents to Read:
- **JOINS_EXPLAINED.md** - Complete joins guide (20 min)

### Key Takeaways:
✅ Joins defined once in YAML, available in all queries
✅ Star schema: fact table + dimension tables
✅ Can group/filter by ANY dimension from ANY joined table
✅ Enables rich natural language questions in Genie

---

## Part 3: Genie Integration (15-30 minutes)

### What You'll Do:
1. Create a Genie space
2. Connect it to your metric view
3. Ask natural language questions
4. Build visualizations

### Steps:
1. In Databricks workspace, click "Genie"
2. Create space: "Sales Metrics Analysis"
3. Select data source: `metric_view_demo.sales_metrics_enriched` (the joined version!)
4. Start asking questions

### Questions to Try:

**Basic (from Part 1):**
- "What is total revenue by product category?"
- "Show me monthly revenue trends"
- "Compare Enterprise vs SMB customer segments"

**Advanced (with Joins - Part 2):**
- "What is revenue by brand?"
- "Show me performance by account manager"
- "Which industry generates the most revenue?"
- "Compare brand performance across industries"
- "What's the revenue by supplier and customer segment?"

### Key Takeaways:
✅ Genie understands all dimensions (even from joined tables)
✅ Natural language works across the entire data model
✅ No need to know SQL or table structure
✅ Visualizations are automatic

---

## Complete Lesson Timeline

### Session 1: Basics (1-1.5 hours)
- 0:00-0:15: Read START_HERE.md and METRIC_VIEWS_EXPLAINED.md
- 0:15-0:30: Run notebooks 01, 02, 00
- 0:30-1:00: Work through 03_example_queries
- 1:00-1:15: Review README.md for deeper understanding

### Session 2: Joins (1-1.5 hours)
- 0:00-0:20: Read JOINS_EXPLAINED.md
- 0:20-0:35: Run notebooks 04, 05
- 0:35-1:15: Work through 06_example_queries_with_joins
- 1:15-1:30: Understand star schema pattern

### Session 3: Genie (0.5-1 hour)
- 0:00-0:10: Create Genie space
- 0:10-0:40: Try various natural language questions
- 0:40-1:00: Build a dashboard with visualizations

**Total Time:** 2.5 - 4 hours (depending on depth)

---

## Learning Path Options

### Quick Path (1.5 hours)
- Skim METRIC_VIEWS_EXPLAINED.md (10 min)
- Run notebooks 01, 02, 00, 04, 05 (25 min)
- Try a few queries from 03 and 06 (30 min)
- Create Genie space and ask questions (25 min)

### Standard Path (3 hours)
- Read METRIC_VIEWS_EXPLAINED.md thoroughly (20 min)
- Complete Part 1 notebooks and queries (1 hour)
- Read JOINS_EXPLAINED.md (20 min)
- Complete Part 2 notebooks and queries (1 hour)
- Genie integration (40 min)

### Deep Path (4+ hours)
- Read all documentation thoroughly
- Run ALL queries in ALL notebooks
- Experiment with your own queries
- Try modifying the metric view definitions
- Build comprehensive Genie dashboards
- Create your own dimension tables

---

## Key Files Reference

### Documentation (Read These)
| File | Purpose | Time | When to Read |
|------|---------|------|--------------|
| START_HERE.md | Navigation guide | 5 min | First |
| METRIC_VIEWS_EXPLAINED.md | Core concepts | 15 min | Before Part 1 |
| JOINS_EXPLAINED.md | Joins deep dive | 20 min | Before Part 2 |
| README.md | Complete tutorial | 30 min | Reference |
| QUICK_REFERENCE.md | Syntax cheat sheet | 5 min | As needed |
| TROUBLESHOOTING.md | Error solutions | 5 min | When stuck |

### Notebooks (Run These in Order)

**Part 1: Basics**
1. `01_create_demo_data` - Sales transactions fact table
2. `02_create_metric_view_CORRECT` - First metric view
3. `00_quick_test` - Validation
4. `03_example_queries_FIXED` - Query examples

**Part 2: Joins**
5. `04_create_dimension_tables` - Product, customer, region dimensions
6. `05_create_metric_view_with_joins` - Enriched metric view
7. `06_example_queries_with_joins` - Cross-table analysis

---

## What You'll Build

### After Part 1:
A metric view with:
- 6 dimensions (date, month, category, region, segment, product)
- 9 measures (revenue, profit, quantity, counts, averages)
- Single table queries

### After Part 2:
An enriched metric view with:
- 16+ dimensions across 4 tables
- 12+ measures including calculated metrics
- Cross-table dimensional analysis
- Star schema design

### After Part 3:
A Genie space that can answer:
- Revenue questions across any dimension
- Customer intelligence queries
- Product performance analysis
- Regional management dashboards
- Complex cross-dimensional analysis

All in **natural language**!

---

## Success Criteria

You'll know you've mastered metric views when you can:
- ✅ Explain the difference between metric views and regular views
- ✅ Write YAML metric view definitions
- ✅ Add joins to connect dimension tables
- ✅ Query metric views with proper column naming
- ✅ Understand dimensions vs measures
- ✅ Use Genie to analyze data in natural language
- ✅ Create your own metric views on different data

---

## Next Steps After the Tutorial

1. **Apply to Real Data**
   - Identify fact tables in your workspace
   - Map dimension tables
   - Create production metric views

2. **Advanced Patterns**
   - Snowflake schemas (dimension to dimension joins)
   - Calculated measures (ratios, percentiles)
   - Time intelligence (YoY, MoM comparisons)
   - Conditional aggregations (FILTER clauses)

3. **Share and Govern**
   - Share Genie spaces with teams
   - Document metric definitions
   - Version control your YAML definitions
   - Create metric catalogs

4. **Integrate with BI Tools**
   - Use metric views in Lakeview dashboards
   - Connect to Tableau/Power BI
   - Build automated reports
   - Set up alerts on metrics

---

## Additional Resources

- [Databricks Metric Views Documentation](https://docs.databricks.com/en/metric-views/)
- [Genie Documentation](https://docs.databricks.com/en/genie/)
- [Unity Catalog Documentation](https://docs.databricks.com/en/data-governance/unity-catalog/)
- [SQL Analytics Best Practices](https://docs.databricks.com/en/sql/)

Happy learning! 🚀
