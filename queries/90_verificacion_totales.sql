-- 90_verificacion_totales.sql
-- Cuadre de totales: cada fichero de resultados debe sumar exactamente las filas del dataset.
-- Esperado: train = 650.000 (130.000 por estrella) y test = 50.000 (10.000 por estrella).
SELECT
    r.split,
    count(*)                                         AS n_reviews,
    count(*) FILTER (r.stars = 1)                    AS n_1star,
    count(*) FILTER (r.stars = 2)                    AS n_2star,
    count(*) FILTER (r.stars = 3)                    AS n_3star,
    count(*) FILTER (r.stars = 4)                    AS n_4star,
    count(*) FILTER (r.stars = 5)                    AS n_5star,
    count(*) FILTER (r.label_raw NOT BETWEEN 0 AND 4) AS n_label_out_of_range,
    count(*) FILTER (r.text IS NULL)                 AS n_text_null,
    count(*) FILTER (trim(r.text) = '')              AS n_text_empty,
    count(*) - count(DISTINCT r.text)                AS n_duplicate_text,
    count(f.row_id)                                  AS n_with_features,
    count(*) FILTER (f.n_words = 0)                  AS n_zero_words,
    count(*) FILTER (f.n_words < 5)                  AS n_under_5_words
FROM reviews r
LEFT JOIN review_features f USING (row_id)
GROUP BY r.split
ORDER BY r.split DESC;
