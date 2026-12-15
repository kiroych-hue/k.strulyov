SELECT
c.code AS currency_code,
er.rate_date,
er.rate_value,
LAG(er.rate_value) OVER (
PARTITION BY er.currency_id
ORDER BY er.rate_date ASC, er.exchange_rate_id ASC
) AS prev_rate_value,
er.rate_value - LAG(er.rate_value) OVER (
PARTITION BY er.currency_id
ORDER BY er.rate_date ASC, er.exchange_rate_id ASC
) AS rate_diff
FROM exchange_rate AS er
JOIN currency AS c
ON c.currency_id = er.currency_id
ORDER BY c.code ASC, er.rate_date DESC, er.exchange_rate_id DESC;