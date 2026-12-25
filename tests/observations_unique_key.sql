-- 1 行が 1 か国の 1 指標の 1 時期
select country_code, topic_code, indicator_code, frequency, period_start, count(*) as n
from {{ ref('observations') }}
group by all
having count(*) > 1
