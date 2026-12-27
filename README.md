# 各国の統計局が公表する主要な経済統計

日本・ドイツ・フランス・英国・スペイン・パキスタンなど 22 か国の、GDP、消費者物価、生産者物価、鉱工業生産、就業者、失業、賃金、人口、輸出入の統計です。どの国も同じ項目名で、1 つの表に入っています。

各国は、IMF のデータ公表基準に沿って、主要な統計を National Summary Data Page（NSDP）というページにまとめ、共通の形式（SDMX）のファイルを付けています。このデータセットは、そのファイルを各国のサイトから直接取得しています。

| テーブル | 内容 |
| --- | --- |
| `statistics.observations` | 国×指標×時期の値 |
| `statistics.series` | 国ごとにある指標の一覧（周期、単位の倍率、基準年、期間） |
| `statistics.countries` | 国と公表機関の一覧（利用条件、ページ） |

## 使い方

消費者物価の前年同月比（%）を国ごとに並べる:

```sql
SELECT iso3_code, period_start,
  100 * (value / lag(value, 12) OVER (PARTITION BY iso3_code ORDER BY period_start) - 1) AS change
FROM nsdp.statistics.observations
WHERE indicator_code = 'PCPI_IX' AND frequency = 'monthly'
  AND iso3_code <> 'HUN'  -- 前年 12 月を 100 とした値なので、この式では求められない
ORDER BY period_start DESC, iso3_code;
```

ある国にある指標を探す:

```sql
SELECT topic, indicator_code, frequency, first_period, last_period
FROM nsdp.statistics.series
WHERE iso3_code = 'JPN';
```

## 読むときの注意

- 指数の基準年は国によって違います。伸び率で比べてください
- 賃金は、国によって月額・週額・時間額・指数の違いがあります
- 国によって、ある指標とない指標があります。イスラエルとオーストリアの GDP などは、このデータセットにはありません
- `value` は、公表された値に単位の倍率を掛けたものです。公表された値は `published_value` にあります
- 倍率のとおりに掛けると桁が合わない系列は、倍率を直しています。チェコの就業者数・輸出入額・平均賃金、ルクセンブルクの就業者数、ラトビアの失業率と鉱工業生産指数、セルビアの人口、パナマの輸出入額、フィンランドの実質 GDP、スリナムの人口・輸出入額・1 人あたりの GDP などです。元の倍率は `series` の `published_unit_multiplier` にあります
- 指標コードと値の単位が合わない系列など、読むときに注意が要る系列は、`series` の `note` に書いています
- ジョージアの人口は、2025 年と 2026 年の間でつながりません。2025 年までの値は、2024 年の人口調査に合わせて改定する前のもので、世界銀行の値より数 % 少なくなります
- パナマの消費者物価は 2025 年 6 月、生産者物価は 2025 年第 1 四半期までです。配布元のファイルが、その後更新されていません。ほかの系列の最新の時期は `series` の `last_period` で確かめられます
- パナマの輸出額（`TXG_FOB_XDC`）と輸入額（`TMG_CIF_XDC`）は、コロン自由貿易地域の分を含みません。パナマ統計局が[自由貿易地域を除いて集計している](https://www.inec.gob.pa/archivos/P0705547520260122110743COMPILADO_ANUARIO%20COMERCIO%20EXTERIOR%20VOL%20%20I%20IMP%20Y%20II%20EXP%20A%C3%91O%202024.pdf)ためです。自由貿易地域の再輸出（`TRXFZ_FOB_XDC`）と輸入（`TMGFZ_CIF_XDC`）を足すと、世界銀行の値とほぼ同じになります
- スロベニアの輸出入額は、世界銀行の値より 1 割から 2 割小さくなります。スロベニア国内で付加価値税に登録した会社の貿易だけを数えるためです（[スロベニアの定義](https://dsbb.imf.org/sddsplus/dqaf-base/country/SVN/category/MET00)）
- オランダの輸出入額は、国境を越えた額でなく、所有権の移転で数えた額です。2024 年の輸入は、[国境を越えた額](https://www.cbs.nl/en-gb/figures/detail/85429ENG)より約 1 割小さくなります
- ハンガリーの消費者物価と生産者物価の指数は、前年 12 月を 100 とした値です。そのまま年の間で比べられません。ある月の前年同月比は、その月の値に前年 12 月の値を掛け、前年同月の値で割って求めます
- 就業者数は、国によって数える範囲が違います。フランス・オーストリア・オランダ・ルクセンブルクは雇用者だけで、自営業を含みません。オランダは仕事の件数です。ルクセンブルクは国外から通勤する人を含むので、国内に住む就業者より多くなります
- ジョージアの就業者数と失業率は、賃金か利益を得るために働いた人だけを就業者とする基準によります。世界銀行の値と比べて、2024 年の就業者数は約 2 割少なく、失業率は高くなります
- 英国の消費者物価指数は CPI です。世界銀行の英国の値は、持ち家の費用を含む CPIH と同じ伸び率です
- フィンランド・フランス・ハンガリー・オランダ・スペインの GDP は、指標の名前の付け方が違うファイルで公表されているので、名目を `NGDP_XDC`、連鎖方式の実質を `NGDP_R_CH_XDC`、固定価格の実質を `NGDP_R_XDC` に直しています。季節調整済みの値は `_SA` が付きます。フランスは季節調整済みの値だけです
- スリナムの付加価値額のうち 4 つの産業の系列は、公表されたファイルで同じ指標コードに 2 つの値が付いているので、含めていません
- スリナムの輸出額は、再輸出を含みません
- パキスタンの 2023 年の人口は、世界銀行の値より約 2.5% 少なくなります。国連の人口推計は、アザド・カシミールとギルギット・バルティスタンを含むように人口調査の値を調整しています
- パキスタンの GDP と労働力は、会計年度（7 月から翌年 6 月）の値です。2024 年度は `period_start` が 2023-07-01 です

## 出典と利用条件

利用条件は国ごとに違います。どの国も出典を示せば利用できます（ルクセンブルクは出典の表示も任意）。使う国の公表機関を出典として示してください。ブルネイは、加工した値であることも示してください。Queria は、時期の書き方と単位をそろえ、値の無い時期を除いています。

| 国 | 公表機関 | 利用条件 |
| --- | --- | --- |
| [ジョージア](https://nbg.gov.ge/en/page/nsdp) | National Statistics Office of Georgia (Geostat) | [出典を示せば商用も含め自由に利用できる](https://geostat.ge/en/page/monacemta-gamoyenebis-pirobebi) |
| [モンゴル](https://nsdp.nso.mn/) | National Statistics Office of Mongolia | [CC BY 4.0](https://www.nso.mn/en/terms_of_use) |
| [オーストリア](https://www.oenb.at/en/daten-und-forschung/individuelle-datenabfrage/sdds-plus/national-summary-data-page.html) | Statistics Austria | [出典を示せば商用も含め自由に利用できる](https://www.statistik.at/en/about-us/responsibilities-and-principles/legal-basis/website-information) |
| [オーストリア](https://www.oenb.at/en/daten-und-forschung/individuelle-datenabfrage/sdds-plus/national-summary-data-page.html) | Oesterreichische Nationalbank | [CC BY 4.0](https://www.oenb.at/en/Services/copyright-notice-and-disclaimer.html) |
| [チェコ](https://www.cnb.cz/en/statistics/sdds_plus/) | Czech Statistical Office | [CC BY 4.0](https://csu.gov.cz/conditions_for_use_and_further_dissemination) |
| [フィンランド](https://www.suomenpankki.fi/en/Statistics/economic-and-financial-data/) | Statistics Finland | [CC BY 4.0](https://stat.fi/en/about-us/get-to-know-statistics-finland/legislation/terms-of-use) |
| [フランス](https://www.insee.fr/en/statistiques/2136564) | Insee | [Licence Ouverte 2.0](https://insee.fr/en/information/2409130) |
| [ドイツ](https://www.destatis.de/EN/Themes/Economy/Short-Term-Indicators/IMF/NSDP.html) | Statistisches Bundesamt (Destatis) | [出典を示せば複製・配布できる](https://www.destatis.de/EN/Service/Legal-Notice/CopyrightGeneral.html) |
| [ハンガリー](https://www.ksh.hu/docs/eng/imf/sdds_plus.html) | Hungarian Central Statistical Office | [CC BY 4.0](https://www.ksh.hu/copyright_eng) |
| [イスラエル](https://boardsgenerator.cbs.gov.il/pages/WebParts/SddsPagePlus.aspx) | Israel Central Bureau of Statistics | [出典を示せば商用も含め利用できる](https://www.cbs.gov.il/en/Pages/Enduser-license.aspx) |
| [日本](https://www.e-stat.go.jp/en/data/nsdp/) | 政府統計の総合窓口（e-Stat） | [政府統計の総合窓口（e-Stat）利用規約（CC BY 4.0 と互換）](https://www.e-stat.go.jp/terms-of-use) |
| [ラトビア](https://www.csp.gov.lv/en/national_summary_data_page) | Central Statistical Bureau of Latvia | [CC BY 4.0](https://stat.gov.lv/en/about-osp) |
| [ルクセンブルク](https://statistiques.public.lu/fr/donnees/sdds-plus-ecofin.html) | STATEC | [CC0 1.0](https://statistiques.public.lu/en/support/notice.html) |
| [スウェーデン](https://www.scb.se/en/finding-statistics/thematic-areas/economic-statistics/sdds-plus-economic-and-financial-data/) | Statistics Sweden | [CC BY 4.0](https://www.scb.se/en/About-us/about-the-website-and-terms-of-use/) |
| [英国](http://www.ons.gov.uk/aboutus/IMFpage) | Office for National Statistics | [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/) |
| [オランダ](https://www.dnb.nl/statistieken/achtergrond-informatie/macrodata-voor-imf/) | Statistics Netherlands (CBS) | [CC BY 4.0](https://www.cbs.nl/en-gb/about-us/website/copyright) |
| [スロベニア](https://www.bsi.si/en/statistics/sddsplus) | Statistical Office of the Republic of Slovenia (SURS) | [出典を示せば商用も含め自由に利用できる](https://www.stat.si/StatWeb/en/StaticPages/Index/Copyright) |
| [スペイン](https://www.ine.es/en/fmi/nsdp_en.htm) | Instituto Nacional de Estadística (INE) | [CC BY 4.0](https://ine.es/dyngs/AYU/en/index.htm?cid=125) |
| [セルビア](https://www.stat.gov.rs/en-US/nsdp-serbia) | Statistical Office of the Republic of Serbia | [出典を示せば商用も含め利用できる](https://www.stat.gov.rs/en-us/copyright/) |
| [ブルネイ](https://www.deps.gov.bn/nsdp/) | Department of Economic Planning and Statistics | [出典と加工した旨を示せば自由に利用できる](https://deps.mofe.gov.bn/terms-of-use/) |
| [パキスタン](https://www.pbs.gov.pk/nsdp/) | Pakistan Bureau of Statistics | [出典を示せば商用も含め利用できる](https://www.pbs.gov.pk/data-dissemination/) |
| [パナマ](https://www.inec.gob.pa/pdnr/PanamaNSDP.htm) | Instituto Nacional de Estadística y Censo (INEC) | [CC BY 4.0](https://www.inec.gob.pa/) |
| [スリナム](https://statistics-suriname.org/enhanced-general-data-dissemination-standard-egdds/) | General Bureau of Statistics (ABS) | [CC BY 4.0](https://statistics-suriname.org/) |

日本の企業物価指数は日本銀行の統計なので、含めていません。

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
