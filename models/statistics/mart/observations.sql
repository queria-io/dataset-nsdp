{# 指標に絞り込んで国を並べることが多いので、指標・国・周期・時期の順に並べる #}

select
    o.country_code as iso3_code,
    o.country_code,
    o.topic_code,
    o.indicator_code,
    o.frequency,
    o.period_start,
    round(o.value * power(10, s.unit_multiplier), 6) as value,
    o.value as published_value,
    o.source_url
from {{ ref('stg_observations') }} o
join {{ ref('stg_series') }} s using (country_code, topic_code, indicator_code, frequency)
order by o.indicator_code, o.country_code, o.frequency, o.period_start
