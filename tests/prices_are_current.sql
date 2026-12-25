-- 消費者物価は毎月か四半期ごとに公表されるので、最新の値が半年より古い国は、配布元のファイルの更新が止まっている
{{ config(severity='warn') }}

select country_code, max(period_start) as last_period
from {{ ref('observations') }}
where indicator_code = 'PCPI_IX'
group by country_code
having max(period_start) < current_date - interval 6 month
