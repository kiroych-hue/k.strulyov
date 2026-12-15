SHELL := cmd.exe
.SHELLFLAGS := /C

DB_NAME := k_strulyov
DUMP_FILE := k.strulyov.sql
PG_BIN := C:\Program Files\PostgreSQL\18\bin
PGUSER ?= postgres
PSQL := "$(PG_BIN)\psql.exe" -U $(PGUSER)
PG_DUMP := "$(PG_BIN)\pg_dump.exe" -U $(PGUSER)

.PHONY: db dump check

db:
	$(PSQL) -d postgres -v ON_ERROR_STOP=1 -f "$(DUMP_FILE)"

dump:
	$(PG_DUMP) --no-owner --no-privileges --clean --if-exists --create -d "$(DB_NAME)" > "$(DUMP_FILE)"

check:
	$(PSQL) -d "$(DB_NAME)" -v ON_ERROR_STOP=1 -c "\dt"