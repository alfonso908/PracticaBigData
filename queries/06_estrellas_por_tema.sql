-- 06_estrellas_por_tema.sql
-- Subpregunta 5 (b): entre las reseñas que SOLO hablan de servicio y las que SOLO hablan de comida,
-- ¿cuál es la media de estrellas y el % de 1★?
-- OJO: el dataset está equilibrado (20 % por estrella). La media de referencia de todo el
-- dataset es exactamente 3,0 y el % de 1★ de referencia es 20 %; solo tiene sentido comparar
-- contra esa referencia, NO interpretarlo como la nota real de los negocios en Yelp.
SELECT
    split,
    CASE
        WHEN mentions_service AND NOT mentions_food THEN 'solo_servicio'
        WHEN mentions_food AND NOT mentions_service THEN 'solo_comida'
        WHEN mentions_food AND mentions_service     THEN 'ambos'
        ELSE 'ninguno'
    END                                                       AS topic_group,
    count(*)                                                  AS n_reviews,
    round(avg(stars), 3)                                      AS mean_stars,
    round(100.0 * count(*) FILTER (stars = 1) / count(*), 2)  AS pct_1star,
    round(100.0 * count(*) FILTER (stars = 5) / count(*), 2)  AS pct_5star
FROM review_features
GROUP BY ALL
ORDER BY split DESC, topic_group;
