-- 5.5 Lesson
-- Загрузка данных в мастер-витрину по расписанию
-- ***************************************************************

CREATE MATERIALIZED VIEW IF NOT EXISTS edu_etl.mv_silver_to_gold_users_daily_master
REFRESH EVERY 30 MINUTE
APPEND TO edu_gold.users_daily_master
AS 
	SELECT
		event_date AS "date",
		user_id,
		dictGet('edu_dicts.traffic_source', 'trafic_source_name', argMax(traffic_source_id, event_date)) AS trafic_source_name,
		dictGet('edu_dicts.region', 'region_name', argMin(region_id, event_date)) AS region_name,
		count(*) AS total_hits,
		sum(param_price) AS revenue_total,
		countIf(watch_id, is_not_bounce=1) AS total_non_bounce_visits,
		countIf(watch_id, is_mobile=1) AS total_mobile_visits,
		sumIf(param_price, is_mobile=1) AS revenue_mobile,
		groupUniqArray(url_domain) AS url_domains_list
	FROM edu_silver.ym_visits FINAL
	WHERE event_date NOT IN (SELECT date FROM edu_gold.users_daily_master)
	GROUP BY 
		event_date, 
		user_id
;

SYSTEM REFRESH VIEW edu_etl.mv_silver_to_gold_users_daily_master

SELECT 
	"date",
	count(*) AS total_rows
FROM edu_gold.users_daily_master
GROUP BY "date";

Иван, привет!

5_5_loading_to_master_mart_final - sql-скрипт материализованного представления для загрузки по расписанию агрегированных данных в голд
5_5_hw_ch.png - cкриншот вывода запроса для проверки строк в мастер витрине
По условию задания: требование "Обновление должно происходить каждые полчаса" не согласуется с условием "Представление должно забирать только те данные, которых нет в Мастер-витрине. Для этого измените условие на отбор данных за период в агрегирующем запросе, используя данную конструкцию: WHERE event_date NOT IN (SELECT date FROM gold.{название_витрины})"
