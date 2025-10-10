
WITH sales_2023 AS (
    SELECT 
        *,
        extract(year from purchase_datetime) as year
    FROM sales
    WHERE extract(year from purchase_datetime) = 2023),  
BASE_TABLE as (
   select 
	    date(purchase_datetime) as dt,
	    client_id,
	    total_price,
	    max(date(purchase_datetime)) over () - date(purchase_datetime) as diffdays,
	    count (client_id) over (partition by client_id) 
   from sales_2023),
BASE_TABLE_2 as (
    select
	    client_id,
	    min (diffdays) as Recency,
	    count as Frequency,
	    sum(total_price) as Monetary
    from BASE_TABLE
    where count !=1  ----- Исключаем из анализа клиентов  которые купили 1 раз за 2023 год
    group by client_id,Frequency),
Segments_Limits as  (
     select
		percentile_disc (0.33)  within group (order by Recency) as R_33,
		percentile_disc (0.5)   within group (order by Recency) as R_50, 
		percentile_disc (0.66)  within group (order by Recency) as R_66, 
		percentile_disc (0.33)  within group (order by Frequency) as F_33,
		percentile_disc (0.5)   within group (order by Frequency) as F_50,
		percentile_disc (0.66)  within group (order by Frequency) as F_66,
		percentile_disc (0.33)  within group (order by Monetary) as M_33,
		percentile_disc (0.5)   within group (order by Monetary) as M_50,
		percentile_disc (0.66)  within group (order by Monetary) as M_66
from BASE_TABLE_2),
RFM_RATING as ( ----- Ранжирование  R-F-M
  select 
    client_id,
    Recency, Frequency, Monetary,
    case 
	when recency <= (select R_33 from Segments_Limits)  then 1 
	when recency <= (select R_66 from Segments_Limits)  then 2
	else 3
end as R_score,
case 
	when frequency <= (select F_33 from Segments_Limits) then 3 
	when frequency <= (select F_66 from Segments_Limits) then 2
	else 1
end as F_score,
case 
	when Monetary <= (select M_33 from Segments_Limits) then 3 
	when Monetary <= (select M_66 from Segments_Limits) then 2
	else 1
end as M_score 
from BASE_TABLE_2),
RFM_TABLE as (------------------------------------------------------------Присвоение  названий сегментам R-F-M
select 
 Client_id, 
 Recency, Frequency, Monetary,
 R_score, F_score,   M_score,
 concat_ws('-',R_score,F_score,M_score )  as R_F_M,
case ---------------------------------------------------------------------Названия  сегментов 
 when  concat_ws('-',R_score,F_score,M_score ) = '1-1-1' then 'VIP'
 when  concat_ws('-',R_score,F_score,M_score ) ='1-1-2' then 'Лояльные' 
 when  concat_ws('-',R_score,F_score,M_score ) ='1-1-3' then 'Лояльные'
 when  concat_ws('-',R_score,F_score,M_score ) ='1-2-1' then 'Перспективные'
 when  concat_ws('-',R_score,F_score,M_score ) ='1-2-2' then 'Перспективные'
 when  concat_ws('-',R_score,F_score,M_score ) ='1-2-3' then 'Перспективные'
 when  concat_ws('-',R_score,F_score,M_score ) ='1-3-1' then 'Новички'
 when  concat_ws('-',R_score,F_score,M_score ) ='1-3-2' then 'Новички'
 when  concat_ws('-',R_score,F_score,M_score ) ='1-3-3' then 'Новички'
 when  concat_ws('-',R_score,F_score,M_score ) ='2-1-1' then 'Обещающие'
 when  concat_ws('-',R_score,F_score,M_score ) ='2-1-2' then 'Обещающие'
 when  concat_ws('-',R_score,F_score,M_score ) ='2-1-3' then 'Обещающие'
 when  concat_ws('-',R_score,F_score,M_score ) ='2-2-1' then 'В зоне риска'
 when  concat_ws('-',R_score,F_score,M_score ) ='2-2-2' then 'В зоне риска'
 when  concat_ws('-',R_score,F_score,M_score ) ='2-2-3' then 'В зоне риска'
 when  concat_ws('-',R_score,F_score,M_score ) ='2-3-1' then 'Спящие'
 when  concat_ws('-',R_score,F_score,M_score ) ='2-3-2' then 'Спящие'
 when  concat_ws('-',R_score,F_score,M_score ) ='2-3-3' then 'Спящие'
 when  concat_ws('-',R_score,F_score,M_score ) ='3-1-1' then 'Уходящие'
 when  concat_ws('-',R_score,F_score,M_score ) ='3-1-2' then 'Уходящие'
 when  concat_ws('-',R_score,F_score,M_score ) ='3-1-3' then 'Уходящие'
 when  concat_ws('-',R_score,F_score,M_score ) ='3-2-1' then 'В зоне потери'
 when  concat_ws('-',R_score,F_score,M_score ) ='3-2-2' then 'В зоне потери'
 when  concat_ws('-',R_score,F_score,M_score ) ='3-2-3' then 'В зоне потери'
 when  concat_ws('-',R_score,F_score,M_score ) ='3-3-1' then 'Потерянные'
 when  concat_ws('-',R_score,F_score,M_score ) ='3-3-2' then 'Потерянные'
 when  concat_ws('-',R_score,F_score,M_score ) ='3-3-3' then 'Потерянные'
end as Client_type,
  case --------------------------------------------------------------------------Тип чека
  	when  M_score  = 1 then 'Высокий'
    when  M_score  = 2 then 'Средний'
    when  M_score  = 3 then 'Низкий'
  end as Check_Type
  from RFM_RATING
order by R_F_M)
select ----------------------------------Итоговая таблица  и  Агрегатция даных 
distinct R_F_M,  
min(Client_type) as Client_type,
min (Check_Type) as Check_Type,
count (Client_id) over W as Customers_Qty,
round ((count (Client_id) over W * 1.0/count (Client_id) over ()),3) * 100 as "%_Customers",
sum (monetary) over W as Money_Spent,
round ((sum (monetary) over W * 1.0/sum (monetary) over ()),3) * 100 as "%_Money_Spent",
round ((avg (monetary) over W),0) as AVG_Money_Spent,
round ((avg (recency) over W),0) as AVG_Days_since_Last_Visit
from RFM_TABLE
group by R_F_M ,Client_id,monetary,recency
window W as ( partition by R_F_M)



-------------------------------Круговая диаграмма------------------------
WITH sales_2023 AS (
    SELECT 
        *,
        extract(year from purchase_datetime) as year
    FROM sales
    WHERE extract(year from purchase_datetime) = 2023),  
BASE_TABLE as (
   select 
	    date(purchase_datetime) as dt,
	    client_id,
	    total_price,
	    max(date(purchase_datetime)) over () - date(purchase_datetime) as diffdays,
	    count (client_id) over (partition by client_id) 
   from sales_2023),
BASE_TABLE_2 as (
    select
	    client_id,
	    min (diffdays) as Recency,
	    count as Frequency,
	    sum(total_price) as Monetary
    from BASE_TABLE
    group by client_id,Frequency)
    select *,
    case 
    	when Frequency=1 then '1 per year' 
    	when Frequency>1 then 'more than 1 per year'
    end as status
    from BASE_TABLE_2






















