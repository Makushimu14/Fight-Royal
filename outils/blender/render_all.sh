#!/usr/bin/env bash
# Rend tous les personnages décrits dans outils/blender/specs vers jeu/art.
# Usage : [ONLY=walk|attack|dirs|card] bash outils/blender/render_all.sh [id ...]   (sans argument : tous les personnages ; ONLY limite le rendu)
BLENDER="${BLENDER:-/d/SteamLibrary/steamapps/common/Blender/blender.exe}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
ids=("$@")
if [ ${#ids[@]} -eq 0 ]; then
  for f in outils/blender/specs/*.json; do ids+=("$(basename "$f" .json)"); done
fi
for id in "${ids[@]}"; do
  echo "== $id"
  "$BLENDER" -b -P outils/blender/fr_char.py -- --spec "outils/blender/specs/$id.json" --out jeu/art --only "${ONLY:-all}" 2>&1 | grep -E "FR_CHAR_OK|Traceback|Error"
done
