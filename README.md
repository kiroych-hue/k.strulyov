# k_strulyov

База данных PostgreSQL (кодировка UTF-8), схема в 3НФ, таблицы: `regulator`, `currency`, `exchange_rate`, `market_index`, `currency_market_index`, `key_rate`, `inflation`.

## Запуск

Через `make`:

```cmd
make db
make check
make dump