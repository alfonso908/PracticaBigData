"""Paso 1: descarga los ficheros Parquet de Yelp/yelp_review_full desde Hugging Face.

Uso:  uv run python scripts/download_data.py
Deja los ficheros en data/download/ (data/ está en .gitignore: los datos no se suben).
"""

import os

os.environ.setdefault("HF_HUB_DISABLE_SYMLINKS_WARNING", "1")

from huggingface_hub import HfApi, hf_hub_download  # noqa: E402

from common import DATASET, DATASET_REVISION, DOWNLOAD_DIR, FILES  # noqa: E402


def main() -> None:
    DOWNLOAD_DIR.mkdir(parents=True, exist_ok=True)
    info = HfApi().dataset_info(DATASET, revision=DATASET_REVISION)
    print(f"Dataset {DATASET} @ commit {info.sha}")
    for split, filename in FILES.items():
        path = hf_hub_download(
            repo_id=DATASET,
            filename=filename,
            repo_type="dataset",
            revision=info.sha,
            local_dir=DOWNLOAD_DIR,
        )
        size_mb = os.path.getsize(path) / 1e6
        print(f"  {split}: {filename} ({size_mb:.1f} MB)")
    # Guardamos el commit exacto descargado para poder citarlo en el informe
    (DOWNLOAD_DIR / "COMMIT.txt").write_text(info.sha + "\n", encoding="utf-8")
    print("Descarga terminada.")


if __name__ == "__main__":
    main()
