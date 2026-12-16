begin;
insert into exchange_rate (currency_id, regulator_id, rate_date, rate_value)
select c.currency_id, 1, date '1900-01-01' + n, 50
from currency as c
cross join generate_series(1, 5000) as n;

drop index ix_exchange_rate_rate_date;
analyze exchange_rate;
\echo === before ===
explain (analyze, buffers)
select currency_id, rate_date, rate_value
from exchange_rate
where rate_date >= date '2025-01-01'
order by rate_value desc, currency_id;

create index ix_exchange_rate_rate_date on exchange_rate (rate_date);
analyze exchange_rate;
\echo === after ===
explain (analyze, buffers)
select currency_id, rate_date, rate_value
from exchange_rate
where rate_date >= date '2025-01-01'
order by rate_value desc, currency_id;
rollback;
