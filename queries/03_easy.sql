select decision_date, valid_period, rate_value
from key_rate
where rate_value >= 16
order by rate_value desc, decision_date desc
limit 5;