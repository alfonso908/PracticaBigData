# Revisión manual de la muestra (`muestra_revision_manual.csv`)

30 reseñas de train (6 por nivel de estrellas, elegidas con `hash(row_id + 42)`, repetible).
Se leyó cada texto y se compararon a mano las columnas calculadas.

| Comprobación | Resultado |
|---|---|
| `n_caps_words` | Correcto en los casos con mayúsculas: 75879 (HORRIBLE, THEY HAVE AN ACCOUNT...: 7), 242669 (COCKROACH, ZERO: 2), 581410 (HIGHLY RECOMMENDED: 2), 341599 (VERY: 1). |
| `n_excl` | Correcto: 242669 tiene 13 "!" (`!!!!!` + otros), 601533 tiene 5. |
| Saltos de línea | Se ven como ` / ` en la muestra: el texto está bien decodificado; no quedan `\n` literales. |
| `n_neg` | **Infraestimado en algunos casos**: 576113 escribe `don' t` (con espacio) y 341599 escribe `cant` sin apóstrofo; ninguno cuenta como negación. |
| `mentions_food` / `mentions_service` | Correctos como presencia de palabra, pero **no equivalen a "tema"**: 323081 (hotel) cuenta "room service" como servicio; 9 de las 30 reseñas no son de restaurantes ni de comida (66682 y 323081 hoteles, 653751 jardinería, 340643 Cirque du Soleil, 576113 tienda de textil, 54902 granja histórica, 66147 jardín botánico, 601533 peluquería canina, 154878 tienda de bombones). |
| Estrellas vs. texto | Coherentes en las 30 (p. ej. las de 1★ son quejas claras, las de 5★ elogios). |

Consecuencias aplicadas: limitación añadida al informe y a la skill `yelp-dataset` (trampa 9 y
apartado 4), y regla 10 en `CLAUDE.md`.
