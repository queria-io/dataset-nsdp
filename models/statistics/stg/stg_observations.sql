{# 値の無い時期（NaN・. など）は行にしない #}

select
    s.country_code,
    o.data_domain as topic_code,
    o.indicator as indicator_code,
    {{ frequency('o.freq') }} as frequency,
    case
        when length(trim(o.time_period)) = 4 then make_date(cast(trim(o.time_period) as integer), 1, 1)
        when o.time_period like '____-Q_'
            then make_date(cast(o.time_period[1:4] as integer), cast(o.time_period[7] as integer) * 3 - 2, 1)
        else strptime(trim(o.time_period) || '-01', '%Y-%m-%d')::date
    end as period_start,
    try_cast(o.obs_value as double) as value,
    o._unit as source_url
from {{ source('_source', 'observations') }} o
join {{ ref('stg_sources') }} s on s.source_url = o._unit
where isfinite(try_cast(o.obs_value as double))
