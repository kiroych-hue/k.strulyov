select currency_id, rate_date, rate_value
from exchange_rate
where rate_date >= date '2025-01-01'
order by rate_value desc, currency_id;