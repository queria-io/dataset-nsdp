{# 国と公表機関の一覧。オーストリアは統計局と中央銀行の 2 つに分かれる #}

select country_code, iso2_code, country, publisher, license, license_url, page_url, unnest(files) as source_url
from read_json('sources.json')
