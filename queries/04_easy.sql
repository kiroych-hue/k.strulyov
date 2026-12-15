SELECT
regulator_id,
short_name,
full_name,
country,
website
FROM regulator
ORDER BY short_name ASC, regulator_id ASC;