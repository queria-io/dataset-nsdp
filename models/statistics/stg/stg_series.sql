{# 系列の属性。単位の倍率は、公表された値のとおりに掛けると桁が合わない系列だけ直す。
   どれも人口や同じ国のほかの統計と比べて確かめた:
   - チェコの就業者数は千人、輸出入と貿易収支は 10 億コルナ、平均賃金は 1 コルナ
   - ルクセンブルクの就業者数は千人
   - ラトビアの失業率は % #}

select distinct
    s.country_code,
    o.data_domain as topic_code,
    o.indicator as indicator_code,
    {{ frequency('o.freq') }} as frequency,
    case
        when s.country_code in ('CZE', 'LUX') and o.data_domain = 'EMP' and o.indicator like '%\_NUM' escape '\' then 3
        when s.country_code = 'CZE' and o.data_domain = 'MET' then 9
        when s.country_code = 'CZE' and o.indicator = 'LCEA_XDC' then 0
        when s.country_code = 'LVA' and o.indicator = 'LU_RATE' then 0
        else cast(o.unit_mult as integer)
    end as unit_multiplier,
    cast(o.unit_mult as integer) as published_unit_multiplier,
    nullif(o.base_per, '') as base_period,
    case
        when s.country_code = 'GEO' and o.data_domain = 'MET' then '指標のコードは自国通貨だが、値は米ドル'
        when s.country_code = 'FIN' and o.indicator = 'LCEA_XDC' then '指標のコードは自国通貨だが、値は指数'
    end as note,
    s.source_url
from {{ source('_source', 'observations') }} o
join {{ ref('stg_sources') }} s on s.source_url = o._unit
