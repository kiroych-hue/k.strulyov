SELECT
c.currency_id,
c.code,
c.name,
COUNT(er.exchange_rate_id) AS rate_records_count,
ROUND(AVG(er.rate_value), 4) AS avg_rate_value,
MAX(er.rate_value) AS max_rate_value
FROM currency AS c
LEFT JOIN exchange_rate AS er
ON er.currency_id = c.currency_id
GROUP BY
c.currency_id,
c.code,
c.name
ORDER BY rate_records_count DESC, c.code ASC, c.currency_id ASC;