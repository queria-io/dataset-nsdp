-- 基準年に「該当なし」の印（_Z・0 など）を残さない
select country_code, topic_code, indicator_code, base_period
from {{ ref('series') }}
where not regexp_matches(base_period, '[1-9]') and base_period not like '%previous year%'
