-- 05_menciones_servicio_comida.sql
-- Subpregunta 5 (a): ¿qué % de reseñas de cada nivel de estrellas habla del servicio y de la comida?
-- Servicio: service, staff, waiter, waitress, server, servers, manager.
-- Comida:   food, dish, dishes, taste, flavor, menu, meal.
-- Es presencia de la palabra, no "tema" real (ver limitaciones en report.md).
SELECT
    split,
    stars,
    count(*)                                                                                  AS n_reviews,
    round(100.0 * count(*) FILTER (mentions_service) / count(*), 2)                           AS pct_service,
    round(100.0 * count(*) FILTER (mentions_food) / count(*), 2)                              AS pct_food,
    round(100.0 * count(*) FILTER (mentions_service AND mentions_food) / count(*), 2)         AS pct_both,
    round(100.0 * count(*) FILTER (NOT mentions_service AND NOT mentions_food) / count(*), 2) AS pct_neither
FROM review_features
GROUP BY split, stars
ORDER BY split DESC, stars;
