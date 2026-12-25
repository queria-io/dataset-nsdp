{# 系列の属性。単位の倍率は、公表された値のとおりに掛けると桁が合わない系列だけ直す。
   どれも人口や同じ国のほかの統計と比べて確かめた:
   - チェコの就業者数は千人、輸出入は 10 億コルナ、平均賃金は 1 コルナ
   - ルクセンブルクの就業者数は千人
   - ラトビアの失業率は %
   - セルビアの人口は 1 人
   - パナマの輸出入は 1 バルボアと 1 キログラム。自由貿易地域の重さは千トン
   - スリナムの人口・輸出入・1 人あたりの GDP・伸び率・デフレーターは、公表された値のまま
   - フィンランドの実質 GDP は百万ユーロ #}

select distinct
    o.country_code,
    o.data_domain as topic_code,
    o.indicator as indicator_code,
    {{ frequency('o.freq') }} as frequency,
    case
        when o.country_code in ('CZE', 'LUX') and o.data_domain = 'EMP' and o.indicator like '%\_NUM' escape '\' then 3
        when o.country_code = 'CZE' and o.data_domain = 'MET' then 9
        when o.country_code = 'CZE' and o.indicator = 'LCEA_XDC' then 0
        when o.country_code = 'PAN' and o.indicator in ('PAN_MET_MCT_XDC', 'TMGFZ_CIF_XDC', 'TRXFZ_FOB_XDC') then 3
        when o.country_code = 'PAN' and o.indicator in ('PAN_MET_MCT_KG', 'TMGFZ_R_KG', 'TRXFZ_R_KG') then 6
        when o.country_code = 'PAN' and o.data_domain = 'MET' then 0
        when o.country_code = 'FIN' and o.indicator = 'NGDP_R_CH_XDC' then 6
        when o.country_code = 'SUR'
            and (o.data_domain in ('POP', 'MET') or o.indicator in ('NGDP_D', 'NGDPPC_XDC') or o.indicator like '%GRATE') then 0
        when o.country_code = 'SRB' and o.data_domain = 'POP' then 0
        when o.country_code = 'LVA' and o.indicator = 'LU_RATE' then 0
        else cast(o.unit_mult as integer)
    end as unit_multiplier,
    cast(o.unit_mult as integer) as published_unit_multiplier,
    nullif(o.base_per, '') as base_period,
    case
        when o.country_code = 'GEO' and o.data_domain = 'MET' then '指標のコードは自国通貨だが、値は米ドル'
        when o.country_code = 'FIN' and o.indicator = 'LCEA_XDC' then '指標のコードは自国通貨だが、値は指数'
        when o.country_code = 'SVN' and o.indicator = 'LCEA_IX' then '1 つ前の期間を 100 とした値'
        when o.country_code = 'PAN' and o.indicator in ('TXG_FOB_XDC', 'TMG_CIF_XDC')
            then 'コロン自由貿易地域の輸入と再輸出を含まない。含めるには TMGFZ_CIF_XDC と TRXFZ_FOB_XDC を足す'
        when o.country_code = 'GEO' and o.data_domain = 'POP'
            then '2025 年までは、2024 年の人口調査に合わせて改定する前の値。2026 年は改定後の値で、2025 年と比べられない'
        when o.country_code = 'PAK' and (o.data_domain = 'NAG' or contains(o.indicator, '_FY_'))
            then '会計年度（7 月から翌年 6 月）の値'
    end as note,
    o._unit as source_url
from {{ ref('raw_observations') }} o
