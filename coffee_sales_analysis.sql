-- COFFEE SHOP SALES ANALYSIS
-- DATASET: JAN TO JUN 2023
use coffee_shop_sales;
-- 1. DATA EXPLORATION AND PREPARATION
select * from coffee_shop_sales1;
DESC coffee_shop_sales1;

SELECT transaction_date
FROM coffee_shop_sales1
LIMIT 10;

-- Run these conversions only when the source columns are text.
update coffee_shop_sales1
set transaction_date= str_to_date(transaction_date,'%m/%d/%Y');

alter TABLE coffee_shop_sales1
modify column transaction_date DATE;

update coffee_shop_sales1
set transaction_time= str_to_date(transaction_time,'%H:%i:%s');

alter TABLE coffee_shop_sales1
modify column transaction_time time;

DESC coffee_shop_sales1;

-- Run only if the imported column has this BOM-prefixed name.
SELECT transaction_date
FROM coffee_shop_sales1
LIMIT 10;
alter TABLE coffee_shop_sales1
change COLUMN `ï»¿transaction_id`transaction_id INT;

-- 2. SELECTED-MONTH SALES ANALYSIS
-- Total sales for May
select sum(unit_price*transaction_qty)as Total_sales
from coffee_shop_sales1
where
month(transaction_date)=5; -- may month

-- 3. MONTH-OVER-MONTH ANALYSIS: APRIL AND MAY
-- Monthly sales and MoM percentage change

select
 Month(transaction_date) as months,
 round(sum(unit_price*transaction_qty)) as total_sales,
 (sum(unit_price*transaction_qty)-LAG(sum(unit_price*transaction_qty),1)
 over(order by month(transaction_date)))/LAG(sum(unit_price*transaction_qty),1)
 over(order by month(transaction_date))*100 as mom_increase_percentage
 from coffee_shop_sales1
 where month(transaction_date)in(4,5) -- for month of april and may
 group by
 month(transaction_date)
 order by
month(transaction_date);


-- total order by month
-- Total orders for March
select count(transaction_id) as total_orders
from coffee_shop_sales1
where month(transaction_date)=3; -- march month order


-- mom difference and mom growth
select
month(transaction_date) as month,
round(count(transaction_id)) as total_orders,
(count(transaction_id)-lag(count(transaction_id),1)
over(order by month(transaction_date)))/lag(count(transaction_id),1)
over(order by month(transaction_date))*100 as mom_increase_percentage
from coffee_shop_sales1
where
month(transaction_date) in(4,5) -- april may
group by month(transaction_date)
order by month(transaction_date);

-- total quantity sold in june
select sum(transaction_qty) as total_quantity_sold
from coffee_shop_sales1
where month(transaction_date)=6;

-- Monthly quantity and MoM percentage change: April and May
SELECT 
    MONTH(transaction_date) AS month,
    ROUND(SUM(transaction_qty)) AS total_quantity_sold,
    (SUM(transaction_qty) - LAG(SUM(transaction_qty), 1) 
    OVER (ORDER BY MONTH(transaction_date))) / LAG(SUM(transaction_qty), 1) 
    OVER (ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage
FROM 
    coffee_shop_sales1
WHERE 
    MONTH(transaction_date) IN (4, 5)   -- for April and May
GROUP BY 
    MONTH(transaction_date)
ORDER BY 
    MONTH(transaction_date);
    
    
-- 4. DAILY SALES ANALYSIS
-- Sales, quantity, and orders for 18 May 2023 
-- calender table-daily sales,quantity,total orders
select
sum(unit_price*transaction_qty)as total_sales,
sum(transaction_qty)as total_quantity,
count(transaction_id)as total_orders
from coffee_shop_sales1
where transaction_date="2023-05-18"; -- 18 may 2023
  
-- Same daily KPIs formatted in thousands (k)  
select concat(round(sum(unit_price*transaction_qty)/1000,1),'k')as total_sales,
concat(round(sum(transaction_qty)/1000,1),'k')as total_quantity,
concat(round(count(transaction_id)/1000,1),'k')as total_orders
from coffee_shop_sales1
where transaction_date="2023-05-18"; -- 18 may 2023

-- Average daily sales during May
select avg(total_sales) as average_sales
from (
select
sum(unit_price*transaction_qty) as total_sales
from coffee_shop_sales1
where month(transaction_date)=5 -- for may month
group by transaction_date )as internal_query;


-- daily sales for month selected
select
day(transaction_date)as day_of_month,
round(sum(unit_price*transaction_qty))as total_sales
from coffee_shop_sales1
where month(transaction_date)=5
group by day(transaction_date)
order by day(transaction_date);

-- Classify each May day relative to average daily sales
select 
day_of_month,
	case
    when total_sales>avg_sales then 'above average'
    when total_sales<avg_sales then 'below average'
    else 'average'
    end as sales_status,
total_sales
from 
(  select
        day(transaction_date) as day_of_month,
        sum(unit_price*transaction_qty)as total_sales,
        avg(sum(unit_price*transaction_qty)) over()as avg_sales
        from coffee_shop_sales1
        where month(transaction_date)=5
    group by 
	day(transaction_date) 
)as sales_data
        order by day_of_month;
        
        
 -- 5. WEEKDAY AND WEEKEND ANALYSIS
-- MySQL DAYOFWEEK(): Sunday = 1, Saturday = 7       
 -- sales by weekday/weenkend sun 1 mon 2        
 select
 case 
 when dayofweek(transaction_date)in(1,7)then 'weekend'
 else 'weekdays'
 end as day_type,
 round(sum(unit_price*transaction_qty))as total_sales
 from coffee_shop_sales1
 where month(transaction_date)=5
 group by 
 case 
 when dayofweek(transaction_date)in(1,7)then 'weekend'
 else 'weekdays'
 end;
 
  -- to get sales from monday to sunday for month of may
 SELECT 
    CASE 
        WHEN DAYOFWEEK(transaction_date) = 2 THEN 'Monday'
        WHEN DAYOFWEEK(transaction_date) = 3 THEN 'Tuesday'
        WHEN DAYOFWEEK(transaction_date) = 4 THEN 'Wednesday'
        WHEN DAYOFWEEK(transaction_date) = 5 THEN 'Thursday'
        WHEN DAYOFWEEK(transaction_date) = 6 THEN 'Friday'
        WHEN DAYOFWEEK(transaction_date) = 7 THEN 'Saturday'
        ELSE 'Sunday'
    END AS Day_of_Week,
    ROUND(SUM(unit_price * transaction_qty)) AS Total_Sales
FROM 
    coffee_shop_sales1
WHERE 
    MONTH(transaction_date) = 5-- Filter for May (month number 5)
GROUP BY 
    CASE 
        WHEN DAYOFWEEK(transaction_date) = 2 THEN 'Monday'
        WHEN DAYOFWEEK(transaction_date) = 3 THEN 'Tuesday'
        WHEN DAYOFWEEK(transaction_date) = 4 THEN 'Wednesday'
        WHEN DAYOFWEEK(transaction_date) = 5 THEN 'Thursday'
        WHEN DAYOFWEEK(transaction_date) = 6 THEN 'Friday'
        WHEN DAYOFWEEK(transaction_date) = 7 THEN 'Saturday'
        ELSE 'Sunday'
    END;

-- 6. STORE PERFORMANCE
-- Sales by store location in May
 select store_location,
 sum(unit_price*transaction_qty)as total_sales
 from coffee_shop_sales1
 where month(transaction_date)=5
 group by store_location
 order by sum(unit_price*transaction_qty) desc;
 
-- 7. PRODUCT PERFORMANCE
-- Sales by product category in May
 select product_category,
 round(sum(unit_price*transaction_qty))as total_sales
 from coffee_shop_sales1
 where month(transaction_date)=5
 group by product_category
 order by sum(unit_price*transaction_qty) desc
 ;
 
 -- top 10 product by sales in may
 select product_type,
 round(sum(unit_price*transaction_qty))as total_sales
 from coffee_shop_sales1
 where month(transaction_date)=5
 group by product_type
 order by sum(unit_price*transaction_qty) desc
 limit 10;
 
 -- 8. SELECTED DATE AND HOUR ANALYSIS
-- Third calendar day of May at 8 AM (not a weekday filter
 -- sales by day|hour
 select
  round(sum(unit_price*transaction_qty))as total_sales,
  sum(transaction_qty) as total_quantity,
  count(*) as total_orders
 from coffee_shop_sales1
 where dayofmonth(transaction_date)=3 -- for mon tue wed
 and hour(transaction_time)=8 -- filter for hour 8
 and month(transaction_date)=5 -- for may month
 ;

 -- 9. HOURLY SALES ANALYSIS
-- Sales by hour in May
 -- to get sales for all hours for month of may
 SELECT 
    HOUR(transaction_time) AS Hour_of_Day,
    ROUND(SUM(unit_price * transaction_qty)) AS Total_Sales
FROM 
    coffee_shop_sales1
WHERE 
    MONTH(transaction_date) = 5 -- Filter for May (month number 5)
GROUP BY 
    HOUR(transaction_time)
ORDER BY 
    HOUR(transaction_time);
    
    
