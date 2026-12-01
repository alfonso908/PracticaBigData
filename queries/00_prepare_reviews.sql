-- 00_prepare_reviews.sql
-- Crea la base data/yelp.duckdb a partir de los Parquet descargados.
-- Lo ejecuta scripts/prepare_data.py (única consulta que escribe; el resto son de solo lectura).
--
-- Trampas que corrige (ver .claude/skills/yelp-dataset/SKILL.md):
--   * label va de 0 a 4  -> stars = label + 1 (1 a 5 estrellas)
--   * el texto viene ESCAPADO: '\n' (barra + n) es un salto de línea, '\"' una comilla
--     y '\\' una barra. Se decodifica en text; text_raw se conserva intacto.

CREATE OR REPLACE TABLE reviews AS
SELECT
    row_number() OVER (ORDER BY split, file_row_number) AS row_id,
    split,
    file_row_number                                     AS source_row,
    label                                               AS label_raw,
    CAST(label + 1 AS TINYINT)                          AS stars,
    text                                                AS text_raw,
    replace(replace(replace(replace(text,
        '\\', chr(1)),         -- 1) protege las barras escapadas
        '\n', chr(10)),        -- 2) '\n' literal -> salto de línea real
        '\"', '"'),            -- 3) '\"' -> comilla
        chr(1), '\')           -- 4) devuelve las barras
                                                        AS text
FROM (
    SELECT 'train' AS split, label, text, file_row_number
    FROM read_parquet('data/download/yelp_review_full/train-00000-of-00001.parquet', file_row_number = true)
    UNION ALL
    SELECT 'test' AS split, label, text, file_row_number
    FROM read_parquet('data/download/yelp_review_full/test-00000-of-00001.parquet', file_row_number = true)
);

-- Rasgos por reseña. Todas las métricas de las preguntas salen de aquí.
-- Palabra = secuencia de letras a-z (con apóstrofo interno: don't, i'm), en minúsculas.
CREATE OR REPLACE TABLE review_features AS
WITH tok AS (
    SELECT
        row_id, split, stars, text,
        regexp_extract_all(lower(text), '[a-z]+(?:''[a-z]+)*') AS tokens
    FROM reviews
)
SELECT
    row_id,
    split,
    stars,
    length(text)                                                    AS n_chars,
    len(tokens)                                                     AS n_words,
    length(text) - length(replace(text, '!', ''))                   AS n_excl,
    -- "gritar": palabras de 3+ letras todo en mayúsculas (incluye siglas como BBQ, AAA: ver limitaciones)
    len(regexp_extract_all(text, '\b[A-Z]{3,}\b'))                  AS n_caps_words,
    len(list_filter(tokens, t -> t IN ('not', 'no', 'never', 'nothing', 'nobody', 'none', 'nor', 'neither', 'nowhere')
                               OR suffix(t, 'n''t')))               AS n_neg,
    list_has_any(tokens, ['service', 'staff', 'waiter', 'waitress', 'server', 'servers', 'manager'])  AS mentions_service,
    list_has_any(tokens, ['food', 'dish', 'dishes', 'taste', 'flavor', 'menu', 'meal'])              AS mentions_food,
    list_contains(tokens, 'but')                                    AS has_but
FROM tok;
