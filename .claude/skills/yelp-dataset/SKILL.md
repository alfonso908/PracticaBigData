---
name: yelp-dataset
description: Columnas, calidad, trampas y limitaciones del dataset Yelp/yelp_review_full (650.000 reseñas de train y 50.000 de test) tal y como está en data/yelp.duckdb. Úsala antes de escribir cualquier consulta o de interpretar cualquier cifra sobre las reseñas.
---

# Dataset Yelp/yelp_review_full

Viene de Hugging Face (`Yelp/yelp_review_full`, el commit descargado se guarda en
`data/download/COMMIT.txt`). Lo hicieron Zhang et al. en 2015 a partir del Yelp Dataset Challenge
para entrenar clasificadores de texto. Se descarga con `scripts/download_data.py` y se carga en
DuckDB con `scripts/prepare_data.py`.

## Tablas de data/yelp.duckdb

### reviews (700.000 filas, una por reseña)

| columna | tipo | qué es |
|---|---|---|
| row_id | BIGINT | identificador que creo yo (ordenado por split y fila del Parquet) |
| split | VARCHAR | `train` (650.000) o `test` (50.000). No comparten ningún texto |
| source_row | BIGINT | fila en el Parquet original |
| label_raw | BIGINT | etiqueta original, va de 0 a 4 |
| stars | TINYINT | estrellas de 1 a 5 (label_raw + 1) |
| text_raw | VARCHAR | texto tal cual viene, escapado |
| text | VARCHAR | texto ya decodificado, es el que hay que usar |

### review_features (700.000 filas, se une por row_id)

Columnas: n_chars, n_words, n_excl, n_caps_words, n_neg, mentions_service, mentions_food, has_but.
Cómo se calcula cada una está en `queries/00_prepare_reviews.sql`. Las he comprobado volviendo a
calcularlas en Python en 2.000 reseñas y coinciden todas (`results/verificacion_recuento_python.csv`).

## Problemas del dataset

1. La etiqueta va de 0 a 4 y no de 1 a 5. Usa siempre `stars`: un label 4 son 5 estrellas.
2. El texto viene escapado. En `text_raw` un salto de línea aparece como barra y n (`\n`), una
   comilla como `\"` y una barra como `\\`. Pasa en 350.784 de las 700.000 reseñas (50,1 %) con
   `\n` y en 125.990 con `\"`. Si no se decodifica, "great.\n\nThe" se separa en great, n y nthe,
   y en train salen más de un millón de palabras "n" falsas (`results/91_verificacion_escapes.csv`).
   No uses nunca `text_raw` para analizar.
3. Está equilibrado a propósito: exactamente 130.000 reseñas de cada nota en train y 10.000 en
   test. En Yelp de verdad hay muchas más de 4 y 5 estrellas. Esto implica que:
   - decir que "el 20 % de las reseñas son de 1 estrella" no es un resultado, es cómo se hizo el dataset;
   - la media de estrellas de todo el dataset es 3,0 por construcción;
   - solo se puede comparar cómo se escribe dentro de cada nivel, o cuánto se separa un grupo de
     esa referencia (20 % y 3,0). Nunca cuántas reseñas malas hay.
4. Solo tiene dos columnas originales (label y text). No hay negocio, categoría, ciudad, fecha ni
   usuario, así que no se sabe si una reseña es de un restaurante, un hotel o una peluquería, ni si
   dos reseñas son de la misma persona o del mismo sitio.
5. Está casi todo en inglés y solo tiene caracteres ASCII (no hay ninguna reseña con caracteres
   fuera de ASCII, los emojis se perdieron). Los emoticonos son de texto, tipo `:)` o `:-p`.
6. Hay reseñas muy cortas: 28 sin ninguna palabra (por ejemplo ".", ":)" o "1") y 3.159 con menos
   de 5 palabras (`results/90_verificacion_totales.csv`). No las metas en las tasas por 100 palabras.
7. 21 reseñas tienen códigos HTML (`&amp;`, `&quot;`). Son tan pocas que no las he corregido.
8. No hay nulos, ni textos vacíos, ni textos repetidos entre las 700.000.
9. Faltas de ortografía: "cant", "dont" o "don' t" no cuentan como negación con la definición que
   uso (lo vi en la revisión manual). Por eso las negaciones salen algo por debajo de lo real, en
   todos los niveles.
10. Las palabras en mayúsculas también incluyen siglas (BBQ, AAA, USA), no solo gente gritando.

## Al usarla
- Agrupa siempre por `split` además de por `stars`. Las conclusiones salen de train y se
  comprueban en test.
- Une `reviews` con `review_features` por `row_id`, nunca por posición.
