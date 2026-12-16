select distinct index_code
from market_index
where trade_date >= date '2025-01-01'
order by index_code;