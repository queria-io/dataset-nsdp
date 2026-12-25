"""各国の National Summary Data Page（NSDP）が並べる SDMX のファイルを取得する。

ファイルの一覧は sources.json。どの国も IMF の ECOFIN の構造（SDMX-ML 2.1 の StructureSpecificData）で、
系列の属性と値の名前が共通なので、1 つの読み方で同じ形の行にする。
"""

import json
import time
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.error import HTTPError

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
SCHEMA = pa.schema([(name.lower(), pa.string()) for name in SERIES + OBSERVATION])


def rows(body: bytes) -> list[dict]:
    """SDMX の 1 ファイルを、1 行が 1 系列の 1 時期の行にする。"""
    series = [e for e in ET.fromstring(body).iter() if e.tag.split("}")[-1] == "Series"]
    return [
        {name.lower(): source.get(name) for source, names in ((s, SERIES), (o, OBSERVATION)) for name in names}
        for s in series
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


def fetch_file(url: str, out: Path) -> None:
    found = rows(get(url))
    if not found:
        raise RuntimeError("値が 1 件も無い")
    pq.write_table(pa.Table.from_pylist(found, schema=SCHEMA), out / "observations.parquet")


def fetch_all(con=None) -> None:
    urls = [url for source in json.loads(SOURCES.read_text(encoding="utf-8")) for url in source["files"]]
    ingest(TABLE, dict.fromkeys(urls), fetch_file, remove_missing=True, con=con)
