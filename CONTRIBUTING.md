# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
scripts/build.sh   # fdl clone → python main.py → fdl commit
```

公開せずに確かめるときは、手元の DuckDB ファイルに作ります。

```bash
uv run python -m ci.fetch
uv run dbt build --profiles-dir ci
```

178 個のファイルを 1 つずつ間を空けて取得します（10 分ほど）。取得できないファイルがあっても、前回の値を残して続けます。1 割を超えると止まります。毎週月曜に取り直します。

## 国を足す

1. [IMF の一覧](https://dsbb.imf.org/)から、その国の NSDP のページを開き、SDMX のファイルがあるかを見る
2. 公表機関の利用条件を読み、再配布できることを確かめる
3. `sources.json` に、国・公表機関・利用条件・ファイルの URL を足す。更新のたびにファイルの URL が変わる国は、`ページの URL#分野コード`（例: `…/egdds/#CPI`）と書くと、ページのリンクから探す。足した国のコードを `datapackage.json` の `spatial_coverage` にも書く
4. 人口・GDP・就業者数・輸出入額を世界銀行などの値と比べ、単位の倍率の誤りがあれば `models/statistics/stg/stg_series.sql` で直す
