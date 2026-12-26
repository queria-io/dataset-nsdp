select
    s.country_code as iso3_code,
    s.country_code,
    s.topic_code,
    case s.topic_code
        when 'NAG' then '国民経済計算（GDP）'
        when 'CPI' then '消費者物価'
        when 'PPI' then '生産者物価'
        when 'IND' then '鉱工業生産'
        when 'EMP' then '就業者'
        when 'UEM' then '失業'
        when 'WOE' then '賃金'
        when 'LMI' then '労働市場（就業・失業・賃金）'
        when 'POP' then '人口'
        when 'MET' then '輸出入'
    end as topic,
    s.indicator_code,
    contains(s.indicator_code || '_', '_SA_') as is_seasonally_adjusted,
    s.frequency,
    s.unit_multiplier,
    s.published_unit_multiplier,
    s.base_period,
    s.note,
    o.first_period,
    o.last_period,
    s.source_url
from {{ ref('stg_series') }} s
join (
    select country_code, topic_code, indicator_code, frequency,
        min(period_start) as first_period, max(period_start) as last_period
    from {{ ref('stg_observations') }}
    group by all
) o using (country_code, topic_code, indicator_code, frequency)
order by s.country_code, s.topic_code, s.indicator_code, s.frequency
