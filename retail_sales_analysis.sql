


CREATE TABLE customer2(
transaction_id INT PRIMARY KEY,
date DATE,
month VARCHAR(50),
quarter VARCHAR(50),
year INT,
customer_id VARCHAR(50),
gender VARCHAR(50),
age INT,
age_group VARCHAR(50),
product_category VARCHAR(50),
quantity INT,
price_per_unit NUMERIC,
total_amount NUMERIC(10,2)
);

SELECT * FROM customer2


COPY customer2
FROM 'C:\tmp\retail_sales2.csv'
WITH(FORMAT csv, HEADER true, DELIMITER ',');


--Basic SQL business questions--


--Calculate total revenue.

SELECT SUM(total_amount) as total_revenue
FROM customer2

--Calculate total number of transactions.

SELECT COUNT(transaction_id) as total_transactions 
FROM customer2

--Calculate total units sold.

SELECT SUM(quantity) as total_units_sold 
FROM customer2

--Calculate average transaction value.

SELECT AVG(total_amount) as avg_trans_value 
FROM customer2

--Calculate average quantity per transaction.

SELECT AVG(quantity) FROM customer2

--Find the minimum and maximum transaction amount.

SELECT MAX(total_amount) as max_amount 
FROM customer2
SELECT MIN(total_amount) as min_amount 
FROM customer2

--Calculate total revenue by product category.

SELECT product_category,SUM(total_amount) 
FROM customer2 
GROUP BY product_category
ORDER BY sum DESC;

--Calculate transaction count by product category.

SELECT product_category,COUNT(transaction_id) 
FROM customer2 GROUP BY product_category                     

--Calculate total quantity sold by product category.

SELECT product_category, SUM(quantity) 
FROM customer2 
GROUP BY product_category

--Find the percentage contribution of each category to total revenue.

SELECT 
      product_category, 
	  SUM(total_amount),
      ROUND(
	  (SUM(total_amount)*100)/SUM(SUM(total_amount)) OVER(), 2)as percentage 
FROM customer2 
GROUP BY product_category
ORDER BY percentage DESC;


--Monthly and quarterly analysis--

--Calculate monthly revenue.

SELECT month, SUM(total_amount)as monthly_revenue 
FROM customer2 
GROUP BY month 
ORDER BY SUM(total_amount) DESC;

--Find the highest revenue month.

SELECT month, SUM(total_amount)as monthly_revenue 
FROM customer2 
GROUP BY month 
ORDER BY SUM(total_amount) DESC
LIMIT 1;

-- Find the lowest revenue month.

SELECT month, 
           SUM(total_amount)as monthly_revenue 
FROM customer2
GROUP BY month
ORDER BY SUM(total_amount) ASC
LIMIT 1;

-- Calculate quarterly revenue.

SELECT quarter,
             SUM(total_amount)
FROM customer2
GROUP BY quarter
Order by sum DESC;

-- Identify the top three revenue months.

SELECT month,
             SUM(total_amount)as monthly_revenue 
FROM customer2 
GROUP BY month 
ORDER BY SUM(total_amount) DESC
LIMIT 3;

-- Calculate revenue by category for each month.

SELECT product_category,month,
                SUM(total_amount)
FROM customer2
GROUP BY product_category,month


--Customer analysis--

-- Calculate revenue by gender.

SELECT gender,
          SUM(total_amount)
FROM customer2 
GROUP BY gender;

--Calculate transactions by gender.

SELECT gender, 
           COUNT(transaction_id)
FROM customer2
GROUP BY gender;

--Calculate revenue by age group.

SELECT age_group, 
             SUM(total_amount) 
FROM customer2
GROUP BY age_group
Order By sum DESC;

--Calculate average transaction amount by age group.

SELECT age_group, 
                AVG(total_amount) 
FROM customer2
GROUP BY age_group;

-- Find the age group with the highest revenue.

SELECT age_group,
               SUM(total_amount) as sum 
FROM customer2 
GROUP BY age_group 
ORDER BY sum DESC
LIMIT 1;

-- Calculate percentage of total revenue by age group.

SELECT age_group, 
               SUM(total_amount),
                ROUND((SUM(total_amount)*100)/SUM(SUM(total_amount)) OVER(), 2)as percentage
FROM customer2 
GROUP BY age_group
ORDER BY percentage DESC;

--Find the average age of customers for each product category.

SELECT product_category, 
                   AVG(age)
FROM customer2
GROUP BY product_category;


--Advanced SQL--

--Rank product categories by revenue

WITH ranked_product AS(
                       SELECT product_category,
SUM(total_amount) AS revenue,
ROW_NUMBER() OVER(ORDER BY SUM(total_amount)DESC) AS rn
FROM customer2
GROUP BY product_category)
                            SELECT product_category,revenue,rn
                            FROM ranked_product;

--Rank months by total revenue.

WITH ranked_month AS(
                       SELECT month,
SUM(total_amount) AS revenue,
ROW_NUMBER() OVER(ORDER BY SUM(total_amount)DESC) AS rn
FROM customer2
GROUP BY month)
                            SELECT revenue,month,rn
                            FROM ranked_month;

--Calculate running total of revenue over the months.

WITH monthly_revenue AS (
    SELECT month,
        SUM(total_amount) AS revenue
FROM customer2
GROUP BY month)
SELECT
    month,revenue,
SUM(revenue) OVER (ORDER BY month) AS running_total_revenue
FROM monthly_revenue
ORDER BY month;


--Find the top revenue-generating age group for each product category.

WITH ranked_age_group AS(
                       SELECT age_group,product_category,
SUM(total_amount) AS revenue,
ROW_NUMBER() OVER(PARTITION BY product_category ORDER BY SUM (total_amount)DESC) AS rn
FROM customer2
GROUP BY product_category,age_group)
                            SELECT product_category,age_group,revenue
                            FROM ranked_age_group
                            WHERE rn=1;


--Calculate the average transaction amount for each gender and product category combination.

SELECT gender,product_category
              AVG(total_amount) 
FROM customer2 
GROUP BY gender,product_category

--Identify transactions above the overall average transaction amount.

SELECT transaction_id,total_amount
FROM customer2
WHERE total_amount> (SELECT AVG(total_amount)FROM customer2);

--Use a window function to rank monthly revenue within each product category.

WITH ranked_month AS(
                       SELECT product_category,month,
SUM(total_amount) AS revenue,
ROW_NUMBER() OVER(Partition BY product_category ORDER BY month,SUM(total_amount)DESC) AS rn
FROM customer2
GROUP BY month,product_category)
                            SELECT product_category,month,revenue,rn
                            FROM ranked_month;