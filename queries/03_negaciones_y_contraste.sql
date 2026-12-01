-- 03_negaciones_y_contraste.sql
-- Subpregunta 3: ¿las reseñas negativas usan más negaciones? ¿las de 3 estrellas son "mixtas" (usan más "but")?
-- Negación = not, no, never, nothing, nobody, none, nor, neither, nowhere o cualquier palabra terminada en n't.
SELECT
    split,
    stars,
    count(*)                                                    AS n_reviews,
    round(100.0 * count(*) FILTER (n_neg > 0) / count(*), 2)    AS pct_with_negation,
    round(100.0 * sum(n_neg) FILTER (n_words > 0)
               / sum(n_words) FILTER (n_words > 0), 3)          AS neg_per_100w,
    round(100.0 * count(*) FILTER (has_but) / count(*), 2)      AS pct_with_but
FROM review_features
GROUP BY split, stars
ORDER BY split DESC, stars;
