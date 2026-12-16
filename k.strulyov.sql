--
-- PostgreSQL database dump
--

\restrict wftqMq7IayvHZhWfoxR5Y5gtbgngfzRSmy7hQFtoElQIDc12a5ak5u8pIZkWAZy

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS "k.strulyov";
--
-- Name: k.strulyov; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "k.strulyov" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'Russian_Russia.1251';


\unrestrict wftqMq7IayvHZhWfoxR5Y5gtbgngfzRSmy7hQFtoElQIDc12a5ak5u8pIZkWAZy
\connect "k.strulyov"
\restrict wftqMq7IayvHZhWfoxR5Y5gtbgngfzRSmy7hQFtoElQIDc12a5ak5u8pIZkWAZy

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: currency; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.currency (
    currency_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    country text NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_currency_code CHECK ((code ~ '^[A-Z]{3}$'::text))
);


--
-- Name: currency_currency_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.currency ALTER COLUMN currency_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.currency_currency_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: currency_market_index; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.currency_market_index (
    currency_id bigint NOT NULL,
    market_index_id bigint NOT NULL,
    relation_type text NOT NULL,
    CONSTRAINT ck_currency_market_index_type CHECK ((relation_type = ANY (ARRAY['base'::text, 'quote'::text, 'linked'::text])))
);


--
-- Name: exchange_rate; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.exchange_rate (
    exchange_rate_id bigint NOT NULL,
    currency_id bigint NOT NULL,
    regulator_id bigint NOT NULL,
    rate_date date NOT NULL,
    rate_value numeric(14,4) NOT NULL,
    CONSTRAINT ck_exchange_rate_value CHECK ((rate_value > (0)::numeric))
);


--
-- Name: exchange_rate_exchange_rate_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.exchange_rate ALTER COLUMN exchange_rate_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.exchange_rate_exchange_rate_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: inflation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inflation (
    inflation_id bigint NOT NULL,
    regulator_id bigint NOT NULL,
    period_date date NOT NULL,
    inflation_value numeric(6,2) NOT NULL,
    period_type text DEFAULT 'annual'::text NOT NULL,
    CONSTRAINT ck_inflation_period_type CHECK ((period_type = ANY (ARRAY['monthly'::text, 'annual'::text]))),
    CONSTRAINT ck_inflation_value CHECK (((inflation_value >= ('-50'::integer)::numeric) AND (inflation_value <= (500)::numeric)))
);


--
-- Name: inflation_inflation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.inflation ALTER COLUMN inflation_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.inflation_inflation_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: key_rate; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.key_rate (
    key_rate_id bigint NOT NULL,
    regulator_id bigint NOT NULL,
    decision_date date NOT NULL,
    valid_period daterange NOT NULL,
    rate_value numeric(5,2) NOT NULL,
    CONSTRAINT ck_key_rate_period CHECK (((NOT isempty(valid_period)) AND lower_inc(valid_period) AND (NOT upper_inc(valid_period)))),
    CONSTRAINT ck_key_rate_value CHECK (((rate_value >= (0)::numeric) AND (rate_value <= (100)::numeric)))
);


--
-- Name: key_rate_key_rate_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.key_rate ALTER COLUMN key_rate_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.key_rate_key_rate_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: market_index; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.market_index (
    market_index_id bigint NOT NULL,
    regulator_id bigint NOT NULL,
    index_code text NOT NULL,
    trade_date date NOT NULL,
    index_value numeric(12,2) NOT NULL,
    CONSTRAINT ck_market_index_code CHECK ((index_code ~ '^[A-Z0-9_]+$'::text)),
    CONSTRAINT ck_market_index_value CHECK ((index_value > (0)::numeric))
);


--
-- Name: market_index_market_index_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.market_index ALTER COLUMN market_index_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.market_index_market_index_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: regulator; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.regulator (
    regulator_id bigint NOT NULL,
    short_name text NOT NULL,
    full_name text NOT NULL,
    country text NOT NULL,
    website text,
    CONSTRAINT ck_regulator_short_name CHECK ((short_name ~ '^[A-Z0-9_]+$'::text))
);


--
-- Name: regulator_regulator_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.regulator ALTER COLUMN regulator_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.regulator_regulator_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: currency; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.currency (currency_id, code, name, country, is_active) FROM stdin;
1	USD	US Dollar	United States	t
2	EUR	Euro	European Union	t
3	CNY	Chinese Yuan	China	t
4	GBP	Pound Sterling	United Kingdom	t
5	CHF	Swiss Franc	Switzerland	t
6	JPY	Japanese Yen	Japan	t
7	AED	UAE Dirham	United Arab Emirates	t
8	AUD	Australian Dollar	Australia	t
9	BYN	Belarusian Ruble	Belarus	t
10	CAD	Canadian Dollar	Canada	t
11	HKD	Hong Kong Dollar	Hong Kong	t
12	INR	Indian Rupee	India	t
13	KZT	Kazakhstani Tenge	Kazakhstan	t
14	SGD	Singapore Dollar	Singapore	t
15	TRY	Turkish Lira	Turkey	t
16	OLD	Legacy Test Currency	Test Region	f
\.


--
-- Data for Name: currency_market_index; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.currency_market_index (currency_id, market_index_id, relation_type) FROM stdin;
1	1	quote
1	2	quote
1	3	quote
1	7	quote
1	8	quote
2	1	linked
2	3	linked
3	9	quote
4	1	linked
\.


--
-- Data for Name: exchange_rate; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.exchange_rate (exchange_rate_id, currency_id, regulator_id, rate_date, rate_value) FROM stdin;
1	1	1	2021-12-31	74.2926
2	1	1	2022-12-31	70.3375
3	1	1	2023-12-01	89.2015
4	1	1	2023-12-22	91.7062
5	1	1	2023-12-29	90.3041
6	1	1	2023-12-31	89.6883
7	1	1	2024-12-31	101.6797
8	1	1	2025-12-31	78.2267
9	2	1	2021-12-31	84.0695
10	2	1	2022-12-31	75.6553
11	2	1	2023-12-02	97.9126
12	2	1	2023-12-22	100.5113
13	2	1	2023-12-30	99.1919
14	2	1	2023-12-31	99.1919
15	2	1	2024-12-31	106.1028
16	2	1	2025-12-31	92.0938
17	3	1	2023-12-31	12.5762
18	3	1	2024-12-31	13.4272
19	3	1	2025-12-31	11.1592
20	4	1	2023-12-26	116.3960
21	5	1	2023-12-26	107.4910
22	6	1	2023-12-26	0.6412
\.


--
-- Data for Name: inflation; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.inflation (inflation_id, regulator_id, period_date, inflation_value, period_type) FROM stdin;
1	2	2016-12-01	5.38	annual
2	2	2017-12-01	2.52	annual
3	2	2018-12-01	4.27	annual
4	2	2019-12-01	3.05	annual
5	2	2020-12-01	4.91	annual
6	2	2021-12-01	8.39	annual
7	2	2022-12-01	11.94	annual
8	2	2023-12-01	7.42	annual
9	2	2024-12-01	9.52	annual
10	2	2025-12-01	5.59	annual
\.


--
-- Data for Name: key_rate; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.key_rate (key_rate_id, regulator_id, decision_date, valid_period, rate_value) FROM stdin;
1	1	2022-02-11	[2022-02-14,2022-02-28)	9.50
2	1	2022-02-28	[2022-02-28,2022-04-11)	20.00
3	1	2022-04-08	[2022-04-11,2022-05-04)	17.00
4	1	2022-04-29	[2022-05-04,2022-06-14)	14.00
5	1	2022-09-16	[2022-09-19,2023-07-24)	7.50
6	1	2023-12-15	[2023-12-18,2024-07-29)	16.00
7	1	2024-07-26	[2024-07-29,2024-09-16)	18.00
8	1	2024-09-13	[2024-09-16,2024-10-28)	19.00
9	1	2024-10-25	[2024-10-28,2025-06-09)	21.00
10	1	2025-12-19	[2025-12-22,)	16.00
\.


--
-- Data for Name: market_index; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.market_index (market_index_id, regulator_id, index_code, trade_date, index_value) FROM stdin;
1	3	IMOEX	2021-12-30	3787.26
2	3	IMOEX	2022-12-30	2154.12
3	3	IMOEX	2023-12-29	3099.11
4	3	IMOEX	2024-12-30	2883.04
5	3	IMOEX	2025-12-29	2742.03
6	3	IMOEX	2025-12-30	2766.62
7	3	RTSI	2023-12-29	1083.47
8	3	RTSI	2024-12-30	892.35
9	3	IMOEXCNY	2025-12-30	1245.80
\.


--
-- Data for Name: regulator; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.regulator (regulator_id, short_name, full_name, country, website) FROM stdin;
1	CBR	Central Bank of the Russian Federation	Russia	https://cbr.ru
2	ROSSTAT	Federal State Statistics Service	Russia	https://rosstat.gov.ru
3	MOEX	Moscow Exchange	Russia	https://moex.com
4	ECB	European Central Bank	European Union	https://ecb.europa.eu
5	FED	Federal Reserve System	United States	https://federalreserve.gov
6	PBOC	People's Bank of China	China	https://pbc.gov.cn
7	BOE	Bank of England	United Kingdom	https://bankofengland.co.uk
8	BOJ	Bank of Japan	Japan	https://boj.or.jp
9	SNB	Swiss National Bank	Switzerland	\N
10	BOC	Bank of Canada	Canada	https://bankofcanada.ca
11	RBA	Reserve Bank of Australia	Australia	https://rba.gov.au
12	RBI	Reserve Bank of India	India	https://rbi.org.in
13	NBK	National Bank of Kazakhstan	Kazakhstan	https://nationalbank.kz
14	NBRB	National Bank of the Republic of Belarus	Belarus	https://nbrb.by
15	MAS	Monetary Authority of Singapore	Singapore	https://mas.gov.sg
\.


--
-- Name: currency_currency_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.currency_currency_id_seq', 16, true);


--
-- Name: exchange_rate_exchange_rate_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.exchange_rate_exchange_rate_id_seq', 22, true);


--
-- Name: inflation_inflation_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.inflation_inflation_id_seq', 10, true);


--
-- Name: key_rate_key_rate_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.key_rate_key_rate_id_seq', 10, true);


--
-- Name: market_index_market_index_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.market_index_market_index_id_seq', 9, true);


--
-- Name: regulator_regulator_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.regulator_regulator_id_seq', 15, true);


--
-- Name: currency currency_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.currency
    ADD CONSTRAINT currency_pkey PRIMARY KEY (currency_id);


--
-- Name: key_rate ex_key_rate_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.key_rate
    ADD CONSTRAINT ex_key_rate_no_overlap EXCLUDE USING gist (regulator_id WITH =, valid_period WITH &&);


--
-- Name: exchange_rate exchange_rate_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exchange_rate
    ADD CONSTRAINT exchange_rate_pkey PRIMARY KEY (exchange_rate_id);


--
-- Name: inflation inflation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inflation
    ADD CONSTRAINT inflation_pkey PRIMARY KEY (inflation_id);


--
-- Name: key_rate key_rate_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.key_rate
    ADD CONSTRAINT key_rate_pkey PRIMARY KEY (key_rate_id);


--
-- Name: market_index market_index_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.market_index
    ADD CONSTRAINT market_index_pkey PRIMARY KEY (market_index_id);


--
-- Name: currency_market_index pk_currency_market_index; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.currency_market_index
    ADD CONSTRAINT pk_currency_market_index PRIMARY KEY (currency_id, market_index_id);


--
-- Name: regulator regulator_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regulator
    ADD CONSTRAINT regulator_pkey PRIMARY KEY (regulator_id);


--
-- Name: currency uq_currency_code; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.currency
    ADD CONSTRAINT uq_currency_code UNIQUE (code);


--
-- Name: exchange_rate uq_exchange_rate_currency_date; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exchange_rate
    ADD CONSTRAINT uq_exchange_rate_currency_date UNIQUE (currency_id, rate_date);


--
-- Name: inflation uq_inflation_date_type; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inflation
    ADD CONSTRAINT uq_inflation_date_type UNIQUE (period_date, period_type);


--
-- Name: key_rate uq_key_rate_decision_date; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.key_rate
    ADD CONSTRAINT uq_key_rate_decision_date UNIQUE (decision_date);


--
-- Name: market_index uq_market_index_code_date; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.market_index
    ADD CONSTRAINT uq_market_index_code_date UNIQUE (index_code, trade_date);


--
-- Name: regulator uq_regulator_short_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regulator
    ADD CONSTRAINT uq_regulator_short_name UNIQUE (short_name);


--
-- Name: ix_currency_market_index_index_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_currency_market_index_index_id ON public.currency_market_index USING btree (market_index_id);


--
-- Name: ix_exchange_rate_currency_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_exchange_rate_currency_id ON public.exchange_rate USING btree (currency_id);


--
-- Name: ix_exchange_rate_rate_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_exchange_rate_rate_date ON public.exchange_rate USING btree (rate_date);


--
-- Name: ix_exchange_rate_regulator_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_exchange_rate_regulator_id ON public.exchange_rate USING btree (regulator_id);


--
-- Name: ix_inflation_regulator_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_inflation_regulator_id ON public.inflation USING btree (regulator_id);


--
-- Name: ix_key_rate_regulator_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_key_rate_regulator_id ON public.key_rate USING btree (regulator_id);


--
-- Name: ix_key_rate_valid_period; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_key_rate_valid_period ON public.key_rate USING gist (valid_period);


--
-- Name: ix_market_index_regulator_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_market_index_regulator_id ON public.market_index USING btree (regulator_id);


--
-- Name: ix_market_index_trade_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_market_index_trade_date ON public.market_index USING btree (trade_date);


--
-- Name: currency_market_index fk_currency_market_index_currency; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.currency_market_index
    ADD CONSTRAINT fk_currency_market_index_currency FOREIGN KEY (currency_id) REFERENCES public.currency(currency_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: currency_market_index fk_currency_market_index_index; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.currency_market_index
    ADD CONSTRAINT fk_currency_market_index_index FOREIGN KEY (market_index_id) REFERENCES public.market_index(market_index_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: exchange_rate fk_exchange_rate_currency; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exchange_rate
    ADD CONSTRAINT fk_exchange_rate_currency FOREIGN KEY (currency_id) REFERENCES public.currency(currency_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: exchange_rate fk_exchange_rate_regulator; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exchange_rate
    ADD CONSTRAINT fk_exchange_rate_regulator FOREIGN KEY (regulator_id) REFERENCES public.regulator(regulator_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: inflation fk_inflation_regulator; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inflation
    ADD CONSTRAINT fk_inflation_regulator FOREIGN KEY (regulator_id) REFERENCES public.regulator(regulator_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: key_rate fk_key_rate_regulator; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.key_rate
    ADD CONSTRAINT fk_key_rate_regulator FOREIGN KEY (regulator_id) REFERENCES public.regulator(regulator_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: market_index fk_market_index_regulator; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.market_index
    ADD CONSTRAINT fk_market_index_regulator FOREIGN KEY (regulator_id) REFERENCES public.regulator(regulator_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict wftqMq7IayvHZhWfoxR5Y5gtbgngfzRSmy7hQFtoElQIDc12a5ak5u8pIZkWAZy

