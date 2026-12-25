use e_commerce;

select * from customers;
select * from orderdetails;
select * from orders;
select * from products;

# MARKET SEGMENTATION ANALYSIS
# The top 3 cities with the highest number of customers.

select location , count(customer_id) from customers
group by location
order by count(customer_id) desc
limit 3;



# ANGAGEMENT DEPTH ANALYSIS
# The distribution of customers by the number of orders placed.

with cte as(
    select customer_id,count(order_id) as NumberOfOrders from orders
    group by customer_id
),
t1 as(
select 
NumberOfOrders,
count(customer_id) as CustomerCount,
 CASE
        WHEN NumberOfOrders = 1 THEN 'One-time buyer'
        WHEN NumberOfOrders BETWEEN 2 AND 4 THEN 'Occasional Shoppers'
        WHEN NumberOfOrders > 4 THEN 'Regular Customers'
        ELSE 'None'
    END AS CustomerSegment

from cte
group by
NumberOfOrders 
)
select NumberOfOrders,CustomerCount from t1 order by NumberOfOrders asc;




# PURCHASE HIGH-VALUE PRODUCTS
# Identify products where the average purchase quantity per order is 2 but with a high total revenue.

select product_id,avg(quantity) as AvgQuantity, sum(price_per_unit * quantity) as TotalRevenue
from OrderDetails
group by product_id
having AvgQuantity = 2;



# CATEGORY-wise CUSTOMER REACH
# The unique number of customers purchasing from it.

select category, count(distinct customer_id) as unique_customers from products p 
inner join orderdetails od on
p.product_id = od.product_id
inner join orders o on
o.order_id = od.order_id
group by category
order by unique_customers desc;





# SALES TREND ANALYSIS
# Analyzing the month-on-month percentage change in total sales.

WITH MonthlySales AS (
    SELECT 
        DATE_FORMAT(Order_Date, '%Y-%m') AS Month,
        SUM(Total_Amount) AS TotalSales
    FROM 
        Orders
    GROUP BY 
        Month
),
MonthlySalesWithLag AS (
    SELECT 
        Month,
        TotalSales,
        LAG(TotalSales, 1) OVER (ORDER BY Month) AS PreviousMonthSales
    FROM 
        MonthlySales
)
SELECT 
    Month,
    TotalSales,
    ROUND(((TotalSales - PreviousMonthSales) / PreviousMonthSales) * 100, 2) AS PercentChange
FROM 
    MonthlySalesWithLag;




# AVERAGE ORDER VALUE FLUCTUATION
# Average order value changes month-on-month.

WITH MonthlyOrderValues AS (
    SELECT 
        DATE_FORMAT(Order_Date, '%Y-%m') AS Month,
        AVG(total_amount) AS AvgOrderValue
    FROM Orders
    GROUP BY Month
)
SELECT Month,AvgOrderValue,
    ROUND(AvgOrderValue - LAG(AvgOrderValue) OVER (ORDER BY Month), 2) AS ChangeInValue
FROM MonthlyOrderValues
ORDER BY  ChangeInValue DESC;





# INVENTORY REFRESH RATE
# Products with the fastest turnover rates.

select product_id, count(order_id) as salesFrequency
from OrderDetails
group by product_id
order by salesFrequency desc limit 5;




# LOW ENGAGEMENT PRODUCTS
# Products purchased by less than 40% of the customer base.

select p.product_id,p. name, count(distinct c.customer_id) as UniqueCustomerCount 
from products p inner join orderdetails od
on p.product_id = od.product_id inner join orders o
on o.order_id = od.order_id inner join customers c
on c.customer_id = o.customer_id
group by product_id, name
having  UniqueCustomerCount < 40




# CUSTOMER ACQUISITION TRENDS
# The month-on-month growth rate in the customer base.

WITH cte AS (
    SELECT Customer_ID,
        MIN(Order_Date) AS FirstPurchaseDate
    FROM Orders
    GROUP BY Customer_ID
)
SELECT 
    DATE_FORMAT(FirstPurchaseDate, '%Y-%m') AS FirstPurchaseMonth,
    COUNT(distinct Customer_ID) AS TotalNewCustomers
FROM 
    cte
GROUP BY 
    FirstPurchaseMonth
ORDER BY 
    FirstPurchaseMonth ASC;
    
    
    
    
    
    
# PEAK SALES PERIOD IDENTIFICATION
# The months with the highest sales volume   

select DATE_FORMAT(Order_Date, '%Y-%m') as month, sum(total_amount) as TotalSales
from orders 
group by month 
order by TotalSales desc 
limit 3;
    
    
    





