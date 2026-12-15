select * from orders
where order_status in ('CLOSED','COMPLETE') and order_date = '2013-07-25 00:00:00';

select * from order_items;

with main_cte as(
select order_item_order_id, order_date, 
to_char(order_date, 'yyyy-mm') as order_month,
round(sum(order_item_subtotal)::numeric,2) as sub_total
from orders as ord inner join order_items as oi
on ord.order_id = oi.order_item_order_id
where order_status in ('CLOSED','COMPLETE')
group by order_item_order_id, order_date
order by order_item_order_id asc) select * from main_cte where order_month = '2013-07';

create table daily_prod_revenue as (
									select order_item_order_id, order_date, 
									to_char(order_date, 'yyyy-mm') as order_month,
									round(sum(order_item_subtotal)::numeric,2) as sub_total
									from orders as ord inner join order_items as oi
									on ord.order_id = oi.order_item_order_id
									where order_status in ('CLOSED','COMPLETE')
									group by order_item_order_id, order_date
								   )

select * from daily_prod_revenue;
select * from daily_prod_revenue where order_month = '2013-07';

select order_month, sum(sub_total) from daily_prod_revenue as dpr group by order_month order by 1;

select *, sum(sub_total) over(partition by order_month) as monthly_order_revenue from daily_prod_revenue as dpr order by 3; 
--will give rev on month

select *, sum(sub_total) over(partition by 1) as monthly_order_revenue from daily_prod_revenue as dpr order by 3; 
--will give total revenue

select *, rank() over(order by order_month) as rank_number from daily_prod_revenue as dpr; 
-- here we can see the diff 2013-07 got rank as 1 since date is same for 2013-08 it should have been 2 but it skipped and added as 565

select *,rank() over(order by order_item_order_id) as rank, 
dense_rank() over(order by order_month) as dense_rank from daily_prod_revenue as dpr;
--when we used dense_rank it continued with 2 instead of 565 here we are not suppose to use group by clause in windows functions

--now we cant directly use these rank functions in the where clause because order of execution would be from, where, select. so these colums will
--come in select clause we cant use so we can use CTE or CTAS or subquery to filter the data using the rank functions

with rank_cte as (select *,rank() over(order by order_item_order_id) as rank, 
dense_rank() over(order by order_month) as dense_rank from daily_prod_revenue as dpr
) select * from rank_cte 
where rank <= 10 and 
dense_rank = 1;
-- using CTE it is recommened way of doing it

-- below is using subquery its not recommened
select * from (select *,rank() over(order by order_item_order_id) as rank, 
dense_rank() over(order by order_month) as dense_rank from daily_prod_revenue as dpr) 
where rank <= 10 and 
dense_rank = 1;