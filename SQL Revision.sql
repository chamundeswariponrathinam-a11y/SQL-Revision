create database Amazon_Revision;
use Amazon_Revision;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL,
    city VARCHAR(30),
    age INT
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50) NOT NULL,
    category VARCHAR(30),
    price DECIMAL(10,2)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    amount DECIMAL(10,2),
    status VARCHAR(20),
    payment_mode VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

INSERT INTO Customers VALUES
(101,'Arun','Chennai',25),
(102,'Priya','Bangalore',28),
(103,'Karthik','Chennai',22),
(104,'Divya','Hyderabad',30),
(105,'Rahul','Mumbai',26),
(106,'Sneha','Bangalore',24);

INSERT INTO Products VALUES
(201,'Laptop','Electronics',55000),
(202,'Mobile','Electronics',25000),
(203,'Shoes','Fashion',3000),
(204,'Watch','Accessories',5000),
(205,'Headphones','Electronics',2000);

insert into Orders values
(1001,101,201,55000,'Delivered','UPI'),
(1002,102,202,25000,'Delivered','Card'),
(1003,101,203,3000,'Cancelled','UPI'),
(1004,103,204,5000,'Delivered','Cash'),
(1005,104,201,55000,'Pending','Card'),
(1006,105,205,2000,'Delivered','UPI'),
(1007,102,203,3000,'Delivered','Cash'),
(1008,106,202,25000,'Pending','UPI'),
(1009,103,205,2000,'Delivered','Card'),
(1010,101,202,25000,'Delivered','UPI');

-- select

select * from Customers;
select customer_name, city from Customers;
select distinct city from customers;

-- where

select customer_name, city from customers where city= "chennai";
select customer_name, age from customers where age> 25;
select order_id, amount from orders where amount between 2000 and 25000;
select order_id, status from orders where status="delivered" or status= "pending";
select *  from customers where customer_name like "A%";
select * from orders order by amount desc limit 3;

-- update and alter
insert into customers values 
(107,"chamu","chennai",27);
select * from customers;

SET SQL_SAFE_UPDATES = 0;
update customers set city = "Delhi" where customer_name="Rahul";
update orders set status= "Delivered" where order_id=1005;
alter table customers add Email varchar(50);
alter table customers modify city varchar(50);
rename table products to Amazon_products;

-- Aggregate function
select count(*) from orders;
select sum(amount) from orders;
select avg(amount) from orders;
select max(amount) as highest_amount, min(amount) as lowest_amount from orders;
select count(*) as delivered_order from orders where status="delivered";
 
 -- case&group by;
 
select order_id,amount, case 
when amount>=55000 then "High_value"
when amount>= 25000 then "Medium_value"
when amount>=2000 then "low_value"
else "Not Eligible"
End as order_category from orders;

select payment_mode, sum(amount) as Total_sales from orders 
group by payment_mode;
select status, count(*) as Total_orderstatus from orders group by status;
select payment_mode, sum(amount) as Total_sales from orders 
group by payment_mode having sum(amount)>20000;

-- Constraints

create table employee(
emp_id int primary key,
emp_name varchar(50) Not null,
Email varchar(50) unique,
age int check (age>18),
salary decimal(10,2),
city varchar(50)default ("chennai"));

drop table employee;

INSERT INTO Employee
VALUES
(1, 'Arun', 'arun@gmail.com', 25, 30000, 'Chennai'),
(2, 'Priya', 'priya@gmail.com', 28, 45000, 'Madurai'),
(3, 'Kumar', 'kumar@gmail.com', 30, 50000, 'Coimbatore'),
(4, 'Divya', 'divya@gmail.com', 24, 35000, 'Salem'),
(5, 'Ravi', 'ravi@gmail.com', 35, 60000, 'Trichy');

insert into employee 
(emp_id, emp_name, Email, age, salary)values
(6, 'Ravis', 'ravis@gmail.com', 35, 60000);

select* from employee;

-- joins

select c.customer_name, o.order_id from customers c 
inner join Orders o on c.customer_id = o.customer_id;
select c.customer_name, o.order_id from customers c 
left join Orders o on c.customer_id = o.customer_id;
select p.product_name, p.category from Products p 
inner join Orders o on p.product_id = o.product_id;
SELECT c.customer_name, p.product_name, o.amount
FROM Orders o
INNER JOIN Customers c ON o.customer_id = c.customer_id
INNER JOIN Amazon_Products p ON o.product_id = p.product_id;

select c.* from Customers c left join Orders o
on c.Customer_ID = o.Customer_ID where o.Order_ID is null;

-- subqueries

select * from orders where amount<
(select avg(amount) from orders);
select * from customers c where exists
(select 1 from Orders o where o.customer_id=c.customer_id);
select * from products where price<
(select avg(price) from products);
select * from orders where customer_id in
(select customer_id from customers where amount >30000);
select * from orders where amount=
(select max(amount) from Orders);


-- Windows function

select order_id, amount, row_number() 
over( order by amount desc) as row_num from orders;
select order_id, amount, rank()
over(order by amount desc) as order_rank from orders;
SELECT order_id, payment_mode, amount,
       RANK() OVER (
           PARTITION BY payment_mode
           ORDER BY amount DESC
       ) AS payment_mode_rank
FROM Orders;

select order_id, customer_id, product_id, amount, lag(amount)
over(order by order_id) as Previous_Order_Amount
from Orders;
select order_id, customer_id, product_id, amount, lead(amount)
over(order by order_id) as Previous_Order_Amount
from Orders;
select order_id, customer_id, product_id, amount, ntile(3)
over(order by amount) as sales_group from orders;
select *from orders o1 where amount=
(select max(o2.amount) as max_total from orders o2
WHERE o2.payment_mode = o1.payment_mode);

-- Subquery + Window Functions
select * from (select order_id, payment_mode, amount,
rank() over ( partition by payment_mode order by amount desc
) as order_rank from Orders) as ranked_orders where order_rank = 1;

select *from (select order_id,amount,row_number() over (order by amount desc) 
as row_num from Orders) as ranked_orders where row_num <= 2;

select order_id, amount, rank() over (order by amount desc ) as order_rank
from Orders where amount > ( select avg(amount) from Orders);

-- CTE (Common Table Expression)
with Payment_Sales as ( select payment_mode, sum(amount) as total_sales
from Orders group by payment_mode)
select * from Payment_Sales;

with Payment_Sales as ( select payment_mode, sum(amount) as total_sales
from Orders group by payment_mode)
select * from Payment_Sales where total_sales > 30000;

with Average_Sales as (select avg(amount) as avg_amount from Orders)
select o.order_id, o.amount, a.avg_amount from Orders o
cross join Average_Sales a where o.amount > a.avg_amount;







