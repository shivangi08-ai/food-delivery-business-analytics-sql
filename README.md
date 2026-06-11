# 🍔 Food Delivery Business Analytics — SQL Project

> *"Is this platform actually healthy, or are we buying growth with discounts?"*
> I answered that question — and 12 others — using only SQL.

---

## ⚡ Quick Snapshot

| | |
|---|---|
| **Role Simulated** | Data Analyst (Simulated Business Scenario) |
| **Tool** | Microsoft SQL Server · T-SQL |
| **Dataset** | 73 Orders · 47 Customers · Jan–Mar 2025 |
| **Queries Written** | 13 business-driven SQL queries |
| **Core Skills** | Window Functions · CTEs · Cohort Analysis · RFM Segmentation · Churn Modeling |
| **Stakeholders** | CEO · CFO · CRM Lead · Growth Team · Business Development |

> 📸 **Screenshot 1 — Cohort Retention Output**
> *(Add cohort table screenshot here — shows Month-0 through Month-3 retention % per acquisition cohort)*
>
> ![Cohort Retention Output](Screenshots/cohort_retention.png)

---

## 🪝 The Problem

A food delivery startup had been live for 3 months. Leadership needed data-driven insights on retention, promotions, churn risk, and restaurant performance. No dashboards existed. Everything had to come from the database.

I defined 13 business questions independently, wrote the SQL to answer each one, and paired every result with a concrete recommendation.

---

## 🔧 Why This SQL Stack
I used **Microsoft SQL Server with T-SQL** because operational business decisions live in relational databases — not notebooks.

| Technique | Why I Chose It |
|---|---|
| **CTEs** | Separate complex logic into readable, auditable steps |
| **`ROW_NUMBER()` + `PARTITION BY`** | Detect first orders, rank restaurants per cuisine, flag loyalty milestones |
| **`DENSE_RANK()`** | Rank restaurants by revenue and reliability without skipping ranks |
| **`NTILE(5)`** | Percentile-based RFM scoring across customer segments |
| **Cohort Analysis** | `DATEDIFF` + `DATEFROMPARTS` to build a monthly retention matrix |
| **Conditional Aggregation** | `CASE WHEN` inside `SUM()` / `COUNT()` for promo vs. organic splits |
| **Modular Arithmetic** | `% 3 = 0` to auto-detect every 3rd order loyalty milestone |


 ## 🎯 Analytical & Technical Skills Demonstrated

| Skill | Where It Shows |
|---|---|
| **Advanced SQL** | Multi-CTE pipelines, window functions, subqueries, date arithmetic across all 13 queries |
| **Business Framing** | Every query tied to a stakeholder question with a real decision behind it |
| **Insight Synthesis** | Three independent analyses diagnosing the same root cause |
| **Analytical Honesty** | RFM dataset limitation documented and explained, not hidden |
| **Stakeholder Communication** | Findings packaged separately for CEO, CFO, CRM, Growth, and BD |

---

## 😤 The Hardest Problem I Solved

The toughest query was **RFM segmentation** (Query 11).

The logic was correct: calculate Recency, Frequency, and Monetary value → score with `NTILE(5)` → classify into Champion, Loyal, At-Risk, and Lost segments. But when I ran it, nearly every customer landed in the same bucket.

The SQL wasn't broken. The dataset was too small. With 73 orders across 47 customers — most with only 1–2 orders — `NTILE()` had almost no behavioral variation to work with.

I documented it directly in the SQL rather than hiding it:

```sql
-- NOTE: RFM segmentation requires sufficient behavioral variation across customers.
-- Current dataset (73 orders, 47 customers) has limited repeat purchase data,
-- which compresses segment differentiation. In production this query runs on
-- 10,000+ customer records where recency, frequency, and monetary vary significantly.
```

The architecture is production-ready. The logic is correct. Recognizing the difference between a bad query and a dataset limitation is part of the analyst's job.

> 📸 **Screenshot 2 — RFM Segmentation Output**
> *(Add RFM segment summary screenshot here — shows segment name, avg spend, avg orders, avg recency days)*
>
> ![RFM Segmentation Output](Screenshots/rfm_segmentation.png)

---

## 📊 13 Business Questions — 13 SQL Answers

| # | Business Question | SQL Technique |
|---|---|---|
| 1 | Which restaurant leads each cuisine by order volume? | CTE + `ROW_NUMBER()` `PARTITION BY` cuisine |
| 2 | How many new customers do we acquire each day? | CTE + `MIN(placed_at)` first-order detection |
| 3 | How many January customers ordered once and never returned? | Subquery exclusion + `HAVING COUNT(*) = 1` |
| 4 | Which promo-acquired customers have gone quiet for 7+ days? | Multi-CTE + `DATEADD` / `GETDATE()` |
| 5 | Which customers have hit loyalty milestones (3rd, 6th, 9th order)? | `ROW_NUMBER()` + modulo `% 3 = 0` |
| 6 | Which customers have never paid full price? | `HAVING COUNT(*) = COUNT(promo_column)` |
| 7 | What % of January customers were organically acquired? | `ROW_NUMBER()` + conditional `COUNT` percentage |
| 8 | One-slide investor KPI snapshot — orders, revenue, AOV, cancellations | Single-query `CASE WHEN` aggregation |
| 9 | Are we above the CFO's 40% promo dependency red flag? | Split rate calculation in one `SELECT` |
| 10 | Monthly cohort table — what % of customers return each month? | Multi-CTE + `DATEDIFF` month pivot |
| 11 | RFM segmentation — Champions, Loyal, At-Risk, Lost | `NTILE(5)` scoring + composite segment logic |
| 12 | Restaurant scorecard — revenue rank, reliability rank, promo rate | `DENSE_RANK()` + multi-metric CTE |
| 13 | Churn risk list — who's gone quiet and is worth winning back? | Date arithmetic + tiered risk classification |

> 📸 **Screenshot 3 — Churn Risk Output**
> *(Add churn risk table screenshot here — shows customer code, last order date, days since last order, total spend, risk tier)*
>
> ![Churn Risk Output](Screenshots/churn_risk.png)

---

## 💡 Key Insights

### 🔴 Retention Crisis
> Month-1 cohort retention: **4.88%.** Most January customers never placed a second order.

Three independent queries (Q3 one-and-done, Q10 cohort table, Q13 churn flag) all converged on the same root cause: **no post-first-order engagement existed.** Customers ordered once and disappeared.

### 🟡 Promo Dependency — Red Flag Confirmed
> **45.21% of orders were promo-driven** — above the CFO's 40% threshold.

A subset of customers had never placed a single full-price order. If promo budgets were cut, order volume would likely fall sharply.

### 🟢 Operational Health
> Cancellation rate: **1.37%** vs. ~10% industry benchmark.
> Total revenue: **₹27,098** · Average Order Value: **₹371**

Operations are clean. The platform has a mid-to-premium customer base that could be retained with the right engagement strategy.

### 🔵 Churn Risk
> **39 customers flagged.** ~31 are High Risk: single-order buyers silent for 60+ days.
> Highest-value at-risk customer: **₹1,290 in total spend.**

---

## 📈 Business Recommendations

| Finding | Recommended Action | Goal |
|---|---|---|
| 4.88% Month-1 retention | Automate a Day-3 re-engagement message for first-time customers | Reduce one-and-done churn |
| 45.21% promo dependency | Launch loyalty points program; reward organic orders | Shift buyers toward full-price behavior |
| 39 churn-risk customers | Prioritize win-back campaigns ranked by total spend | Recover high-value lapsed revenue |
| Jan acquisition spikes (Jan 5, 10, 31) | Identify the trigger; replicate in Feb–Mar | Restore acquisition momentum |
| One restaurant dominates each cuisine | Onboard a second partner per cuisine | Reduce single-restaurant dependency |

---

## 🎯 Skills Demonstrated

| Skill | Where It Shows |
|---|---|
| **Advanced SQL** | Multi-CTE pipelines, window functions, subqueries, date arithmetic across all 13 queries |
| **Business Framing** | Every query tied to a stakeholder question with a real decision behind it |
| **Insight Synthesis** | Three independent analyses diagnosing the same root cause |
| **Analytical Honesty** | RFM dataset limitation documented and explained, not hidden |
| **Stakeholder Communication** | Findings packaged separately for CEO, CFO, CRM, Growth, and BD |

---

## 🗂️ Dataset Schema

| Column | Type | Description |
|---|---|---|
| `Order_id` | VARCHAR | Unique order identifier |
| `Customer_code` | VARCHAR | Customer identifier |
| `Placed_at` | DATETIME | Order timestamp |
| `Restaurant_id` | VARCHAR | Restaurant identifier |
| `Cuisine` | VARCHAR | Cuisine category |
| `Order_status` | VARCHAR | Delivered / Cancelled |
| `Promo_code_Name` | VARCHAR | Promo code used — NULL means organic order |
| `order_value` | DECIMAL | Order value in ₹ |

---

## 📁 Repository Structure

```
Food-Delivery-Business-Analytics-SQL/
│
├── README.md                 ← You are here
├── SQL_Project.sql           ← All 13 queries with inline findings and recommendations
├── Dataset.csv               ← Raw orders dataset (73 records, 8 columns)
├── Business_Questions.md     ← Stakeholder questions and context
└── Screenshots/              ← Query output screenshots
```

---

## 📄 Resume-Ready Summary

> **Food Delivery Business Analytics | SQL · T-SQL · Microsoft SQL Server**
>
> Executed end-to-end SQL analytics for a food delivery platform, independently formulating 13 business questions for CEO, CFO, CRM, Growth, and BD stakeholders. Built advanced multi-CTE pipelines using `ROW_NUMBER`, `DENSE_RANK`, and `NTILE` window functions, cohort analysis, RFM segmentation, and churn modeling. Surfaced a 45.21% promo dependency rate exceeding the CFO's red flag threshold, identified 39 at-risk customers for win-back targeting, and diagnosed a 4.88% Month-1 retention rate as the platform's core growth risk — with three independent analyses converging on the same root cause.

---

*Tags: `sql` `t-sql` `data-analytics` `business-intelligence` `cohort-analysis` `rfm-segmentation` `churn-analysis` `microsoft-sql-server`*
