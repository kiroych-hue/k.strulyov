drop database if exists "k.strulyov";
create database "k.strulyov" encoding 'UTF8';

\connect "k.strulyov"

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

insert into regulator (short_name, full_name, country, website) values
('CBR', 'Central Bank of the Russian Federation', 'Russia', 'https://cbr.ru'),
('ROSSTAT', 'Federal State Statistics Service', 'Russia', 'https://rosstat.gov.ru'),
('MOEX', 'Moscow Exchange', 'Russia', 'https://moex.com'),
('ECB', 'European Central Bank', 'European Union', 'https://ecb.europa.eu'),
('FED', 'Federal Reserve System', 'United States', 'https://federalreserve.gov'),
('PBOC', 'People''s Bank of China', 'China', 'https://pbc.gov.cn'),
('BOE', 'Bank of England', 'United Kingdom', 'https://bankofengland.co.uk'),
('BOJ', 'Bank of Japan', 'Japan', 'https://boj.or.jp'),
('SNB', 'Swiss National Bank', 'Switzerland', null);

insert into currency (code, name, country, is_active) values
('USD', 'US Dollar', 'United States', true),
('EUR', 'Euro', 'European Union', true),
('CNY', 'Chinese Yuan', 'China', true),
('GBP', 'Pound Sterling', 'United Kingdom', true),
('CHF', 'Swiss Franc', 'Switzerland', true),
('JPY', 'Japanese Yen', 'Japan', true),
('AED', 'UAE Dirham', 'United Arab Emirates', true),
('AUD', 'Australian Dollar', 'Australia', true),
('BYN', 'Belarusian Ruble', 'Belarus', true),
('CAD', 'Canadian Dollar', 'Canada', true),
('HKD', 'Hong Kong Dollar', 'Hong Kong', true),
('INR', 'Indian Rupee', 'India', true),
('KZT', 'Kazakhstani Tenge', 'Kazakhstan', true),
('SGD', 'Singapore Dollar', 'Singapore', true),
('TRY', 'Turkish Lira', 'Turkey', true),
('OLD', 'Legacy Test Currency', 'Test Region', false);

insert into exchange_rate (currency_id, regulator_id, rate_date, rate_value) values
(1, 1, date '2021-12-31', 74.2926),
(1, 1, date '2022-12-31', 70.3375),
(1, 1, date '2023-12-01', 89.2015),
(1, 1, date '2023-12-22', 91.7062),
(1, 1, date '2023-12-29', 90.3041),
(1, 1, date '2023-12-31', 89.6883),
(1, 1, date '2024-12-31', 101.6797),
(1, 1, date '2025-12-31', 78.2267),
(2, 1, date '2021-12-31', 84.0695),
(2, 1, date '2022-12-31', 75.6553),
(2, 1, date '2023-12-02', 97.9126),
(2, 1, date '2023-12-22', 100.5113),
(2, 1, date '2023-12-30', 99.1919),
(2, 1, date '2023-12-31', 99.1919),
(2, 1, date '2024-12-31', 106.1028),
(2, 1, date '2025-12-31', 92.0938),
(3, 1, date '2023-12-31', 12.5762),
(3, 1, date '2024-12-31', 13.4272),
(3, 1, date '2025-12-31', 11.1592),
(4, 1, date '2023-12-26', 116.3960),
(5, 1, date '2023-12-26', 107.4910),
(6, 1, date '2023-12-26', 0.6412);

insert into market_index (regulator_id, index_code, trade_date, index_value) values
(3, 'IMOEX', date '2021-12-30', 3787.26),
(3, 'IMOEX', date '2022-12-30', 2154.12),
(3, 'IMOEX', date '2023-12-29', 3099.11),
(3, 'IMOEX', date '2024-12-30', 2883.04),
(3, 'IMOEX', date '2025-12-29', 2742.03),
(3, 'IMOEX', date '2025-12-30', 2766.62),
(3, 'RTSI', date '2023-12-29', 1083.47),
(3, 'RTSI', date '2024-12-30', 892.35),
(3, 'IMOEXCNY', date '2025-12-30', 1245.80);

insert into currency_market_index (currency_id, market_index_id, relation_type) values
(1, 1, 'quote'),
(1, 2, 'quote'),
(1, 3, 'quote'),
(1, 7, 'quote'),
(1, 8, 'quote'),
(2, 1, 'linked'),
(2, 3, 'linked'),
(3, 9, 'quote'),
(4, 1, 'linked');

insert into key_rate (regulator_id, decision_date, valid_period, rate_value) values
(1, date '2022-02-11', daterange(date '2022-02-14', date '2022-02-28', '[)'), 9.50),
(1, date '2022-02-28', daterange(date '2022-02-28', date '2022-04-11', '[)'), 20.00),
(1, date '2022-04-08', daterange(date '2022-04-11', date '2022-05-04', '[)'), 17.00),
(1, date '2022-04-29', daterange(date '2022-05-04', date '2022-06-14', '[)'), 14.00),
(1, date '2022-09-16', daterange(date '2022-09-19', date '2023-07-24', '[)'), 7.50),
(1, date '2023-12-15', daterange(date '2023-12-18', date '2024-07-29', '[)'), 16.00),
(1, date '2024-07-26', daterange(date '2024-07-29', date '2024-09-16', '[)'), 18.00),
(1, date '2024-09-13', daterange(date '2024-09-16', date '2024-10-28', '[)'), 19.00),
(1, date '2024-10-25', daterange(date '2024-10-28', date '2025-06-09', '[)'), 21.00),
(1, date '2025-12-19', daterange(date '2025-12-22', null, '[)'), 16.00);

insert into inflation (regulator_id, period_date, inflation_value, period_type) values
(2, date '2016-12-01', 5.38, 'annual'),
(2, date '2017-12-01', 2.52, 'annual'),
(2, date '2018-12-01', 4.27, 'annual'),
(2, date '2019-12-01', 3.05, 'annual'),
(2, date '2020-12-01', 4.91, 'annual'),
(2, date '2021-12-01', 8.39, 'annual'),
(2, date '2022-12-01', 11.94, 'annual'),
(2, date '2023-12-01', 7.42, 'annual'),
(2, date '2024-12-01', 9.52, 'annual'),
(2, date '2025-12-01', 5.59, 'annual');
