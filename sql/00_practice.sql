-- Week 1 practice: SQL basics on churn.db
-- Tip (DB Browser for SQLite): select ONE query with the mouse and press Ctrl+Enter to run only that query.

-- Q1: How many customers are there?
-- Expected: 7043
SELECT COUNT(*) AS total_customers
FROM customers;

-- Q2: How many customers left and how many stayed?
-- Expected: No 5209, Yes 1834
SELECT churn, COUNT(*) AS customers
FROM churn_labels
GROUP BY churn;

-- Q3: How many customers have an empty total_charges?
-- Expected: 12
SELECT COUNT(*) AS missing_total_charges
FROM contracts_billing
WHERE total_charges IS NULL;

-- Q4: Average monthly charge and longest tenure
-- Expected: about 64.13 and 72
SELECT ROUND(AVG(monthly_charges), 2) AS avg_monthly_charge,
       MAX(tenure_months) AS longest_tenure
FROM contracts_billing;

-- Q5: Churn rate by contract type
-- Expected: Month-to-month 43.4, One year 8.5, Two year 1.6
SELECT contract,
       COUNT(*) AS customers,
       ROUND(AVG(churn) * 100, 1) AS churn_rate_pct
FROM customer_features
GROUP BY contract
ORDER BY churn_rate_pct DESC;
-- Insight: Month-to-month customers churn far more than yearly contract customers.

-- Q6: Churn rate by payment method, highest first
-- Expected: Electronic check 42.3, Mailed check 23.5, Bank transfer 18.1, Credit card 18.0
SELECT payment_method,
       COUNT(*) AS customers,
       ROUND(AVG(churn) * 100, 1) AS churn_rate_pct
FROM customer_features
GROUP BY payment_method
ORDER BY churn_rate_pct DESC;
-- Insight: Electronic check customers churn the most.

-- Q7: Churn rate by internet service
-- Expected: Fiber optic 38.1, DSL 22.1, No 5.9
SELECT internet_service,
       COUNT(*) AS customers,
       ROUND(AVG(churn) * 100, 1) AS churn_rate_pct
FROM customer_features
GROUP BY internet_service
ORDER BY churn_rate_pct DESC;
-- Insight: Fiber optic customers churn more than DSL customers.

-- Q8: Churn rate for senior citizens vs others
-- Expected: 0 -> 25.1, 1 -> 30.9
SELECT senior_citizen,
       COUNT(*) AS customers,
       ROUND(AVG(churn) * 100, 1) AS churn_rate_pct
FROM customer_features
GROUP BY senior_citizen;
-- Insight: Senior citizens churn a little more than other customers.

-- Q9: Average monthly charge and tenure for customers who left vs stayed
-- Expected: churn 0 -> 59.67 and 38.3, churn 1 -> 76.78 and 15.4
SELECT churn,
       ROUND(AVG(monthly_charges), 2) AS avg_monthly_charge,
       ROUND(AVG(tenure_months), 1) AS avg_tenure_months
FROM customer_features
GROUP BY churn;
-- Insight: Customers who leave pay more per month and have a much shorter tenure.

-- Q10: JOIN practice: churn rate by tech support (services + churn_labels)
-- Expected: No 33.6, Yes 26.1, No internet service 5.9
SELECT s.tech_support,
       COUNT(*) AS customers,
       ROUND(AVG(CASE WHEN l.churn = 'Yes' THEN 1.0 ELSE 0 END) * 100, 1) AS churn_rate_pct
FROM services s
JOIN churn_labels l ON l.customer_id = s.customer_id
GROUP BY s.tech_support
ORDER BY churn_rate_pct DESC;
-- Insight: Customers without tech support churn more.
