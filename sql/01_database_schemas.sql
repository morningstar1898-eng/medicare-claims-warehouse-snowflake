-- 01_database_schemas.sql
-- Layered (medallion-style) design: land raw -> clean -> serve. Each layer has
-- one job, giving traceability and the ability to rebuild downstream layers
-- without re-ingesting source data.

CREATE DATABASE IF NOT EXISTS HEALTHCARE_DW;
USE DATABASE HEALTHCARE_DW;

CREATE SCHEMA IF NOT EXISTS RAW;       -- data as-ingested
CREATE SCHEMA IF NOT EXISTS STAGING;   -- cleaned / typed
CREATE SCHEMA IF NOT EXISTS MARTS;     -- analytics-ready star schema
