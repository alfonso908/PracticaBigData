# Proyecto: cómo escriben los usuarios de Yelp según las estrellas que ponen

Datos: `data/yelp.duckdb` (se crea con los scripts, no está en el repositorio).
Tablas `reviews` y `review_features`, 700.000 filas (650.000 `train` + 50.000 `test`).
Pregunta de investigación: `question.md`. Antes de consultar nada, lee la skill `yelp-dataset`;
para calcular métricas, la skill `text-metrics-by-group`.

Entorno: ejecuta siempre con `uv run python ...` desde la raíz del repositorio. No instales paquetes
ni cambies versiones (DuckDB 1.5.6 está fijado para ser compatible con el servidor MCP).

## Reglas de trabajo (síguelas siempre)

1. **Usa `stars`, nunca `label_raw`.**
   Motivo: la etiqueta original va de 0 a 4; un `label = 4` es 5 estrellas. Confundirlas desplaza
   todos los resultados un nivel.

2. **Analiza la columna `text`, nunca `text_raw`.**
   Motivo: el texto original viene escapado (`\n` literal en 350.784 reseñas, `\"` en 125.990).
   Tokenizar `text_raw` crea ~1 millón de palabras falsas `n` y otras como `nthe`
   (`results/91_verificacion_escapes.csv`).

3. **No digas cuántas reseñas son buenas o malas ni la "nota media" de Yelp.**
   Motivo: el dataset está equilibrado a propósito (130.000 por estrella en train). El 20 % por
   estrella y la media 3,0 son del muestreo, no de Yelp. Solo se compara cómo se escribe en cada nivel.

4. **Con cada cifra, indica su n y el fichero de `results/` del que sale.**
   Motivo: el informe se corrige comprobando cada cifra; una cifra sin n ni origen no se puede verificar.

5. **Para tasas usa cociente de totales (`sum(x)/sum(palabras)`) y excluye reseñas con 0 palabras.**
   Motivo: hay 28 reseñas con 0 palabras y 3.159 con menos de 5; con `avg(x/palabras)` una reseña
   de una palabra con un "!" cuenta como 100 % y distorsiona la media.

6. **Vocabulario: frecuencia documental (una vez por reseña) y nunca `LIKE '%palabra%'`.**
   Motivo: `'%not%'` encuentra `nothing` o `notch`, y una reseña que repite "worst" 20 veces
   no debe pesar 20. Tokeniza con la expresión de la skill y usa `list_contains`.

7. **Toda diferencia entre estrellas tiene que replicarse en `test` antes de darla por buena.**
   Motivo: `test` son 50.000 reseñas independientes. Si el orden entre estrellas cambia
   (como pasa con `pct_with_caps` en 3 y 4 estrellas), la diferencia no es real: di "no distinguible".

8. **Abre la base en solo lectura; solo `scripts/prepare_data.py` escribe.**
   Motivo: si una consulta modifica las tablas, los resultados dejan de ser repetibles por otra persona.

9. **Guarda cada consulta final en `queries/NN_nombre.sql` con `ORDER BY` completo y
   regenera `results/` con `scripts/run_analysis.py` y `scripts/verify_results.py`.**
   Motivo: el análisis tiene que repetirse con los comandos del README, no desde el chat.

10. **No hables de "temas", "restaurantes" ni "sentimiento" como si estuvieran en los datos.**
    Motivo: solo hay texto y estrellas. "Menciona servicio" = contiene una de 7 palabras; muchas
    reseñas son de hoteles, tiendas o peluqueros (visto en la revisión manual).

11. **No inventes resultados.** Si algo no está calculado en `results/`, dilo y propón la consulta.
    Motivo: es el criterio de evaluación del proyecto.

## Formato de las respuestas
Primero 2-3 líneas de respuesta, luego la tabla (con n), luego limitaciones.
Termina siempre con «Qué no sé / qué conviene verificar».
