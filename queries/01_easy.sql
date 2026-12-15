SELECT
currency_id,
code,
name,
country,
is_active
FROM currency
WHERE is_active = TRUE
ORDER BY code ASC, currency_id ASC;