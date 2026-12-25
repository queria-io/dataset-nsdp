-- 就業者数は人口の 3 割から 8 割に収まる。単位の倍率の誤りを見つける
with latest as (
    select country_code, topic_code, arg_max(value, period_start) as value
    from {{ ref('observations') }}
    where indicator_code in ('LP_PE_NUM', 'LE_PE_NUM', 'LE_PE_SA_NUM')
    group by country_code, topic_code
)

select p.country_code, p.value as population, e.value as employment
from latest p
join latest e on e.country_code = p.country_code and e.topic_code = 'EMP'
where p.topic_code = 'POP' and e.value not between p.value * 0.3 and p.value * 0.8
