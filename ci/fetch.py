"""PR のビルド確認用に、手元の DuckDB ファイルへ取り込む。"""

import logging
from pathlib import Path

import duckdb

from pipelines import nsdp

logging.basicConfig(level=logging.INFO, format="%(message)s")
Path("target").mkdir(exist_ok=True)
with duckdb.connect("target/nsdp.duckdb") as con:
    nsdp.fetch_all(con)
