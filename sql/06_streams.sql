-- 06_streams.sql
-- A STREAM records row-level changes (CDC) on a table, so downstream loads
-- process only what's new instead of doing a full refresh.

CREATE OR REPLACE STREAM HEALTHCARE_DW.RAW.claims_stream
  ON TABLE HEALTHCARE_DW.RAW.claims_raw;

-- Simulate new claims arriving
INSERT INTO HEALTHCARE_DW.RAW.claims_raw
SELECT SEQ8() + 900000, 1, 1, CURRENT_DATE, 123.45, 1
FROM TABLE(GENERATOR(ROWCOUNT => 3));

-- The stream now exposes exactly those new rows as a change set
SELECT claim_id, paid_amount, METADATA$ACTION
FROM HEALTHCARE_DW.RAW.claims_stream;
