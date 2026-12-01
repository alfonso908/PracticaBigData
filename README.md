# Práctica Big Data con IA: reseñas de Yelp

Análisis de 700.000 reseñas de Yelp (`Yelp/yelp_review_full`) con DuckDB y Claude Code. La idea
es ver cómo cambia la forma de escribir según las estrellas que pone el usuario.

- Pregunta y subpreguntas: `question.md`
- Informe final: `report.md`
- Reglas para Claude: `CLAUDE.md`
- Skills: carpeta `.claude/skills/`

## Qué hace falta

- uv (se encarga de instalar Python 3.12 y las librerías)
- Git
- Alrededor de 1 GB libre (los Parquet ocupan unos 320 MB y luego está la base de DuckDB)
- Claude Code, solo si quieres usar el MCP

## Cómo repetir el análisis

Todos los comandos se lanzan desde la carpeta principal del repositorio.

```bash
# Clonar e instalar las dependencias (mismas versiones que en uv.lock)
git clone https://github.com/alfonso908/PracticaBigData
cd PracticaBigData
uv sync

# 1. Descargar el dataset de Hugging Face en data/download/
uv run python scripts/download_data.py

# 2. Crear la base data/yelp.duckdb (tarda unos 30-45 segundos)
uv run python scripts/prepare_data.py

# 3. Lanzar todas las consultas de queries/ y guardar los CSV en results/
uv run python scripts/run_analysis.py

# 4. Comprobaciones (recálculo en Python, train contra test, totales y muestra para revisar a mano)
uv run python scripts/verify_results.py
```

Al terminar, `git status` no debería mostrar cambios en `results/`. Si aparecen cambios es que
algo no ha salido igual.

## MCP de DuckDB

```bash
uv run python scripts/make_mcp_config.py
claude
```

El primer comando crea el `.mcp.json` con la ruta de tu carpeta (el servidor necesita una ruta
absoluta, por eso en el repositorio solo está `.mcp.json.example`). Después abre Claude Code en la
carpeta del repositorio y con `/mcp` puedes ver si el servidor `duckdb` está conectado.

La base se abre en solo lectura (no se pasa `--read-write`) y como mucho devuelve 200 filas por
consulta.

## Carpetas

```
├── README.md, pyproject.toml, uv.lock
├── question.md
├── CLAUDE.md
├── .claude/skills/
│   ├── yelp-dataset/            columnas, problemas y limitaciones del dataset
│   └── text-metrics-by-group/   cómo comparar métricas de texto entre grupos
├── .mcp.json.example
├── queries/    00 prepara la base, 01-06 son el análisis y 90-91 comprobaciones
├── scripts/    descarga, preparación, análisis, comprobaciones y config del MCP
├── results/    un CSV por consulta, las comprobaciones y la revisión manual
└── report.md
```

No se suben los datos (se descargan con el paso 1) ni el `.mcp.json`. No hace falta cuenta de
Hugging Face porque el dataset es público.
