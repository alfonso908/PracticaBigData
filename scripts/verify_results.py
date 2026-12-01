"""Paso 4: comprobaciones independientes de los resultados.

Uso:  uv run python scripts/verify_results.py

1. Recuento en Python puro (módulo re, sin DuckDB) sobre una muestra aleatoria con semilla fija
   y comparación con review_features: ¿calcula SQL lo mismo que otra implementación?
2. Replicación train vs test: cada métrica por estrellas se compara entre las 650.000 reseñas de
   train y las 50.000 de test (independientes). Si el orden entre estrellas cambia, la cifra no es fiable.
3. Cuadre de totales de cada fichero de results/ (650.000 / 50.000).
4. Muestra para revisión manual (results/muestra_revision_manual.csv).
"""

import csv
import re

import duckdb

from common import DATABASE_PATH, RESULTS_DIR, SEED

SAMPLE_SIZE = 2000
WORD_RE = re.compile(r"[a-z]+(?:'[a-z]+)*")
CAPS_RE = re.compile(r"\b[A-Z]{3,}\b")
NEG_WORDS = {"not", "no", "never", "nothing", "nobody", "none", "nor", "neither", "nowhere"}
SERVICE = {"service", "staff", "waiter", "waitress", "server", "servers", "manager"}
FOOD = {"food", "dish", "dishes", "taste", "flavor", "menu", "meal"}


def decode(raw: str) -> str:
    """Decodificación independiente de la de SQL: recorre el texto carácter a carácter."""
    out, i = [], 0
    while i < len(raw):
        if raw[i] == "\\" and i + 1 < len(raw) and raw[i + 1] in "n\"\\":
            out.append({"n": "\n", '"': '"', "\\": "\\"}[raw[i + 1]])
            i += 2
        else:
            out.append(raw[i])
            i += 1
    return "".join(out)


def python_features(raw: str) -> dict:
    text = decode(raw)
    toks = WORD_RE.findall(text.lower())
    return {
        "n_words": len(toks),
        "n_excl": text.count("!"),
        "n_caps_words": len(CAPS_RE.findall(text)),
        "n_neg": sum(1 for t in toks if t in NEG_WORDS or t.endswith("n't")),
        "mentions_service": bool(SERVICE & set(toks)),
        "mentions_food": bool(FOOD & set(toks)),
        "has_but": "but" in toks,
    }


def write_csv(name: str, header: list, rows: list) -> None:
    with (RESULTS_DIR / name).open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(header)
        w.writerows(rows)
    print(f"  -> results/{name}")


def read_csv(name: str) -> list[dict]:
    with (RESULTS_DIR / name).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def check_python_recount(con) -> None:
    metrics = list(python_features("x").keys())
    rows = con.sql(f"""
        SELECT r.row_id, r.text_raw, {", ".join("f." + m for m in metrics)}
        FROM reviews r JOIN review_features f USING (row_id)
        USING SAMPLE reservoir({SAMPLE_SIZE} ROWS) REPEATABLE ({SEED})
        ORDER BY r.row_id
    """).fetchall()
    matches = {m: 0 for m in metrics}
    mismatches = []
    for row_id, raw, *sql_vals in rows:
        py = python_features(raw)
        for m, v in zip(metrics, sql_vals):
            if py[m] == v:
                matches[m] += 1
            else:
                mismatches.append([row_id, m, v, py[m]])
    write_csv("verificacion_recuento_python.csv", ["metric", "n_sample", "n_match", "pct_match"],
              [[m, len(rows), matches[m], round(100 * matches[m] / len(rows), 2)] for m in metrics])
    write_csv("verificacion_recuento_python_discrepancias.csv", ["row_id", "metric", "sql_value", "python_value"],
              mismatches)


def check_train_vs_test() -> None:
    files = {
        "01_longitud_por_estrellas.csv": ["median_words", "mean_words"],
        "02_intensidad_exclamaciones_mayusculas.csv": ["pct_with_excl", "excl_per_100w", "pct_with_caps", "caps_per_100w"],
        "03_negaciones_y_contraste.csv": ["pct_with_negation", "neg_per_100w", "pct_with_but"],
        "05_menciones_servicio_comida.csv": ["pct_service", "pct_food"],
    }
    out = []
    for fname, metrics in files.items():
        data = read_csv(fname)
        for m in metrics:
            train = {int(r["stars"]): float(r[m]) for r in data if r["split"] == "train"}
            test = {int(r["stars"]): float(r[m]) for r in data if r["split"] == "test"}
            order_train = sorted(train, key=lambda s: (train[s], s))
            order_test = sorted(test, key=lambda s: (test[s], s))
            max_diff = max(abs(train[s] - test[s]) for s in train)
            out.append([fname, m,
                        "-".join(map(str, order_train)), "-".join(map(str, order_test)),
                        order_train[0] == order_test[0] and order_train[-1] == order_test[-1],
                        order_train == order_test, round(max_diff, 3)])
    words = read_csv("04_palabras_caracteristicas_1_vs_5.csv")
    same = sum(r["same_sign_in_test"] == "True" for r in words)
    out.append(["04_palabras_caracteristicas_1_vs_5.csv", "same_sign_in_test",
                f"{same}/{len(words)} palabras", "", same == len(words), "", ""])
    write_csv("verificacion_train_vs_test.csv",
              ["file", "metric", "stars_order_train_low_to_high", "stars_order_test_low_to_high",
               "same_min_and_max", "same_full_order", "max_abs_diff"], out)


def check_totals() -> None:
    expected = {"train": 650_000, "test": 50_000}
    out = []
    for fname in ["01_longitud_por_estrellas.csv", "02_intensidad_exclamaciones_mayusculas.csv",
                  "03_negaciones_y_contraste.csv", "05_menciones_servicio_comida.csv",
                  "06_estrellas_por_tema.csv"]:
        data = read_csv(fname)
        for split, exp in expected.items():
            total = sum(int(r["n_reviews"]) for r in data if r["split"] == split)
            out.append([fname, split, total, exp, total == exp])
    write_csv("verificacion_cuadre_totales.csv", ["file", "split", "sum_n_reviews", "expected", "ok"], out)


def manual_sample(con) -> None:
    rows = con.sql(f"""
        WITH s AS (
            SELECT r.row_id, r.stars, r.text, f.n_words, f.n_excl, f.n_caps_words, f.n_neg,
                   f.mentions_service, f.mentions_food,
                   row_number() OVER (PARTITION BY r.stars ORDER BY hash(r.row_id + {SEED})) AS k
            FROM reviews r JOIN review_features f USING (row_id)
            WHERE r.split = 'train'
        )
        SELECT row_id, stars, n_words, n_excl, n_caps_words, n_neg, mentions_service, mentions_food,
               replace(left(text, 400), chr(10), ' / ') AS text_first_400
        FROM s WHERE k <= 6 ORDER BY stars, row_id
    """)
    write_csv("muestra_revision_manual.csv", rows.columns, rows.fetchall())


def main() -> None:
    with duckdb.connect(str(DATABASE_PATH), read_only=True) as con:
        check_python_recount(con)
        manual_sample(con)
    check_train_vs_test()
    check_totals()
    print("Verificación terminada.")


if __name__ == "__main__":
    main()
