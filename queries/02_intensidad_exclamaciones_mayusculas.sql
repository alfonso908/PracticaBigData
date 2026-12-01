-- 02_intensidad_exclamaciones_mayusculas.sql
-- Subpregunta 2: ¿se usan más exclamaciones y palabras en MAYÚSCULAS en las reseñas extremas?
-- Dos medidas por grupo (ver skill text-metrics-by-group):
--   * pct_*: % de reseñas con al menos una (n = reseñas del grupo)
--   * *_per_100w: total de signos / total de palabras * 100 (cociente de totales,
--     no media de cocientes: así las reseñas cortísimas no disparan la media).
-- Las reseñas con 0 palabras se excluyen de los cocientes por 100 palabras (n_reviews_rate).
SELECT
    split,
    stars,
    count(*)                                                        AS n_reviews,
    round(100.0 * count(*) FILTER (n_excl > 0) / count(*), 2)       AS pct_with_excl,
    round(100.0 * count(*) FILTER (n_caps_words > 0) / count(*), 2) AS pct_with_caps,
    count(*) FILTER (n_words > 0)                                   AS n_reviews_rate,
    sum(n_words)                                                    AS total_words,
    round(100.0 * sum(n_excl) FILTER (n_words > 0)
               / sum(n_words) FILTER (n_words > 0), 3)              AS excl_per_100w,
    round(100.0 * sum(n_caps_words) FILTER (n_words > 0)
               / sum(n_words) FILTER (n_words > 0), 3)              AS caps_per_100w
FROM review_features
GROUP BY split, stars
ORDER BY split DESC, stars;
