# Architecture

## Layered data flow (medallion)

```text
                 ┌──────────────────────────────────────────────┐
   Source data   │                HEALTHCARE_DW                 │
  (claims, FHIR) │                                              │
        │        │   RAW          STAGING          MARTS        │
        ▼        │  ┌──────┐     ┌──────────┐    ┌────────────┐  │
   ingest  ───►  │  │claims│ ──► │ claims_  │ ──►│ fact_claims│  │
                 │  │_raw  │     │ curated  │    │ dim_provider│ │
                 │  │patient│    └──────────┘    │ dim_drug    │ │
                 │  │_raw   │      ▲             └────────────┘  │
                 │  │(VARIANT)     │ (Stream + Task, CDC)        │
                 │  └──────────────┘                            │
                 └──────────────────────────────────────────────┘

   Compute (separated from storage):
     LOAD_WH       -> ingestion / transformation
     ANALYTICS_WH  -> analytics queries
```

## Why this design

- **Separation of compute and storage.** Two virtual warehouses (`LOAD_WH`, `ANALYTICS_WH`) so loading never contends with analytics; each scales and bills independently and auto-suspends when idle.
- **RAW → STAGING → MARTS.** Raw data is preserved for traceability; cleaning and serving are isolated so downstream layers can be rebuilt without re-ingesting.
- **Star schema in MARTS.** A central `fact_claims` with `dim_provider` / `dim_drug` — fast joins and a model BI tools and stakeholders understand.
- **Native CDC.** A `STREAM` on `claims_raw` captures new rows; a `TASK` loads only those rows into `claims_curated` on a schedule — a serverless incremental pipeline with no external orchestrator.
- **Semi-structured handling.** Raw FHIR/JSON lands in a `VARIANT` column and is queried with path syntax, eliminating a brittle pre-flattening step.
- **Operational features.** Zero-copy clones for instant dev environments, Time Travel for recovery, and a clustering key for partition pruning at scale.
