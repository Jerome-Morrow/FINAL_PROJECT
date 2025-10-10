

--------------------Распределение выручки по  типу клиента (Новый/Уже в системе)---------------
WITH new_clients AS (
    SELECT
        Client_id,
        gender,
        DATE_TRUNC('month', purchase_datetime) AS month,
        total_price,
        CASE
            WHEN ROW_NUMBER() OVER (PARTITION BY Client_id ORDER BY purchase_datetime) = 1 THEN 'Новый'
            ELSE 'Уже в системе'
        END AS status
    FROM sales2025 
	---WHERE 1=1
	-- [[and {{purchase_datetime}}]]
	---[[and {{gender}}]]
    ORDER BY Client_id, purchase_datetime)
    SELECT  
	    month,
	    gender,
	    status,
	    SUM(total_price) AS total_revenue
	FROM new_clients 
	GROUP BY month, gender, status
	



-----------------------ARPU------------------------------------
SELECT 
	DATE_TRUNC('month', purchase_datetime) AS month,
	count (distinct (client_id)) as Unic_Clients,
	sum(total_price) as total_revenue,
	sum(total_price)/count (distinct (client_id)) as ARPU
FROM sales2025
WHERE total_price>0
-- [[and {{purchase_datetime}}]]
---[[and {{gender}}]]
group BY  month
    
    

-----------------------------LTV--------------------------------
WITH aov_table AS (
	 SELECT
		 DATE_TRUNC('month', purchase_datetime) AS month,
		 client_id,
		 COUNT(*) AS order_QTY,
		 ROUND(AVG(total_price), 2) AS AOV
	 FROM sales
	 WHERE total_price > 0
	 GROUP BY month, client_id
),
client_metrics AS (
	 SELECT
		 client_id,
		 MIN(month) AS first_purchase,
		 MAX(month) AS last_purchase,
		 COUNT(*) AS active_months
	 FROM aov_table
	 GROUP BY client_id
),
ltv_metrics AS (
	 SELECT
		 month,
		 cm.client_id,
		 aov,
		 order_qty,
		 CASE 
		    WHEN month = first_purchase THEN 0
		 ELSE 
		 (EXTRACT(DAY FROM (month - MIN(first_purchase) OVER (PARTITION BY cm.client_id))) / 30.0) END AS lt_months,
		 ROUND((SUM(order_qty) OVER (PARTITION BY cm.client_id) / COUNT(*) OVER (PARTITION BY cm.client_id)), 2) AS frequency
	 FROM aov_table a
	 JOIN client_metrics cm ON a.client_id = cm.client_id
),
final_ltv AS (
	 SELECT
		 month,
		 client_id,
		 aov,
		 order_qty,
		 lt_months,
		 frequency,
		 ROUND(aov * frequency * lt_months, 2) AS ltv  ------Расчет LTV = Средний чек × Частота покупок × Срок жизни клиента----
	 FROM ltv_metrics
)
	SELECT 
		 month,
		 AVG(lt_months) AS avg_lt,
		 AVG(ltv) AS avg_ltv,
		 AVG(aov) AS avg_aov,
		 AVG(frequency) AS avg_frequency
	FROM final_ltv
	GROUP BY month
	ORDER BY month;

























