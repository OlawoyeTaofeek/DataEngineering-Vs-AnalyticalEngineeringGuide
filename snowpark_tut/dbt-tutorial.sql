-- =========================================================
-- dbt tutorial setup: jaffle_shop + stripe raw data
-- =========================================================

-- 1. Role (the dbt tutorial uses ACCOUNTADMIN on a trial account)
use role accountadmin;

-- 2. Warehouse: small and auto-suspending so it doesn't use up trial credits
create warehouse if not exists transforming
  warehouse_size = 'XSMALL'
  auto_suspend = 60
  auto_resume = true
  initially_suspended = true;

use warehouse transforming;

-- 3. Databases and schemas
create database if not exists raw;
create database if not exists analytics;

create schema if not exists raw.jaffle_shop;
create schema if not exists raw.stripe;

-- 4. Customers
create or replace table raw.jaffle_shop.customers
( id integer,
  first_name varchar,
  last_name varchar
);

copy into raw.jaffle_shop.customers (id, first_name, last_name)
from 's3://dbt-tutorial-public/jaffle_shop_customers.csv'
file_format = (
    type = 'CSV'
    field_delimiter = ','
    skip_header = 1
);

-- 5. Orders
create or replace table raw.jaffle_shop.orders
( id integer,
  user_id integer,
  order_date date,
  status varchar,
  _etl_loaded_at timestamp default current_timestamp
);

copy into raw.jaffle_shop.orders (id, user_id, order_date, status)
from 's3://dbt-tutorial-public/jaffle_shop_orders.csv'
file_format = (
    type = 'CSV'
    field_delimiter = ','
    skip_header = 1
);

-- 6. Payments
create or replace table raw.stripe.payment
( id integer,
  orderid integer,
  paymentmethod varchar,
  status varchar,
  amount integer,
  created date,
  _batched_at timestamp default current_timestamp
);

copy into raw.stripe.payment (id, orderid, paymentmethod, status, amount, created)
from 's3://dbt-tutorial-public/stripe_payments.csv'
file_format = (
    type = 'CSV'
    field_delimiter = ','
    skip_header = 1
);

-- 7. Check the loads (expected: 100 customers, 99 orders, 120 payments)
select count(*) as customers from raw.jaffle_shop.customers;
select count(*) as orders    from raw.jaffle_shop.orders;
select count(*) as payments  from raw.stripe.payment;

select * from raw.jaffle_shop.customers;
select * from raw.jaffle_shop.orders;
select * from raw.stripe.payment;


use role accountadmin;

select current_role(), current_user();

alter user "taofeekolawoye391" set rsa_public_key = 'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEArh8LV65jMIw1llu+J+xkK4PdY4Ifrdrx7kUZedQjVNgg7VMFWzTKkJGUffQ96G4pTcutkM22cxaRHnMInjoSvIlNLzqmzPdKOi2Mx3bfwm9ridi3qjQgqTvQ+gHNdQhUKsdFwa+MFffTYdpFwc1MNFnPkqt72ewv986QrFLC7H9r8cXq9KWXfNbxbJ08yIDfH+VlY2YZ5DFOqM3ll1Pdun48LkQnmlMGuKBVXomTvH4gP0QqibkquvroceuLegBXb9nr8tc8Hdo5NdJN+6a09mAIhOlhZufTzMKJBoog3eza3RJszC+ixVKRiOVwe69+Y3xYewqI3bkHT1eD4PgnLwIDAQAB';

describe user "taofeekolawoye391";


select current_role(), current_user();

use role accountadmin;
create schema if not exists analytics.dbt_dev;

use role accountadmin;

alter table raw.jaffle_shop.customers
  add column _etl_loaded_at timestamp_ntz;

update raw.jaffle_shop.customers
  set _etl_loaded_at = current_timestamp();


CREATE SCHEMA IF NOT EXISTS RAW_BUILD;


-- where dbt builds
CREATE DATABASE IF NOT EXISTS ZOMATO_ANALYTICS;
CREATE WAREHOUSE IF NOT EXISTS WH_TRANSFORM WAREHOUSE_SIZE = XSMALL AUTO_SUSPEND = 60 AUTO_RESUME = TRUE;

-- the role dbt uses
CREATE ROLE IF NOT EXISTS TRANSFORMER;
GRANT USAGE ON WAREHOUSE WH_TRANSFORM TO ROLE TRANSFORMER;
GRANT USAGE, CREATE SCHEMA ON DATABASE ZOMATO_ANALYTICS TO ROLE TRANSFORMER;
GRANT USAGE ON DATABASE ZOMATO_RAW TO ROLE TRANSFORMER;                 -- read raw...
GRANT USAGE ON ALL SCHEMAS IN DATABASE ZOMATO_RAW TO ROLE TRANSFORMER;
GRANT SELECT ON ALL TABLES IN DATABASE ZOMATO_RAW TO ROLE TRANSFORMER;  -- ...but not write it
GRANT SELECT ON FUTURE TABLES IN DATABASE ZOMATO_RAW TO ROLE TRANSFORMER;

-- a service user for dbt, logging in with your key
CREATE USER IF NOT EXISTS DBT_USER
  TYPE = SERVICE
  DEFAULT_ROLE = TRANSFORMER
  DEFAULT_WAREHOUSE = WH_TRANSFORM
  RSA_PUBLIC_KEY = 
'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEArh8LV65jMIw1llu+J+xkK4PdY4Ifrdrx7kUZedQjVNgg7VMFWzTKkJGUffQ96G4pTcutkM22cxaRHnMInjoSvIlNLzqmzPdKOi2Mx3bfwm9ridi3qjQgqTvQ+gHNdQhUKsdFwa+MFffTYdpFwc1MNFnPkqt72ewv986QrFLC7H9r8cXq9KWXfNbxbJ08yIDfH+VlY2YZ5DFOqM3ll1Pdun48LkQnmlMGuKBVXomTvH4gP0QqibkquvroceuLegBXb9nr8tc8Hdo5NdJN+6a09mAIhOlhZufTzMKJBoog3eza3RJszC+ixVKRiOVwe69+Y3xYewqI3bkHT1eD4PgnLwIDAQAB';     -- your PUBLIC key text, without the BEGIN/END lines
GRANT ROLE TRANSFORMER TO USER DBT_USER;

USE ROLE ACCOUNTADMIN;

-- the role, the warehouse, and where dbt builds
CREATE ROLE IF NOT EXISTS TRANSFORMER;
CREATE WAREHOUSE IF NOT EXISTS WH_TRANSFORM WAREHOUSE_SIZE = XSMALL AUTO_SUSPEND = 60 AUTO_RESUME = TRUE;
CREATE DATABASE IF NOT EXISTS ZOMATO_ANALYTICS;

-- give the role to the user (this is the line that's missing)
GRANT ROLE TRANSFORMER TO USER DBT_USER;
ALTER USER DBT_USER SET DEFAULT_ROLE = TRANSFORMER, DEFAULT_WAREHOUSE = WH_TRANSFORM;

-- what TRANSFORMER may do
GRANT USAGE ON WAREHOUSE WH_TRANSFORM TO ROLE TRANSFORMER;
GRANT USAGE, CREATE SCHEMA ON DATABASE ZOMATO_ANALYTICS TO ROLE TRANSFORMER;

-- read (not write) the raw data
GRANT USAGE ON DATABASE ZOMATO_RAW TO ROLE TRANSFORMER;
GRANT USAGE ON ALL SCHEMAS IN DATABASE ZOMATO_RAW TO ROLE TRANSFORMER;
GRANT SELECT ON ALL TABLES IN DATABASE ZOMATO_RAW TO ROLE TRANSFORMER;
GRANT SELECT ON FUTURE TABLES IN DATABASE ZOMATO_RAW TO ROLE TRANSFORMER;

-- so ACCOUNTADMIN/SYSADMIN can still manage what dbt creates
GRANT ROLE TRANSFORMER TO ROLE SYSADMIN;