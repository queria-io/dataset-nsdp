{# 系列の属性。単位の倍率は、公表された値のとおりに掛けると桁が合わない系列だけ直す。
   どれも人口や同じ国のほかの統計と比べて確かめた:
   - チェコの就業者数は千人、輸出入は 10 億コルナ、平均賃金は 1 コルナ
   - ルクセンブルクの就業者数は千人
   - ラトビアの失業率は %、鉱工業生産は指数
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
        when o.country_code = 'LVA' and o.indicator in ('LU_RATE', 'AIP_SA_IX') then 0
        else cast(o.unit_mult as integer)
    end as unit_multiplier,
    cast(o.unit_mult as integer) as published_unit_multiplier,
    -- 基準年の無い系列には、「該当なし」を表す _Z や 0 が書かれている
    case when upper(trim(o.base_per)) not in ('', '_Z', '0') then trim(o.base_per) end as base_period,
    case
        when o.country_code = 'GEO' and o.data_domain = 'MET' then '指標のコードは自国通貨だが、値は米ドル'
        when o.country_code = 'FIN' and o.indicator = 'LCEA_XDC' then '指標のコードは自国通貨だが、値は指数'
        when o.country_code = 'SVN' and o.indicator = 'LCEA_IX' then '1 つ前の期間を 100 とした値'
        when o.country_code = 'PAN' and o.indicator in ('TXG_FOB_XDC', 'TMG_CIF_XDC')
            then 'コロン自由貿易地域の輸入と再輸出を含まない。含めるには TMGFZ_CIF_XDC と TRXFZ_FOB_XDC を足す'
        when o.country_code = 'HUN' and o.indicator in ('PCPI_IX', 'PPPI_IX')
            then '前年 12 月を 100 とした値。年をまたいで比べられない'
        when o.country_code = 'HUN' and o.indicator = 'LCEA_IX' then '前年の同じ月を 100 とした値'
        when o.country_code = 'SWE' and o.indicator = 'AIP_SA_IX'
            then '基準年は 2015 と書かれているが、値は 2015 年の平均が 100 にならない（約 86）'
        when o.country_code = 'FRA' and o.indicator = 'LE_PE_SA_NUM' then '雇用者だけ。自営業を含まない'
        when o.country_code = 'AUT' and o.indicator = 'LE_PE_NUM' then '社会保険に登録された雇用の件数。自営業を含まない'
        when o.country_code = 'NLD' and o.indicator in ('LE_PE_NUM', 'LE_PE_SA_NUM')
            then '雇用者の仕事の件数。1 人が 2 つの仕事を持つと 2 件と数え、自営業を含まない'
        when o.country_code = 'LUX' and o.indicator = 'LE_PE_NUM'
            then '国内で働く雇用者。国外から通勤する人を含み、自営業を含まない'
        when o.country_code in ('AUT', 'LUX') and o.indicator = 'LU_PE_NUM' then '職業紹介所に登録した人の数'
        when o.country_code = 'GEO' and o.data_domain in ('EMP', 'UEM')
            then '賃金か利益を得るために働いた人だけを就業者とする、2013 年の国際基準による値'
        when o.country_code = 'NLD' and o.data_domain = 'MET'
            then '所有権の移転で数えた額。国境を越えた額は、これより輸入で約 11%、輸出で約 3% 多い（2024 年）'
        when o.country_code = 'SVN' and o.data_domain = 'MET' then 'スロベニアで付加価値税に登録した会社の貿易だけ'
        when o.country_code = 'GEO' and o.data_domain = 'POP'
            then '2025 年までは、2024 年の人口調査に合わせて改定する前の値。2026 年は改定後の値で、2025 年と比べられない'
        when o.country_code = 'PAK' and (o.data_domain = 'NAG' or contains(o.indicator, '_FY_'))
            then '会計年度（7 月から翌年 6 月）の値'
    end as note,
    o._unit as source_url
from {{ ref('raw_observations') }} o
