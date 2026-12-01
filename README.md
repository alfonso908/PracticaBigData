# Analista de Big Data con IA: reseñas de Yelp

Análisis reproducible de **700.000 reseñas de Yelp** (`Yelp/yelp_review_full`) con DuckDB y
Claude Code: ¿cómo cambia la forma de escribir según las estrellas?

- Pregunta y subpreguntas: [question.md](question.md)
- Informe con resultados, comprobaciones y limitaciones: [report.md](report.md)
- Reglas para Claude: [CLAUDE.md](CLAUDE.md) · Skills: [.claude/skills/](.claude/skills/)

## Requisitos

- [uv](https://docs.astral.sh/uv/) (instala Python 3.12 y las dependencias por ti)
- Git
- ~1 GB libre en disco (330 MB de Parquet + base DuckDB)
- Claude Code (solo para la parte de MCP)

## Repetir el análisis paso a paso

Todos los comandos se ejecutan **desde la raíz del repositorio**.

```bash
# 0. Clonar e instalar dependencias (versiones exactas de uv.lock)
git clone <URL-de-este-repositorio>
cd <carpeta-del-repositorio>
uv sync

# 1. Descargar el dataset de Hugging Face a data/download/ (~320 MB)
uv run python scripts/download_data.py

# 2. Crear data/yelp.duckdb (tablas reviews y review_features) ~30 s
uv run python scripts/prepare_data.py

# 3. Ejecutar todas las consultas de queries/ y guardar results/*.csv
uv run python scripts/run_analysis.py

# 4. Comprobaciones independientes (Python puro, train vs test, totales, muestra manual)
uv run python scripts/verify_results.py
```

Después del paso 3 y 4, `git status` no debería mostrar cambios en `results/`: si los muestra,
el resultado no se ha reproducido igual.

## Usar Claude Code con el MCP de DuckDB (solo lectura)

```bash
uv run python scripts/make_mcp_config.py   # crea .mcp.json con la ruta de TU copia
claude                                      # abrir siempre en la raíz del repositorio
```

Dentro de Claude Code, `/mcp` debe mostrar el servidor `duckdb` conectado. El servidor
(`mcp-server-motherduck@1.1.0`) abre la base en **solo lectura** (no se le pasa `--read-write`) y
devuelve como máximo 200 filas. `.mcp.json` no se sube (lleva una ruta absoluta);
el repositorio solo incluye `.mcp.json.example`.

## Estructura

```
├── README.md, pyproject.toml, uv.lock
├── question.md               pregunta y subpreguntas
├── CLAUDE.md                 11 reglas de trabajo con su motivo
├── .claude/skills/
│   ├── yelp-dataset/         columnas, calidad, trampas y limitaciones del dataset
│   └── text-metrics-by-group/ método para comparar métricas de texto entre grupos
├── .mcp.json.example         configuración MCP sin rutas personales
├── queries/                  00 = preparación · 01-06 = análisis · 90-91 = verificación
├── scripts/                  descarga, preparación, análisis, verificación, config MCP
├── results/                  un CSV por consulta + verificaciones + revisión manual
└── report.md                 informe final
```

## Qué NO está en el repositorio

Los datos (`data/`, se descargan con el paso 1), `.mcp.json` (ruta personal), claves o tokens.
No hace falta cuenta de Hugging Face: el dataset es público.
