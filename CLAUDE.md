# s3-ingest

dbt-duckdb project querying Parquet directly in S3 (no ingestion copy), after
the MotherDuck cookbook recipe "Build Hacker News Models From S3 With dbt".

## Commands

- `uv run dbt run --target local` — build into `local.db` (DuckDB file)
- `uv run dbt run --target prod` — build into `md:hacker_news_stats`
  (requires `MOTHERDUCK_TOKEN` env var; database must already exist)
- `uv run dbt test --target <local|prod>` — schema tests

## Layout

- `models/sources.yml` — S3 data declared via `meta.external_location`;
  `{name}` expands to the table name. Swap the bucket/prefix here to change
  input data.
- `models/*.sql` — one model per analytical table, materialized as `table`
- `profiles.yml` — in project root (not `~/.dbt/`); targets `local` and
  `prod`. No `dev` target.

## Constraints

- Python pinned to 3.12: dbt-core fails on 3.14 (mashumaro
  `UnserializableField` at import time). Re-test on dbt upgrades.
- Never hardcode the MotherDuck token; it is read from the environment.
- Private S3 buckets need a DuckDB `SECRET` (credential_chain locally, a
  persistent `CREATE SECRET IN MOTHERDUCK` for prod).
