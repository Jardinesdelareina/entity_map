#!/usr/bin/env bash
# Пересборка Entity Map из дампов в dump/ и открытие карты в браузере.
# Работает при любой раскладке: скрипт в корне проекта (build_map.py рядом)
# или внутри entity-map/ (тогда рядом лежат dump/ и out/).
set -e
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE"

PY="${PYTHON:-}"
if [ -z "$PY" ]; then
    for c in python3 python py; do
        if command -v "$c" >/dev/null 2>&1; then PY="$c"; break; fi
    done
fi
if [ -z "$PY" ]; then
    echo "ОШИБКА: Python не найден. Установите Python 3.8+ и повторите." >&2
    echo "  Linux / WSL: sudo apt update && sudo apt install -y python3" >&2
    echo "  Windows    : winget install Python.Python.3.12" >&2
    exit 1
fi

# build_map.py может лежать рядом со скриптом или в подкаталоге entity-map/
if [ -f "$HERE/build_map.py" ]; then
    "$PY" build_map.py "$@"
elif [ -f "$HERE/entity-map/build_map.py" ]; then
    "$PY" entity-map/build_map.py "$@"
else
    echo "ОШИБКА: build_map.py не найден рядом с $0" >&2
    exit 1
fi

# ищем готовую карту
OUT=""
for cand in "$HERE/out/entity_map.html" "$HERE/entity-map/out/entity_map.html"; do
    [ -f "$cand" ] && OUT="$cand" && break
done
[ -n "$OUT" ] || { echo "Карта не найдена после сборки — проверьте вывод выше." >&2; exit 1; }
echo "Готово: $OUT"

if command -v xdg-open >/dev/null 2>&1; then xdg-open "$OUT" >/dev/null 2>&1 || true
elif command -v open >/dev/null 2>&1; then open "$OUT" >/dev/null 2>&1 || true
else echo "Откройте файл вручную: $OUT"
fi
