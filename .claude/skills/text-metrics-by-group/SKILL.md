---
name: text-metrics-by-group
description: Método para comparar métricas de texto (longitud, signos, palabras, vocabulario característico) entre grupos de cientos de miles de documentos con DuckDB, de forma repetible y comprobable. Úsala cuando haya que contar palabras, calcular tasas por 100 palabras, porcentajes de documentos o palabras típicas de un grupo frente a otro.
---

# Métricas de texto por grupo con DuckDB

## Método
1. **Conecta en solo lectura**: `duckdb.connect("data/yelp.duckdb", read_only=True)`.
   Solo `scripts/prepare_data.py` escribe en la base.
2. **Tokeniza siempre igual**: `regexp_extract_all(lower(text), '[a-z]+(?:''[a-z]+)*')`.
   Es la definición de "palabra" de todo el proyecto (incluye contracciones: `don't`, `i'm`).
   Si la cambias, cámbiala en `00_prepare_reviews.sql`, en `04_*.sql` y en `scripts/verify_results.py`.
3. **No busques palabras con `LIKE '%x%'`**: `'%not%'` encuentra `nothing`, `notch`, `knot`.
   Usa la lista de tokens: `list_contains(tokens, 'not')`, `list_has_any(tokens, [...])`.
4. **Elige la unidad y dila**:
   - *% de documentos* (`count(*) FILTER (cond) / count(*)`): cuántas reseñas tienen al menos uno.
   - *Tasa por 100 palabras* = `sum(eventos) / sum(palabras) * 100` (**cociente de totales**).
     No uses `avg(eventos / palabras)`: una reseña de 1 palabra con un `!` pesa como 100 %.
     Excluye documentos con 0 palabras del cociente y di cuántos son.
   - *Frecuencia documental* para vocabulario: cada palabra cuenta **una vez por reseña**
     (`list_distinct(tokens)` antes de `unnest`). Si no, una reseña que repite "worst" 20 veces domina.
5. **Distribuciones sesgadas → mediana y cuartiles** (`median`, `quantile_cont(x, 0.25)`), y la media solo como dato adicional.
6. **Palabras características de A frente a B: log-odds con suavizado +1**
   `ln( ((dfA+1)/(nA-dfA+1)) / ((dfB+1)/(nB-dfB+1)) )` y un **mínimo de frecuencia**
   (aquí ≥ 2.000 documentos) para que palabras rarísimas no salgan arriba por azar.
   Desempata con `ORDER BY log_odds DESC, word` para que el ranking sea repetible.
7. **Guarda cada consulta final** en `queries/NN_nombre.sql` con `ORDER BY` completo y genera su
   CSV con `uv run python scripts/run_analysis.py` (→ `results/NN_nombre.csv`).
8. **Replica en test**: toda consulta agrupa por `split`. Una diferencia entre estrellas solo se
   reporta si el orden se mantiene en test (`results/verificacion_train_vs_test.csv`).

## Antes de dar una cifra
- [ ] ¿Lleva su **n** (reseñas del grupo, o palabras si es una tasa)?
- [ ] ¿Sale de un CSV de `results/`? Cita el fichero.
- [ ] ¿Los totales cuadran (650.000 train / 50.000 test)? → `results/verificacion_cuadre_totales.csv`
- [ ] ¿Se replica en test? Si el orden cambia, di "no distinguible".
- [ ] ¿La diferencia es mayor que la variación train↔test (`max_abs_diff`)? Si no, no es una diferencia.
- [ ] ¿Has mirado al menos unos cuantos textos de ejemplo (`results/muestra_revision_manual.csv`)?
- [ ] ¿Estás describiendo cómo se escribe, y no "cuántas reseñas malas hay"? (dataset equilibrado)

## Sintaxis DuckDB útil (versión 1.5.6)
- `count(*) FILTER (cond)` para contar condicionado.
- `list_filter(tokens, t -> t IN (...))`, `len(lista)`, `list_distinct`, `unnest`.
- `USING SAMPLE reservoir(2000 ROWS) REPEATABLE (42)` para muestras repetibles.
- Palabras reservadas como alias (`nulls`, `empty`...) dan error de sintaxis: usa `n_null`, `n_empty`.
