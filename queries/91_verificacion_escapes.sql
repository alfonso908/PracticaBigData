-- 91_verificacion_escapes.sql
-- ¿Cuánto habría cambiado el análisis si NO se decodifica el texto escapado?
-- En text_raw un salto de línea es la secuencia literal '\n', así que "great.\n\nThe" se
-- tokeniza como "great", "n", "nthe": aparecen palabras falsas ("n", "nthe", "nthey"...).
-- Comparamos el recuento de palabras con text_raw frente a text (decodificado).
WITH c AS (
    SELECT
        r.split,
        r.stars,
        contains(r.text_raw, '\n')                                                    AS has_escaped_newline,
        len(regexp_extract_all(lower(r.text_raw), '[a-z]+(?:''[a-z]+)*'))             AS n_words_raw,
        f.n_words                                                                     AS n_words_clean,
        len(list_filter(regexp_extract_all(lower(r.text_raw), '[a-z]+(?:''[a-z]+)*'),
                        t -> t = 'n'))                                                AS n_fake_n_tokens
    FROM reviews r
    JOIN review_features f USING (row_id)
)
SELECT
    split,
    stars,
    count(*)                                                           AS n_reviews,
    count(*) FILTER (has_escaped_newline)                              AS n_with_escaped_newline,
    round(100.0 * count(*) FILTER (has_escaped_newline) / count(*), 2) AS pct_with_escaped_newline,
    count(*) FILTER (n_words_raw <> n_words_clean)                     AS n_word_count_differs,
    sum(n_fake_n_tokens)                                               AS total_fake_n_tokens,
    median(n_words_raw)                                                AS median_words_raw,
    median(n_words_clean)                                              AS median_words_clean
FROM c
GROUP BY split, stars
ORDER BY split DESC, stars;
