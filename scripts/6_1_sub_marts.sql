-- 6.1 Lesson
-- Запросы для дочерних витрин
-- ***************************************************************

-- 6.1.1
-- Витрина 1 - для расчета дневных продуктовых метрик
SELECT
	-- измерения
	"date",
	region_name,
	trafic_source_name,
	
	-- меры
	-- общее количество хитов
	sum(total_hits) AS total_hits,
	
	-- общая сумма покупок
	sum(revenue_total) AS revenue_total,
	
	-- количество неотказных визитов
	sum(total_non_bounce_visits) AS total_non_bounce_visits,
	
	-- количество визитов с мобильных устройств
	sum(total_mobile_visits) AS total_mobile_visits,
	
	-- сумма покупок только для мобильных устройств
	sum(revenue_mobile) AS revenue_mobile,
	
	-- промежуточное состояние агрегации для расчета уникальных пользователей
	uniqState(user_id) AS users_state,
	
	-- промежуточное состояние агрегации для вычисления средней суммы покупок
	avgState(revenue_total) AS avg_revenue_state
	
FROM edu_gold.users_daily_master
GROUP BY "date", region_name, trafic_source_name;
-- ***************************************************************

-- 6.1.2
-- Витрина 2 - для расчета финансовых метрик за месяц
SELECT
	-- измерения
	toStartOfMonth("date") AS month,
	region_name,
	trafic_source_name,
	
	-- меры
	-- общая сумма покупок
	sum(revenue_total) AS revenue_total,
	
	-- сумма покупок только для мобильных устройств
	sum(revenue_mobile) AS revenue_mobile
	
FROM edu_gold.users_daily_master
GROUP BY toStartOfMonth("date"), region_name, trafic_source_name;
-- ***************************************************************

-- 6.1.3
-- Витрина 3 - для расчета метрик в разрезе источников трафика за месяц
SELECT
	-- измерения
	toStartOfMonth("date") AS month,
	region_name,
	trafic_source_name,
	
	-- меры
	-- промежуточное состояние агрегации для расчета уникальных пользователей
	uniqState(user_id) AS users_state,
	
	-- общее количество хитов
	sum(total_hits)
	
FROM edu_gold.users_daily_master
GROUP BY toStartOfMonth("date"), region_name, trafic_source_name;