# k_strulyov

База данных PostgreSQL (кодировка UTF-8), схема в 3НФ, таблицы: `regulator`, `currency`, `exchange_rate`, `market_index`, `currency_market_index`, `key_rate`, `inflation`.

## Запуск

Через `make`:
chcp 1251
```cmd
make db
make check
make dump
make queries

для прогона запросов
for %f in (queries\*.sql) do @echo === %f === && "C:\Program Files\PostgreSQL\18\bin\psql.exe" -U postgres -d k.strulyov -v ON_ERROR_STOP=1 -f "%f" 