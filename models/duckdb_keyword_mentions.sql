-- Monthly count of stories mentioning DuckDB in the title or text.

select
    date_trunc('month', "timestamp") as month,
    count(*) as mentions
from {{ source('hn_external', 'hacker_news_2021_2022') }}
where type = 'story'
  and (title ilike '%duckdb%' or text ilike '%duckdb%')
group by 1

union all

select
    date_trunc('month', "timestamp") as month,
    count(*) as mentions
from {{ source('hn_external', 'hacker_news_2024_2025') }}
where type = 'story'
  and (title ilike '%duckdb%' or text ilike '%duckdb%')
group by 1

order by 1
