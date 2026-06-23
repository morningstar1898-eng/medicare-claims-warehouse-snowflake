-- 08_tasks.sql
-- A STREAM (what changed) + a TASK (run on a schedule, only when there's data)
-- = a native, serverless incremental pipeline with no external orchestrator.
-- The WHEN clause means the task does no work -- and incurs no cost -- when the
-- stream is empty.

CREATE TABLE IF NOT EXISTS HEALTHCARE_DW.STAGING.claims_curated
  LIKE HEALTHCARE_DW.RAW.claims_raw;

CREATE OR REPLACE TASK HEALTHCARE_DW.RAW.load_new_claims
  WAREHOUSE = LOAD_WH
  SCHEDULE  = '60 MINUTE'
  WHEN SYSTEM$STREAM_HAS_DATA('HEALTHCARE_DW.RAW.claims_stream')
AS
  INSERT INTO HEALTHCARE_DW.STAGING.claims_curated
  SELECT claim_id, provider_id, drug_id, claim_date, paid_amount, place_of_service
  FROM HEALTHCARE_DW.RAW.claims_stream;

-- Activate the task (runs on schedule from here on)
ALTER TASK HEALTHCARE_DW.RAW.load_new_claims RESUME;

-- Manually trigger one run for testing
EXECUTE TASK HEALTHCARE_DW.RAW.load_new_claims;

-- Verify the stream's rows landed in the curated table
SELECT COUNT(*) AS rows_loaded_by_task FROM HEALTHCARE_DW.STAGING.claims_curated;
