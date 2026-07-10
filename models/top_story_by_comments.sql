-- Top story per month, ranked by comment count.

with stories as (

    select
        id,
        title,
        "by" as author,
        descendants as comment_count,
        year("timestamp") as story_year,
        month("timestamp") as story_month
    from {{ source('hn_external', 'hacker_news_2021_2022') }}
    where type = 'story'
      and descendants is not null
      and not coalesce(dead, false)
      and not coalesce(deleted, false)

    union all

    select
        id,
        title,
        "by" as author,
        descendants as comment_count,
        year("timestamp") as story_year,
        month("timestamp") as story_month
    from {{ source('hn_external', 'hacker_news_2024_2025') }}
    where type = 'story'
      and descendants is not null
      and not coalesce(dead, false)
      and not coalesce(deleted, false)
),

ranked as (

    select
        *,
        row_number() over (
            partition by story_year, story_month
            order by comment_count desc
        ) as monthly_rank
    from stories

)

select
    story_year,
    story_month,
    id,
    title,
    author,
    comment_count
from ranked
where monthly_rank = 1
order by story_year, story_month
