create extension if not exists btree_gist;

create table regulator (
regulator_id bigint generated always as identity primary key,
short_name text not null,
full_name text not null,
country text not null,
website text,
constraint uq_regulator_short_name unique (short_name),
constraint ck_regulator_short_name check (short_name ~ '^[A-Z0-9_]+$')
);

create table currency (
currency_id bigint generated always as identity primary key,
code text not null,
name text not null,
country text not null,
is_active boolean not null default true,
constraint uq_currency_code unique (code),
constraint ck_currency_code check (code ~ '^[A-Z]{3}$')
);

create table exchange_rate (
exchange_rate_id bigint generated always as identity primary key,
currency_id bigint not null,
regulator_id bigint not null,
rate_date date not null,
rate_value numeric(14, 4) not null,
constraint uq_exchange_rate_currency_date unique (currency_id, rate_date),
constraint ck_exchange_rate_value check (rate_value > 0),
constraint fk_exchange_rate_currency foreign key (currency_id)
references currency (currency_id) on delete restrict on update cascade,
constraint fk_exchange_rate_regulator foreign key (regulator_id)
references regulator (regulator_id) on delete restrict on update cascade
);
create index ix_exchange_rate_currency_id on exchange_rate (currency_id);
create index ix_exchange_rate_regulator_id on exchange_rate (regulator_id);
create index ix_exchange_rate_rate_date on exchange_rate (rate_date);

create table market_index (
market_index_id bigint generated always as identity primary key,
regulator_id bigint not null,
index_code text not null,
trade_date date not null,
index_value numeric(12, 2) not null,
constraint uq_market_index_code_date unique (index_code, trade_date),
constraint ck_market_index_code check (index_code ~ '^[A-Z0-9_]+$'),
constraint ck_market_index_value check (index_value > 0),
constraint fk_market_index_regulator foreign key (regulator_id)
references regulator (regulator_id) on delete restrict on update cascade
);
create index ix_market_index_regulator_id on market_index (regulator_id);
create index ix_market_index_trade_date on market_index (trade_date);

create table currency_market_index (
currency_id bigint not null,
market_index_id bigint not null,
relation_type text not null,
constraint pk_currency_market_index primary key (currency_id, market_index_id),
constraint ck_currency_market_index_type check (relation_type in ('base', 'quote', 'linked')),
constraint fk_currency_market_index_currency foreign key (currency_id)
references currency (currency_id) on delete restrict on update cascade,
constraint fk_currency_market_index_index foreign key (market_index_id)
references market_index (market_index_id) on delete restrict on update cascade
);
create index ix_currency_market_index_index_id on currency_market_index (market_index_id);

create table key_rate (
key_rate_id bigint generated always as identity primary key,
regulator_id bigint not null,
decision_date date not null,
valid_period daterange not null,
rate_value numeric(5, 2) not null,
constraint uq_key_rate_decision_date unique (decision_date),
constraint ck_key_rate_value check (rate_value >= 0 and rate_value <= 100),
constraint ck_key_rate_period check (not isempty(valid_period) and lower_inc(valid_period) and not upper_inc(valid_period)),
constraint fk_key_rate_regulator foreign key (regulator_id)
references regulator (regulator_id) on delete restrict on update cascade,
constraint ex_key_rate_no_overlap exclude using gist (regulator_id with =, valid_period with &&)
);
create index ix_key_rate_regulator_id on key_rate (regulator_id);
create index ix_key_rate_valid_period on key_rate using gist (valid_period);

create table inflation (
inflation_id bigint generated always as identity primary key,
regulator_id bigint not null,
period_date date not null,
inflation_value numeric(6, 2) not null,
period_type text not null default 'annual',
constraint uq_inflation_date_type unique (period_date, period_type),
constraint ck_inflation_period_type check (period_type in ('monthly', 'annual')),
constraint ck_inflation_value check (inflation_value >= -50 and inflation_value <= 500),
constraint fk_inflation_regulator foreign key (regulator_id)
references regulator (regulator_id) on delete restrict on update cascade
);
create index ix_inflation_regulator_id on inflation (regulator_id);