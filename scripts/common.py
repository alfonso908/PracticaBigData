"""Rutas y constantes compartidas por todos los scripts (sin rutas absolutas del ordenador)."""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data"
DOWNLOAD_DIR = DATA_DIR / "download"
DATABASE_PATH = DATA_DIR / "yelp.duckdb"
QUERIES_DIR = ROOT / "queries"
RESULTS_DIR = ROOT / "results"

DATASET = "Yelp/yelp_review_full"
# Fijamos la revisión del dataset para que todos descarguen exactamente lo mismo.
DATASET_REVISION = "main"
FILES = {
    "train": "yelp_review_full/train-00000-of-00001.parquet",
    "test": "yelp_review_full/test-00000-of-00001.parquet",
}

# Semilla fija para cualquier muestra aleatoria
SEED = 42

# Windows: que la consola no rompa con tildes o emojis de las reseñas
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")
