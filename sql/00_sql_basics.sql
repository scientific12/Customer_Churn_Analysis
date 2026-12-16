-- Week 1: SQL basics practice (SELECT, WHERE, ORDER BY, DISTINCT, aggregates, GROUP BY)
-- Database: data/raw/churn.db
-- Tip (DB Browser for SQLite): select ONE query with the mouse and press Ctrl+Enter.

-- 1. See the first 10 rows of the customers table
SELECT * FROM customers LIMIT 10;

-- 2. Select only some columns
SELECT customer_id, gender, senior_citizen
FROM customers
LIMIT 5;

-- 3. How many customers are there? (expected: 7043)
SELECT COUNT(*) AS total_customers
FROM customers;

-- 4. How many senior citizens are there? (expected: 1146)
SELECT COUNT(*) AS senior_customers
FROM customers
WHERE senior_citizen = 1;

-- 5. How many customers have a month-to-month contract? (expected: 3878)
SELECT COUNT(*) AS month_to_month_customers
FROM contracts_billing
WHERE contract = 'Month-to-month';

-- 6. How many customers pay more than 100 per month? (expected: 413)
SELECT COUNT(*) AS high_bill_customers
FROM contracts_billing
WHERE monthly_charges > 100;

-- 7. Top 5 highest monthly charges (expected first row: 7286-BZRXY, 116.25)
SELECT customer_id, monthly_charges
FROM contracts_billing
ORDER BY monthly_charges DESC
LIMIT 5;

-- 8. List the different payment methods (expected: 4 rows)
SELECT DISTINCT payment_method
FROM contracts_billing;

-- 9. Average monthly charge, lowest and highest tenure
-- (expected: average 64.13, lowest 0, highest 72)
SELECT ROUND(AVG(monthly_charges), 2) AS avg_monthly_charge,
       MIN(tenure_months) AS lowest_tenure,
       MAX(tenure_months) AS highest_tenure
FROM contracts_billing;

-- 10. Number of customers in each contract type
-- (expected: Month-to-month 3878, One year 1465, Two year 1700)
SELECT contract, COUNT(*) AS customers
FROM contracts_billing
GROUP BY contract;

-- 11. How many customers left and how many stayed? (expected: No 5209, Yes 1834)
SELECT churn, COUNT(*) AS customers
FROM churn_labels
GROUP BY churn;

-- 12. Average monthly charge for each contract type
-- (expected: Month-to-month 64.23, One year 63.30, Two year 64.62)
SELECT contract, ROUND(AVG(monthly_charges), 2) AS avg_monthly_charge
FROM contracts_billing
GROUP BY contract;
