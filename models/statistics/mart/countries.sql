select distinct country_code as iso3_code, country_code, iso2_code, country, publisher, license, license_url, page_url
from {{ ref('stg_sources') }}
order by country_code, publisher
