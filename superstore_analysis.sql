---SUPERSTORE ANALYSIS--
--SECTION 1: SALES ANALYSIS--
--Q1. Total sales and profit by year--
select YEAR(order_Date) as order_year,
sum(sales) as total_sales,
sum(profit) as total_profit
from Orders
group by YEAR(Order_Date)
order by order_year

--Q2. Total sales by category--
select category,
sum(sales) as total_sales
from Orders
group by Category
order by total_sales desc;

---Q3. Total profit by sub-category--
select Sub_Category,
sum(profit) as total_profit
from Orders
group by Sub_Category
order by total_profit desc

--SECTION 2: CUSTOMER & ORDER ANALYSIS--

--Q4. Number of orders per customer--
select customer_id,COUNT(order_id) as order_count
from Orders
group by Customer_ID
order by order_count desc;	
--Q5. Average sales per order--
select 
avg(sales) as avg_sales
from Orders;
--SECTION 3: DATE FUNCTIONS--
--Q6. Sales by month--
select MONTH(order_date) as order_month,
sum(sales) as total_sales
from Orders
group by MONTH(Order_Date)
order by order_month;
--Q7. Orders placed in last 30 days--
select count(*) as recent_orders
from Orders
WHERE DATEDIFF(DAY, Order_Date, GETDATE()) <= 30;

--SECTION 4: RETURNS & JOINS ANALYSIS--
--Q8. How many orders were returned?--
select COUNT(distinct o.Order_ID) as returned_orders
from Orders o 
inner join returns$ r 
on o.Order_ID=r.[Order Id];

--Q9. Total orders vs returned orders--
select
COUNT(distinct o.Order_ID) as total_orders,
count(distinct r.[Order Id]) as returned_orders
from Orders o 
left join returns$ r 
on o.Order_ID=r.[Order Id];
--Q10. Return rate (% of orders returned)--
select count(distinct r.[Order Id])*100 / count(distinct o.order_id)
from orders o 
left join returns$ r 
on o.Order_ID=r.[Order Id]
--Q11. Returned orders by category--
select o.Category,COUNT(distinct o.Order_ID) as returned_orders
from Orders o 
inner join returns$ r 
on o.Order_ID=r.[Order Id]
group by o.Category
order by returned_orders ASC;
--Q12. Returned orders by sub-category--
select o.Sub_Category,count(distinct o.Order_ID) as returned_orders
from Orders o
inner join returns$ r 
on o.Order_ID=r.[Order Id]
group by o.Sub_Category
order by returned_orders DESC;
--Q13. Sales: returned vs non-returned orders--
select case 
when r.[order Id] is null then 'Not Returned' else 'Returned'
end as return_status,ROUND(sum(o.sales),2) as total_sales
from Orders o 
left join returns$ r 
on o.Order_ID=r.[Order Id]
group by case 
when r.[order Id] is null then 'Not Returned' else 'Returned' END;
--Q14. Profit impact of returns--
select case when
r.[Order Id] is null then 'Not Returned' else 'Returned'
end as return_status, ROUND(sum(o.profit),2) as total_profit
from Orders o 
left join returns$ r 
on o.Order_ID=r.[Order Id]
group by
CASE
when r.[Order Id] is null then 'Not Returned' else 'Returned' END;

--Q15. Top 5 products with highest return impact on profit--
select top 5 o.Product_Name,
sum(o.profit) as total_profit
from Orders o
inner join returns$ r 
on o.Order_ID= r.[Order Id]
group by o.Product_Name
order by total_profit;
--Q16. Categories with high sales but high returns--

SELECT  o.category,
COUNT(DISTINCT r.[Order Id]) AS returned_orders,
SUM(o.sales) AS total_sales
FROM orders o
LEFT JOIN returns$ r
ON o.order_id = r.[Order Id]
GROUP BY o.category
ORDER BY returned_orders DESC;

--Q17. Monthly trend of returned orders--
select FORMAT(o.Order_Date,'yyyy-MM') as order_month,
COUNT(distinct o.Order_ID) as returned_orders
from Orders o 
inner join returns$ r
on o.Order_ID=r.[Order Id]
group by FORMAT(o.Order_Date,'yyyy-MM')
order by order_month


--Q18. Month-over-Month Sales Growth
with monthly_sales as (
select FORMAT(order_Date, 'yyyy-MM') as order_month,
sum(sales) as monthly_sales
from Orders
group by FORMAT(Order_Date,'yyyy-MM')
)
select order_month,monthly_sales,monthly_sales
-LAG(monthly_sales) over(order by order_month) as mom_growth 
from monthly_sales
order by order_month
--Q19. Total number of unique customers--
select COUNT(distinct Customer_ID) as total_customers
from Orders
--Q20.Orders per customer----
select Customer_ID,
COUNT(distinct Order_ID) as total_orders
from Orders
group by Customer_ID
order by total_orders desc
