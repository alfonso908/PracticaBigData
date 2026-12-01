"""Paso 2: crea data/yelp.duckdb ejecutando queries/00_prepare_reviews.sql.

Uso:  uv run python scripts/prepare_data.py
Es el ÚNICO script que escribe en la base. Los demás la abren en solo lectura.
"""

import os
import time

import duckdb

from common import DATABASE_PATH, DOWNLOAD_DIR, QUERIES_DIR, ROOT


def main() -> None:
    if not (DOWNLOAD_DIR / "yelp_review_full").exists():
        raise SystemExit("Faltan los datos: ejecuta antes scripts/download_data.py")
    os.chdir(ROOT)  # las rutas del SQL son relativas a la raíz del repositorio
    if DATABASE_PATH.exists():
        DATABASE_PATH.unlink()
    sql = (QUERIES_DIR / "00_prepare_reviews.sql").read_text(encoding="utf-8")
    t0 = time.time()
    with duckdb.connect(str(DATABASE_PATH)) as con:
        con.execute(sql)
        for split, n in con.sql("SELECT split, count(*) FROM reviews GROUP BY 1 ORDER BY 1").fetchall():
            print(f"  reviews[{split}] = {n:,} filas")
        n_feat = con.sql("SELECT count(*) FROM review_features").fetchone()[0]
        print(f"  review_features = {n_feat:,} filas")
    print(f"Base creada en {DATABASE_PATH.relative_to(ROOT)} ({time.time() - t0:.0f} s)")


if __name__ == "__main__":
    main()
