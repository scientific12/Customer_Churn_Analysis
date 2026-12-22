-- Q1. Show customer_id, gender and senior_citizen for the first 5 customers --
select customer_id, gender, senior_citizen from customers
limit 5;

-- Q2. How many female customers are there? --
select count(*) from customers
where gender = "Female";

-- Q3. How many senior citizens are there?--
select count(*) from customers
where senior_citizen =1;

-- Q4. How many customers have a Two year contract and monthly charges above 70?--
select count(*) from customer_features where contract ="Two year" and monthly_charges > 70;

-- Q5. How many customers have tenure between 12 and 24 months?--
select count(*) from contracts_billing 
where tenure_months BETWEEN 12 and 24;

-- Q6. How many customers pay by any kind of check?--
select count(*) from contracts_billing 
where payment_method like "%check%";

-- Q7. How many customers have an empty total_charges?--
select count(*) from contracts_billing 
WHERE total_charges is NULL;

-- Q8. What payment methods exist?--
select DISTINCT(payment_method) from contracts_billing;

-- Q9. How many different internet service types are there?--
select DISTINCT(internet_service) from customer_features;

-- Q10. Show the 3 customers with the highest monthly charges --
select customer_id,monthly_charges from contracts_billing
order by monthly_charges DESC
limit 3;

-- Q11. Show 3 customers with the lowest tenure, using customer_id as the tie-breaker.--
select customer_id,tenure_months from contracts_billing 
order by tenure_months ASC
limit 3;

-- Q12. Find the average, minimum and maximum monthly charge.--
SELECT ROUND(AVG(monthly_charges), 2) AS avg_charge,
       MIN(monthly_charges) AS min_charge,
       MAX(monthly_charges) AS max_charge
FROM contracts_billing;

-- Q13. How many customers are in each contract type?--
select contract , count(*) as total_customer from contracts_billing 
group by contract;

-- Q14. What is the average tenure for each contract type?--
select  round(avg(tenure_months),1) as avg_customer , contract from contracts_billing
group by contract;

-- Q15. Which payment methods have more than 1500 customers?--
select  payment_method ,count(*) as total_customer from contracts_billing 
group by payment_method
having total_customer > 1500;

--Q16. How many customers churned and how many stayed?--
select count(*) as churn_customer , churn from churn_labels
GROUP by churn;

-- Q17. Compare SUM and COUNT on total_charges--
select round(SUM(total_charges) , 2) AS TOTAL_REVENUE ,
count(total_charges)AS COUNT_ROW  FROM contracts_billing;

-- Q18. Show customer id, gender and churn outcome together.
SELECT 	c.customer_id, c.gender, c_l.churn from customers as c
INNER JOIN churn_labels as c_l on c.customer_id = c_l.customer_id
limit 3
;

-- Q19. How many customers churned in each contract type?--
select c_b.contract , count(*) as churn_customer from  contracts_billing as c_b INNER JOIN churn_labels as c_l
on c_l. customer_id = c_b.customer_id
where churn = "Yes"
GROUP by c_b.contract;

-- Q20. What is the average monthly charge for each internet service type?--
SELECT s.internet_service,
       ROUND(AVG(b.monthly_charges), 2) AS avg_charge
FROM services AS s
INNER JOIN contracts_billing AS b
  ON s.customer_id = b.customer_id
GROUP BY s.internet_service
ORDER BY avg_charge DESC;

-- Q21. Join all 4 tables: how many Fiber optic customers churned --
SELECT COUNT(*) as Fiber_optic_customer
FROM customers AS c
INNER JOIN services AS s ON c.customer_id = s.customer_id
INNER JOIN contracts_billing AS b ON c.customer_id = b.customer_id
INNER JOIN churn_labels AS ch ON c.customer_id = ch.customer_id
WHERE s.internet_service = 'Fiber optic'
  AND ch.churn = 'Yes';
  
 --Q22. What percentage of customers without tech support churned? --
SELECT round (100 * sum(case WHEN churn = "Yes" THEN 1 ELSE 0 END)/ count(*),1) as percentage
FROM services AS s INNER JOIN churn_labels AS c_l on s.customer_id = c_l.customer_id
WHERE s.tech_support = "No";

-- Q23. Use a LEFT JOIN to find customers that have no churn label.--
SELECT count(*) as NO_churn_label FROM customers as c 
LEFT JOIN  churn_labels as c_l on c.customer_id = c_l.customer_id
WHERE c.customer_id IS NULL;

-- Q24. How many customers pay more than the average monthly charge?--
SELECT COUNT(*) AS AVG_CHARGE
FROM contracts_billing
WHERE monthly_charges > (SELECT AVG(monthly_charges) FROM contracts_billing);

-- Q25. How many customers have tenure above the average tenure? --
SELECT COUNT(*) AS AVG_TENURE
FROM contracts_billing
WHERE tenure_months > (SELECT AVG(tenure_months) FROM contracts_billing);

-- Q26. For each contract type, show total customers, churned customers and churn percentage--
WITH contract_churn AS (
    SELECT b.contract,
           COUNT(*) AS total,
           SUM(CASE WHEN ch.churn = 'Yes' THEN 1 ELSE 0 END) AS churned
    FROM contracts_billing AS b
    INNER JOIN churn_labels AS ch
      ON b.customer_id = ch.customer_id
    GROUP BY b.contract
)
SELECT contract, total, churned,
       ROUND(100.0 * churned / total, 1) AS churn_pct
FROM contract_churn
ORDER BY churn_pct DESC;

-- Q27. Rank customers by monthly charge (highest first) and show the top 5.--
SELECT customer_id, monthly_charges,
       RANK() OVER (ORDER BY monthly_charges DESC) AS charge_rank
FROM contracts_billing
LIMIT 5;

-- Q28. Number the customers with ROW_NUMBER--
SELECT customer_id, monthly_charges,
       ROW_NUMBER() OVER (ORDER BY monthly_charges DESC, customer_id) AS rn
FROM contracts_billing
LIMIT 5;

--Q29. Find the highest-paying customer within each contract type.--
SELECT contract, customer_id, monthly_charges, rk
FROM (
    SELECT contract, customer_id, monthly_charges,
           RANK() OVER (PARTITION BY contract ORDER BY monthly_charges DESC) AS rk
    FROM contracts_billing
)
WHERE rk = 1
ORDER BY contract;