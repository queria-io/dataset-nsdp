select distinct iso3_code, iso2_code, country, publisher, license, license_url, page_url
from {{ ref('stg_sources') }}
order by iso3_code, publisher
