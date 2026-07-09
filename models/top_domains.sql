-- Top 20 domains stories link to.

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
