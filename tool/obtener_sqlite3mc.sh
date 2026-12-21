#!/usr/bin/env bash
# Descarga el código fuente de SQLite3MultipleCiphers para compilarlo aquí en
# lugar de usar el binario publicado. Hace falta para F-Droid y para quien
# prefiera no descargar binarios. Ver docs/08-fase-0.md.
set -euo pipefail

# La misma versión que trae el binario de package:sqlite3 3.5.2.
version=2.5.0
sqlite=3.53.4
sha256=cd3a598b667dea206b6c5319d4ecb9d687ee40565f9fd2ba280d0c2f93790f58

raiz="$(cd "$(dirname "$0")/.." && pwd)"
destino="$raiz/third_party/sqlite3mc"
nombre="sqlite3mc-$version-sqlite-$sqlite-amalgamation.zip"
url="https://github.com/utelle/SQLite3MultipleCiphers/releases/download/v$version/$nombre"

temporal="$(mktemp -d)"
trap 'rm -rf "$temporal"' EXIT

curl --fail --silent --show-error --location --output "$temporal/$nombre" "$url"
echo "$sha256  $temporal/$nombre" | sha256sum --check --quiet
mkdir -p "$destino"
unzip -q -o "$temporal/$nombre" -d "$destino"
echo "Código fuente verificado en third_party/sqlite3mc"
