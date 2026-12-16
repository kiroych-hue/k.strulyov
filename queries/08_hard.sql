
-- Средний курс каждой валюты при каждой ключевой ставке Банка России
-- и его изменение по сравнению с предыдущим периодом, где есть данные.
with period_stats as (
    select er.currency_id,
           k.key_rate_id,
           k.valid_period,
           k.rate_value as key_rate,
           count(*) as records_count,
           avg(er.rate_value) as avg_rate
    from exchange_rate as er
    join key_rate as k
      on k.regulator_id = er.regulator_id
     and k.valid_period @> er.rate_date
    group by er.currency_id, k.key_rate_id
)
select c.code,
       s.valid_period,
       s.key_rate,
       s.records_count,
       round(s.avg_rate, 4) as avg_rate,
       round(s.avg_rate - lag(s.avg_rate) over w, 4) as avg_rate_diff
from period_stats as s
join currency as c on c.currency_id = s.currency_id
window w as (partition by s.currency_id order by lower(s.valid_period))
order by c.code, lower(s.valid_period);
 