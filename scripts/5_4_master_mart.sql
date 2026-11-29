-- 5.4 Lesson
-- Создание мастер-витрины
-- ***************************************************************

CREATE TABLE IF NOT EXISTS edu_gold.users_daily_master(
	-- Измерения
	"date"							Date	COMMENT 'Дата посещения', 
	user_id							UInt64	COMMENT 'Идентификатор пользователя',
	trafic_source_name				LowCardinality(String) COMMENT 'Источник трафика',
	region_name						LowCardinality(String) COMMENT 'Регион',
	-- Меры
	total_hits						UInt16	COMMENT 'Общее количество посещений',
	revenue_total					Decimal(18, 2)	COMMENT 'Общая сумма покупок',
	total_non_bounce_visits			UInt16	COMMENT 'Количество неотказных посещений',
	total_mobile_visits				UInt16	COMMENT 'Количество посещений с мобильного устройства',
	revenue_mobile					Decimal(18, 2)	COMMENT 'Сумма покупок с мобильного устройства',
	url_domains_list				Array(String) COMMENT 'Список доменов сайтов, на которых происходил просмотр',
	-- Служебные поля
	_calculated_time 				DateTime DEFAULT now() COMMENT 'Время расчета и записи строки'
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM("date")
ORDER BY ("date", trafic_source_name, region_name)
TTL "date" + INTERVAL 3 YEAR DELETE
COMMENT 'Ежедневная статистика по пользователям';

describe TABLE edu_gold.users_daily_master;
DROP TABLE edu_gold.users_daily_master;
