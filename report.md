# Informe: cómo escriben los usuarios de Yelp según las estrellas que ponen

**Pregunta** (`question.md`): ¿en qué se diferencia la forma de escribir de una reseña de Yelp
según las estrellas que pone su autor?

**Datos**: `Yelp/yelp_review_full`, commit `c1f9ee939b7d05667af864ee1cb066393154bf85`.
Todas las cifras son del conjunto **train (n = 650.000; 130.000 por estrella)** salvo que se diga
otra cosa, y se han **replicado en test (n = 50.000; 10.000 por estrella)**.
Cada tabla indica el fichero de `results/` del que sale. DuckDB 1.5.6.

## Resumen

Las reseñas negativas son **más largas**, usan **más negaciones** y hablan **más del servicio**;
las de 5 estrellas son **más cortas** y usan **más exclamaciones**. Las exclamaciones y las
mayúsculas siguen una forma de U (más en los extremos), pero las mayúsculas son sobre todo cosa de
las de 1 estrella. Las de 2-3 estrellas son las más "mixtas" (más *but*). Todas estas diferencias
se mantienen en el conjunto de test, salvo el orden 3★/4★ en "% con mayúsculas", que no es distinguible.

## 1. Longitud (`results/01_longitud_por_estrellas.csv`)

| Estrellas | n reseñas | P25 palabras | **Mediana** | P75 | Media |
|---|---|---|---|---|---|
| 1 | 130.000 | 57 | **108** | 196 | 151,2 |
| 2 | 130.000 | 64 | **116** | 200 | 152,5 |
| 3 | 130.000 | 59 | **108** | 184 | 139,5 |
| 4 | 130.000 | 50 | **94** | 165 | 124,3 |
| 5 | 130.000 | 40 | **75** | 136 | 105,6 |

- La reseña típica de 5★ tiene 75 palabras, frente a 108 de la de 1★ (un 31 % menos).
- La más larga no es la de 1★ sino la de **2★** (mediana 116). La relación no es lineal.
- Test (n = 10.000 por estrella): medianas 109 / 116 / 109 / 94 / 75. Mismo orden; diferencia máxima con train: 1 palabra.

## 2. Exclamaciones y mayúsculas (`results/02_intensidad_exclamaciones_mayusculas.csv`)

| Estrellas | n | % con "!" | "!" por 100 palabras | % con MAYÚSCULAS | mayúsculas por 100 palabras |
|---|---|---|---|---|---|
| 1 | 130.000 | 43,01 | 1,050 | **37,28** | **0,958** |
| 2 | 130.000 | 31,50 | 0,521 | 29,58 | 0,498 |
| 3 | 130.000 | 33,11 | 0,560 | 25,27 | 0,406 |
| 4 | 130.000 | 49,97 | 1,059 | 25,17 | 0,444 |
| 5 | 130.000 | **62,08** | **1,842** | 27,39 | 0,606 |

Tasas por 100 palabras = total de signos / total de palabras (n palabras: 19.656.834 en 1★,
13.729.752 en 5★; se excluyen 13 reseñas de 1★ y 8 de 5★ con 0 palabras, ver CSV).

- **Forma de U** en las exclamaciones: mínimo en 2★, máximo en 5★ (62 % de las reseñas).
- Las **mayúsculas** son la marca de las de 1★ (37 % las usan frente a 25-30 % en el resto).
- **No distinguible:** % con mayúsculas en 3★ (25,27) frente a 4★ (25,17): en test el orden se
  invierte (25,69 frente a 26,06). Diferencia de 0,1 puntos < variación train-test (0,89 puntos).

## 3. Negación y contraste (`results/03_negaciones_y_contraste.csv`)

| Estrellas | n | % con negación | negaciones por 100 palabras | % con "but" |
|---|---|---|---|---|
| 1 | 130.000 | 88,33 | 2,423 | 50,18 |
| 2 | 130.000 | 87,93 | 2,247 | 67,81 |
| 3 | 130.000 | 80,59 | 1,900 | **70,78** |
| 4 | 130.000 | 66,08 | 1,417 | 56,81 |
| 5 | 130.000 | 57,08 | 1,268 | 38,99 |

- Las negaciones bajan de forma **monótona** con las estrellas: 2,42 por 100 palabras en 1★ frente
  a 1,27 en 5★ (casi el doble). Mismo orden exacto en test.
- *But* tiene forma de U invertida: las de **3★ (70,8 %) y 2★ (67,8 %)** son las más "mixtas";
  las de 1★ (50,2 %) y 5★ (39,0 %) son más tajantes.

## 4. Palabras características 1★ frente a 5★ (`results/04_palabras_caracteristicas_1_vs_5.csv`)

Frecuencia documental (palabra presente en la reseña), log-odds con suavizado, solo palabras en
≥ 2.000 reseñas de 1★+5★. n = 130.000 reseñas de 1★ y 130.000 de 5★.

| Típicas de 1★ | % de reseñas 1★ | % de 5★ | | Típicas de 5★ | % 5★ | % 1★ |
|---|---|---|---|---|---|---|
| unprofessional | 2,03 | 0,01 | | perfection | 1,54 | 0,07 |
| worst | 12,38 | 0,24 | | gem | 1,63 | 0,10 |
| disgusting | 3,20 | 0,07 | | delicious | 13,85 | 1,26 |
| refund | 2,25 | 0,05 | | yum | 1,61 | 0,14 |
| rude | 9,98 | 0,28 | | fantastic | 5,80 | 0,56 |
| refused | 2,17 | 0,06 | | amazing | 16,85 | 1,86 |
| horrible | 10,46 | 0,31 | | incredible | 2,32 | 0,24 |
| tasteless | 1,54 | 0,04 | | perfect | 7,74 | 0,87 |

(Las 25 de cada lado están en el CSV.)

- Las de 1★ están dominadas por el **trato y los problemas de gestión** (*unprofessional, rude,
  refund, refused, ignored, charged, response*), además de adjetivos negativos.
- Las de 5★, por **adjetivos sobre el producto** (*delicious, yum, flavorful, homemade*) y elogios
  generales (*gem, perfection, knowledgeable*).
- **Replicación:** las 50 palabras tienen el mismo signo en test (50/50), con log-odds parecidos
  (p. ej. *worst* −4,06 en train y −4,12 en test).

## 5. Servicio frente a comida (`results/05_menciones_servicio_comida.csv`, `results/06_estrellas_por_tema.csv`)

| Estrellas | n | % menciona servicio | % menciona comida |
|---|---|---|---|
| 1 | 130.000 | **50,12** | 40,42 |
| 2 | 130.000 | 49,80 | 56,87 |
| 3 | 130.000 | 44,63 | 55,52 |
| 4 | 130.000 | 42,71 | 51,65 |
| 5 | 130.000 | 41,98 | 41,53 |

| Grupo (train) | n | Media de estrellas | % 1★ | % 5★ |
|---|---|---|---|---|
| Solo servicio | 116.330 | 2,873 | **28,05** | 21,72 |
| Solo comida | 138.112 | 3,085 | **14,50** | 17,87 |
| Ambos | 181.673 | 2,914 | 17,90 | 16,13 |
| Ninguno | 213.885 | 3,087 | 20,96 | 23,73 |
| *Referencia (todo el dataset)* | *650.000* | *3,000* | *20,00* | *20,00* |

- La mención al servicio **baja** con las estrellas (50 % → 42 %). La comida se menciona más en
  las reseñas intermedias (2-4★) que en los extremos.
- Entre las reseñas que solo hablan del servicio, el 28 % son de 1★ (referencia 20 %); entre las
  que solo hablan de comida, el 14,5 %. **Las quejas más duras se asocian más al servicio que a la comida.**
- Test: 28,21 % y 14,11 % respectivamente.

## Cómo se ha comprobado cada resultado

| Comprobación | Resultado | Fichero |
|---|---|---|
| Cuadre de totales: cada tabla suma 650.000 / 50.000 | 10 de 10 correctas | `results/verificacion_cuadre_totales.csv` |
| Calidad: nulos, vacíos, duplicados, etiquetas fuera de rango | 0 en todo | `results/90_verificacion_totales.csv` |
| Reimplementación en Python puro (sin DuckDB) de las 7 métricas sobre 2.000 reseñas aleatorias (semilla 42) | 2.000/2.000 coinciden en las 7 | `results/verificacion_recuento_python.csv` |
| Replicación en test (50.000 reseñas independientes) del orden entre estrellas | 10 de 11 métricas con el mismo orden exacto; la otra (% con mayúsculas) no (ver nota) | `results/verificacion_train_vs_test.csv` |
| Palabras características con el mismo signo en test | 50/50 | `results/04_*.csv` |
| Revisión manual de 30 reseñas (6 por estrella) | Métricas correctas; negación infraestimada en faltas de ortografía; "comida/servicio" no es tema | `results/muestra_revision_manual.csv`, `results/revision_manual_notas.md` |

Nota sobre la replicación: en `pct_with_caps` cambian de orden 3★ y 4★ y también el mínimo
(train 4★, test 3★), por eso esa comparación se declara "no distinguible" en el apartado 2.

## Limitaciones

1. **Dataset equilibrado artificialmente** (20 % por estrella). No dice nada de la distribución
   real de notas en Yelp: solo de cómo se escribe *dado* un nivel de estrellas.
2. **Sin metadatos**: no hay negocio, categoría, fecha ni autor. Las diferencias pueden deberse a
   qué tipo de negocios reciben cada nota (p. ej. muchas 1★ de servicios no gastronómicos) y no a
   la forma de escribir. En la muestra manual, 9 de 30 reseñas no eran de comida.
3. **Las reseñas no son independientes**: un mismo usuario o negocio puede aparecer muchas veces y
   no se puede detectar. Por eso no se dan intervalos de confianza ni p-valores; la comprobación de
   estabilidad es la replicación en test.
4. **"Menciona servicio/comida" es presencia de 7 palabras**, no un clasificador de temas.
5. **Negaciones infraestimadas** cuando hay faltas (`cant`, `dont`, `don' t`), por igual en todos
   los niveles (no medido cuánto).
6. **Mayúsculas incluyen siglas** (BBQ, AAA), no solo "gritos".
7. Texto solo ASCII (se perdieron emojis en origen) y casi todo en inglés; 21 reseñas con entidades HTML sin corregir.
8. Los datos son de 2015 (Yelp Dataset Challenge); no tienen por qué valer hoy.

## Errores de la IA y cómo se detectaron

1. **Texto escapado (el más importante).** El primer planteamiento era tokenizar la columna
   `text` tal cual. Al perfilar el dataset antes de analizar, se contó la secuencia literal `\n`
   en 350.784 reseñas y `\"` en 125.990. Sin corregir, aparecían 1.024.665 palabras falsas `n` en
   train (`results/91_verificacion_escapes.csv`), que habrían contaminado el vocabulario del
   apartado 4. **Qué se cambió:** se decodifica en `00_prepare_reviews.sql` (columna `text`, se
   conserva `text_raw`), regla 2 de `CLAUDE.md`, trampa 2 de la skill `yelp-dataset` y consulta de
   control `91_verificacion_escapes.sql`. El efecto en la longitud fue pequeño (mediana +1 palabra),
   pero en vocabulario habría sido grave.
2. **Alias con palabra reservada.** La IA escribió `... AS nulls` en una consulta de perfilado y
   DuckDB dio error de sintaxis. Detectado por el error; se añadió a la skill `text-metrics-by-group`.
3. **Unión con test que perdía el tamaño de muestra.** En el primer borrador de la consulta 04,
   `n1`/`n5` de test venían de un `LEFT JOIN` por palabra, así que serían NULL para cualquier palabra
   que no apareciera en test. Detectado revisando la consulta antes de ejecutarla; se cambió a un
   `CROSS JOIN` con los totales de test y `coalesce(df, 0)`.
4. **Ruta relativa en el MCP.** Se iba a usar `--db-path data/yelp.duckdb`, pero la documentación
   del servidor pide ruta absoluta. Para no subir rutas del ordenador, `.mcp.json.example` lleva un
   marcador y `scripts/make_mcp_config.py` genera el `.mcp.json` local (ignorado por git), negándose
   a hacerlo si alguien añade `--read-write`.
5. **Una diferencia que no era real.** El orden 3★/4★ en "% con mayúsculas" parecía indicar algo
   (25,27 frente a 25,17), pero en test se invierte. Detectado con `verify_results.py`; se declara no
   distinguible y se añadió la regla 7 de `CLAUDE.md`.
