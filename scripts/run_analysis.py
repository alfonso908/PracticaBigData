"""Paso 3: ejecuta las consultas de análisis (queries/01_*.sql ... ) y guarda cada resultado en results/.

Uso:  uv run python scripts/run_analysis.py
La base se abre en SOLO LECTURA. Cada consulta NN_nombre.sql genera results/NN_nombre.csv.
"""

import csv
import time

import duckdb

from common import DATABASE_PATH, DOWNLOAD_DIR, QUERIES_DIR, RESULTS_DIR, ROOT


def main() -> None:
    if not DATABASE_PATH.exists():
        raise SystemExit("Falta data/yelp.duckdb: ejecuta antes scripts/prepare_data.py")
    RESULTS_DIR.mkdir(exist_ok=True)
    manifest = []
    with duckdb.connect(str(DATABASE_PATH), read_only=True) as con:
        for sql_file in sorted(QUERIES_DIR.glob("[0-9][0-9]_*.sql")):
            if sql_file.name.startswith("00_"):
                continue  # 00 es la preparación (escribe), no forma parte del análisis
            t0 = time.time()
            rel = con.sql(sql_file.read_text(encoding="utf-8"))
            cols, rows = rel.columns, rel.fetchall()
            out = RESULTS_DIR / f"{sql_file.stem}.csv"
            with out.open("w", newline="", encoding="utf-8") as f:
                w = csv.writer(f, lineterminator="\n")
                w.writerow(cols)
                w.writerows(rows)
            secs = time.time() - t0
            manifest.append((sql_file.relative_to(ROOT).as_posix(), out.relative_to(ROOT).as_posix(), len(rows)))
            print(f"  {sql_file.name:45s} -> {out.name} ({len(rows)} filas, {secs:.1f} s)")
    commit = (DOWNLOAD_DIR / "COMMIT.txt").read_text(encoding="utf-8").strip()
    with (RESULTS_DIR / "manifest.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["query", "result", "rows", "dataset_commit", "duckdb_version"])
        for q, r, n in manifest:
            w.writerow([q, r, n, commit, duckdb.__version__])
    print("Resultados guardados en results/")


if __name__ == "__main__":
    main()
