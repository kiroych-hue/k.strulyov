SHELL := cmd.exe
.SHELLFLAGS := /C

DB_NAME := k.strulyov
DUMP_FILE := k.strulyov.sql
PG_BIN := C:\Program Files\PostgreSQL\18\bin
PGUSER ?= postgres
PSQL := "$(PG_BIN)\psql.exe" -U $(PGUSER) -v ON_ERROR_STOP=1
PG_DUMP := "$(PG_BIN)\pg_dump.exe" -U $(PGUSER)
CREATEDB := "$(PG_BIN)\createdb.exe" -U $(PGUSER)
DROPDB := "$(PG_BIN)\dropdb.exe" -U $(PGUSER)

.PHONY: db dump restore check queries

# база с нуля из рукописных файлов
db:
	$(DROPDB) --if-exists $(DB_NAME)
	$(CREATEDB) -E UTF8 -T template0 --locale=C $(DB_NAME)
	$(PSQL) -d $(DB_NAME) -f db/schema.sql
	$(PSQL) -d $(DB_NAME) -f db/seed.sql

dump:
	$(PG_DUMP) --no-owner --no-privileges --clean --if-exists --create -f "$(DUMP_FILE).tmp" $(DB_NAME)
	findstr /v /b /l /c:"SET " /c:"SELECT pg_catalog.set_config" /c:"\\restrict" /c:"\\unrestrict" "$(DUMP_FILE).tmp" > "$(DUMP_FILE)"
	del "$(DUMP_FILE).tmp"

# проверка, что дамп загружается
restore:
	$(PSQL) -d postgres -f "$(DUMP_FILE)"

check:
	$(PSQL) -d $(DB_NAME) -c "\dt"

# все запросы из queries/ по порядку
QUERIES := $(sort $(wildcard queries/*.sql))

queries:
	@$(PSQL) -P pager=off -d $(DB_NAME) $(foreach q,$(QUERIES),-c "\echo === $(q) ===" -f $(q))