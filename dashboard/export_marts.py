"""Export the dbt marts to CSV for the Looker Studio dashboard.

Run from the project root after `dbt build`:  python dashboard/export_marts.py
"""
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "data" / "flights_dbt.duckdb"
OUT = Path(__file__).parent / "data"
MARTS = ["mart_overview", "mart_price_by_days_left", "mart_airline_price_drops",
         "mart_route_prices", "mart_scraper_coverage"]

OUT.mkdir(exist_ok=True)
con = duckdb.connect(str(DB), read_only=True)
for name in MARTS:
    path = OUT / f"{name}.csv"
    con.execute(f"COPY {name} TO '{path.as_posix()}' (HEADER)").fetchall()
    n = con.execute(f"SELECT count(*) FROM {name}").fetchall()[0][0]
    print(f"{path.name}: {n:,} rows, {path.stat().st_size / 1e3:.0f} KB")
