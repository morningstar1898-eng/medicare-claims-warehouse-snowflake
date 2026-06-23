# Medicare Claims & Clinical Data Warehouse — Snowflake

*An end-to-end Snowflake data warehouse for healthcare claims — dimensional modeling over 500K+ records, semi-structured FHIR ingestion, native change-data-capture, and the cloud-warehouse features that make it production-grade.*

**`500K+ claims modeled into a star schema`** &nbsp;|&nbsp; **`FHIR/JSON ingested via VARIANT`** &nbsp;|&nbsp; **`Native CDC with Streams + Tasks`** &nbsp;|&nbsp; **`Zero-copy clones · Time Travel · Clustering`**

---

## Business Problem

Healthcare payers and providers sit on enormous, messy claims and clinical data — structured claim lines alongside deeply nested FHIR/JSON, arriving continuously. Traditional warehouses force teams to choose between performance and flexibility, pre-flatten semi-structured data through brittle pipelines, and stand up heavy orchestration for incremental loads. This project builds a Snowflake warehouse that handles all of it: a layered, governed architecture that models 500K+ Medicare claims into an analytics-ready star schema, ingests semi-structured FHIR without pre-flattening, and keeps a curated layer current with a serverless change-data-capture pipeline.

## Architecture

See [`docs/architecture.md`](docs/architecture.md). In short: `RAW → STAGING → MARTS` inside `HEALTHCARE_DW`, with **compute separated from storage** (`LOAD_WH` for ingestion, `ANALYTICS_WH` for queries).

## Snowflake features demonstrated — and *why* each was chosen

| Feature | What it does here | Why it's the right tool |
|---|---|---|
| **Virtual warehouses** | `LOAD_WH` + `ANALYTICS_WH` | Compute is decoupled from storage, so loads never slow analytics; each auto-suspends to control cost. |
| **Layered schemas** | RAW → STAGING → MARTS | Traceability and safe rebuilds — each layer has one job. |
| **VARIANT** | FHIR/JSON in one column, queried by path (`data:address:city`) | Ingest semi-structured healthcare data as-is — no rigid schema, no brittle flattening pipeline. |
| **GENERATOR** | Synthesized 500K realistic claims | Build and load-test a real warehouse without sourcing a file. |
| **Star schema** | `fact_claims` + `dim_provider`/`dim_drug` | Fast joins and an intuitive model for BI and stakeholders. |
| **Zero-copy clone** | Instant `DEV` copy of MARTS | A full prod-size dev environment in seconds at no extra storage cost. |
| **Time Travel** | `DROP` + `UNDROP` recovery | Accidental changes are recoverable without restoring a backup. |
| **Streams** | CDC on `claims_raw` | Process only what's new, not a full refresh. |
| **Clustering key** | `fact_claims` clustered on `claim_date` | Date-filtered queries prune micro-partitions instead of full-scanning. |
| **Tasks** | Scheduled, condition-gated load from the stream | Serverless incremental pipeline — no external orchestrator; does no work (and incurs no cost) when there's no new data. |

## Key findings (from the synthetic dataset)

- **500,000 claims** spanning Jan–Dec 2025, **~$1.26B** total paid.
- **Top provider:** ~1,112 claims / ~$2.82M paid (via `fact_claims ⋈ dim_provider`).
- **March 2025:** 42,629 claims / ~$107M — the date-filtered query the clustering key optimizes.
- **CDC pipeline verified:** Stream captured 3 new claims → Task loaded exactly those 3 into the curated table.

## Project structure

```text
medicare-claims-warehouse-snowflake/
├── sql/
│   ├── 00_setup_warehouses.sql     -- compute/storage separation
│   ├── 01_database_schemas.sql     -- RAW / STAGING / MARTS
│   ├── 02_variant_fhir.sql         -- semi-structured (VARIANT) ingestion
│   ├── 03_generate_data.sql        -- 500K synthetic claims (GENERATOR)
│   ├── 04_star_schema.sql          -- dimensions + fact + analytics query
│   ├── 05_clone_timetravel.sql     -- zero-copy clone + Time Travel
│   ├── 06_streams.sql              -- change data capture
│   ├── 07_clustering.sql           -- clustering key + partition pruning
│   └── 08_tasks.sql                -- scheduled incremental pipeline
├── docs/
│   └── architecture.md
├── screenshots/
└── README.md
```

## How to reproduce

1. Create a free Snowflake trial account and open a SQL worksheet (Snowsight → **Projects → Workspaces → + → SQL file**).
2. Run the files in `sql/` in order (`00` → `08`). Each is idempotent (`IF NOT EXISTS` / `CREATE OR REPLACE`).
3. Inspect the result of each script — the warehouse, the VARIANT shred, the star-schema query, the clone/Time-Travel counts, the stream change set, and the Task-loaded curated rows.

## Tech stack

| Layer | Tools |
|---|---|
| Cloud warehouse | Snowflake (Snowsight) |
| Modeling | SQL, dimensional (star schema) |
| Semi-structured | VARIANT, `OBJECT_CONSTRUCT`, path queries |
| Pipeline | Streams + Tasks (native CDC) |
| Performance | Clustering keys, micro-partition pruning |

## Connect

- **LinkedIn:** [meagan-parsons-37321a177](https://www.linkedin.com/in/meagan-parsons-37321a177)
- **GitHub:** [morningstar1898-eng](https://github.com/morningstar1898-eng)
- **Portfolio:** [career-os-beta-gray.vercel.app](https://career-os-beta-gray.vercel.app)
