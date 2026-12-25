-- 一覧にある国は、どれも値を持つ
select country_code
from {{ ref('countries') }}
where country_code not in (select country_code from {{ ref('observations') }})
