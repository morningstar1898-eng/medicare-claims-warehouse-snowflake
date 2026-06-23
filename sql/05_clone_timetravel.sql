-- 05_clone_timetravel.sql
-- Zero-copy clone: Snowflake points the clone at the same micro-partitions until
-- they change, so a full prod-size dev copy is instant and costs no extra
-- storage. Time Travel: every change is recoverable within a retention window --
-- UNDROP / AT() means no restore-from-backup for accidental drops/updates.

USE WAREHOUSE ANALYTICS_WH;

-- Instant, zero-storage dev copy of the analytics layer
CREATE OR REPLACE SCHEMA HEALTHCARE_DW.DEV CLONE HEALTHCARE_DW.MARTS;

-- Time Travel recovery
DROP TABLE HEALTHCARE_DW.DEV.dim_drug;
UNDROP TABLE HEALTHCARE_DW.DEV.dim_drug;

SELECT (SELECT COUNT(*) FROM HEALTHCARE_DW.DEV.fact_claims) AS cloned_fact_rows,
       (SELECT COUNT(*) FROM HEALTHCARE_DW.DEV.dim_drug)   AS recovered_drug_rows;
