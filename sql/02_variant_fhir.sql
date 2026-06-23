-- 02_variant_fhir.sql
-- VARIANT stores a whole semi-structured object (e.g. a FHIR/JSON patient) in a
-- single column. Nested fields are queried with path syntax (data:address:city)
-- and cast with ::type -- no rigid up-front schema and no brittle flattening
-- pipeline. This is a major win for healthcare data, which is deeply nested JSON.

USE WAREHOUSE LOAD_WH;
USE SCHEMA HEALTHCARE_DW.RAW;

CREATE OR REPLACE TABLE patient_raw (data VARIANT);

INSERT INTO patient_raw
SELECT OBJECT_CONSTRUCT(
  'patient_id','PT-1001',
  'gender','female',
  'address', OBJECT_CONSTRUCT('city','Lawton','state','OK')
);

-- Shred nested JSON into relational columns
SELECT data:patient_id::string      AS patient_id,
       data:gender::string          AS gender,
       data:address:city::string    AS city,
       data:address:state::string   AS state
FROM patient_raw;
