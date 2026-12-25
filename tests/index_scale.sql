-- 指数は 1 から 100 万の間に収まる。単位の倍率の誤りを見つける
select country_code, indicator_code, frequency, median(value) as value
from {{ ref('observations') }}
where indicator_code like '%\_IX' escape '\'
group by country_code, indicator_code, frequency
having median(value) not between 1 and 1000000
