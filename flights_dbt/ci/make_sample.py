# Make a small sample of the raw scraper database for CI.

from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "data" / "flights.db"
OUT = Path(__file__).parent / "sample.duckdb"
N_FLIGHTS = 2000

# only the columns the dbt models read (legs.seat_pitch_short has text like "76 cm"
# in an integer column, and the pipeline doesn't use it)
COLUMNS = {
    "itin": "*",
    "legs": "itinerary_id, airline_code, flight_number, airline_name, aircraft, src, dst, "
            "departure_datetime, arrival_datetime, travel_time, emissions",
    "prices": "*",
}
NORM_ID = r"regexp_replace(itinerary_id, 'T\d{2}:\d{2}:\d{2}', '')"


def run(con, sql):
    return con.execute(sql).fetchall()   # duckdb 2.0: finish each result before the next query


OUT.unlink(missing_ok=True)
con = duckdb.connect(str(OUT))
run(con, f"ATTACH '{RAW.as_posix()}' AS raw (READ_ONLY)")

# pick flights by the id WITHOUT the departure time, so a flight whose time changed
# keeps all its versions (the duplicates int_flights has to remove)
run(con, f"""
    CREATE TEMP TABLE picked AS
    SELECT DISTINCT {NORM_ID} AS norm_id FROM raw.main.itin
    ORDER BY hash(norm_id)     -- looks random, but gives the same sample every run
    LIMIT {N_FLIGHTS}
""")
for table, cols in COLUMNS.items():
    run(con, f"CREATE TABLE {table} AS SELECT {cols} FROM raw.main.{table} "
             f"WHERE {NORM_ID} IN (SELECT norm_id FROM picked)")
    print(f"{table}: {run(con, f'SELECT count(*) FROM {table}')[0][0]:,} rows")

run(con, "DETACH raw")
con.close()
print(f"saved {OUT} ({OUT.stat().st_size / 1e6:.1f} MB)")
