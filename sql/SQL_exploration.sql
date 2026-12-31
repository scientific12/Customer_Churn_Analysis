-- Week 3: churn exploration (24-30 Dec)

-- ===== Day 1 (24 Dec): basics and contract =====

-- Q1. What percentage of all customers churned?
SELECT round(100 * sum(CASE WHEN churn ="Yes" THEN 1 ELSE 0 END) / count(*),1)as churn_percentage 
from churn_labels ;
--Result : churn = 26.0
--Meaning : About 1 in 4 customers has Left 

-- Q2. Churn % by contract
SELECT b.contract, 
count(*) AS total ,
SUM(CASE WHEN c_l.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
round (100.0 * sum(CASE WHEN c_l.churn = "Yes" THEN 1 ELSE 0 END )/ count(*),1) as Churn_percentage
from contracts_billing as b
INNER JOIN churn_labels as c_l on b.customer_id = c_l.customer_id 
GROUP by b.contract;
--Result :Month-to-month 43.4%, One year 8.5%, Two year 1.6% --
-- Meaning: Customers on short contracts leave far more often.--

-- ===== Day 2 (25 Dec): payment =====

-- Q3. Churn % by payment method
SELECT b.payment_method ,
count(*) as total,
sum(CASE WHEN c_l.churn ="Yes" THEN 1 ELSE 0 END) as total_churn,
round(100.0 * sum (CASE WHEN c_l.churn = "Yes" THEN 1 ELSE 0 END)/count (*),1) AS churn_rate 
FROM contracts_billing as b
INNER JOIN churn_labels as c_l on b.customer_id = c_l.customer_id 
GROUP by b.payment_method 
order by payment_method DESC;
-- Result: Electronic check 42.3%, Mailed check 23.5%, Bank transfer 18.1%, Credit card 18.0%
-- Meaning: Electronic check users are the riskiest payment group

-- Q4. Churn % by paperless billing--
SELECT b.paperless_billing , 
count(*) as total,
sum(CASE WHEN c_l.churn ="Yes" THEN 1 ELSE 0 END) as total_churn ,
round(100.0 * sum (CASE WHEN c_l.churn ="Yes" THEN 1 ELSE 0 END )/ count(*) , 1) AS churn_rate
from contracts_billing as b 
INNER JOIN churn_labels as c_l on b.customer_id = c_l.customer_id 
GROUP by b.paperless_billing 
ORDER by b.paperless_billing DESC;
-- Result: Paperless Yes 26.9%, No 24.8%
-- Meaning: Paperless billing makes only a small difference.

-- ===== Day 3 (26 Dec): tenure =====

-- Q5. Churn % by tenure group
SELECT CASE
         WHEN tenure_months <=12 THEN "0-12"
			WHEN tenure_months <=24 THEN "13-24"
			WHEN tenure_months <= 48 THEN "25-48"
			ELSE "49+"
            END as tenure_group ,
count(*) as total ,
sum (churn) as churn_total ,
round(100 * sum (churn) / count(*) ,1) as tenure_percentage
from customer_features
GROUP by tenure_group
ORDER by tenure_group DESC;
-- Result: 0-12: 52.3%, 13-24: 36.5%, 25-48: 16.5%, 49+: 4.4% 
-- Meaning: New customers are the most likely to leave. 

-- Q6. Average tenure: churned (1) vs stayed (0)
SELECT churn,round(avg(tenure_months),1) as avg_tenure from customer_features 
GROUP by churn;
-- Result: Stayed 38.3 months, churned 15.4 months
-- Meaning: Churned customers had been with the company for much less time.

-- ===== Day 4 (27 Dec): services =====

-- Q7. Churn % by internet service --
SELECT s.internet_service,
count(*) as total,
sum(CASE WHEN c_l.churn  = "Yes" THEN 1 ELSE 0 END) as total_churn,
round(100.0 * sum(CASE WHEN c_l.churn = "Yes" THEN 1 ELSE 0 END)/count(*),1) as Churn_internet_percentage 
from services as s 
INNER JOIN churn_labels as c_l on s.customer_id = c_l.customer_id
GROUP by s.internet_service;
-- Result: Fiber optic 38.1%, DSL 22.1%, No internet 5.9%
-- Meaning: Fiber optic customers churn the most.

-- Q8. Churn % by tech support
SELECT s.tech_support ,
count(*) as total,
sum(CASE WHEN c_l.churn  = "Yes" THEN 1 ELSE 0 END) as total_churn,
round(100.0 * sum(CASE WHEN c_l.churn = "Yes" THEN 1 ELSE 0 END)/count(*),1) as Churn_tech_rate
FROM services as s 
INNER JOIN churn_labels as c_l on s.customer_id = c_l.customer_id
GROUP by s.tech_support;
-- Result: No support 33.6%, Support 26.1%, No internet 5.9%
-- Meaning: Customers without tech support churn more.

-- Q9. Churn % by online security
SELECT s.online_security ,
count(*) as total,
sum(CASE WHEN c_l.churn  = "Yes" THEN 1 ELSE 0 END) as total_churn,
round(100.0 * sum(CASE WHEN c_l.churn = "Yes" THEN 1 ELSE 0 END)/count(*),1) as Churn_tech_rate
FROM services as s 
INNER JOIN churn_labels as c_l on s.customer_id = c_l.customer_id
GROUP by s.online_security
ORDER by s.online_security;
-- Result: No security 32.2%, Security 29.7%, No internet 5.9%
-- Meaning: Online security makes a small difference.

-- Q10. Churn % by device protection
SELECT s.device_protection ,
count(*) as total,
sum(CASE WHEN c_l.churn  = "Yes" THEN 1 ELSE 0 END) as total_churn,
round(100.0 * sum(CASE WHEN c_l.churn = "Yes" THEN 1 ELSE 0 END)/count(*),1) as Churn_tech_rate
FROM services as s 
INNER JOIN churn_labels as c_l on s.customer_id = c_l.customer_id
GROUP by s.device_protection
ORDER by s.device_protection;
-- Result: No protection 31.8%, Protection 30.9%, No internet 5.9%
-- Meaning: Device protection makes very little difference.

-- ===== Day 5 (28 Dec): customer type =====

-- Q11. Churn % by senior citizen
SELECT t.senior_citizen,
       COUNT(*) AS total,
       SUM(CASE WHEN l.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
       ROUND(100.0 * SUM(CASE WHEN l.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS churn_pct
FROM customers AS t
INNER JOIN churn_labels AS l ON t.customer_id = l.customer_id
GROUP BY t.senior_citizen
ORDER BY churn_pct DESC;
-- Result: Senior 30.9%, Not senior 25.1%
-- Meaning: Senior citizens churn somewhat more.

-- Q12. Churn % by partner
SELECT t.partner,
       COUNT(*) AS total,
       SUM(CASE WHEN l.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
       ROUND(100.0 * SUM(CASE WHEN l.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS churn_pct
FROM customers AS t
INNER JOIN churn_labels AS l ON t.customer_id = l.customer_id
GROUP BY t.partner
ORDER BY churn_pct DESC;
-- Result: No partner 27.1%, Partner 25.0%
-- Meaning: Having a partner makes little difference.

-- Q13. Churn % by dependents
SELECT t.dependents,
       COUNT(*) AS total,
       SUM(CASE WHEN l.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
       ROUND(100.0 * SUM(CASE WHEN l.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS churn_pct
FROM customers AS t
INNER JOIN churn_labels AS l ON t.customer_id = l.customer_id
GROUP BY t.dependents
ORDER BY churn_pct DESC;
-- Result: No dependents 26.6%, Dependents 23.6%
-- Meaning: Customers with dependents churn slightly less.

-- ===== Day 6 (29 Dec): deeper analysis =====

-- Q14. Churn % by contract and internet service
SELECT contract, internet_service,
       COUNT(*) AS total,
       ROUND(100.0 * SUM(churn) / COUNT(*), 1) AS churn_pct
FROM customer_features
GROUP BY contract, internet_service
ORDER BY churn_pct DESC;
-- Result: Highest: Month-to-month + Fiber optic 62.5%. Lowest: Two year + DSL 0.6%
-- Meaning: Contract and internet service together show a very high-risk group.

-- Q15. Monthly revenue lost to churn
SELECT ROUND(SUM(monthly_charges), 2) AS monthly_revenue_lost
FROM customer_features
WHERE churn = 1;
-- Result: 140806.57 per month
-- Meaning: This is the monthly billing of the customers who left.

-- Q16. Average monthly charge: churned (1) vs stayed (0)
SELECT churn, ROUND(AVG(monthly_charges), 1) AS avg_charge
FROM customer_features
GROUP BY churn;
-- Result: Stayed 59.7, churned 76.8
-- Meaning: Churned customers paid more per month on average.

-- Q17. Which groups have churn above 30%?
SELECT contract, internet_service,
       COUNT(*) AS total,
       ROUND(100.0 * SUM(churn) / COUNT(*), 1) AS churn_prt
FROM customer_features
GROUP BY contract, internet_service
HAVING churn_prt > 30
ORDER BY churn_prt DESC;
-- Result: Month-to-month + Fiber optic 62.5%, Month-to-month + DSL 37.8%
-- Meaning: These two groups need retention action first.

-- ===== Subqueries =====

-- Q18. How many customers pay more than the average monthly charge?
SELECT count(*) as avg_montly__charge FROM contracts_billing
WHERE monthly_charges >
(SELECT avg(monthly_charges) FROM contracts_billing );
-- Result: 3679
-- Meaning: These customers pay more than the typical customer.

-- Q19. Churned customers in each contract type (IN)
SELECT contract , count(*) as churn_contract from contracts_billing 
WHERE customer_id IN (SELECT customer_id from churn_labels WHERE churn = "Yes")
GROUP by contract ;
-- Result: Month-to-month 1682, One year 124, Two year 28
-- Meaning: Most churned customers were month-to-month.

-- Q20. How many customers have churned? (EXISTS)
SELECT count(*) as churn_customer from customers as c
WHERE EXISTS (SELECT churn FROM churn_labels as c_l
WHERE c.customer_id = c_l.customer_id AND churn = "Yes");
-- SELECT COUNT(*) AS churned
-- FROM customers AS c
-- WHERE EXISTS (SELECT 1 FROM churn_labels AS l
--               WHERE l.churn = 'Yes');

-- "Is there any row in churn_labels with churn = Yes?" The answer is always yes, so all 7043 customers are counted.

-- Q21. Customers paying above the average of their own contract (correlated) 
SELECT contract , count(*) as above_avg
FROM contracts_billing as b
where monthly_charges >(SELECT avg(monthly_charges) FROM contracts_billing
WHERE contract = b.contract )
GROUP BY contract;

-- ===== Constraints (practice tables, real data is not changed) =====

DROP TABLE if EXISTS demo_customer;

-- Q22. PRIMARY KEY, NOT NULL, UNIQUE, CHECK, DEFAULT
CREATE TABLE demo_customer (
id INT PRIMARY KEY ,
email TEXT NOT NULL UNIQUE,
age int CHECK(age >= 18),
status TEXT DEFAULT "Active" );

INSERT INTO demo_customer (id, email, age) 
VALUES(1, "a@test.com",19 );

INSERT INTO demo_customer (id, email, age) 
VALUES(2 , "a@test.com", 20) ; -- UNIQUE 

INSERT INTO demo_customer (id, email, age) 
VALUES (3, "c@test", 17); -- CHECK

INSERT INTO demo_customer (id, email, age) 
VALUES(4, NULL, 23);  -- NOT NULL

SELECT * from demo_customer;

DROP TABLE if EXISTS demo_bill;

-- Q23. FOREIGN KEY
CREATE TABLE demo_bill (
    bill_id     INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    amount      REAL CHECK (amount > 0),
    FOREIGN KEY (customer_id) REFERENCES demo_customer(id)
);

INSERT INTO demo_bill (bill_id, customer_id, amount)
VALUES (1, 1, 500);

SELECT * FROM demo_bill;

DROP TABLE demo_bill ;
DROP TABLE  demo_customer ;

-- Q24. LEFT JOIN: find customers with no churn label
SELECT count(*) as missing 
FROM customers as c 
LEFT JOIN churn_labels as c_l on c.customer_id= c_l.customer_id
WHERE c_l.customer_id IS NULL;
-- Result: 0
-- Meaning: Every customer has a churn label.