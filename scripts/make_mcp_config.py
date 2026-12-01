"""Crea .mcp.json (no se sube, está en el .gitignore) a partir de .mcp.json.example.

Uso:  uv run python scripts/make_mcp_config.py

Sustituye <RUTA_ABSOLUTA_DEL_REPOSITORIO> por la ruta de TU copia del repositorio, porque el
servidor MCP de DuckDB necesita una ruta absoluta. Así en el repositorio no hay rutas de ningún ordenador.

Solo lectura: mcp-server-motherduck abre los ficheros locales en solo lectura salvo que se le pase
--read-write. Este script se niega a generar la configuración si alguien añade ese parámetro.
"""

import json

from common import DATABASE_PATH, ROOT

PLACEHOLDER = "<RUTA_ABSOLUTA_DEL_REPOSITORIO>"


def main() -> None:
    template = (ROOT / ".mcp.json.example").read_text(encoding="utf-8")
    config = json.loads(template.replace(PLACEHOLDER, ROOT.as_posix()))
    args = config["mcpServers"]["duckdb"]["args"]
    if "--read-write" in args:
        raise SystemExit("La configuración debe ser de solo lectura: quita --read-write")
    if not DATABASE_PATH.exists():
        print("Aviso: aún no existe data/yelp.duckdb (ejecuta scripts/prepare_data.py)")
    (ROOT / ".mcp.json").write_text(json.dumps(config, indent=2) + "\n", encoding="utf-8")
    print("Creado .mcp.json (solo lectura). Abre Claude Code en la raíz y compruébalo con /mcp")


if __name__ == "__main__":
    main()
