# Informe final: reseñas de Yelp según las estrellas

## Pregunta

La pregunta que me planteé (está en `question.md`) es en qué se diferencia la forma de escribir
de una reseña de Yelp dependiendo de las estrellas que pone el usuario.

He usado el dataset `Yelp/yelp_review_full` de Hugging Face (commit
`c1f9ee939b7d05667af864ee1cb066393154bf85`). Tiene dos partes:

- train: 650.000 reseñas, 130.000 de cada nivel de estrellas. Todas las cifras del informe salen de aquí.
- test: 50.000 reseñas distintas (10.000 por nivel). Las he usado para comprobar que lo que sale
  en train se repite en otro conjunto de datos.

Cada tabla indica el CSV de la carpeta `results/` del que sale. He trabajado con DuckDB 1.5.6.

## Resumen de lo que he encontrado

Las reseñas negativas son más largas, tienen más negaciones y hablan más del servicio. Las de 5
estrellas son más cortas y llevan más exclamaciones. Las de 2 y 3 estrellas son las que más
usan "but", que es lo que esperaría de una reseña con cosas buenas y malas. Todo esto se repite
en test, salvo una comparación (mayúsculas en 3 y 4 estrellas) que comento en el apartado 2.

## 1. Longitud de las reseñas

Fichero: `results/01_longitud_por_estrellas.csv`

| Estrellas | n reseñas | Percentil 25 | Mediana de palabras | Percentil 75 | Media |
|---|---|---|---|---|---|
| 1 | 130.000 | 57 | 108 | 196 | 151,2 |
| 2 | 130.000 | 64 | 116 | 200 | 152,5 |
| 3 | 130.000 | 59 | 108 | 184 | 139,5 |
| 4 | 130.000 | 50 | 94 | 165 | 124,3 |
| 5 | 130.000 | 40 | 75 | 136 | 105,6 |

He usado la mediana porque hay reseñas larguísimas (más de 1.000 palabras) que suben mucho la media.

Una reseña normal de 5 estrellas tiene 75 palabras y una de 1 estrella tiene 108, es decir,
alrededor de un 31 % menos. Lo que no esperaba es que las más largas sean las de 2 estrellas
(116), no las de 1. En test las medianas salen 109, 116, 109, 94 y 75, prácticamente iguales.

## 2. Exclamaciones y mayúsculas

Fichero: `results/02_intensidad_exclamaciones_mayusculas.csv`

| Estrellas | n | % con "!" | "!" cada 100 palabras | % con mayúsculas | mayúsculas cada 100 palabras |
|---|---|---|---|---|---|
| 1 | 130.000 | 43,01 | 1,050 | 37,28 | 0,958 |
| 2 | 130.000 | 31,50 | 0,521 | 29,58 | 0,498 |
| 3 | 130.000 | 33,11 | 0,560 | 25,27 | 0,406 |
| 4 | 130.000 | 49,97 | 1,059 | 25,17 | 0,444 |
| 5 | 130.000 | 62,08 | 1,842 | 27,39 | 0,606 |

Para lo de "cada 100 palabras" he sumado todos los signos del grupo y lo he dividido entre todas
las palabras del grupo (por ejemplo 19.656.834 palabras en las de 1 estrella y 13.729.752 en las
de 5). He quitado las reseñas que no tienen ninguna palabra: 13 de 1 estrella y 8 de 5 estrellas.

Las exclamaciones tienen forma de U: el mínimo está en 2 estrellas y el máximo en 5, donde el
62 % de las reseñas tienen al menos una. Las mayúsculas en cambio son más típicas de las de 1
estrella (37 % frente a 25-30 % en el resto).

Hay una cosa que no se puede afirmar: en train las de 3 estrellas tienen un poco más de
mayúsculas que las de 4 (25,27 % frente a 25,17 %), pero en test pasa al revés (25,69 % frente
a 26,06 %). La diferencia es de una décima y es más pequeña que lo que varía entre train y test,
así que la doy como no distinguible.

## 3. Negaciones y "but"

Fichero: `results/03_negaciones_y_contraste.csv`

| Estrellas | n | % con alguna negación | negaciones cada 100 palabras | % con "but" |
|---|---|---|---|---|
| 1 | 130.000 | 88,33 | 2,423 | 50,18 |
| 2 | 130.000 | 87,93 | 2,247 | 67,81 |
| 3 | 130.000 | 80,59 | 1,900 | 70,78 |
| 4 | 130.000 | 66,08 | 1,417 | 56,81 |
| 5 | 130.000 | 57,08 | 1,268 | 38,99 |

He contado como negación: not, no, never, nothing, nobody, none, nor, neither, nowhere y
cualquier palabra acabada en n't.

Las negaciones bajan según suben las estrellas, sin excepciones: 2,42 cada 100 palabras en las
de 1 estrella y 1,27 en las de 5, casi la mitad. En test el orden es exactamente el mismo.

Con "but" pasa lo contrario que con las exclamaciones: lo usan más las de 3 estrellas (70,8 %) y
las de 2 (67,8 %), y mucho menos las de 1 (50,2 %) y las de 5 (39,0 %).

## 4. Palabras que distinguen una reseña de 1 estrella de una de 5

Fichero: `results/04_palabras_caracteristicas_1_vs_5.csv`

Aquí he comparado las 130.000 reseñas de 1 estrella con las 130.000 de 5. Para cada palabra he
contado en cuántas reseñas aparece (una vez por reseña aunque se repita) y he calculado el
log-odds con suavizado. Solo he tenido en cuenta palabras que aparecen en 2.000 reseñas o más,
porque si no salen arriba palabras rarísimas por casualidad.

Las 8 primeras de cada lado (las 25 están en el CSV):

| Típicas de 1 estrella | % en 1 estrella | % en 5 estrellas | | Típicas de 5 estrellas | % en 5 estrellas | % en 1 estrella |
|---|---|---|---|---|---|---|
| unprofessional | 2,03 | 0,01 | | perfection | 1,54 | 0,07 |
| worst | 12,38 | 0,24 | | gem | 1,63 | 0,10 |
| disgusting | 3,20 | 0,07 | | delicious | 13,85 | 1,26 |
| refund | 2,25 | 0,05 | | yum | 1,61 | 0,14 |
| rude | 9,98 | 0,28 | | fantastic | 5,80 | 0,56 |
| refused | 2,17 | 0,06 | | amazing | 16,85 | 1,86 |
| horrible | 10,46 | 0,31 | | incredible | 2,32 | 0,24 |
| tasteless | 1,54 | 0,04 | | perfect | 7,74 | 0,87 |

En las de 1 estrella salen muchas palabras sobre el trato y problemas con el negocio
(unprofessional, rude, refund, refused, ignored, charged, response), además de los adjetivos
negativos de siempre. En las de 5 estrellas abundan adjetivos sobre la comida (delicious, yum,
flavorful, homemade) y elogios en general (gem, perfection, knowledgeable).

Las 50 palabras salen hacia el mismo lado en test. Por ejemplo "worst" tiene -4,06 en train y
-4,12 en test.

## 5. Servicio y comida

Ficheros: `results/05_menciones_servicio_comida.csv` y `results/06_estrellas_por_tema.csv`

He considerado que una reseña "habla del servicio" si contiene service, staff, waiter, waitress,
server, servers o manager, y que "habla de la comida" si contiene food, dish, dishes, taste,
flavor, menu o meal.

| Estrellas | n | % habla del servicio | % habla de la comida |
|---|---|---|---|
| 1 | 130.000 | 50,12 | 40,42 |
| 2 | 130.000 | 49,80 | 56,87 |
| 3 | 130.000 | 44,63 | 55,52 |
| 4 | 130.000 | 42,71 | 51,65 |
| 5 | 130.000 | 41,98 | 41,53 |

Y al revés, mirando las estrellas de cada grupo (en train):

| Grupo | n | Media de estrellas | % de 1 estrella | % de 5 estrellas |
|---|---|---|---|---|
| Solo servicio | 116.330 | 2,873 | 28,05 | 21,72 |
| Solo comida | 138.112 | 3,085 | 14,50 | 17,87 |
| Las dos cosas | 181.673 | 2,914 | 17,90 | 16,13 |
| Ninguna | 213.885 | 3,087 | 20,96 | 23,73 |
| Todo el dataset (referencia) | 650.000 | 3,000 | 20,00 | 20,00 |

Hablar del servicio es más habitual cuanto peor es la nota (del 50 % al 42 %). La comida en
cambio sale más en las reseñas intermedias que en los extremos.

Si miramos las reseñas que solo hablan del servicio, el 28 % son de 1 estrella, cuando lo normal
en este dataset es el 20 %. En las que solo hablan de comida es el 14,5 %. O sea, las quejas más
fuertes tienen más que ver con el servicio que con la comida. En test salen 28,21 % y 14,11 %.

## Cómo he comprobado los resultados

| Qué he comprobado | Resultado | Dónde está |
|---|---|---|
| Que cada tabla sume 650.000 en train y 50.000 en test | Las 10 cuadran | `results/verificacion_cuadre_totales.csv` |
| Nulos, textos vacíos, duplicados y etiquetas fuera de rango | No hay ninguno | `results/90_verificacion_totales.csv` |
| Volver a calcular las 7 métricas con Python normal (sin DuckDB) en 2.000 reseñas al azar con semilla 42 | Coinciden las 2.000 en las 7 métricas | `results/verificacion_recuento_python.csv` |
| Que el orden entre estrellas sea el mismo en test | 10 de 11 métricas igual; la de % con mayúsculas no (ver apartado 2) | `results/verificacion_train_vs_test.csv` |
| Que las palabras del apartado 4 vayan al mismo lado en test | 50 de 50 | `results/04_palabras_caracteristicas_1_vs_5.csv` |
| Leer a mano 30 reseñas (6 de cada nivel) y comparar con lo calculado | Las métricas cuadran, pero vi fallos en negaciones con faltas de ortografía y reseñas que no son de restaurantes | `results/muestra_revision_manual.csv` y `results/revision_manual_notas.md` |

Además, al clonar el repositorio en otra carpeta y seguir el README desde cero, los CSV de
`results/` salen idénticos a los que hay subidos.

## Limitaciones

- El dataset está equilibrado a propósito: hay el mismo número de reseñas de cada nota. Eso no
  es lo que pasa en Yelp de verdad, así que no se puede sacar nada sobre cuántas reseñas malas o
  buenas hay. Solo se puede comparar cómo escribe la gente dentro de cada nivel.
- Solo hay texto y estrellas. No sé de qué negocio es cada reseña, ni de qué tipo, ni de qué fecha,
  ni quién la escribió. Puede que parte de las diferencias vengan de que ciertos negocios reciben
  más notas malas. En las 30 reseñas que leí, 9 no eran de restaurantes ni de comida.
- Una misma persona o un mismo negocio puede aparecer muchas veces y no hay forma de saberlo. Por
  eso no he calculado intervalos de confianza ni p-valores; para ver si los resultados eran
  estables he usado la comparación con test.
- Lo de "habla del servicio" o "de la comida" es solo que aparezca alguna de esas 7 palabras. No es
  un clasificador de temas.
- Las negaciones están por debajo de lo real cuando hay faltas (cant, dont, don' t). Pasa en todos
  los niveles, pero no he medido cuánto.
- Las palabras en mayúsculas incluyen siglas como BBQ o AAA, no solo gente "gritando".
- El texto está en inglés y solo tiene caracteres ASCII (los emojis se perdieron en el dataset
  original). Hay 21 reseñas con códigos HTML tipo `&amp;` que no he corregido.
- Los datos son de 2015, así que no tienen por qué valer para hoy.

## Errores de la IA y qué cambié

1. El texto venía escapado. La primera idea de Claude fue contar palabras directamente sobre la
   columna de texto. Al hacer el perfilado del dataset antes de analizar nada vi que 350.784
   reseñas tenían `\n` escrito como texto (barra y n) en vez de saltos de línea, y 125.990 tenían
   `\"`. Si no se corrige salen 1.024.665 palabras falsas "n" solo en train
   (`results/91_verificacion_escapes.csv`), y habrían estropeado sobre todo el apartado 4. Lo
   arreglé decodificando el texto en `queries/00_prepare_reviews.sql` (guardando el original en
   `text_raw`), añadí la regla 2 al `CLAUDE.md`, lo apunté en la skill del dataset y dejé la
   consulta 91 para comprobarlo. En la longitud apenas cambiaba (una palabra en la mediana), pero
   en el vocabulario sí habría sido un problema.
2. En una consulta de perfilado puso `AS nulls` como nombre de columna, que es una palabra
   reservada, y DuckDB dio error. Se vio por el propio error y lo añadí a la skill de método.
3. En el primer borrador de la consulta 04, el número de reseñas de test venía de un `LEFT JOIN`
   por palabra, así que habría quedado vacío para las palabras que no salen en test. Lo vi
   revisando la consulta antes de ejecutarla y lo cambié por un `CROSS JOIN` con los totales.
4. Para el MCP se iba a poner la ruta de la base como `data/yelp.duckdb`, pero en la
   documentación del servidor pone que tiene que ser absoluta. Como no se pueden subir rutas de
   mi ordenador, `.mcp.json.example` lleva un marcador y `scripts/make_mcp_config.py` crea el
   `.mcp.json` en cada ordenador (no se sube). Ese script además no deja generarlo si alguien pone
   `--read-write`. Comprobé que funciona: una consulta normal va bien y un `CREATE TABLE` da error
   de solo lectura.
5. Lo de las mayúsculas en 3 y 4 estrellas parecía una diferencia, pero en test se invierte.
   Lo detecté con `verify_results.py`, lo puse como no distinguible y añadí la regla 7 al
   `CLAUDE.md` para que no se vuelvan a dar diferencias sin comprobarlas en test.
