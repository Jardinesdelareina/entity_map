#!/usr/bin/env bash
# Пересборка Entity Map из дампов в dump/ и открытие карты в браузере (Linux/macOS).
set -e
cd "$(dirname "$0")/.."
python3 entity-map/build_map.py "$@"
OUT="$PWD/entity-map/out/entity_map.html"
echo "Готово: $OUT"
if command -v xdg-open >/dev/null 2>&1; then xdg-open "$OUT"
elif command -v open >/dev/null 2>&1; then open "$OUT"
fi
