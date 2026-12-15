SELECT
c.code AS currency_code,
c.name AS currency_name,
mi.index_code,
mi.trade_date,
mi.index_value,
cmi.relation_type
FROM currency_market_index AS cmi
JOIN currency AS c
ON c.currency_id = cmi.currency_id
JOIN market_index AS mi
ON mi.market_index_id = cmi.market_index_id
ORDER BY c.code ASC, mi.index_code ASC, mi.trade_date DESC;