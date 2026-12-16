-- Когда каждая валюта была дороже всего, насколько этот пик выше среднего,
-- какие тогда были ключевая ставка и годовая инфляция.
-- Берутся валюты минимум с двумя записями курса.
with currency_stats as (
    select currency_id,
           max(rate_value) as max_rate,
           avg(rate_value) as avg_rate
    from exchange_rate
    group by currency_id
    having count(*) >= 2
)
select c.code,
       er.rate_date as peak_date,
       er.rate_value as peak_rate,
       round((er.rate_value / s.avg_rate - 1) * 100, 2) as above_avg_percent,
       k.rate_value as key_rate,
       i.inflation_value as year_inflation
from currency_stats as s
join exchange_rate as er
  on er.currency_id = s.currency_id
 and er.rate_value = s.max_rate
join currency as c on c.currency_id = s.currency_id
left join key_rate as k
  on k.regulator_id = er.regulator_id
 and k.valid_period @> er.rate_date
left join inflation as i
  on i.period_type = 'annual'
 and extract(year from i.period_date) = extract(year from er.rate_date)
order by above_avg_percent desc, c.code, er.rate_date;