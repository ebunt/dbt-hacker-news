# s3-ingest

dbt models built directly on Parquet in S3 — no copy/load step. DuckDB (and
MotherDuck) read the files in place via a dbt source with an
`external_location`. Based on the MotherDuck recipe
[Build Hacker News Models From S3 With dbt](https://motherduck.com/docs/cookbook/dbt-ingestion-s3).

## How it works

```mermaid
flowchart LR
    S3[("S3 Parquet")] -->|read in place| SRC["dbt source\n(external_location)"]
    SRC --> M["models/*.sql"]
    M -->|--target local| L[("local.db (DuckDB)")]
    M -->|--target prod| MD[("md:hacker_news_stats (MotherDuck)")]
```

The source is declared in `models/sources.yml`; `{name}` expands to each table
name, so `{{ source('hn_external', 'hacker_news_2024_2025') }}` compiles to a
direct S3 Parquet scan.

## Run

Local (writes `local.db` in the project root; this is the default target):

```sh
uv run dbt run --target local
uv run dbt test --target local
```

MotherDuck (database must exist: `CREATE DATABASE IF NOT EXISTS hacker_news_stats;`):

```sh
export MOTHERDUCK_TOKEN=...   # never commit this
uv run dbt run --target prod
uv run dbt test --target prod
```

## Models

- `top_story_by_comments` — top story per month by comment count
- `duckdb_keyword_mentions` — monthly count of stories mentioning DuckDB
- `top_domains` — top 20 domains stories link to

## Adapting to your own data

1. Point `external_location` in `models/sources.yml` at your bucket. Globs and
   hive partitioning work:

   ```yaml
   meta:
     external_location: "s3://my-bucket/exposures/{name}/*.parquet"
   ```

2. For CSV, wrap the location in a reader call instead:

   ```yaml
   meta:
     external_location: "read_csv('s3://my-bucket/{name}/*.csv', header=true)"
   ```

3. For a private bucket, create a DuckDB secret before running. Locally, the
   simplest is the AWS credential chain (uses your profile/SSO):

   ```sql
   CREATE SECRET (TYPE s3, PROVIDER credential_chain);
   ```

   On MotherDuck, create a persistent secret once:

   ```sql
   CREATE SECRET IN MOTHERDUCK (TYPE s3, KEY_ID '...', SECRET '...', REGION '...');
   ```

4. Rename the MotherDuck database in `profiles.yml` (`md:...`) and create it
   first; dbt does not create databases.

## Notes

- Requires Python 3.12: dbt-core does not yet run on 3.14
  (mashumaro serialization error).
- `profiles.yml` lives in the project root and is picked up automatically;
  there is no `dev` target — use `local`.
