-- 5.4 Lesson
-- Создание мастер-витрины
-- ***************************************************************

CREATE TABLE IF NOT EXISTS edu_gold.users_daily_master(
	-- Измерения
	"date"							Date	COMMENT 'Дата посещения', 
	user_id							UInt64	COMMENT 'Идентификатор пользователя',
	trafic_source					String	COMMENT 'Источник трафика',
	region							LowCardinality(String) COMMENT 'Регион',
	-- Меры
	total_hits						UInt16	COMMENT 'Общее количество посещений',
	total_purchase_amount			UInt32	COMMENT 'Общая сумма покупок',
	total_non_bounce_visits			UInt16	COMMENT 'Количество неотказных посещений',
	total_mobile_visits				UInt16	COMMENT 'Количество посещений с мобильного устройства',
	total_mobile_purchase_amount	UInt32	COMMENT 'Сумма покупок с мобильного устройства',
	url_domains_list				Array(String) COMMENT 'Список доменов сайтов, на которых происходил просмотр',
	-- Служебные поля
	_calculated_time 				DateTime DEFAULT now() COMMENT 'Время расчета и записи строки'
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM("date")
ORDER BY ("date", user_id, region, trafic_source)
TTL "date" + INTERVAL 3 YEAR DELETE
COMMENT 'Ежедневная статистика по пользователям';

describe TABLE edu_gold.users_daily_master;

