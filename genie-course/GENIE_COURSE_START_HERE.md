# Databricks Genie Course: AI-Powered Analytics with Semantic Support

## Welcome to the Genie-First Approach

This course teaches you how to build **conversational analytics** using Databricks Genie, where metric views serve as intelligent guardrails that encode business logic AI cannot infer.

### What You'll Learn

- **Genie's Auto-Join Capabilities**: How Genie automatically connects tables using Unity Catalog metadata
- **When Auto-Join Works**: Understanding what Genie can figure out on its own
- **When You Need Metric Views**: Identifying scenarios requiring business context
- **Multi-Layer Architecture**: Combining raw tables, metric views, and Knowledge Store
- **Real-World Patterns**: Practical examples from revenue analysis to fiscal calendars

### Course Philosophy

**Genie is the star. Metric views are the supporting cast.**

Traditional approaches start with data modeling and build up to analytics. This course flips that script:

1. Start with natural language questions
2. Let Genie auto-join what it can
3. Discover limitations through real examples
4. Add metric views only where business logic is needed
5. Optimize for both user experience and performance

### Key Discovery

During our exploration, we found that Genie can handle queries like:
- "Show me revenue by brand and region" (auto-joins sales and products)
- "Which products had the highest sales last month?" (understands temporal filters)
- "Compare sales across regions" (handles grouping and aggregation)

But struggles with:
- "What was Q4 revenue?" (fiscal vs calendar quarters)
- "Show me 30-day average revenue" (specific business calculations)
- "Net revenue after returns" (business rules and calculated metrics)

This is where metric views become essential.

## Course Structure

This course consists of four interconnected guides:

### 1. GENIE_COURSE_README.md - Your Hands-On Tutorial
The main learning path with step-by-step instructions:
- Part 1: Genie basics with auto-join
- Part 2: Adding business logic via metric views
- Part 3: Knowledge Store configuration
- Part 4: Advanced patterns

**Start here for hands-on learning**

### 2. GENIE_ARCHITECTURE_GUIDE.md - Understanding the Design
Deep dive into the multi-layer architecture:
- How Genie infers relationships
- Raw tables vs metric views vs Knowledge Store
- Performance optimization strategies
- Unity Catalog metadata best practices

**Reference this when you need architectural understanding**

### 3. GENIE_LESSON_PLAN.md - Structured Learning Path
Organized curriculum with timelines and exercises:
- 4-hour workshop format
- Progressive complexity
- Hands-on exercises with solutions
- Assessment checkpoints

**Use this if you're teaching or need structured pacing**

### 4. Existing SQL Notebooks (Reused in New Context)
The course leverages existing notebooks but explains them from a Genie perspective:
- `01_create_demo_data.ipynb` - Creating tables Genie will query
- `02_create_metric_view.ipynb` - Adding business logic layer
- `example_queries_with_joins.sql` - Understanding what Genie automates

## How This Differs from the Metric Views Course

There are TWO courses in this repository:

### Original Course: Metric Views Deep Dive
- **Entry Point**: START_HERE.md
- **Focus**: Understanding metric views as a technology
- **Approach**: Bottom-up (data modeling to queries)
- **Audience**: Data engineers building semantic layers
- **Goal**: Master metric view syntax and patterns

### This Course: Genie with Semantic Support
- **Entry Point**: GENIE_COURSE_START_HERE.md (this file)
- **Focus**: Building conversational analytics with Genie
- **Approach**: Top-down (questions to data structures)
- **Audience**: Analysts and engineers enabling AI analytics
- **Goal**: Build effective Genie spaces with smart semantic support

Both courses use the same demo data and notebooks but teach different perspectives.

## Prerequisites

- Access to Databricks workspace (Unity Catalog enabled)
- Basic SQL knowledge
- Familiarity with data warehousing concepts
- Curiosity about AI-powered analytics

No prior knowledge of metric views or Genie required!

## Quick Start

Ready to begin? Choose your path:

### Fast Track (2 hours)
Go directly to **GENIE_COURSE_README.md** and follow Parts 1-2

### Deep Understanding (4 hours)
1. Read **GENIE_ARCHITECTURE_GUIDE.md** (30 min)
2. Work through **GENIE_COURSE_README.md** (2.5 hours)
3. Review **GENIE_LESSON_PLAN.md** exercises (1 hour)

### Teaching a Workshop
Start with **GENIE_LESSON_PLAN.md** for structured curriculum

## What Makes This Course Unique

### Discovery-Based Learning
Rather than presenting solutions, we recreate the journey of discovery:
- "Let's ask Genie about revenue by brand" → Works great!
- "Now let's ask about Q4 revenue" → Wait, why isn't this working?
- "Aha! Genie doesn't know our fiscal calendar" → Add metric view
- Result: You understand not just how, but why

### Real Examples from Our Journey
Every example comes from actual experimentation:
- The surprise when auto-join worked seamlessly
- The frustration when "Q4" meant different things
- The solution using fiscal period metric views
- The performance gains from proper architecture

### Practical Architecture
Learn the multi-layer approach that scales:
```
Natural Language Questions
        ↓
    Genie AI Layer
        ↓
   ┌─────────┴─────────┐
   ↓                   ↓
Raw Tables      Metric Views
(Auto-Join)     (Business Logic)
   ↓                   ↓
   └─────────┬─────────┘
             ↓
    Unity Catalog
  (Metadata & Security)
```

## Support and Resources

- **Stuck?** Check the troubleshooting sections in each guide
- **Want more examples?** See the existing SQL notebooks
- **Teaching this?** Use GENIE_LESSON_PLAN.md as your outline
- **Architectural questions?** Dive into GENIE_ARCHITECTURE_GUIDE.md

## Ready to Start?

Proceed to **GENIE_COURSE_README.md** for your first hands-on exercise with Genie!

---

*This course was created based on real discoveries while exploring Databricks Genie's capabilities with metric views. Every example, insight, and "aha moment" is drawn from actual experimentation.*
