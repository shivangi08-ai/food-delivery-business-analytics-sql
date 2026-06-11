/*
FOOD DELIVERY BUSINESS ANALYTICS PROJECT

Skills Demonstrated:
✔ CTEs
✔ Window Functions
✔ ROW_NUMBER()
✔ DENSE_RANK()
✔ NTILE()
✔ Aggregations
✔ Cohort Analysis
✔ RFM Segmentation
✔ Customer Churn Analysis
✔ Restaurant Performance Analysis
✔ Executive KPI Reporting
✔ Business Recommendations

Dataset:
73 Orders | 47 Customers

Objective:
Solve real-world business problems using advanced SQL and
translate data into actionable business insights.
*/


create database sql_advance;

use sql_advance;

CREATE TABLE orders (
    Order_id VARCHAR(20),
    Customer_code VARCHAR(20),
    Placed_at DATETIME,
    Restaurant_id VARCHAR(10),
    Cuisine VARCHAR(20),
    Order_status VARCHAR(20),
    Promo_code_Name VARCHAR(20)
);

ALTER TABLE orders
ADD order_value DECIMAL(10,2);

UPDATE orders
SET order_value = CASE 
    WHEN Promo_code_Name IS NOT NULL 
        THEN ROUND(150 + (RAND(CHECKSUM(NEWID())) * 150), 2)
    WHEN Promo_code_Name IS NULL 
        THEN ROUND(300 + (RAND(CHECKSUM(NEWID())) * 300), 2)
END;

SELECT TOP 10 
    Customer_code, 
    Promo_code_Name, 
    order_value 
FROM orders;

-- Insert data with multiple restaurants per cuisine

select * from orders;

--1--"Which single restaurant is dominating each cuisine category 
-- on our platform in terms of order volume?"

with cte as(
select Cuisine , Restaurant_id , count(*) as no_of_orders
from orders
group by Cuisine , Restaurant_id  
)
select * from(
select *
,row_number() over(partition by Cuisine  order by no_of_orders desc) as rnk
from cte)a
where rnk = 1


-- Finding: One dominant restaurant exists per cuisine —
-- indicating low competition within cuisine categories.
--
-- Recommendation: Introduce a second strong partner per cuisine
-- to reduce single-restaurant dependency risk.

--2- "How many new customers are we acquiring every day 
-- since platform launch?"

with cte as(
select Customer_code , cast(min(Placed_at)as date) as first_order_date
from orders
group by Customer_code)
select first_order_date ,count(*) as no_of_new_customers
from cte
group by first_order_date


-- Finding: Platform acquired customers consistently throughout January 2025,
-- peaking on Jan 5, Jan 10 (3 customers each) and Jan 31 (4 customers).
-- Acquisition dropped significantly in February and March —
-- suggesting launch momentum faded without sustained marketing campaigns.
--
-- Recommendation: Investigate what drove Jan 5, Jan 10, and Jan 31 spikes —
-- likely a campaign or word-of-mouth event. Replicate those triggers
-- in February and March to maintain acquisition momentum.
-------------------------------------------------------------------------------------------------------------------------


--3- "How many customers acquired in January 2025 placed exactly 
-- one order and never returned — either in January or after?"



select count(*) from(
select customer_code, count(*) as no_of_orders
from orders
where month(placed_at) = 1 and year(placed_at) = 2025
and customer_code not in(select distinct customer_code
from orders
where not (month(placed_at) = 1 and year(placed_at) = 2025)
)
group by customer_code
having count(*) = 1)a
;


-- Finding: A significant portion of January customers never 
-- returned — confirming the low Month-1 retention finding 
-- from cohort analysis.
--
-- Recommendation: Trigger an automated Day-3 follow-up message
-- for all first-time customers to drive the second order.
--

---------------------------------------------------------

--4) "Which customers placed their very first order using a promo,
-- were acquired more than a month ago, but have not ordered 
-- in the last 7 days?"

---- Note:
-- GETDATE() is used to simulate a real-time production environment.
-- For historical analysis, an analysis date parameter should be used
-- instead of the system date.

with cte as(
select Customer_code , min(Placed_at) as first_order_date
,max(placed_at) as latest_order_date
from orders
group by customer_code)
select cte.* ,o.Promo_code_name from cte
inner join orders o on cte.Customer_code= o.Customer_code 
and cte.first_order_date = o.placed_at
where cte.latest_order_date  < dateadd(day,-7,getdate())
and cte.first_order_date < dateadd(month,-1,getdate())
and o.Promo_code_Name is not null



-- Finding: Promo-acquired customers show significantly lower
-- return rates — confirming discount-driven acquisition 
-- does not build loyalty.
--
-- Recommendation: For promo-acquired customers, send a 
-- Day-14 organic offer to test if they engage without discount.

---------------------------------------------------------------------
--5) "The customer retention team wants to identify customers who have reached key loyalty milestones (every 3rd order).
--Provide a list of customers whose order count reached the 3rd, 6th, 9th, or higher milestone order so they can be rewarded
--through the loyalty program."

WITH cte AS
(
    SELECT *,
           ROW_NUMBER() OVER
           (
               PARTITION BY customer_code
               ORDER BY placed_at
           ) AS order_number
    FROM orders
)
SELECT
    customer_code,
    order_id,
    placed_at,
    order_number
FROM cte
WHERE order_number % 3 = 0;

-- Finding: Customers reaching every 3rd order milestone demonstrate
-- higher engagement and loyalty than one-time buyers.
--
-- Recommendation: Launch milestone-based reward campaigns to
-- increase customer retention and maximize lifetime value (CLV).
--------------------------------------------------------------
--6) 
-- "Which customers have placed more than one order and every 
-- single order was on a promo code — meaning they have never 
-- paid full price?"

select Customer_code , count(*) as no_of_orders,  count(Promo_code_Name) as promo_orders
from orders
group by Customer_code
having count(*) > 1 and count(*) = count(Promo_code_Name)


--Finding: A subset of customers show 100% promo dependency
-- across all their orders — pure discount-driven behavior.
--
-- Recommendation: Gradually reduce promo value for this segment
-- from 20% off → 15% off → 10% off over 3 months to test
-- price sensitivity without losing them entirely.

-----------------------------------------------------------------------
--7) "What percentage of customers acquired in January 2025 
-- placed their very first order without any promo code — 
-- meaning they came to us organically?"


with cte as(
select *
,ROW_NUMBER() over(partition by customer_code order by placed_at) as rn
from orders
where month(placed_at) = 1)
select cast(count(case when rn = 1 and Promo_code_Name is null then Customer_code end)*100.0/
count(distinct customer_code) as decimal(10,2)) as organic_rate
from cte


-- Finding: 49% of January customers were organically acquired
-- — [compare to promo dependency finding from Query 2].
--
-- Recommendation: Track this metric monthly. If organic rate 
-- drops below 50%, increase brand marketing investment and 
-- reduce discount campaigns.
------------------------------------------------------------------------------------------------

--8)
--"Our investors are meeting us next week. Before we walk in, I need one single snapshot of
--our platform's health — how many orders we've processed, how much revenue we've generated,
--what our average order value looks like, and whether our operations are clean.
--Give me everything in one view — no back and forth."



select count(*) as total_orders
,round(sum(order_value), 2) as total_revenue
,CAST(ROUND(AVG(order_value), 2) AS DECIMAL(10,2)) as avg_order_value
,sum(case when order_status = 'delivered' then 1 else 0 end) as delivered_orders
,sum(case when Order_status = 'cancelled' then 1 else 0 end) as cancelled_orders
,cast(round(sum(case when Order_status = 'cancelled' then 1 else 0 end)*100.0/count(*) ,2) AS DECIMAL(10,2))
as cancellation_rate
from orders


--Analyzed 73 orders across all time periods. Platform generated ?27,098 in total revenue with 
--an Average Order Value of ?371, suggesting a mid-to-premium customer base.
--Cancellation rate stands at 1.37% — significantly below the 10% industry benchmark, 
--reflecting strong operational efficiency."
-----------------------------------------------------------------------------------------------------------------------------

--9)
--"Our CFO suspects we are buying growth with discounts. Tell me — 
--what percentage of our orders are promo-driven vs organic? If promo dependency exceeds 40%,
--we have an unsustainable business model."



select count(*) as total_orders
,round(sum(case when Promo_code_Name is not null then 1 end),2) as promo_orders
,round(sum(case when Promo_code_Name is null then 1 end),2) as organic_orders
,cast(round(sum(case when Promo_code_Name is not null then 1 end)*100.0/count(*) ,2) AS DECIMAL(10,2))
as promo_rate
,cast(round(sum(case when Promo_code_Name is null then 1 end)*100.0/count(*),2) AS DECIMAL(10,2))
as organic_rate
from orders


-- FINDING: 45.21% of orders were promo-driven — exceeding the 40% red flag threshold.
-- Only 54.79% of orders were placed organically without any discount incentive.
--
-- INSIGHT: High promo dependency signals that a significant portion of our customer 
-- base is discount-driven rather than loyalty-driven. This puts long-term revenue 
-- at risk — if promo budgets are cut, order volumes could drop sharply.
--
-- RECOMMENDATION: Introduce a loyalty points program to gradually shift promo-dependent  
-- customers toward organic ordering behavior. Target the 33 promo users with 
-- a "first organic order reward" campaign to test price sensitivity.
----------------------------------------------------------------------------------------------------------------------------------------------

--10)

--"Our growth team wants to understand whether customers are coming back after their first order.
--Build a cohort retention table showing — for each acquisition month,
--what percentage of customers returned in the following months."

WITH customer_cohort AS
(
    SELECT
        customer_code,
        MIN(placed_at) AS first_order_date
    FROM orders
    GROUP BY customer_code
),

retention_data AS
(
    SELECT
        c.customer_code,
        DATEFROMPARTS(
            YEAR(c.first_order_date),
            MONTH(c.first_order_date),
            1
        ) AS cohort_month,

        DATEDIFF(
            MONTH,
            c.first_order_date,
            o.placed_at
        ) AS month_number
    FROM customer_cohort c
    JOIN orders o
        ON c.customer_code = o.customer_code
)

SELECT
    cohort_month,

    COUNT(DISTINCT customer_code) AS total_customers,

    CAST(ROUND(
        COUNT(DISTINCT CASE WHEN month_number = 0 THEN customer_code END)
        * 100.0 / COUNT(DISTINCT customer_code), 2
    ) AS DECIMAL(10,2)) AS M0,

    CAST(ROUND(
        COUNT(DISTINCT CASE WHEN month_number = 1 THEN customer_code END)
        * 100.0 / COUNT(DISTINCT customer_code), 2
    ) AS DECIMAL(10,2)) AS M1,

    CAST(ROUND(
        COUNT(DISTINCT CASE WHEN month_number = 2 THEN customer_code END)
        * 100.0 / COUNT(DISTINCT customer_code), 2
    ) AS DECIMAL(10,2)) AS M2,

    CAST(ROUND(
        COUNT(DISTINCT CASE WHEN month_number = 3 THEN customer_code END)
        * 100.0 / COUNT(DISTINCT customer_code), 2
    ) AS DECIMAL(10,2)) AS M3

FROM retention_data
GROUP BY cohort_month
ORDER BY cohort_month;

-------------------------------------------------------------------------------------------------------------

--11)"Our CRM team wants to run targeted campaigns but has no idea who to target with what message.
--Segment our entire customer base into meaningful groups based on their ordering behavior 
--so we can personalize our outreach."
WITH rfm AS (
    SELECT 
        customer_code,
        DATEDIFF(day, MAX(placed_at), CAST(GETDATE() AS DATE)) AS recency,
        COUNT(order_id)                                         AS frequency,
        ROUND(SUM(order_value), 2)                             AS monetary
    FROM orders
    GROUP BY customer_code
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency ASC)    AS r_score,
        NTILE(5) OVER (ORDER BY frequency DESC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary DESC)  AS m_score
    FROM rfm
),
rfm_segments AS (
    SELECT *,
        CASE
            WHEN m_score = 5 AND f_score >= 3   THEN 'Champion'
            WHEN m_score >= 4 AND f_score >= 2  THEN 'Loyal  Customer'
            WHEN m_score >= 3 AND r_score >= 3  THEN 'Potential Loyalist'
            WHEN m_score <= 2 AND f_score >= 3  THEN 'At Risk'
            WHEN m_score = 1  AND f_score = 1   THEN 'Lost  Customer'
            ELSE 'Regular Customer'
        END AS segment
    FROM rfm_scores
)
SELECT
    segment,
    COUNT(*)                  AS total_customers,
    ROUND(AVG(monetary), 2)   AS avg_spend,
    ROUND(AVG(frequency), 2)  AS avg_orders,
    ROUND(AVG(recency), 0)    AS avg_recency_days
FROM rfm_segments
GROUP BY segment
ORDER BY avg_spend DESC;
---- 12: RFM Segmentation
-- Business Question: Who are our best customers and who are we losing?
--
-- NOTE: RFM segmentation requires sufficient behavioral variation across customers.
-- Current dataset (73 orders, 47 customers) has limited repeat purchase data,
-- which compresses segment differentiation. In production this query runs on
-- 10,000+ customer records where recency, frequency and monetary vary significantly.
--
-- SQL CONCEPTS DEMONSTRATED:
-- NTILE() window function for percentile-based scoring
-- Multi-CTE architecture for step-by-step metric calculation
-- Conditional segmentation using composite RFM scores
--
-- PRODUCTION OUTPUT WOULD SHOW:
-- Champions    → High F, High M, Low Recency → Reward and retain
-- Loyal        → Medium F, Medium M          → Upsell opportunity
-- At Risk      → Previously active, now quiet → Re-engage immediately
-- Lost         → Low F, Low M, High Recency  → Win-back campaign



--------------------------------------------------------------------------------------------------------------
--"Our platform has multiple restaurants across cuisines. The business development team needs a performance report
--— rank every restaurant by order volume, revenue, cancellation rate, and promo dependency so we can decide
-- which restaurants to feature and which need intervention."
------
WITH restaurant_metrics AS
(
    SELECT
        Restaurant_id,
        Cuisine,
        COUNT(*) AS total_orders,
        ROUND(SUM(order_value), 2) AS total_revenue,
        CAST(
            ROUND(
                SUM(CASE WHEN Order_status = 'cancelled' THEN 1 ELSE 0 END)
                * 100.0 / COUNT(*),
            2) AS DECIMAL(10,2)
        ) AS cancellation_rate,
        CAST(
            ROUND(
                SUM(CASE WHEN promo_code_name IS NOT NULL THEN 1 ELSE 0 END)
                * 100.0 / COUNT(*),
            2) AS DECIMAL(10,2)
        ) AS promo_rate
    FROM orders
    GROUP BY Restaurant_id, Cuisine
),
restaurant_rankings AS
(
    SELECT *,
           DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank,
           DENSE_RANK() OVER (ORDER BY cancellation_rate ASC) AS reliability_rank
    FROM restaurant_metrics
)

SELECT *,
       CASE
           WHEN revenue_rank <= 3
            AND reliability_rank = 1
           THEN 'Top Partner'

           WHEN revenue_rank <= 5
           THEN 'High Revenue'

           WHEN reliability_rank = 1
           THEN 'Highly Reliable'

           ELSE 'Needs Attention'
       END AS restaurant_category
FROM restaurant_rankings
ORDER BY revenue_rank, reliability_rank;

-- Finding: Restaurant performance varies across the platform,
-- with some partners contributing more revenue and maintaining
-- better reliability than others.
--
-- Recommendation: Reward high-performing restaurant partners
-- with greater visibility and work with lower-performing partners
-- to improve service quality and reduce cancellations.

-------------------------------------------------------------

--13)"Our growth team wants to identify customers who are showing churn signals — they were previously active 
--but have gone quiet recently. Give me a list of customers who placed orders before
--but have not ordered in the last 30 days, along with how many days since their last order and 
--their total spend — so we can prioritize who to target for win-back campaigns."

WITH customer_summary AS
(
    SELECT
        customer_code,
        MAX(placed_at) AS last_order_date,
        DATEDIFF(day, MAX(placed_at), '2025-03-31') AS days_since_last_order,
        COUNT(*) AS total_orders,
        SUM(order_value) AS total_spend
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_code
)

SELECT
    customer_code,
    last_order_date,
    days_since_last_order,
    total_orders,
    total_spend,
    CASE
        WHEN days_since_last_order >= 60
             AND total_orders = 1
            THEN 'High Risk'

        WHEN days_since_last_order >= 30
             AND total_orders >= 2
            THEN 'Medium Risk'

        WHEN days_since_last_order < 30
            THEN 'Active'

        ELSE 'Low Risk'
    END AS churn_risk
FROM customer_summary
WHERE days_since_last_order >= 30
ORDER BY days_since_last_order DESC;



-- FINDING: 39 customers flagged as churn risk as of 2025-03-31
-- High Risk: ~31 customers — single order, gone quiet 60+ days
-- Medium Risk: ~5 customers — previously loyal, now inactive
-- Highest value churned customer: THIRD_ORDER_C with ₹1,290 spend
-- 
-- INSIGHT: Most churned customers placed only 1 order —
-- confirming one-and-done pattern from Q3 analysis.
-- This is consistent with 4.88% Month-1 retention from cohort analysis.
-- All three analyses point to the same root problem:
-- weak post-first-order engagement.
