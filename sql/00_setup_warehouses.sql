-- 00_setup_warehouses.sql
-- Two separate virtual warehouses: compute is decoupled from storage, so a
-- loading job never contends with analytics queries. AUTO_SUSPEND stops billing
-- when idle; AUTO_RESUME wakes the warehouse on the next query.

USE ROLE ACCOUNTADMIN;

CREATE WAREHOUSE IF NOT EXISTS LOAD_WH
  WAREHOUSE_SIZE = XSMALL AUTO_SUSPEND = 60 AUTO_RESUME = TRUE
  COMMENT = 'Dedicated to data loading';

CREATE WAREHOUSE IF NOT EXISTS ANALYTICS_WH
  WAREHOUSE_SIZE = XSMALL AUTO_SUSPEND = 60 AUTO_RESUME = TRUE
  COMMENT = 'Dedicated to analytics queries';
