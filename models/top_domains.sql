-- Top 20 domains stories link to.

with domains as (
    (
        select
            regexp_extract(url, 'https?://(?:www\.)?([^/]+)', 1) as domain,
            count(*) as story_count
        from {{ source('hn_external', 'hacker_news_2021_2022') }}
        where type = 'story'
        and url is not null
        and url <> ''
        group by domain
        order by story_count desc
        limit 20
    )

    union all

    (
        select
            regexp_extract(url, 'https?://(?:www\.)?([^/]+)', 1) as domain,
            count(*) as story_count
        from {{ source('hn_external', 'hacker_news_2024_2025') }}
        where type = 'story'
        and url is not null
        and url <> ''
        group by domain
        order by story_count desc
        limit 20
    )
)

select
    domain,
    sum(story_count) as story_count
from
    domains
group by
    1
