---
name: yelp-dataset
description: Columnas, calidad, trampas y limitaciones del dataset Yelp/yelp_review_full (650.000 reseñas de train + 50.000 de test) tal como está en data/yelp.duckdb. Úsala antes de escribir cualquier consulta o de interpretar cualquier cifra sobre las reseñas de Yelp.
---

# Dataset Yelp/yelp_review_full

Origen: Hugging Face `Yelp/yelp_review_full` (commit en `data/download/COMMIT.txt`).
Lo construyó Zhang et al. (2015) a partir del Yelp Dataset Challenge 2015 para clasificar texto.
Se descarga con `scripts/download_data.py` y se carga con `scripts/prepare_data.py`.

## Tablas en `data/yelp.duckdb`

### `reviews` (700.000 filas, una por reseña)
| columna | tipo | significado |
|---|---|---|
| `row_id` | BIGINT | id estable creado por nosotros (orden: split, fila del Parquet) |
| `split` | VARCHAR | `train` (650.000) o `test` (50.000). Son reseñas distintas (0 textos en común) |
| `source_row` | BIGINT | fila en el Parquet original |
| `label_raw` | BIGINT | etiqueta ORIGINAL, de **0 a 4** |
| `stars` | TINYINT | estrellas de **1 a 5** (`label_raw + 1`) |
| `text_raw` | VARCHAR | texto tal cual viene, **escapado** |
| `text` | VARCHAR | texto decodificado (usar este) |

### `review_features` (700.000 filas, misma clave `row_id`)
`n_chars`, `n_words`, `n_excl`, `n_caps_words`, `n_neg`, `mentions_service`, `mentions_food`, `has_but`.
Definiciones exactas en `queries/00_prepare_reviews.sql`. Verificadas contra una
reimplementación en Python (2.000 reseñas, 100 % de coincidencia: `results/verificacion_recuento_python.csv`).

## Trampas (comprobadas, con cifras)

1. **`label` va de 0 a 4, no de 1 a 5.** Usa siempre `stars`. Un `label = 4` es 5 estrellas.
2. **El texto viene escapado.** En `text_raw` un salto de línea es la secuencia literal
   barra + n (`\n`), una comilla es `\"` y una barra es `\\`. 350.784 de 700.000 reseñas (50,1 %)
   tienen `\n` literal y 125.990 tienen `\"`. Sin decodificar, "great.\n\nThe" se tokeniza como
   `great`, `n`, `nthe`: aparecen ~1.000.000 de palabras falsas `n` en train
   (`results/91_verificacion_escapes.csv`). **Nunca analices `text_raw`.**
3. **El dataset está equilibrado artificialmente: exactamente 130.000 reseñas por estrella en
   train y 10.000 en test.** NO refleja la distribución real de estrellas en Yelp (donde
   dominan las de 4 y 5). Por tanto:
   - "el 20 % de las reseñas son de 1 estrella" es un artefacto del muestreo, no un hallazgo;
   - la media de estrellas de todo el dataset es 3,0 por construcción;
   - solo se pueden comparar **cómo se escribe dentro de cada nivel de estrellas** o desviaciones
     respecto a esa referencia (20 % / 3,0), nunca "cuántas reseñas malas hay".
4. **Solo hay dos columnas de origen** (`label`, `text`). No hay negocio, categoría, ciudad, fecha
   ni usuario. No se puede saber si una reseña es de un restaurante, un hotel o una peluquería, ni
   si dos reseñas son del mismo autor o del mismo negocio.
5. **Inglés casi exclusivamente y solo ASCII** (0 reseñas con caracteres no ASCII: los emojis y
   tildes se perdieron en origen). Los emoticonos son de texto: `:)`, `:-p`.
6. **Reseñas muy cortas:** 28 con 0 palabras (p. ej. `.`, `:)`, `1`) y 3.159 con menos de 5
   palabras (`results/90_verificacion_totales.csv`). Exclúyelas de los cocientes por 100 palabras.
7. **21 reseñas con entidades HTML** (`&amp;`, `&quot;`). Efecto despreciable; no se corrigen.
8. **Sin nulos, sin textos vacíos y sin duplicados** (0 textos repetidos en las 700.000).
9. **Faltas de ortografía y apóstrofos raros**: `cant`, `dont`, `don' t` no se reconocen como
   negación con la definición actual (visto en la revisión manual): las negaciones están
   infraestimadas, igual en todos los niveles de estrellas.
10. Las palabras en MAYÚSCULAS incluyen siglas (`BBQ`, `AAA`, `USA`), no solo "gritos".

## Cómo usarla
- Agrupa siempre por `split` además de por `stars`; las conclusiones se sacan de `train` y se
  comprueban en `test`.
- Une con `review_features` por `row_id`, nunca por posición.
