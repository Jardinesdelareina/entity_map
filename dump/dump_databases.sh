#!/usr/bin/env bash
# Снятие ДАМПОВ СХЕМЫ с сервера PostgreSQL (для пересборки Entity Map).
#
# Дампы кладутся в этот же каталог (entity-map/dump/) — именно оттуда их
# берёт build_map.py. Пароль берётся из файла .env (см. ../.env.example),
# в git он не попадает.
#
# Нужно: bash (в Windows — Git Bash) + клиент PostgreSQL (psql, pg_dump).
# Запуск из каталога entity-map/dump:  bash dump_databases.sh
set -u

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$DIR"

# --- секреты из .env (../.env относительно этого скрипта) ---
ENV_FILE="${ENV_FILE:-$DIR/../.env}"
if [ -f "$ENV_FILE" ]; then
    set -a; . "$ENV_FILE"; set +a
fi
if [ -z "${PGPASSWORD:-}" ]; then
    echo "ОШИБКА: PGPASSWORD не задан и файл .env не найден ($ENV_FILE)." >&2
    echo "Скопируйте .env.example в .env и заполните значения." >&2
    exit 1
fi

HOST="${PGHOST:-localhost}"
PORT="${PGPORT:-5432}"
USER_NAME="${PGUSER:-postgres}"
export PGPASSWORD

# Какие базы снимать: список БД через пробел в переменной DBS,
# иначе набор дампов-примеров, лежащих в этом каталоге.
if [ -n "${DBS:-}" ]; then
    read -r -a DBS_WANTED <<< "$DBS"
else
    DBS_WANTED=(pulse crs schedule qual)
fi

echo "Сервер: $HOST:$PORT, пользователь: $USER_NAME"
total=0; ok=0; fail=0
for db in "${DBS_WANTED[@]}"; do
    total=$((total + 1))
    out="$OUT/${db}_dump.sql"
    echo ">>> [$db] --schema-only -> $out"
    if pg_dump -h "$HOST" -p "$PORT" -U "$USER_NAME" -d "$db" --schema-only -Fp -f "$out"; then
        size=$(stat -c %s "$out" 2>/dev/null || echo 0)
        echo "    OK ($size bytes)"
        ok=$((ok + 1))
    else
        echo "    ОШИБКА pg_dump для $db" >&2
        fail=$((fail + 1))
    fi
done

echo "==============================="
echo "Готово: всего $total, успешно $ok, ошибок $fail"
echo "Пересборка карты: bash ../rebuild.sh   (Windows: rebuild.bat)"
[ "$fail" -eq 0 ]
