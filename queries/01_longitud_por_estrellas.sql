-- 01_longitud_por_estrellas.sql
-- Subpregunta 1: ¿cambia la longitud de la reseña (en palabras) según las estrellas?
-- Usamos mediana y cuartiles porque la longitud está muy sesgada (máx. > 1.000 palabras).
-- n = reseñas del grupo. Se incluyen las 28 reseñas con 0 palabras (cuentan como longitud 0).
SELECT
    split,
    stars,
    count(*)                                        AS n_reviews,
    quantile_cont(n_words, 0.25)                    AS p25_words,
    median(n_words)                                 AS median_words,
    quantile_cont(n_words, 0.75)                    AS p75_words,
    round(avg(n_words), 1)                          AS mean_words,
    count(*) FILTER (n_words < 20)                  AS n_under_20_words
FROM review_features
GROUP BY split, stars
ORDER BY split DESC, stars;
