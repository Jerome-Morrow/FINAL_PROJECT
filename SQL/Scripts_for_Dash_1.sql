
---Выручка текущий месяц  (тренд)
select 
	date_trunc('month',purchase_datetime) as dt,
	sum(total_price) as total
from sales2025 
group by dt

----Выручка  за год (тренд)

select 
	date_trunc('year',purchase_datetime)  as YEAR,
	sum(total_price) as total
from sales
group by YEAR



---Выручка по месяцам (BAR)
select 
	to_char (purchase_datetime,'YYYY-MM') as dt,
	sum(total_price) as total
from sales2025 
group by dt

---Средний чек---
select
	avg(total_price) as total
from sales2025
where total_price >0


---Средний чек динамика---
select 
	to_char (purchase_datetime,'YYYY-MM') as dt,
	avg(total_price) as total
from sales2025 
group by dt


---Кол-во заказов-----
select 
	date_trunc('month',purchase_datetime) as dt,
	count(*) as orders
from sales2025 
where total_price >0
group by dt



---Динамика выручки по категориям цен---

with PriceTable as (
	select 
		  distinct (product_id), 
		  price_per_item 
from sales2025 s),
  	Price_Segments as (
	select
		 percentile_disc (0.33)  within group (order by price_per_item  ) as Low,
		 percentile_disc (0.66)  within group (order by price_per_item  ) as Middle
from PriceTable)
 	select 
		  to_char (purchase_datetime,'YYYY-MM') as dt,
		  case
		  	when price_per_item <= (select low from Price_Segments) then 'Низкая'
		  	when price_per_item <= (select middle from Price_Segments) then 'Средняя'
		  	else 'Высокая'
		  end as Price_Type,
		  sum(total_price) as total
 from sales2025
 group by 1,2