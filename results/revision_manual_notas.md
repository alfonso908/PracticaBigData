# Revisión manual de la muestra

Fichero: `muestra_revision_manual.csv`. Son 30 reseñas de train, 6 de cada nivel de estrellas,
elegidas con `hash(row_id + 42)` para que siempre salgan las mismas. Las he leído una a una y he
comparado lo que pone el texto con las columnas calculadas.

- Mayúsculas (`n_caps_words`): bien. Por ejemplo la 75879 (HORRIBLE, THEY HAVE AN ACCOUNT...)
  da 7, la 242669 (COCKROACH, ZERO) da 2, la 581410 (HIGHLY RECOMMENDED) da 2 y la 341599 (VERY) da 1.
- Exclamaciones (`n_excl`): bien. La 242669 tiene 13 y la 601533 tiene 5.
- Saltos de línea: en la muestra aparecen como " / " y ya no queda ningún `\n` escrito como texto,
  así que la decodificación funciona.
- Negaciones (`n_neg`): a veces se quedan cortas. La 576113 pone "don' t" con un espacio y la
  341599 pone "cant" sin apóstrofo, y ninguna de las dos cuenta como negación.
- Servicio y comida: cuentan bien si aparece la palabra, pero eso no es lo mismo que el tema. La
  323081 es de un hotel y cuenta "room service" como servicio. Además 9 de las 30 reseñas no son
  de restaurantes ni de comida: 66682 y 323081 (hoteles), 653751 (jardinería), 340643 (Cirque du
  Soleil), 576113 (tienda de textil), 54902 (granja histórica), 66147 (jardín botánico), 601533
  (peluquería canina) y 154878 (tienda de bombones).
- Estrellas y texto: cuadran en las 30. Las de 1 estrella son quejas claras y las de 5 son elogios.

Por esto añadí la limitación al informe, la trampa 9 y el punto 4 en la skill `yelp-dataset` y
la regla 10 en `CLAUDE.md`.
