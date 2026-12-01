# Proyecto: reseñas de Yelp según las estrellas

Los datos están en `data/yelp.duckdb`, que se crea con los scripts (no está subido).
Hay dos tablas, `reviews` y `review_features`, con 700.000 filas: 650.000 de `train` y 50.000 de `test`.
La pregunta está en `question.md`. Antes de hacer consultas lee la skill `yelp-dataset`, y para
calcular métricas la skill `text-metrics-by-group`.

Ejecuta siempre con `uv run python ...` desde la raíz del repositorio. No instales paquetes ni
cambies versiones: DuckDB está fijado en la 1.5.6 porque es la que usa el servidor MCP.

## Reglas

1. Usa la columna `stars` y no `label_raw`.
   Por qué: la etiqueta original va de 0 a 4, así que un 4 es en realidad 5 estrellas. Si se
   confunden, todos los resultados quedan desplazados un nivel.

2. Trabaja con la columna `text` y no con `text_raw`.
   Por qué: el texto original viene escapado (`\n` escrito como texto en 350.784 reseñas y `\"`
   en 125.990). Si se cuentan palabras sobre `text_raw` salen alrededor de un millón de palabras
   "n" que no existen, y otras como "nthe" (`results/91_verificacion_escapes.csv`).

3. No digas cuántas reseñas son buenas o malas ni cuál es la nota media de Yelp.
   Por qué: el dataset tiene a propósito el mismo número de reseñas de cada nota (130.000 en
   train). Ese 20 % por nivel y la media de 3,0 vienen de cómo se hizo el dataset, no de Yelp.
   Solo se puede comparar cómo se escribe en cada nivel.

4. Cada cifra tiene que llevar su n y el CSV de `results/` del que sale.
   Por qué: el informe se corrige comprobando las cifras, y sin n ni origen no se pueden comprobar.

5. Para tasas usa la suma de eventos entre la suma de palabras (`sum(x)/sum(palabras)`) y quita
   las reseñas con 0 palabras.
   Por qué: hay 28 reseñas sin ninguna palabra y 3.159 con menos de 5. Con `avg(x/palabras)` una
   reseña de una palabra con un "!" cuenta como un 100 % y se dispara la media.

6. Para vocabulario cuenta cada palabra una vez por reseña y no uses `LIKE '%palabra%'`.
   Por qué: `'%not%'` también encuentra "nothing" o "notch", y una reseña que repite "worst" 20
   veces no debería contar 20. Separa en palabras con la expresión de la skill y usa `list_contains`.

7. Una diferencia entre estrellas solo vale si también sale en `test`.
   Por qué: test son 50.000 reseñas distintas. Si el orden entre estrellas cambia (como pasa con
   `pct_with_caps` en 3 y 4 estrellas), esa diferencia no es real y hay que decir que no se distingue.

8. Abre la base en solo lectura. El único que escribe es `scripts/prepare_data.py`.
   Por qué: si una consulta cambia las tablas, otra persona ya no podría repetir los resultados.

9. Cada consulta final se guarda en `queries/NN_nombre.sql` con `ORDER BY` completo, y `results/`
   se genera con `scripts/run_analysis.py` y `scripts/verify_results.py`.
   Por qué: el análisis se tiene que poder repetir con los comandos del README, no desde el chat.

10. No hables de "temas", "restaurantes" o "sentimiento" como si fueran columnas del dataset.
    Por qué: solo hay texto y estrellas. "Habla del servicio" quiere decir que aparece una de 7
    palabras, y en la revisión manual vi bastantes reseñas de hoteles, tiendas o peluquerías.

11. No te inventes resultados. Si algo no está en `results/`, dilo y propón la consulta.
    Por qué: es justo lo que se evalúa en la práctica.

## Cómo responder
Primero la respuesta en 2 o 3 líneas, después la tabla con su n y al final las limitaciones.
Acaba siempre con un apartado "Qué no sé / qué conviene verificar".
