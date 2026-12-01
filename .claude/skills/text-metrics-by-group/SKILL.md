---
name: text-metrics-by-group
description: Método para comparar métricas de texto (longitud, signos, palabras, vocabulario típico de un grupo) entre grupos de cientos de miles de reseñas con DuckDB, de forma que se pueda repetir y comprobar. Úsala cuando haya que contar palabras, calcular tasas por cada 100 palabras, porcentajes de reseñas o palabras típicas de un grupo frente a otro.
---

# Métricas de texto por grupos con DuckDB

## Pasos

1. Abre la base en solo lectura: `duckdb.connect("data/yelp.duckdb", read_only=True)`. Solo
   `scripts/prepare_data.py` escribe en ella.
2. Separa el texto en palabras siempre de la misma forma:
   `regexp_extract_all(lower(text), '[a-z]+(?:''[a-z]+)*')`.
   Esa es la definición de palabra de todo el proyecto (cuenta contracciones como don't o i'm).
   Si se cambia, hay que cambiarla también en `00_prepare_reviews.sql`, en `04_*.sql` y en
   `scripts/verify_results.py`.
3. No busques palabras con `LIKE '%x%'`, porque `'%not%'` también encuentra nothing, notch o knot.
   Usa la lista de palabras: `list_contains(tokens, 'not')` o `list_has_any(tokens, [...])`.
4. Ten claro qué estás contando y dilo:
   - Porcentaje de reseñas: `count(*) FILTER (condición) / count(*)`, cuántas reseñas tienen al menos uno.
   - Tasa por 100 palabras: `sum(eventos) / sum(palabras) * 100`, es decir, el total entre el total.
     No hagas `avg(eventos / palabras)`, porque una reseña de una palabra con un "!" cuenta como un
     100 %. Quita las reseñas con 0 palabras y di cuántas eran.
   - Para vocabulario, frecuencia por reseña: cada palabra cuenta una vez por reseña
     (`list_distinct(tokens)` antes del `unnest`). Si no, una reseña que repite "worst" 20 veces
     pesa demasiado.
5. Si la distribución está muy sesgada (como la longitud) usa mediana y cuartiles (`median`,
   `quantile_cont(x, 0.25)`). La media solo como dato extra.
6. Para sacar las palabras típicas de un grupo A frente a otro B usa log-odds con suavizado de +1:
   `ln( ((dfA+1)/(nA-dfA+1)) / ((dfB+1)/(nB-dfB+1)) )`, con un mínimo de frecuencia (aquí 2.000
   reseñas) para que no salgan arriba palabras rarísimas por casualidad. Para desempatar ordena
   con `ORDER BY log_odds DESC, word` y así el ranking sale siempre igual.
7. Guarda cada consulta final en `queries/NN_nombre.sql` con un `ORDER BY` completo y genera su CSV
   con `uv run python scripts/run_analysis.py` (se guarda como `results/NN_nombre.csv`).
8. Comprueba en test: todas las consultas agrupan por `split`. Una diferencia entre estrellas solo
   se da por buena si el orden se mantiene en test (`results/verificacion_train_vs_test.csv`).

## Antes de dar una cifra, comprobar que

- lleva su n (reseñas del grupo, o palabras si es una tasa);
- sale de un CSV de `results/` y se dice cuál;
- los totales cuadran con 650.000 en train y 50.000 en test (`results/verificacion_cuadre_totales.csv`);
- se repite en test, y si el orden cambia se dice que no se distingue;
- la diferencia es mayor que lo que varía entre train y test (columna `max_abs_diff`), si no, no es una diferencia;
- se han mirado algunos textos de ejemplo (`results/muestra_revision_manual.csv`);
- habla de cómo se escribe y no de cuántas reseñas malas hay (el dataset está equilibrado).

## Cosas de DuckDB 1.5.6 que vienen bien

- `count(*) FILTER (condición)` para contar con condición.
- `list_filter(tokens, t -> t IN (...))`, `len(lista)`, `list_distinct` y `unnest`.
- `USING SAMPLE reservoir(2000 ROWS) REPEATABLE (42)` para sacar muestras que salgan siempre iguales.
- Algunas palabras reservadas como alias (`nulls`, `empty`...) dan error de sintaxis. Mejor `n_null`, `n_empty`.
