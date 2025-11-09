# Databricks Genie & Metric Views: Complete Learning Paths

Learn conversational analytics with Databricks Genie through two complementary approaches.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## 🎯 Choose Your Learning Path

### 🚀 Path 1: Genie-First (Top-Down) - **RECOMMENDED**
**Best for:** Analysts, AI-first learners, understanding when semantic layers matter

Discover what Genie can do automatically, then add business logic where needed.

**➡️ [Start with Genie Course](./genie-course/GENIE_COURSE_START_HERE.md)**

**You'll learn:**
- How Genie auto-joins tables using Unity Catalog metadata
- When auto-join works vs. when you need metric views
- Multi-source architecture (raw tables + metric views + Knowledge Store)
- The "Q4 revenue" problem that shows why semantic layers exist

**Time:** 3-4 hours hands-on | **Level:** Beginner to Advanced

---

### 🔧 Path 2: Metric Views (Bottom-Up)
**Best for:** Data engineers, foundation-first learners, deep YAML mastery

Build semantic layers from the ground up and understand the technology in depth.

**➡️ [Start with Metric Views Course](./metric-views-course/START_HERE.md)**

**You'll learn:**
- YAML syntax for metric views
- Dimensions vs measures
- Star schema joins in metric views
- Query patterns with MEASURE() function
- Troubleshooting and best practices

**Time:** 2-3 hours hands-on | **Level:** Beginner to Intermediate

---

## 📚 What's Inside

Both courses use the same hands-on sales analytics demo:

### Demo Data
- **Fact table:** `sales_transactions` (21 transactions over 3 months)
- **Dimensions:** products, customers, regions
- **Metric views:** Basic and enriched (with star schema joins)
- **Genie space:** Natural language analytics interface

### Shared Resources
- **7 SQL notebooks** for Databricks workspace
- Demo data creation scripts
- Example queries demonstrating patterns
- All in the [`notebooks/`](./notebooks/) directory

---

## 🚦 Quick Start

1. **Set up**: Databricks workspace with Unity Catalog enabled
2. **Choose your path**: Genie-first (top-down) or Metric Views (bottom-up)
3. **Follow the course**: Step-by-step with hands-on exercises
4. **Build your Genie space**: Enable conversational analytics

**Prerequisites:**
- Databricks workspace access
- Unity Catalog enabled
- Basic SQL knowledge
- SQL warehouse (for running notebooks)

---

## 💡 Key Discoveries

This course emerged from real hands-on exploration. Here's what we learned:

### Genie Can Auto-Join Tables!
You don't need to pre-define every relationship. Genie infers joins from:
- Unity Catalog metadata (PK/FK relationships)
- Column name matching (e.g., `product_id` in both tables)
- Context from natural language questions

**This works great for straightforward queries** like "Show revenue by brand and region"

### But Genie Needs Help with Business Logic
AI can't infer organizational knowledge like:
- **Fiscal calendars:** "What is Q4?" (Oct-Dec vs fiscal quarters)
- **Calculated metrics:** Standard profit margin formulas
- **Business rules:** How you define "active customers"

**This is where metric views become essential**

### The Solution: Multi-Layer Architecture
```
Layer 1: Raw Tables (for flexibility & auto-join)
Layer 2: Metric Views (for business logic & governance)
Layer 3: Knowledge Store (for terminology & synonyms)
```

Genie orchestrates across all three layers, picking the right source for each question.

---

## 📖 Course Structure

### Genie-First Course (4 parts)
1. **Genie Basics with Auto-Join** (45 min)
   - Set up Genie space with raw tables
   - Ask natural language questions
   - Discover auto-join capabilities and limitations

2. **Adding Business Logic** (90 min)
   - Create fiscal calendar metric view
   - Add calculated metrics
   - Multi-source Genie behavior

3. **Knowledge Store Configuration** (45 min)
   - Add synonyms and business terms
   - SQL expression shortcuts
   - Domain context instructions

4. **Advanced Patterns** (60 min)
   - Performance optimization
   - Complex multi-source scenarios
   - Best practices

### Metric Views Course (3 parts)
1. **Metric Views Basics** (30-45 min)
   - YAML syntax fundamentals
   - Dimensions vs measures
   - Basic query patterns

2. **Metric Views with Joins** (30-45 min)
   - Star schema design
   - Joining dimension tables
   - Cross-table analysis

3. **Genie Integration** (15-30 min)
   - Create Genie space
   - Natural language queries
   - Testing patterns

---

## 🎓 Course Materials

### Genie-First Course Files
```
genie-course/
├── GENIE_COURSE_START_HERE.md - Entry point
├── GENIE_COURSE_README.md - Complete tutorial (4 parts)
├── GENIE_ARCHITECTURE_GUIDE.md - Architecture deep dive
└── GENIE_LESSON_PLAN.md - Instructor guide
```

### Metric Views Course Files
```
metric-views-course/
├── START_HERE.md - Entry point
├── README.md - Complete tutorial
├── METRIC_VIEWS_EXPLAINED.md - Concepts deep dive
├── JOINS_EXPLAINED.md - Star schema patterns
├── QUICK_REFERENCE.md - Syntax cheat sheet
├── LESSON_PLAN.md - Structured curriculum
└── TROUBLESHOOTING.md - Common issues & solutions
```

### Shared Notebooks
```
notebooks/
├── 01_create_demo_data.sql
├── 02_create_metric_view.sql
├── 03_example_queries.sql
├── 04_create_dimension_tables.sql
├── 05_create_metric_view_with_joins.sql
├── 06_example_queries_with_joins.sql
└── 00_quick_test.sql
```

Upload these to your Databricks workspace to follow along with the courses.

---

## 🤝 Contributing

Found an issue? Have a suggestion? Contributions welcome!

- **Issues:** Report bugs or suggest improvements
- **Pull Requests:** Fixes and enhancements appreciated
- **Discussions:** Share your experiences and learnings

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

This course was developed through hands-on exploration of Databricks Genie and collaborative learning with AI assistance. The discoveries about auto-join capabilities and multi-source architecture emerged from real experimentation and iterative learning.

Special thanks to the Databricks community for excellent documentation and the emerging best practices around Genie and Unity Catalog.

---

## 🔗 Related Resources

- [Databricks Documentation - Unity Catalog](https://docs.databricks.com/en/data-governance/unity-catalog/index.html)
- [Databricks Documentation - Metric Views](https://docs.databricks.com/en/metric-views/index.html)
- [Databricks AI/BI - Genie](https://docs.databricks.com/en/genie/index.html)

---

**Ready to start?** Pick your learning path above and dive in! 🚀

Both paths lead to the same destination: **building powerful conversational analytics with Databricks Genie.** Choose the approach that matches your learning style.
