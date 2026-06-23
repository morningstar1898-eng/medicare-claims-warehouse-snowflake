-- 03_generate_data.sql
-- GENERATOR synthesizes any volume of rows instantly -- ideal for building a
-- realistic warehouse without sourcing a file. Here: 500,000 synthetic Medicare
-- claims across calendar year 2025.

USE WAREHOUSE LOAD_WH;
USE SCHEMA HEALTHCARE_DW.RAW;

CREATE OR REPLACE TABLE claims_raw AS
SELECT
  SEQ8()                                                       AS claim_id,
  UNIFORM(1, 500, RANDOM())                                    AS provider_id,
  UNIFORM(1, 50,  RANDOM())                                    AS drug_id,
  DATEADD(day, UNIFORM(0, 364, RANDOM()), DATE '2025-01-01')   AS claim_date,
  ROUND(UNIFORM(20, 5000, RANDOM()) + UNIFORM(0, 99, RANDOM())/100, 2) AS paid_amount,
  UNIFORM(1, 5, RANDOM())                                      AS place_of_service
FROM TABLE(GENERATOR(ROWCOUNT => 500000));

-- Sanity check
SELECT COUNT(*)              AS total_claims,
       MIN(claim_date)       AS first_day,
       MAX(claim_date)       AS last_day,
       ROUND(SUM(paid_amount),0) AS total_paid
FROM claims_raw;
