"""各国の主要経済統計（NSDP）のデータパイプライン。

1. nsdp: 各国の SDMX のファイルを取得し、作業中のカタログの _source に入れる
2. dbt: dbt ビルド
"""

import logging

from dbt.cli.main import dbtRunner

from pipelines import nsdp

logging.basicConfig(level=logging.INFO, format="%(message)s")


def dbt_build():
    dbt = dbtRunner()
    for command in (["deps"], ["build"], ["docs", "generate"]):
        if not dbt.invoke(command).success:
            raise SystemExit(f"dbt {' '.join(command)} failed")


def main():
    nsdp.fetch_all()
    dbt_build()


if __name__ == "__main__":
    main()
