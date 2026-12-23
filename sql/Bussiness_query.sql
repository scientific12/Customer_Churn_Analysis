-- Business Related queries : 

-- QUERY 1: How many customers are in the customers table? --
SELECT count(*) from customers;
-- Result :7043--
-- Meaning :The database has 7,043 customers, one row each--

-- QUERY 2:How many male and female customers are there?--
SELECT gender,count(*)as total_customer from customers 
GROUP by gender;
-- Result : female :3451 and male: 3592--
--Meaning: 	Customers are split almost equally by gender--

-- QUERY 3:How many customers have churned and how many have stayed?--
SELECT churn,count(*) from churn_labels
GROUP by churn;
--Result : churn "no"= 5209 and "yes"= 1834--
-- Meaning :about 26% churned, so the data is imbalanced--

-- QUERY 4 :What is the average monthly charge?
SELECT ROUND(AVG(monthly_charges), 2) AS avg_monthly_charges
FROM contracts_billing;
--Result : avg_montly_charges = 64.13 --
--Meaning : The average customer pays about 64 per month --

--QUERY 5 : What contract types are available--
SELECT DISTINCT(contract) as contract_type from contracts_billing;
--Result : there are 3 type : Month-to-month , One year and two year
--Meaning : These are the contract options offered--

-- QUERY 6 :How many customers are in each contract type?--
SELECT count(*)as total_type ,contract 
from contracts_billing
GROUP by contract;
--Result: in month-to-month =3878 , One year=1465 and two year=1700 customer--
--Meaning :More than half of the customers are on flexible month-to-month contracts.

--Query 7 :Which payment method is used by the most customers?--
SELECT payment_method,  COUNT(*) AS TOTAL_CUSTOMER FROM contracts_billing
GROUP BY payment_method ;
--Result : In Bank transfer = 1937 , Credit card = 1975 , Electronic check =2088 and Mailed check = 1043
--Meaning :	Electronic check is the most popular payment method.

-- Query 8 :  How many customers use each internet service type?--
SELECT count(*) as total_customer , internet_service from services 
GROUP by internet_service;
--Result : DSL = 2313 , Fiber optic =3234 and no =1496-
--Meaning : Fiber optic is the most used internet service. 1,496 customers have no internet.

--QUERY 9 : How many customers have technical support?--
SELECT count(*) as total_customer, tech_support from services
GROUP by tech_support
HAVING tech_support= "Yes" ;
--Result : yes = 1583 --
-- Meaning : Another 3964 have internet but no tech support, and 1496 have no internet service.-

-- QUERY 10 : Which customers have monthly charges above 70?--
SELECT customer_id, monthly_charges
FROM contracts_billing
WHERE monthly_charges > 70
ORDER by monthly_charges DESC;
--Result : the list of customers above 70--
--Meaning :Nearly half of the customers (about 46%) pay more than 70 per month.

-- QUERY 11 :Which 10 customers have the highest monthly charges? --
SELECT customer_id, monthly_charges FROM contracts_billing 
WHERE monthly_charges > 70
ORDER by monthly_charges DESC
LIMIT 10;
--Result : the highest is 7286-BZRXY has montly_charge = 116.25 ...
--Meaning : here are the highest-paying customers, so losing them would hurt revenue the most.

-- QUERY 12 :What is the average tenure for each contract type?--
SELECT round(avg(tenure_months),2) as avg_tenure , contract from  contracts_billing
GROUP by contract;
-- Result: Month-to-month = 18.8, One year = 41.1, Two year = 55.5
-- Meaning: Longer contracts mean customers stay much longer.

-- QUERY 13: How many customers have churned in each contract type--
SELECT count(*) as Churn_customer , c_b.contract from contracts_billing as c_b 
INNER JOIN churn_labels as c_l on c_b.customer_id = c_l.customer_id
WHERE churn = "Yes"
GROUP by contract;
-- Result: Month-to-month = 1682, One year = 124, Two year = 28--
-- Meaning: Almost all churn (1682 of 1834) comes from month-to-month customers--

--QUERY 14 :Which customers have tenure greater than the average tenure
SELECT tenure_months, customer_id FROM contracts_billing WHERE tenure_months >
(SELECT avg(tenure_months) from contracts_billing)
ORDER by tenure_months DESC;
-- Result: 3344 customers (the average tenure is about 32.3 months)
-- Meaning: About 47% of customers have stayed longer than the average customer.
-- SELECT avg(tenure_months) from contracts_billing;

--QUERY 15 : Join customer details with their churn outcome--
SELECT c.customer_id,c.gender , c_l.churn from customers as c INNER join churn_labels as c_l
 on c.customer_id = c_l.customer_id
 LIMIT 20;
 -- Result: 20 sample rows showing customer_id, gender and churn --
-- Meaning: Joining on customer_id links each customer to their churn outcome --
 
 -- QUERY 16:  Join customer, service and billing information for a sample of customers
 SELECT c.customer_id , c.gender, s.internet_service, s.tech_support , b.contract, b.tenure_months , b.monthly_charges 
 from customers  as c INNER JOIN services as s on c.customer_id= s.customer_id
 INNER join contracts_billing as b on c.customer_id = b.customer_id
 LIMIT 20;
 -- Result: 20 rows, e.g. 7311-YNBIQ | Male | No | No internet service | Month-to-month | 10 | 21.31--
-- Meaning: Three tables combine into one view of each customer's profile, services and billing.--
 
 -- QUERY 17 :Rank customers by monthly charges using a window function.
 SELECT customer_id, monthly_charges ,
 rank() over(ORDER by monthly_charges DESC) as rank_charge
 from contracts_billing
 LIMIT 20
--Result: Rank 1 = 7286-BZRXY (116.25), Rank 2 = 4217-PLNUM (115.61), Rank 3 = 7459-AYRZX (115.30)
-- Meaning: RANK orders every customer by charge without removing rows. Customers with equal charges share a rank