create table zepto(
sku_id serial primary key,
category varchar(120),
name varchar(150)not null,
mrp numeric(8,2),
discountpercent numeric(5,2),
availablequantity integer,
discountedsellingprice numeric(8,2),
weightInGms integer,
outofstock boolean,
quantity integer
);

--DATA EXPLORATION

--counting rows
select count(*) from zepto;

--sample data
select * from zepto limit 10;

--null values
select * from zepto 
where name is null
or
category is null
or
mrp is null
or
discountpercent is null 
or
weightinGms is null 
or
availablequantity is null 
or
outofstock is null 
or 
quantity is null;

--different product categories
select distinct category 
from zepto order by category;

--products in stock vs out of stock
select count(outofstock),outofstock from zepto 
group by outofstock;

--product names present multiple times
select name,count(sku_id)as "number of SKUs"
from zepto
group by name
having count(sku_id)>1
order by count(sku_id) desc;

--DATA CLEANING

--products with price=0
select * from zepto where mrp=0 or discountedsellingprice=0;conversion 
delete from zepto where mrp=0;

--conversion of paise into rupees 
update zepto 
set mrp=mrp/100,
discountedsellingprice=discountedsellingprice/100;

select mrp,discountedsellingprice from zepto;

--INSIGHTS FROM THE DATA

--Find the top 10 best-value products based on the discount percentage.
select distinct name,mrp,discountpercent from zepto
order by discountpercent desc limit 10;

--What are the products with high mrp but outofstock.
select distinct name,mrp from zepto
where outofstock=true 
and mrp>300 
order by mrp desc;

--Calculate estimated revenue for each category.
select category,
sum(discountedsellingprice * availableQuantity)as total_revenue from zepto 
group by category 
order by total_revenue desc;

--Find all products where mrp is greater than 500 and discount is less than 10%.
select distinct name,mrp,discountpercent from zepto 
where mrp>500 and discountpercent<10
order by mrp desc,discountpercent desc;

--Identify the top 5 categories offering the highest average discount percentage.
select category,round(avg(discountpercent),2) as avg_discount from zepto
group by category 
order by avg_discount desc 
limit 5;

--Find the price per gram for products above 100g and sort by best value.
select distinct name,weightinGms,discountedsellingprice,
round(discountedsellingprice/weightinGms,2)as price_per_gram from zepto
where weightinGms>=100 
order by price_per_gram;

--Group the products into categories like Low,Medium,Bulk.
select distinct name,weightinGms,
 case when weightinGms<1000 then 'Low'
 when weightinGms<5000 then 'Medium'
 else 'Bulk'
 end as weight_category 
from zepto 
order by weightinGms desc;

--What is the total inventory weight per category.
select category,
sum(weightinGms * availablequantity)as total_weight from zepto
group by category
order by total_weight;

--Find all products whose mrp is greater than the average mrp of all products.
select distinct name,mrp from zepto
where mrp>(select avg(mrp) from zepto);

--Find all products whose discounted selling price is greater than the average discounted selling price of their respective category.
select distinct z1.name,z1.discountedsellingprice,z1.category from zepto z1
where z1.discountedsellingprice>
(select avg(z2.discountedsellingprice) from zepto z2
where z2.category=z1.category
); 

--Find the categories whose average discount percentage is greater than the overall average discount percentage of all products.
select category,round(avg(discountpercent),2) from zepto
group by category
having avg(discountpercent)> 
(select avg(discountpercent) from zepto);

--Find categories where the total available quantity is greater than the average total availability across all categories.
with category as(
select category,sum(availablequantity)as total_quantity from zepto 
group by category
)
select category,total_quantity from category where total_quantity>
(select avg(total_quantity) from category); 

--Find the top 3 most expensive products in each category.

with product_rnk as(
select name,category,discountpercent,
dense_rank() over(partition by category order by discountedsellingprice desc)as rnk from zepto
)
select * from product_rnk where rnk<=3;

--Display each product's name,category,discounted selling price,and its category-wise average selling price alongside it.

select name,category,discountedsellingprice,avg(discountedsellingprice)
over(partition by category) from zepto;














