-- ƒл€ каждой валюты: число записей курса, средний и максимальный курс.
-- ¬алюты без курсов тоже вывод€тс€.
select c.code,
       c.name,
       count(er.exchange_rate_id) as rate_records_count,
       round(avg(er.rate_value), 4) as avg_rate_value,
       max(er.rate_value) as max_rate_value
from currency as c
left join exchange_rate as er on er.currency_id = c.currency_id
group by c.currency_id, c.code, c.name
order by rate_records_count desc, c.code;