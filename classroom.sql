-- create table sales_store(
-- transaction_id varchar (15) ,  customer_id varchar(15) , customer_name varchar ( 50), customer_age int not null, 
-- gender varchar(15), product_id varchar(15) , product_name varchar (50) , product_category varchar(15),
-- quantiy int , prce float, 
-- payment_mode varchar (30) ,purchase_date date , time_of_purchase time , status varchar( 15)

-- );

-- CREATE TABLE sales_copy AS
-- SELECT * FROM sales_store1;


-- select * from  sales_store1;

-- --data cleaning-- 
-- step 1 - to check  for duplicates-- 

select transaction_id , count(*)
from sales_store1
group by transaction_id
having count(transaction_id) > 1;


WITH cte AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY transaction_id ORDER BY transaction_id) AS row_num
    FROM sales_store1
)
DELETE FROM sales_store1
WHERE transaction_id IN (
    SELECT transaction_id FROM cte WHERE row_num > 1
);

-- step 2 - correct of Headers-- 

select * from sales_store1

alter table sales_store1
change  prce price float;

-- step 3 - to check data_type

SHOW FULL COLUMNS FROM  sales_store1;

-- step 4 - To check null values.
 
--  to  check null count
SELECT
    (COUNT(*) - COUNT(transaction_id)) AS null_transaction_id_count,
	(COUNT(*) - COUNT(customer_name)) AS null_customer_name,
	(COUNT(*) - COUNT(customer_age)) AS null_customer_age,
        (COUNT(*) - COUNT(gender)) AS null_gender, 
        (COUNT(*) - COUNT(product_id)) AS null_product_id,
        (COUNT(*) - COUNT(product_name)) AS null_product_name,
        (COUNT(*) - COUNT(product_category)) AS null_product_category,
        (COUNT(*) - COUNT(price)) AS null_price,
        (COUNT(*) - COUNT(payment_mode)) AS null_payment_mode,
        (COUNT(*) - COUNT(time_of_purchase)) AS null_time_of_purchase,
        (COUNT(*) - COUNT(status)) AS null_status,
    (COUNT(*) - COUNT(quantity)) AS null_quantity_count,
    (COUNT(*) - COUNT(purchase_date)) AS null_date_count, -- Replace with actual column name
    (COUNT(*) - COUNT(customer_id)) AS null_customerid -- Replace with actual column name
FROM
    sales_store1;
    
--     treating null values

select * from sales_store1
where transaction_id is null
or customer_id is null
or customer_name IS NULL
OR customer_age IS NULL
or gender IS NULL
OR product_id IS NULL
or product_name IS NULL
OR product_category IS NULL
or quantity IS NULL
OR price IS NULL
or payment_mode IS NULL
OR purchase_date IS null
or time_of_purchase is null;

-- step 5 - data cleaning

select distinct gender
from sales_store1;

update sales_store1
set gender = 'M'
where gender = 'Male'

update sales_store1
set gender = 'F'
where gender = 'Female'

select distinct payment_mode
from sales_store1

update sales_store1
set payment_mode = 'Credit Card'
where payment_mode = 'CC'

-- DATA ANALYSIS-- 

-- # QUES 1 -  WHAT ARE THE TOP 5 MOST SELLING PRODUCTS BY QUANTITY?

select * from sales_store1
select distinct status
from sales;

select  product_name , SUM(quantity) as total_quantity_sold
from sales_store1
where status = 'delivered'
group by product_name
order by total_quantity_sold desc
limit 5;

-- BUISNESS PROBLEM - WE DON'T KNOW WHICH PRODUCTS ARE MOST IN DEMAND.

-- BUISNESS IMPACT - HELPS PRIORITIZE STOCK AND BOOST SALES THROUGH TARGETED PROMOTIONS.

-- # QUES 2 -  WHICH  PRODUCTS ARE MOST FREQUENTLY CANCELLED ?


select  product_name , count(*) as total_cancelled
from sales_store1
where status = 'cancelled'
group by product_name
order by total_cancelled desc
limit 5;

-- BUISNESS PROBLEM - FREQUENT CANCELLATIONS AFFECT REVENUE AND CUSTOMER TRUST.

-- BUISNESS IMPACT - IDENTIFY POOR-PERFORMING PRODUCTS TO IMPROVE QUALITY OR REMOVE FROM CATALOG.


-- QUES 3 - WHAT TIME OF THE DAY HAS THE HIGHEST NUMNER OF PURCHASE ?
SELECT * FROM sales_store1

SELECT
    CASE
        WHEN HOUR(time_of_purchase) BETWEEN 0 AND 5 THEN 'NIGHT'
        WHEN HOUR(time_of_purchase) BETWEEN 6 AND 11 THEN 'MORNING'
        WHEN HOUR(time_of_purchase) BETWEEN 12 AND 17 THEN 'AFTERNOON'
        WHEN HOUR(time_of_purchase) BETWEEN 18 AND 23 THEN 'EVENING'
    END AS time_of_day,
    COUNT(*) AS total_order
FROM
    sales_store1
GROUP BY
    time_of_day
ORDER BY
    total_order DESC; -- Added ORDER BY for a meaningful result set
            
--  BUISNESS PROBLEM SOLVED - FIND PEAK SALES TIMES.

--  BUISNESS IMPACT - OPTIMIZE STAFFING, PROMOTIONS, AND SERVER LOADS.

-- QUES 4 - WHO ARE THE TOP 5 HIGHHEST SPENDING CUSTOMERS?

SELECT * FROM sales_store1

SELECT
    customer_name,
    CONCAT('₹ ', FORMAT(SUM(price * quantity), 0)) AS total_spend -- Formats the number and prepends the Rupee symbol
FROM
    sales_store1
GROUP BY
    customer_name
ORDER BY
    SUM(price * quantity) DESC
LIMIT 5;
        --    C STANDS FOR CURRENCY BY DEF $ , 0 = NO DECIMEL PLACES  , N = NUMBER FORMAT , EN = IN (INDIAN CURRENCY SIGN)
--             
-- BUISNESS PROBLEM SOLVED - IDENTIFY VIP CUSTOMERS.

-- BUISNESS IMPACT - PERSONALIZED OFFERS, LOYALTY REWARDS, AND RETENTION.

-- QUES 5 - WHICH PRODUCT CATEGORIES GENERATE THE HIGHEST REVENUE?

SELECT * FROM sales_store1

select product_category, concat('₹', format(sum(price * quantity), )) as REVENUE
from sales_store1
group by product_category
order by sum(price * quantity) desc ;

-- BUISNESS PROBLEM SOLVED - IDENTIFY TOP-PERFORMING PRODUCT CATEGORIES.

-- BUISNESS IMPACT - REFINE PRODUCT STRATEGY, SUPPLY CHAIN, AND PROMOTION.
-- ALLOWING THE BUISNESS TO INVEST MORE IN HIGH-MARGIN OR HIGH-DEMAND CATEGORIES.


-- QUES 6 - WHAT IS THE RETURN/CANCELLATION RATE PER PRODUCT CATEGORY?

SELECT * FROM sales_store1
-- CANCELLATION
select product_category,
 concat(
 round(
 count(case when status = 'cancelled' then 1 end) *100.0/count(*), 2),' %') as cancelled_percentage
from sales_store1
group by product_category
order by cancelled_percentage desc;

-- RETURN

select product_category,
 concat(
 round(
 count(case when status = 'returned' then 1 end) *100.0/count(*), 2),' %') as returned_percentage
from sales_store1
group by product_category
order by returned_percentage desc;

-- BUISNESS PROBLEM SOLVED - MONITOR DISSATISFACTION TRENDS PER CATEGORY

-- BUISSNESS IMPACT - REDUCE RETURNS, IMPROVE PRODUCT DESCRIPTION/EXPECTATION.
-- HELPS IDENTIFY AND FIX PRODUCT OR LOGISTICS ISSUES.


-- QUES 7 - WHAT IS THE MOST PREFERRED PAYMENT MODE?

SELECT * FROM SALES_STORE1

select payment_mode, count(payment_mode) as total_count
from sales_store1
group by payment_mode
order by total_count desc;

-- BUSINESS PROBLEM SOLVED - KNOW WHICH PAYMENT OPTION CUSTOMERS PREFER.

-- BUSINESS IMPACT - STREAMLINE PAYMENT PROCESSING, PRIORITZE POPULAR MODE.


-- QUES 8 - HOW DOES AGE GROUP AFFECT PURCHASING BEHAVIOUR?

SELECT * FROM SALES_STORE1
-- SELECT 
--     MIN(customer_age),
--     MAX(customer_age)
-- FROM 
-- sales_store1;
SELECT
 CASE
        WHEN customer_age BETWEEN 18 AND 25 THEN '18-25'
        WHEN customer_age BETWEEN 26 AND 35 THEN '26-35'
        WHEN customer_age BETWEEN 36 AND 50 THEN '36-50'
        ELSE '51+'
    END AS customer_age_group, 
  concat('₹',
  format (sum(price*quantity), 'C0'))AS total_purchase_amount
FROM
    sales_store1
GROUP BY customer_age_group
order by total_purchase_amount DESC;

-- BUSINESS PROBLEM SOLVED - UNDERSTAND CUSTOMER DEMOGRAPHICS.

-- BUSINESS IMPACT - TARGETED MARKETING AND PRODUCT RECOMMENDATIONS BY AGE GROUP

-- QUES 9 - WHAT'S THE MONTHLY SALES TREND?
SELECT * FROM SALES_STORE1

SELECT
    MONTH(STR_TO_DATE(purchase_date, '%d/%m/%Y')) AS Month_no,
    DATE_FORMAT(STR_TO_DATE(purchase_date, '%d/%m/%Y'), '%b') AS Month_name,
    FORMAT(SUM(price * quantity), 0, 'en_IN') AS total_sales,
    SUM(quantity) AS total_quantity
FROM sales_store1
GROUP BY Month_no, Month_name
ORDER BY Month_no;

-- BUSINESS PROBLEM - SALES FLUCTUATIONS GO UNNOTICED.

-- BUSINESS IMPACT - PLAN INVENTORY AND MARKETING ACCORDING TO SEASONAL TRENDS.

-- QUES 10 - ARE CERTAIN GENDER BUYING MORE SPECIFIC PRODUCT CATEGORIES?
select * from sales_store1

select gender,product_category,count(product_category) as total_purchase
from sales_store1
group by gender,product_category
order by gender desc;

-- BUSINESS PROBLEM SOLVED - GENDER-BASED PRODUCT PREFERENCES.

-- BUSINESS IMPACT - PERSONALIZED ADS, GENDER-FOCUSED CAMPAIGNS.
