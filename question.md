# Pregunta de investigación

**¿En qué se diferencia la forma de escribir de una reseña de Yelp según las estrellas que pone su autor?**

Dataset: `Yelp/yelp_review_full` (Hugging Face), 650.000 reseñas de entrenamiento
(130.000 por cada nivel de 1 a 5 estrellas) y 50.000 de test usadas para comprobar que los
resultados se replican.

Como el dataset está equilibrado a propósito, la pregunta no es *cuántas* reseñas son malas,
sino *cómo* se escribe en cada nivel.

## Subpreguntas

1. **Longitud.** ¿Las reseñas negativas son más largas que las positivas? (mediana y cuartiles de
   palabras por estrellas) → `queries/01_longitud_por_estrellas.sql`
2. **Intensidad.** ¿Se usan más exclamaciones y palabras en MAYÚSCULAS en las reseñas extremas
   (1 y 5 estrellas) que en las intermedias? → `queries/02_intensidad_exclamaciones_mayusculas.sql`
3. **Negación y contraste.** ¿Las reseñas negativas usan más negaciones (*not, never, don't*...)? ¿Las
   de 3 estrellas son más "mixtas" (usan más *but*)? → `queries/03_negaciones_y_contraste.sql`
4. **Vocabulario.** ¿Qué palabras distinguen mejor una reseña de 1 estrella de una de 5, y se
   mantienen en un conjunto de reseñas independiente? → `queries/04_palabras_caracteristicas_1_vs_5.sql`
5. **De qué se habla.** ¿Las quejas tienen más que ver con el servicio o con la comida? (% de
   reseñas que mencionan cada uno por estrellas y estrellas de las reseñas que solo hablan de uno)
   → `queries/05_menciones_servicio_comida.sql`, `queries/06_estrellas_por_tema.sql`
