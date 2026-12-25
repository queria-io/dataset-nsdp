-- 1 行が 1 か国の 1 指標の 1 周期
select country_code, topic_code, indicator_code, frequency, count(*) as n
from {{ ref('series') }}
group by all
having count(*) > 1
