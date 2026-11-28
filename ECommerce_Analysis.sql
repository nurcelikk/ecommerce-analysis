-- =========================================
-- E-COMMERCE ANALYSIS
-- DATA QUALITY CHECKS
-- =========================================

-- 1. Customers table preview
select *
from customers
limit 10;


-- 2. Customer count and ID completeness
select count(*) as total_customer,
	   count(customer_id) as total_customer_id
	   from customers


select count(*) as total_orders,
       count(order_id) as total_order_id
	   from orders

-- 3. Duplicate Customer IDs

select customer_id,
	   count(*) as record_count
	   from customers
	   group by customer_id
	   having count(*)>1

-- There are no duplicate values in the customer_id column.

-- 4. NULL customer IDs

select
    count(*) as total_rows,
    count(customer_id) as customer_id_not_null
from customers;

select * 
    from customers
    where customer_id is null
 
-- There are no missing values in the customer_id column.

---- 1.Products table preview

select *
from products 
limit 10;

---2.Product count and ID completeness

select
count(*) as total_product,
count(product_id) as count_product_id
from products

---3. Duplicate product IDs

select product_id,
       count(*) as record_count
	   from products
	   group by product_id
	   having count(*)>1

-- There are no duplicate values in the product_id column.

--- 4. NULL product IDs

select 
      count(*) as total_rows,
      count(product_id) as product_id_not_null
      from products

select * 
      from products
      where product_id is null

-- There are no missing values in the product_id column.

-- 1. Orders table preview

select*
from orders
limit 10;

--2. Order count and ID completeness
select
     count(*) as total_orders,
     count(order_id) as total_order_id
     from orders

--3. Duplicate order IDs

select 
     order_id,
     count(*) as record_count
     from orders
     group by order_id
     having count(*)>1

-- There are no duplicate values in the order_id column.

--4. NULL order IDs	 

select 
      count(*) as total_rows,
      count(order_id) as order_id_not_null
      from orders

select * 
      from orders
      where order_id is null

-- There are no missing values in the order_id column.  

-- 1. Order items table preview

select*
from order_items
limit 10;

-- 2. Order items count and ID completeness

select 
      count(*) as total_order_items,
      count(order_id) AS total_order_id,
      count(product_id) AS total_product_id
from order_items;

--3. Duplicate Order_items

select
    order_id,
    product_id,
    count(*) AS record_count
from order_items
group by order_id, product_id
having count(*) > 1;


-- There are no duplicate combinations of order_id and product_id.

--4. NULL Order IDs ve Product IDs

select
      order_id,
      product_id
from order_items
where order_id is null or product_id is null;

-- There are no NULL values in the order_id or product_id columns.

-- Referential Integrity Check

select c.customer_id,
       o.customer_id
from orders o
left join customers as c 
       on c.customer_id=o.customer_id
where c.customer_id is null   

-- Referential integrity is maintained between the orders and customers tables.

select o.order_id,
       ot.order_id
from order_items as ot
left join orders as o 
       on o.order_id=ot.order_id
where o.order_id is null                   

-- Referential integrity is maintained between the order_items and orders tables.

select p.product_id,
       ot.product_id
from order_items ot
left join products as p 
       on p.product_id=ot.product_id
where p.product_id is null

-- Referential integrity is maintained between the order_items and products tables.

-- =========================================
-- DATA CLEANING
-- =========================================
-- No active data cleaning was required, as no issues were identified during the validation process.

-- Exploratory Data Analysis

-- Total Customer Count

select count(customer_id) as total_customers

from customers

-- Total Order Count

select count(order_id) as total_orders

from orders

-- Total Product Count

select count(product_id) as total_products

from products

-- Total Sales Revenue

select
      sum(p.unit_price*ot.quantity*(1-ot.discount)) as total_sales_income
from products p
left join order_items ot 
      on p.product_id=ot.product_id;

-- Best-Selling Product

select p.product_id,
       p.product_name as product_name,
       sum(ot.quantity) as total_quantity_sold
from products p 
join order_items ot on p.product_id=ot.product_id
group by 1,2
order by total_quantity_sold desc

-- Top Revenue-Generating Products

select p.product_id,
	 p.product_name,
	   sum(unit_price * quantity * (1 - discount)) as total_income
from products p
join order_items ot on p.product_id=ot.product_id
group by 1,2
order by total_income desc;

-- Highest-Spending Customers

select
    c.customer_id,
    sum(p.unit_price * ot.quantity * (1 - ot.discount)) as total_spending
from customers c
join orders o
    on c.customer_id = o.customer_id
join order_items ot
    on o.order_id = ot.order_id
join products p
    on ot.product_id = p.product_id
group by 1
order by total_spending desc;

-- Average Order Value per Customer

select c.customer_id,
	   round(
	   sum(p.unit_price*ot.quantity*(1-ot.discount))/count(distinct o.order_id)) as avg_orders
from customers c
join orders o 
		on c.customer_id=o.customer_id
join order_items ot
		on o.order_id=ot.order_id
join products p
	    on ot.product_id=p.product_id
group by 1

-- Repeat Customers

select c.customer_id,
		count(distinct o.order_id) as total_orders
from customers c
join orders o
		on c.customer_id=o.customer_id
group by 1
having count(distinct o.order_id)>1;

-- Repeat Customer Rate

select
    count(*) as repeat_customers,
    (select count(distinct customer_id)
     from customers) as total_customers,
    round(
        count(*) * 100.0 /
        (select count(distinct customer_id)
         from customers),
        2
    ) as repeat_customer_rate
from (
    select
        c.customer_id,
        count(distinct o.order_id) as total_orders
    from customers c
    join orders o
        on c.customer_id = o.customer_id
    group by 1
    having count(distinct o.order_id) > 1
) as repeat_customer_list;
    


-- Orders per Customer

select  c.customer_id,
		o.order_id,
		count(order_id) as order_count_per_customer
from customers c
join orders o 
    on c.customer_id=o.customer_id
group by 1,2

-- Customer Segmentation

-- One-Time, Repeat, and High-Value Customers

select  c.customer_id,
		o.order_id,
		count(o.order_id) as repeat_orders
		and (distinct o.order_id) as one_order
from customers c
join orders o 
    on c.customer_id=o.customer_id
group by 1,2
having count(order_id)>1

-- Product Analysis

-- Top 10 Best-Selling Products

select  p.product_name,
		sum(oi.quantity) as amount_of_product
from products p
join order_items oi
     on p.product_id=oi.product_id
group by 1
order by amount_of_product desc
limit 10

-- Product Revenue Analysis

-- Top Revenue-Generating Products
select p.product_id,
	   p.product_name,
	   round(
	   sum(p.unit_price*ot.quantity*(1-ot.discount)),2) as max_revenue
from products p
join order_items ot 
      on p.product_id=ot.product_id
group by 1,2
order by max_revenue desc

-- Monthly Sales Trend

-- Sales Growth Over Time

select  date_trunc('month',order_date),
        round(
		sum(p.unit_price*oi.quantity*(1-oi.discount)),2) as total_sales_income
from orders o
join order_items oi 
	on o.order_id=oi.order_id
join products p
	on p.product_id=oi.product_id
group by date_trunc('month',order_date)
order by date_trunc('month',order_date) desc

-- Month-over-Month (MoM) Sales Change

with monthly_sales as (
    select
        date_trunc('month', o.order_date) as month,
        round(
            sum(p.unit_price * oi.quantity * (1 - oi.discount)),
            2
        ) as total_sales_income
    from orders o
    join order_items oi
        on o.order_id = oi.order_id
    join products p
        on p.product_id = oi.product_id
    group by month
)

select
    month,
    total_sales_income,
    lag(total_sales_income) over (
        order by month
    ) as previous_month_sales,
    total_sales_income
        - lag(total_sales_income) over (
            order by month
        ) as sales_change
from monthly_sales
order by month; 

-- Sales Revenue Change by Discount Rate (%)

with discount_rate as (
    select
        oi.discount,
        round(
            sum(
                p.unit_price * oi.quantity * (1 - oi.discount)
            ),
            2
        ) as total_sales_income
    from order_items oi
    join products p
        on p.product_id = oi.product_id
    group by oi.discount
),

discount_comparison as (
    select
        discount,
        total_sales_income,
        lag(total_sales_income) over (
            order by discount
        ) as previous_discount_income
    from discount_rate
)

select
    discount,
    total_sales_income,
    previous_discount_income,

    round(
        total_sales_income - previous_discount_income,
        2
    ) as income_change,

    round(
        (
            total_sales_income - previous_discount_income
        )
        / nullif(previous_discount_income, 0)
        * 100,
        2
    ) as income_change_rate

from discount_comparison
order by discount;

-- Low-Revenue Products

with product_sales as(

    select  p.product_id,
            p.product_name,
            sum(oi.quantity) as total_units_sold,
            round(
                sum(p.unit_price * oi.quantity*(1-oi.discount)
            ),2 
) as total_income 
from products p 
join order_items oi
        on p.product_id = oi.product_id
    group by
        p.product_id,
        p.product_name
),
product_averages as(
    select
        avg(total_units_sold) as avg_units_sold,
        avg(total_income) as avg_total_income
from product_sales      
)
select ps.product_id,
       ps.product_name,
       ps.total_units_sold,
       ps.total_income,
       round(pa.avg_units_sold,2) as avg_units_sold,
       round(pa.avg_total_income,2) as avg_income,
       case
            when ps.total_units_sold>pa.avg_units_sold
            and ps.total_income<pa.avg_total_income 
            then 'high volume/ low revenue'
            else 'other'
        end as product_segment
from product_sales ps
cross join product_averages pa
order by
    ps.total_units_sold desc; 



-- Low-Quantity, High-Revenue Products

with product_sales as (

    select
        p.product_id,
        p.product_name,
        round(
            sum(
                p.unit_price * oi.quantity * (1 - oi.discount)
            ),
            2
        ) as total_income,
        sum(oi.quantity) as total_sales
    from products p
    join order_items oi
        on p.product_id = oi.product_id
    group by 1, 2
),

product_averages as (

    select
        avg(total_income) as avg_income,
        avg(total_sales) as avg_sales
    from product_sales
)

select
    ps.product_id,
    ps.product_name,
    ps.total_sales,
    ps.total_income,
    round(pa.avg_income, 2) as avg_income,
    round(pa.avg_sales, 2) as avg_sales,
    case
        when ps.total_sales < pa.avg_sales
             and ps.total_income > pa.avg_income
        then 'low volume / high revenue'
        else 'other'
    end as product_segment
from product_sales ps
cross join product_averages pa
order by
    ps.total_sales desc;

-- Products Contributing to 80% of Total Sales Revenue

with product_sales as (
    select
        p.product_id,
        p.product_name,
        round(
            sum(
                p.unit_price * oi.quantity * (1 - oi.discount)
            ),
            2
        ) as total_income
    from products p
    join order_items oi
        on p.product_id = oi.product_id
    group by 1, 2
),

total_income as (
    select
        sum(total_income) * 0.80 as pareto_income
    from product_sales
),

product_cumulative as (
    select
        ps.product_id,
        ps.product_name,
        ps.total_income,
        sum(ps.total_income) over (
            order by ps.total_income desc
        ) as kümülatif_toplam
    from product_sales ps
)

select
    pc.product_id,
    pc.product_name,
    pc.total_income,
    pc.kümülatif_toplam,
    ti.pareto_income
from product_cumulative pc
cross join total_income ti
where pc.kümülatif_toplam <= ti.pareto_income
order by pc.total_income desc;

-- Monthly Order Count and Average Order Value (AOV) Analysis

with order_amount as (
    select
        date_trunc('month', o.order_date) as month,
        count(distinct o.order_id) as order_count,
        round(
            sum(
                p.unit_price * oi.quantity * (1 - oi.discount)
            ),
            2
        ) as total_income
    from orders o
    join order_items oi
        on o.order_id = oi.order_id
    join products p
        on p.product_id = oi.product_id
    group by month
),

avg_order_value as (
    select
        month,
        order_count,
        total_income,
        round(
            total_income / order_count,
            2
        ) as aov
    from order_amount
),

aov_changes as (
    select
        month,
        order_count,
        total_income,
        aov,
        lag(aov) over (
            order by month
        ) as previous_aov,
        round(
            aov - lag(aov) over (
                order by month
            ),
            2
        ) as aov_change
    from avg_order_value
)

select
    month,
    order_count,
    total_income,
    aov,
    previous_aov,
    aov_change
from aov_changes
order by month;
                      
                   

-- Category Analysis

-- Top-Performing Product Categories
select p.category,
       round(
           sum(p.unit_price * ot.quantity * (1 - ot.discount)),
           2
       ) as max_revenue
from products p
join order_items ot
    on p.product_id = ot.product_id
group by 1
order by max_revenue desc;



















	  