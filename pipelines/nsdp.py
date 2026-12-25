"""各国の National Summary Data Page（NSDP）が並べる SDMX のファイルを取得する。

ファイルの一覧は sources.json。IMF の ECOFIN の構造（SDMX-ML 2.1 の StructureSpecificData）は、
系列の属性と値の名前が共通なので、1 つの読み方で同じ形の行にする。
欧州の国などは GDP だけ国民経済計算の構造（NA_MAIN）で出すので、GDP の系列を ECOFIN のコードに直す。
更新のたびにファイルの URL が変わる国は、「NSDP のページの URL#分野コード」と書き、ページのリンクから探す。
"""

import json
import re
import time
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.error import HTTPError
from urllib.parse import urljoin

import pyarrow as pa
import pyarrow.parquet as pq

from shared.fetch import fetch
from shared.ingest import ingest

USER_AGENT = "dataset-nsdp"
TABLE = "nsdp._source.observations"
SOURCES = Path("sources.json")
# 配布元のうち、1 秒に 1 回までと決めている所（モンゴル）に合わせる
INTERVAL = 1.0
SERIES = ["DATA_DOMAIN", "REF_AREA", "INDICATOR", "COUNTERPART_AREA", "FREQ", "BASE_PER", "UNIT_MULT"]
OBSERVATION = ["TIME_PERIOD", "OBS_VALUE", "OBS_STATUS"]
# NA_MAIN の価格の種類（PRICES）と ECOFIN の指標。L は連鎖、Q は固定価格の実質
GDP = {"V": "NGDP", "L": "NGDP_R_CH", "Q": "NGDP_R"}
SCHEMA = pa.schema([(name.lower(), pa.string()) for name in SERIES + OBSERVATION])


def series_attributes(series: ET.Element) -> dict | None:
    """系列の属性を ECOFIN の名前で返す。NA_MAIN の系列は、自国通貨の GDP だけを使う。"""
    if "STO" not in series.attrib:
        return {name.lower(): series.get(name) for name in SERIES}
    wanted = {"STO": "B1GQ", "TRANSFORMATION": "N", "UNIT_MEASURE": "XDC"}
    if series.get("PRICES") not in GDP or any(series.get(name) != value for name, value in wanted.items()):
        return None
    adjusted = "" if series.get("ADJUSTMENT") == "N" else "_SA"
    return {
        **{name.lower(): series.get(name) for name in SERIES},
        "data_domain": "NAG",
        "indicator": f"{GDP[series.get('PRICES')]}{adjusted}_XDC",
        "counterpart_area": "_Z",
        "base_per": series.get("REF_YEAR_PRICE"),
    }


def rows(body: bytes) -> list[dict]:
    """SDMX の 1 ファイルを、1 行が 1 系列の 1 時期の行にする。"""
    series = [e for e in ET.fromstring(body).iter() if e.tag.split("}")[-1] == "Series"]
    return [
        attributes | {name.lower(): o.get(name) for name in OBSERVATION}
        for s in series
        if (attributes := series_attributes(s)) and attributes["indicator"]
        for o in s
        if o.tag.split("}")[-1] == "Obs"
    ]


def get(url: str, attempts: int = 6) -> bytes:
    """ファイルを取る。ルクセンブルクのサイトは、あるファイルにも 404 を返すことがあるので取り直す。"""
    time.sleep(INTERVAL)
    try:
        return fetch(url, user_agent=USER_AGENT)
    except HTTPError as error:
        if error.code != 404 or attempts <= 1:
            raise
    return get(url, attempts - 1)


def find(page: str, topic: str) -> bytes:
    """ページにあるファイルのうち、分野が topic のものを返す。名前に topic を含むファイルから順に見る。"""
    links = dict.fromkeys(re.findall(r'href="([^"]+\.xml)"', get(page).decode()))
    for link in sorted(links, key=lambda link: topic not in link):
        body = get(urljoin(page, link))
        if f'DATA_DOMAIN="{topic}"'.encode() in body:
            return body
    raise RuntimeError(f"{topic} のファイルがページに無い")


def fetch_file(url: str, out: Path) -> None:
    page, _, topic = url.partition("#")
    found = rows(find(page, topic) if topic else get(page))
    if not found:
        raise RuntimeError("値が 1 件も無い")
    pq.write_table(pa.Table.from_pylist(found, schema=SCHEMA), out / "observations.parquet")


def fetch_all(con=None) -> None:
    urls = [url for source in json.loads(SOURCES.read_text(encoding="utf-8")) for url in source["files"]]
    # テストが全部の国の値を調べるので、PR のビルド確認でも全部のファイルを取得する
    ingest(TABLE, dict.fromkeys(urls), fetch_file, remove_missing=True, sample=len(urls), con=con)
