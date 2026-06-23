-- 04_star_schema.sql
-- A star schema (central fact + descriptive dimensions) is the standard
-- analytics model: fast joins, intuitive for BI tools and stakeholders.

USE SCHEMA HEALTHCARE_DW.MARTS;

CREATE OR REPLACE TABLE dim_provider AS
SELECT DISTINCT provider_id, 'Provider ' || provider_id AS provider_name
FROM HEALTHCARE_DW.RAW.claims_raw;

CREATE OR REPLACE TABLE dim_drug AS
SELECT DISTINCT drug_id, 'Drug ' || drug_id AS drug_name
FROM HEALTHCARE_DW.RAW.claims_raw;

CREATE OR REPLACE TABLE fact_claims AS
SELECT claim_id, provider_id, drug_id, claim_date, paid_amount, place_of_service
FROM HEALTHCARE_DW.RAW.claims_raw;

-- Top providers by spend (fact joined to a dimension)
SELECT p.provider_name,
       COUNT(*)                  AS claims,
       ROUND(SUM(f.paid_amount),0) AS total_paid
FROM fact_claims f
JOIN dim_provider p ON f.provider_id = p.provider_id
GROUP BY p.provider_name
ORDER BY total_paid DESC
LIMIT 10;
