SELECT
r.short_name AS regulator_short_name,
inf.inflation_id,
inf.period_date,
inf.period_type,
inf.inflation_value
FROM inflation AS inf
JOIN regulator AS r
ON r.regulator_id = inf.regulator_id
ORDER BY inf.period_date DESC, r.short_name ASC, inf.inflation_id ASC;