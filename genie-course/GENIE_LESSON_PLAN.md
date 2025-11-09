# Databricks Genie Lesson Plan: Structured Learning Path

## Course Information

**Course Title:** Building AI-Powered Analytics with Databricks Genie and Metric Views

**Duration:** 4 hours (half-day workshop)

**Target Audience:**
- Data engineers building analytics solutions
- Data analysts enabling self-service analytics
- Analytics engineers implementing semantic layers
- Anyone interested in AI-powered data analysis

**Prerequisites:**
- Basic SQL knowledge
- Familiarity with data warehousing concepts
- Access to Databricks workspace with Unity Catalog
- Understanding of table joins and aggregations

**Learning Outcomes:**
By the end of this course, participants will be able to:
1. Set up and configure Databricks Genie spaces
2. Understand when Genie can auto-join vs when metric views are needed
3. Create effective metric views for business logic
4. Configure Knowledge Store for domain context
5. Implement multi-layer analytics architecture
6. Optimize Genie performance and troubleshoot issues

---

## Course Structure

### Module 1: Introduction and Setup (30 minutes)

#### Lesson 1.1: Course Overview (10 min)
**Learning Objective:** Understand the Genie-first approach and course philosophy

**Topics:**
- What is Databricks Genie?
- The multi-layer architecture (Unity Catalog → Raw Tables → Metric Views → Genie)
- Genie as the star, metric views as supporting actors
- Course roadmap and hands-on approach

**Activities:**
- Discussion: Traditional vs AI-powered analytics
- Review: Course materials and navigation

**Materials:**
- GENIE_COURSE_START_HERE.md
- Course overview slides

#### Lesson 1.2: Environment Setup (20 min)
**Learning Objective:** Prepare Databricks workspace and create demo data

**Topics:**
- Unity Catalog requirements
- Demo data schema overview
- Running the setup notebook

**Activities:**
- **Hands-On Exercise 1.1:** Run 01_create_demo_data.ipynb
- **Hands-On Exercise 1.2:** Verify tables created successfully
- **Hands-On Exercise 1.3:** Add Unity Catalog metadata (comments, constraints)

**Expected Output:**
- 4 tables created: sales_transactions, products, stores, customers
- Table and column comments added
- Primary/foreign keys defined

**Verification:**
```sql
-- Check tables exist
SHOW TABLES;

-- Verify row counts
SELECT 'sales_transactions' as table_name, COUNT(*) as row_count FROM sales_transactions
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'stores', COUNT(*) FROM stores
UNION ALL
SELECT 'customers', COUNT(*) FROM customers;

-- Check constraints
DESCRIBE EXTENDED sales_transactions;
```

---

### Module 2: Genie Auto-Join Capabilities (60 minutes)

#### Lesson 2.1: Creating Your First Genie Space (15 min)
**Learning Objective:** Set up a Genie space with raw tables only

**Topics:**
- Genie space configuration
- Adding data sources
- Understanding Genie's initial analysis

**Activities:**
- **Hands-On Exercise 2.1:** Create "Sales Analytics Demo" Genie space
- **Hands-On Exercise 2.2:** Add all four raw tables as data sources
- **Guided Demo:** Explore Genie's table understanding

**Expected Output:**
- Genie space created with 4 raw tables
- No metric views yet (intentional)

**Checkpoints:**
✅ Genie space visible in workspace
✅ All 4 tables added as data sources
✅ Genie shows table summaries

#### Lesson 2.2: Testing Auto-Join Success (25 min)
**Learning Objective:** Discover what Genie can do automatically

**Topics:**
- Simple aggregations
- Automatic table joins
- Temporal filtering
- Multi-dimensional grouping

**Activities:**
- **Hands-On Exercise 2.3:** Ask simple questions (see list below)
- **Partner Exercise:** Compare SQL Genie generates
- **Group Discussion:** What patterns do you notice?

**Test Questions (Progressive Complexity):**
1. "What were total sales yesterday?" (Simple aggregation)
2. "Show me revenue by brand" (One join)
3. "Show me revenue by brand and region" (Two joins)
4. "Which products had sales over $5,000 last week?" (Join + filter + HAVING)
5. "Show me average transaction value by brand and customer city" (Multi-way join)

**Expected Outcomes:**
- Questions 1-5 should ALL work correctly
- Genie generates proper JOINs automatically
- Participants understand auto-join capabilities

**Assessment:**
Ask participants: "How did Genie know how to join the tables?"
Expected answer: Column name matching, foreign keys, Unity Catalog metadata

#### Lesson 2.3: Discovering Auto-Join Limitations (20 min)
**Learning Objective:** Identify where auto-join fails and why

**Topics:**
- Business calendar challenges
- Calculated metrics
- Complex window functions
- Business rule categorizations

**Activities:**
- **Hands-On Exercise 2.4:** Ask challenging questions (see list below)
- **Partner Discussion:** Why didn't this work?
- **Facilitated Analysis:** What's missing from the data?

**Test Questions (Will Fail or Be Wrong):**
1. "What was Q4 revenue?" (Calendar vs fiscal quarter)
2. "Show me net revenue after returns and discounts" (Calculated metric)
3. "Which products have increasing 30-day average revenue?" (Rolling window)
4. "Show me high-value transactions" (Business categorization)

**Expected Outcomes:**
- Participants experience the "aha moment" of limitation
- Discussion about what Genie can vs cannot infer
- Understanding of why metric views are needed

**Key Teaching Moment:**
Create table on whiteboard/slide:

| Question | Works? | Why/Why Not? |
|----------|--------|--------------|
| Total sales yesterday | ✅ Yes | Simple aggregation from raw data |
| Revenue by brand | ✅ Yes | Auto-join based on column names |
| Q4 revenue | ❌ No/Wrong | Fiscal calendar not in data |
| Net revenue | ❌ No | Calculation logic not in data |

---

### Module 3: Adding Business Logic with Metric Views (90 minutes)

#### Lesson 3.1: Creating Fiscal Calendar Metric View (25 min)
**Learning Objective:** Solve the fiscal calendar problem with a metric view

**Topics:**
- Metric view syntax
- Fiscal calendar logic
- Adding temporal intelligence to data
- Including original columns for joins

**Activities:**
- **Guided Demo:** Create sales_by_fiscal_period view together
- **Hands-On Exercise 3.1:** Customize fiscal calendar for your business
- **Hands-On Exercise 3.2:** Add the view to Genie space
- **Hands-On Exercise 3.3:** Retry Q4 revenue question

**SQL Template:**
```sql
CREATE OR REPLACE VIEW sales_by_fiscal_period AS
SELECT
  -- Original columns (for joins)
  transaction_id,
  transaction_date,
  customer_id,
  product_id,
  store_id,
  revenue_usd,
  quantity,

  -- Fiscal calendar additions
  CASE
    WHEN MONTH(transaction_date) IN (2,3,4) THEN 1
    WHEN MONTH(transaction_date) IN (5,6,7) THEN 2
    WHEN MONTH(transaction_date) IN (8,9,10) THEN 3
    WHEN MONTH(transaction_date) IN (11,12,1) THEN 4
  END as fiscal_quarter,

  -- Add fiscal_year and fiscal_period_name
  -- [Participants complete this]

FROM sales_transactions;
```

**Expected Outcomes:**
- Metric view created successfully
- "What was Q4 revenue?" now works correctly
- Participants understand metric view structure

**Assessment Question:**
"Why do we include transaction_id, product_id, etc. in the metric view if we're not calculating anything with them?"
Expected answer: So Genie can still join to other tables (products, stores, customers)

#### Lesson 3.2: Creating Calculated Metrics View (25 min)
**Learning Objective:** Add business logic for calculated metrics

**Topics:**
- Encoding business rules in SQL
- Calculated columns
- Business categorizations
- Performance indicators

**Activities:**
- **Partner Exercise:** Design net_revenue calculation
- **Hands-On Exercise 3.4:** Create sales_metrics view
- **Hands-On Exercise 3.5:** Add transaction tier categorization
- **Hands-On Exercise 3.6:** Test with "Show me net revenue by brand"

**Exercise Template:**
```sql
CREATE OR REPLACE VIEW sales_metrics AS
SELECT
  transaction_id,
  transaction_date,
  product_id,
  store_id,
  revenue_usd as gross_revenue,

  -- TODO: Calculate net_revenue
  -- Formula: gross - 5% returns - 10% discounts

  -- TODO: Add transaction_tier categorization
  -- High Value: >= $1000
  -- Medium Value: >= $100
  -- Low Value: >= $10
  -- Micro: < $10

FROM sales_transactions;
```

**Expected Outcomes:**
- sales_metrics view created
- Net revenue questions work correctly
- Participants can categorize business logic

#### Lesson 3.3: Creating Trending Metrics View (20 min)
**Learning Objective:** Implement time-based calculations with window functions

**Topics:**
- Window function syntax
- Rolling averages
- Period-over-period comparisons
- Cumulative metrics

**Activities:**
- **Guided Demo:** Create 7-day rolling average together
- **Hands-On Exercise 3.7:** Add 30-day rolling average
- **Challenge Exercise:** Add year-over-year comparison

**Starter Code:**
```sql
CREATE OR REPLACE VIEW sales_with_trends AS
SELECT
  transaction_id,
  transaction_date,
  product_id,
  revenue_usd,

  -- 7-day trailing average (COMPLETED)
  AVG(revenue_usd) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ) as revenue_7day_avg

  -- TODO: Add revenue_30day_avg

  -- TODO: Add revenue_same_day_last_year (LAG function)

FROM sales_transactions;
```

**Expected Outcomes:**
- sales_with_trends view created
- Trending questions work correctly
- Participants understand window functions in metric views

#### Lesson 3.4: Understanding Multi-Source Behavior (20 min)
**Learning Objective:** Observe how Genie chooses between data sources

**Topics:**
- Genie's source selection logic
- When raw tables are used
- When metric views are used
- Combining sources in queries

**Activities:**
- **Hands-On Exercise 3.8:** Ask same question multiple ways
- **Analysis Exercise:** Review query history to see which sources Genie used
- **Group Discussion:** Pattern recognition

**Test Questions:**
1. "What were total sales yesterday?" → Uses which source?
2. "What was Q2 fiscal revenue?" → Uses which source?
3. "Show me net revenue by region" → Uses which sources?
4. "Which products have growing 30-day averages in the North region?" → Uses which sources?

**Expected Patterns:**
- Simple questions → Raw tables
- Fiscal questions → sales_by_fiscal_period
- Net revenue questions → sales_metrics
- Trend questions → sales_with_trends
- Complex questions → Multiple sources combined

**Assessment:**
Create table on board and have participants fill in:

| Question | Data Source(s) | Why? |
|----------|----------------|------|
| Total sales yesterday | sales_transactions | Simplest source |
| Q4 fiscal revenue | sales_by_fiscal_period | Only has fiscal_quarter |
| Net revenue by brand | sales_metrics + products | Net revenue + brand |

---

### Module 4: Knowledge Store and Context (45 minutes)

#### Lesson 4.1: Understanding the Knowledge Store (10 min)
**Learning Objective:** Understand Knowledge Store purpose and capabilities

**Topics:**
- What is the Knowledge Store?
- Types of information to add
- How Genie uses Knowledge Store
- When to add instructional examples

**Activities:**
- **Discussion:** What business context can't be inferred from data?
- **Review:** Example Knowledge Store entries

**Teaching Points:**
- Knowledge Store is NOT documentation (it's active guidance)
- Focus on ambiguous terms, synonyms, and business rules
- Quality over quantity

#### Lesson 4.2: Adding Business Definitions (15 min)
**Learning Objective:** Provide domain context to Genie

**Topics:**
- Defining business terms
- Explaining metric calculations
- Documenting categorizations
- Clarifying ambiguous concepts

**Activities:**
- **Hands-On Exercise 4.1:** Add fiscal calendar definition
- **Hands-On Exercise 4.2:** Add net revenue definition
- **Hands-On Exercise 4.3:** Add transaction tier definition

**Template:**
```
Question: What is [business term]?
Answer:
- Clear definition
- Formula if applicable
- Which view/table to use
- Example usage
```

**Expected Outcomes:**
- 3+ business definitions added
- Genie better understands domain terminology

#### Lesson 4.3: Adding Query Patterns (10 min)
**Learning Objective:** Show Genie how to answer common questions

**Topics:**
- Common query patterns
- Comparison queries (period-over-period)
- Trend analysis patterns
- Synonym mappings

**Activities:**
- **Partner Exercise:** Document "How to compare quarters"
- **Hands-On Exercise 4.4:** Add trend analysis pattern
- **Hands-On Exercise 4.5:** Add synonym mappings

**Examples to Add:**
1. How to compare fiscal quarters
2. How to analyze trends
3. Revenue synonyms (sales, earnings, income)
4. Time period synonyms (last month, previous quarter)

#### Lesson 4.4: Testing Knowledge Store Impact (10 min)
**Learning Objective:** Verify Knowledge Store improvements

**Topics:**
- Before/after comparisons
- Testing edge cases
- Iterative refinement

**Activities:**
- **Hands-On Exercise 4.6:** Ask questions using business terms
- **Comparison Exercise:** Did Genie's responses improve?

**Test Questions:**
1. "Show me earnings by brand" (uses revenue synonym)
2. "What were high-value sales last quarter?" (uses tier definition + fiscal period)
3. "Compare performance across quarters" (uses query pattern)

**Expected Outcomes:**
- Genie understands synonyms
- Genie applies business definitions correctly
- Participants see value of Knowledge Store

---

### Module 5: Advanced Patterns and Optimization (45 minutes)

#### Lesson 5.1: Performance Optimization Techniques (20 min)
**Learning Objective:** Optimize metric views for query performance

**Topics:**
- Pre-aggregated views
- Filtered subsets
- Materialized views
- When to optimize

**Activities:**
- **Guided Demo:** Create daily_sales_summary view
- **Discussion:** When is pre-aggregation worth it?
- **Review:** Performance monitoring queries

**Example:**
```sql
-- Pre-aggregated daily summary
CREATE OR REPLACE VIEW daily_sales_summary AS
SELECT
  transaction_date,
  product_id,
  store_id,
  SUM(revenue_usd) as daily_revenue,
  COUNT(*) as transaction_count,
  AVG(revenue_usd) as avg_transaction_value
FROM sales_transactions
GROUP BY transaction_date, product_id, store_id;
```

**Teaching Points:**
- Pre-aggregate when users query at specific grain (daily, weekly, monthly)
- Filter to relevant time windows (last 2 years, active customers)
- Use materialized views for very expensive calculations
- Monitor query patterns to guide optimization

#### Lesson 5.2: Complex Multi-Source Scenarios (15 min)
**Learning Objective:** Combine multiple metric views effectively

**Topics:**
- Unified metric views
- Hierarchical analysis
- Cross-metric calculations
- Design patterns

**Activities:**
- **Challenge Exercise:** Create unified_sales_metrics view
- **Partner Discussion:** When to combine vs keep separate?

**Challenge:**
```sql
-- Create a view that combines:
-- - Fiscal calendar from sales_by_fiscal_period
-- - Calculated metrics from sales_metrics
-- - Trends from sales_with_trends

CREATE OR REPLACE VIEW unified_sales_metrics AS
-- TODO: Design and implement
;
```

**Expected Outcomes:**
- Participants can design multi-source views
- Understanding of when to unify vs keep separate

#### Lesson 5.3: Troubleshooting and Best Practices (10 min)
**Learning Objective:** Identify and resolve common issues

**Topics:**
- Common problems and solutions
- Debugging Genie queries
- Best practices checklist
- Iterative improvement

**Activities:**
- **Review:** Common issues table
- **Discussion:** Share experiences from exercises
- **Checklist Review:** Best practices for metric views

**Common Issues:**
| Issue | Solution |
|-------|----------|
| Genie uses wrong source | Add Knowledge Store guidance |
| Slow queries | Pre-aggregate or use materialized views |
| Wrong SQL generated | Improve column names and comments |
| Can't answer question | Add missing metric view or calculation |

**Best Practices Checklist:**
- ✅ Clear, descriptive names
- ✅ Comprehensive comments
- ✅ Include join keys in metric views
- ✅ Document business logic
- ✅ Test with real questions
- ✅ Monitor and optimize based on usage

---

### Module 6: Wrap-Up and Next Steps (30 minutes)

#### Lesson 6.1: Course Review (10 min)
**Learning Objective:** Consolidate learning and identify key takeaways

**Topics:**
- Multi-layer architecture recap
- Auto-join vs metric views decision framework
- Knowledge Store value
- Performance considerations

**Activities:**
- **Group Discussion:** What was your biggest "aha moment"?
- **Q&A:** Open questions
- **Review:** Key principles

**Key Principles Review:**
1. Genie is the star, metric views support
2. Auto-join first, metric views when needed
3. Unity Catalog metadata is critical
4. Knowledge Store provides domain context
5. Iterate based on usage

#### Lesson 6.2: Real-World Application Planning (15 min)
**Learning Objective:** Plan implementation for participants' own use cases

**Topics:**
- Identifying candidate tables for Genie
- Planning metric view strategy
- Rollout approach
- Success metrics

**Activities:**
- **Individual Exercise:** Document your implementation plan
- **Partner Share:** Discuss plans and get feedback

**Planning Template:**
```
1. Initial Genie Space Setup
   - Tables to include:
   - Expected auto-join queries:

2. Metric Views Needed
   - Business calendar:
   - Calculated metrics:
   - Other logic:

3. Knowledge Store Content
   - Business terms to define:
   - Query patterns to document:

4. Success Criteria
   - User adoption metrics:
   - Query patterns to monitor:
   - Performance targets:
```

#### Lesson 6.3: Resources and Continued Learning (5 min)
**Learning Objective:** Know where to find additional resources

**Topics:**
- Course materials reference
- Databricks documentation
- Community resources
- Support channels

**Resources Provided:**
- GENIE_COURSE_START_HERE.md (navigation)
- GENIE_ARCHITECTURE_GUIDE.md (deep dive)
- GENIE_COURSE_README.md (tutorial)
- GENIE_LESSON_PLAN.md (this document)
- Original metric views course (START_HERE.md)
- SQL notebooks (01_create_demo_data.ipynb, etc.)

**Next Steps:**
1. Review course materials at your own pace
2. Implement in your own workspace
3. Share learnings with your team
4. Iterate based on user feedback

---

## Assessment and Evaluation

### Formative Assessment (Throughout Course)

**Module 1-2:**
- Can create Genie space successfully
- Can add data sources
- Can ask questions and interpret results
- Understands auto-join capabilities

**Module 3:**
- Can create metric views with business logic
- Can add views to Genie space
- Can identify when metric views are needed
- Understands multi-source architecture

**Module 4:**
- Can add Knowledge Store entries
- Can test Knowledge Store impact
- Understands when to use Knowledge Store

**Module 5:**
- Can optimize metric views
- Can troubleshoot common issues
- Can apply best practices

### Summative Assessment (End of Course)

**Practical Exercise: Build Complete Genie Space**

Participants will:
1. Create a Genie space for a new domain (e.g., inventory, HR, finance)
2. Identify what can use auto-join
3. Create 2-3 metric views for business logic
4. Add Knowledge Store entries
5. Test with 10 sample questions

**Evaluation Criteria:**
- Genie space is properly configured
- Metric views are correctly implemented
- Knowledge Store provides useful guidance
- Sample questions are answered correctly
- Architecture follows best practices

**Completion Certificate Criteria:**
- Attended all modules
- Completed hands-on exercises
- Successfully built final Genie space
- Can explain auto-join vs metric view decision framework

---

## Facilitation Notes

### Timing Guidelines

**Strict Timing:**
- Keep introductions brief
- Use timers for exercises
- Have backup plans if running behind

**Flexible Elements:**
- Extend discussions if valuable insights emerge
- Skip advanced optimization if time is short
- Adjust exercise complexity based on audience

### Common Teaching Challenges

**Challenge 1: Participants Have Different SQL Skill Levels**

Solution:
- Pair experienced with less experienced
- Provide solution code for exercises
- Offer "challenge" extensions for advanced learners

**Challenge 2: Genie Generates Unexpected SQL**

Solution:
- Use as teaching moment (why did Genie do this?)
- Show how to improve with metadata or Knowledge Store
- Have backup examples ready

**Challenge 3: Technical Issues with Databricks**

Solution:
- Have screenshots/recordings of expected outputs
- Pre-create demo Genie space as backup
- Share read-only workspace for reference

### Engagement Strategies

**Keep It Interactive:**
- Ask for predictions before running queries
- Use "think-pair-share" for discussions
- Encourage participants to ask Genie creative questions

**Real-World Connections:**
- Ask participants about their use cases
- Relate examples to common business scenarios
- Share war stories from Genie implementations

**Progressive Challenge:**
- Start with simple, guaranteed-to-work examples
- Gradually introduce complexity
- End with open-ended challenges

### Materials Checklist

**Pre-Workshop:**
- ✅ All participants have Databricks access
- ✅ Unity Catalog is enabled
- ✅ Demo notebooks are uploaded
- ✅ Course materials are accessible

**During Workshop:**
- ✅ Presentation slides
- ✅ Shared workspace with demo data
- ✅ Code snippets ready to share
- ✅ Backup examples prepared

**Post-Workshop:**
- ✅ Course materials shared
- ✅ Recording available (if recorded)
- ✅ Follow-up resources sent
- ✅ Feedback survey distributed

---

## Adaptations for Different Formats

### 2-Hour Workshop (Condensed)

**Module 1:** Introduction and Setup (20 min)
- Quick overview
- Use pre-created demo data

**Module 2:** Auto-Join Basics (30 min)
- Demo Genie space setup
- 3-4 test queries
- Quick discussion of limitations

**Module 3:** Metric Views Introduction (50 min)
- Create one metric view (fiscal calendar)
- Add to Genie space
- Test improvement

**Module 4:** Wrap-Up (20 min)
- Key principles review
- Resources for continued learning

### Full-Day Workshop (Expanded)

**Morning (4 hours):**
- All modules from this lesson plan
- Add more hands-on exercises
- Include Knowledge Store deep dive

**Afternoon (4 hours):**
- Advanced optimization workshop
- Real-world use case implementations
- Troubleshooting clinic
- Team project: Build production Genie space

### Self-Paced Online Course

**Structure:**
- Convert to video lessons (10-15 min each)
- Interactive exercises with auto-grading
- Discussion forums for Q&A
- Capstone project for completion

**Additional Resources:**
- Downloadable notebooks
- Quiz after each module
- Office hours for live support

---

## Instructor Background

### Required Knowledge

**Must Have:**
- Databricks Genie experience
- SQL and data warehousing expertise
- Unity Catalog familiarity
- Experience with metric views/semantic layers

**Nice to Have:**
- Teaching or training experience
- Real-world Genie implementation experience
- Knowledge of common analytics use cases
- Troubleshooting expertise

### Preparation Checklist

**1 Week Before:**
- ✅ Review all course materials
- ✅ Test all exercises in fresh workspace
- ✅ Prepare presentation slides
- ✅ Set up demo environment

**1 Day Before:**
- ✅ Verify participant access
- ✅ Upload demo notebooks
- ✅ Test Genie space
- ✅ Prepare backup examples

**Day Of:**
- ✅ Arrive early to test technology
- ✅ Welcome participants
- ✅ Share workspace details
- ✅ Set expectations

---

## Feedback and Iteration

### Collect Feedback On:
- Pacing and timing
- Exercise difficulty
- Clarity of explanations
- Value of examples
- Overall satisfaction

### Continuous Improvement:
- Update examples based on Databricks releases
- Incorporate participant questions into Knowledge Store examples
- Refine exercises based on common challenges
- Add new patterns as they emerge

---

## Appendix: Exercise Solutions

### Module 2 Exercise Solutions

**Exercise 2.3 - Simple Questions:**

1. "What were total sales yesterday?"
```sql
SELECT SUM(revenue_usd) as total_sales
FROM sales_transactions
WHERE transaction_date = CURRENT_DATE - INTERVAL 1 DAY;
```

2. "Show me revenue by brand"
```sql
SELECT
  p.brand,
  SUM(t.revenue_usd) as total_revenue
FROM sales_transactions t
JOIN products p ON t.product_id = p.product_id
GROUP BY p.brand;
```

### Module 3 Exercise Solutions

**Exercise 3.1 - Fiscal Calendar View:**

```sql
CREATE OR REPLACE VIEW sales_by_fiscal_period AS
SELECT
  transaction_id,
  transaction_date,
  customer_id,
  product_id,
  store_id,
  revenue_usd,
  quantity,
  CASE
    WHEN MONTH(transaction_date) IN (2,3,4) THEN 1
    WHEN MONTH(transaction_date) IN (5,6,7) THEN 2
    WHEN MONTH(transaction_date) IN (8,9,10) THEN 3
    WHEN MONTH(transaction_date) IN (11,12,1) THEN 4
  END as fiscal_quarter,
  CASE
    WHEN MONTH(transaction_date) >= 2 THEN YEAR(transaction_date)
    ELSE YEAR(transaction_date) - 1
  END as fiscal_year,
  CONCAT('FY',
    CASE WHEN MONTH(transaction_date) >= 2 THEN YEAR(transaction_date)
    ELSE YEAR(transaction_date) - 1 END,
    '-Q',
    CASE
      WHEN MONTH(transaction_date) IN (2,3,4) THEN 1
      WHEN MONTH(transaction_date) IN (5,6,7) THEN 2
      WHEN MONTH(transaction_date) IN (8,9,10) THEN 3
      WHEN MONTH(transaction_date) IN (11,12,1) THEN 4
    END
  ) as fiscal_period_name
FROM sales_transactions;
```

**Exercise 3.4 - Calculated Metrics View:**

```sql
CREATE OR REPLACE VIEW sales_metrics AS
SELECT
  transaction_id,
  transaction_date,
  customer_id,
  product_id,
  store_id,
  revenue_usd as gross_revenue,
  quantity,
  revenue_usd * 0.85 as net_revenue,  -- After 5% returns, 10% discounts
  revenue_usd / NULLIF(quantity, 0) as revenue_per_unit,
  CASE
    WHEN revenue_usd >= 1000 THEN 'High Value'
    WHEN revenue_usd >= 100 THEN 'Medium Value'
    WHEN revenue_usd >= 10 THEN 'Low Value'
    ELSE 'Micro'
  END as transaction_tier,
  CASE WHEN revenue_usd >= 500 THEN 1 ELSE 0 END as is_high_performance
FROM sales_transactions;
```

**Exercise 3.7 - Trending Metrics View:**

```sql
CREATE OR REPLACE VIEW sales_with_trends AS
SELECT
  transaction_id,
  transaction_date,
  product_id,
  store_id,
  revenue_usd,
  AVG(revenue_usd) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ) as revenue_7day_avg,
  AVG(revenue_usd) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
    ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
  ) as revenue_30day_avg,
  LAG(revenue_usd, 30) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
  ) as revenue_30days_ago,
  LAG(revenue_usd, 365) OVER (
    PARTITION BY product_id
    ORDER BY transaction_date
  ) as revenue_same_day_last_year,
  SUM(revenue_usd) OVER (
    PARTITION BY product_id, YEAR(transaction_date)
    ORDER BY transaction_date
    ROWS UNBOUNDED PRECEDING
  ) as ytd_revenue
FROM sales_transactions;
```

### Module 5 Exercise Solutions

**Challenge Exercise - Unified Metrics View:**

```sql
CREATE OR REPLACE VIEW unified_sales_metrics AS
SELECT
  fp.transaction_id,
  fp.transaction_date,
  fp.customer_id,
  fp.product_id,
  fp.store_id,
  fp.fiscal_quarter,
  fp.fiscal_year,
  fp.fiscal_period_name,
  m.gross_revenue,
  m.net_revenue,
  m.revenue_per_unit,
  m.transaction_tier,
  t.revenue_7day_avg,
  t.revenue_30day_avg,
  t.revenue_same_day_last_year
FROM sales_by_fiscal_period fp
JOIN sales_metrics m ON fp.transaction_id = m.transaction_id
JOIN sales_with_trends t ON fp.transaction_id = t.transaction_id;
```

---

## Summary for Instructors

This lesson plan provides a structured 4-hour workshop teaching Databricks Genie with metric views as supporting actors. The approach is:

1. **Discovery-Based**: Participants experience auto-join success then discover limitations
2. **Hands-On**: 70% exercises, 30% instruction
3. **Progressive**: Simple → Complex
4. **Practical**: Real-world examples and use cases

**Key Success Factors:**
- Maintain pacing to complete all modules
- Emphasize the "aha moments" of discovery
- Keep it interactive and engaging
- Connect to participants' real-world needs
- Provide clear takeaways and next steps

**Flexibility:**
- Adapt timing based on audience skill level
- Extend discussions when valuable
- Skip advanced topics if time is short
- Encourage creative exploration with Genie

Good luck with your workshop!
