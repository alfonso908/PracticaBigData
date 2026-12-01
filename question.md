# Pregunta de investigación

¿En qué se diferencia la forma de escribir de una reseña de Yelp según las estrellas que pone
quien la escribe?

Uso el dataset `Yelp/yelp_review_full` de Hugging Face: 650.000 reseñas de train (130.000 de
cada nivel, de 1 a 5 estrellas) y 50.000 de test, que uso para comprobar que los resultados se
repiten.

Como el dataset tiene el mismo número de reseñas de cada nota, no tiene sentido preguntar
cuántas reseñas malas hay. Lo que sí se puede ver es cómo se escribe en cada nivel.

## Subpreguntas

1. Longitud: ¿las reseñas negativas son más largas que las positivas?
   (`queries/01_longitud_por_estrellas.sql`)
2. Intensidad: ¿se usan más exclamaciones y mayúsculas en las reseñas de 1 y 5 estrellas que en
   las intermedias? (`queries/02_intensidad_exclamaciones_mayusculas.sql`)
3. Negación y contraste: ¿las reseñas negativas tienen más negaciones (not, never, don't...)? ¿Las
   de 3 estrellas usan más "but" porque mezclan cosas buenas y malas?
   (`queries/03_negaciones_y_contraste.sql`)
4. Vocabulario: ¿qué palabras distinguen mejor una reseña de 1 estrella de una de 5? ¿Se mantienen
   en un conjunto de reseñas distinto? (`queries/04_palabras_caracteristicas_1_vs_5.sql`)
5. Servicio o comida: ¿las quejas tienen más que ver con el servicio o con la comida?
   (`queries/05_menciones_servicio_comida.sql` y `queries/06_estrellas_por_tema.sql`)
