-- 一覧にある国は、どれも値を持つ
select iso3_code
from {{ ref('countries') }}
where iso3_code not in (select iso3_code from {{ ref('observations') }})
