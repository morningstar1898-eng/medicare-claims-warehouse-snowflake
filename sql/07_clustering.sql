-- 07_clustering.sql
-- Snowflake stores data in immutable micro-partitions. A clustering key
-- co-locates rows (here by claim_date) so date-filtered queries prune partitions
-- instead of full-scanning the table -- a large speed/cost win at scale.

ALTER TABLE HEALTHCARE_DW.MARTS.fact_claims CLUSTER BY (claim_date);

-- Inspect clustering health (depth, overlap)
SELECT SYSTEM$CLUSTERING_INFORMATION('HEALTHCARE_DW.MARTS.FACT_CLAIMS', '(claim_date)');

-- A date-filtered query that benefits from pruning
SELECT COUNT(*)                  AS march_claims,
       ROUND(SUM(paid_amount),0) AS march_paid
FROM HEALTHCARE_DW.MARTS.fact_claims
WHERE claim_date BETWEEN '2025-03-01' AND '2025-03-31';
