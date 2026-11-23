-- 5.3 Lesson
-- Создание словарей
-- ***************************************************************

-- 5.3.1
-- Создание схемы для словарей
CREATE DATABASE IF NOT EXISTS edu_dicts
COMMENT 'Словари';
-- ***************************************************************

-- 5.3.2
-- Создание словаря для источников трафика
CREATE DICTIONARY IF NOT EXISTS edu_dicts.traffic_source (
	trafic_source_id Int8,
	trafic_source_type String,
	trafic_source_name String
)
PRIMARY KEY trafic_source_id
SOURCE(
	HTTP(
		URL 'https://huggingface.co/datasets/ivannatarov/clickhouse_course/raw/main/dictionaries/trafic_source.txt'
		FORMAT 'TSVWithNames'
	) 
)
LIFETIME(MIN 300 MAX 600)
LAYOUT(COMPLEX_KEY_HASHED())
COMMENT 'Источники траффика';
-- ***************************************************************
DROP DICTIONARY edu_dicts.region
-- 5.3.3
-- Создание словаря для регионов
CREATE DICTIONARY IF NOT EXISTS edu_dicts.region (
	region_id UInt32,
	federal_district String,
	region_name String,
	city_name String,
	settlement_type String
)
PRIMARY KEY region_id
SOURCE(
	HTTP(
		URL 'https://huggingface.co/datasets/ivannatarov/clickhouse_course/raw/main/dictionaries/regions.txt'
		FORMAT 'TSVWithNames'
	) 
)
LIFETIME(MIN 300 MAX 600)
LAYOUT(COMPLEX_KEY_HASHED())
COMMENT 'Регионы';
-- ***************************************************************

-- 5.3.4
-- Запрос на агрегацию данных, обогащенных справочными данными
SELECT
	event_date AS "date",
	user_id,
	dictGet('edu_dicts.traffic_source', 'trafic_source_name', argMax(traffic_source_id, event_date)) AS trafic_source,
	dictGet('edu_dicts.region', 'region_name', argMin(region_id, event_date)) AS region,
	count(*) AS total_hits,
	sum(param_price) AS total_purchase_amount,
	countIf(watch_id, is_not_bounce=1) AS total_non_bounce_visits,
	countIf(watch_id, is_mobile=1) AS total_mobile_visits,
	sumIf(param_price, is_mobile=1) AS total_mobile_purchase_amount,
	groupUniqArray(url_domain) AS url_domains_list
FROM edu_silver.ym_visits FINAL
GROUP BY 
	event_date, 
	user_id;

SELECT * FROM edu_dicts.traffic_source
SELECT * FROM edu_dicts.region
SELECT * FROM system.databases