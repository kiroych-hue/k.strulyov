WITH key_rate_counts AS (
SELECT
kr.regulator_id,
COUNT(*) AS decisions_count,
ROUND(AVG(kr.rate_value), 2) AS avg_key_rate
FROM key_rate AS kr
GROUP BY kr.regulator_id
)
SELECT
r.regulator_id,
r.short_name AS regulator_short_name,
COALESCE(krc.decisions_count, 0) AS decisions_count,
krc.avg_key_rate,
DENSE_RANK() OVER (
ORDER BY COALESCE(krc.decisions_count, 0) DESC, r.short_name ASC
) AS rank_pos
FROM regulator AS r
LEFT JOIN key_rate_counts AS krc
ON krc.regulator_id = r.regulator_id
ORDER BY rank_pos ASC, r.short_name ASC, r.regulator_id ASC;