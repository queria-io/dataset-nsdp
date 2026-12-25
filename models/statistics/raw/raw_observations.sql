{# 各国のファイルの値に、どの国のファイルかを付ける #}

select o.*, s.country_code
from {{ source('_source', 'observations') }} o
join (select country_code, unnest(files) as source_url from {{ ref('raw_sources') }}) s
    on s.source_url = o._unit
