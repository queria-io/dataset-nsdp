{# 値の無い時期（NaN・. など）は行にしない。
   パキスタンの GDP と労働力は会計年度（7 月から翌年 6 月）で書かれているので、実際の初日に直す
   1 つのファイルの中で同じ指標コードに違う値が付いている系列は、どちらの値か決められないので除く #}

with observations as (
    select
        o.country_code,
        o.data_domain as topic_code,
        o.indicator as indicator_code,
        {{ frequency('o.freq') }} as frequency,
        cast(case
            when length(trim(o.time_period)) = 4 then make_date(cast(trim(o.time_period) as integer), 1, 1)
            when o.time_period like '____-Q_'
                then make_date(cast(o.time_period[1:4] as integer), cast(o.time_period[7] as integer) * 3 - 2, 1)
            else strptime(trim(o.time_period) || '-01', '%Y-%m-%d')::date
        end
        - case
            when o.country_code = 'PAK' and (o.data_domain = 'NAG' or contains(o.indicator, '_FY_')) then interval 6 month
            else interval 0 month
        end as date) as period_start,
        try_cast(o.obs_value as double) as value,
        o._unit as source_url
    from {{ ref('raw_observations') }} o
    where isfinite(try_cast(o.obs_value as double))
)

select o.*
from observations o
anti join (
    select country_code, topic_code, indicator_code, frequency
    from observations
    group by country_code, topic_code, indicator_code, frequency, period_start
    having count(distinct value) > 1
) using (country_code, topic_code, indicator_code, frequency)
