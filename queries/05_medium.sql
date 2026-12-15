SELECT
r.short_name AS regulator_short_name,
kr.key_rate_id,
kr.regulator_id,
kr.decision_date,
kr.valid_period,
kr.rate_value
FROM key_rate AS kr
JOIN regulator AS r
ON r.regulator_id = kr.regulator_id
ORDER BY r.short_name ASC, kr.key_rate_id ASC;