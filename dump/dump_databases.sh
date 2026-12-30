#!/usr/bin/env bash
# Снятие ДАМПОВ СХЕМЫ с сервера PostgreSQL (для пересборки Entity Map).
#
# Дампы кладутся в этот же каталог (entity-map/dump/) — именно оттуда их
# берёт build_map.py. Учётные данные берутся из файла .env (см. ../.env.example),
# он в git не попадает.
#
# Нужно: bash (Linux/macOS, в Windows — Git Bash или WSL) + клиент PostgreSQL
# (pg_dump). Запуск из каталога dump:  bash dump_databases.sh
set -u

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$DIR"

# ---------------------------------------------------------------------------
# Чтение .env БЕЗ выполнения файла.
# Признаются только строки вида KEY=VALUE: значения в кавычках, хвостовые
# комментарии и CRLF. Никаких source/eval — опечатка или лишнее слово в .env
# не может запустить произвольную команду (раньше `source` на строке
# `DBS=pulse crs schedule qual` пытался выполнить команду `crs`).
# ---------------------------------------------------------------------------
load_env() {
    local file="$1" line key val
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        case "$line" in ''|'#'*) continue ;; esac
        key="${line%%=*}"; val="${line#*=}"
        [ "$key" = "$line" ] && continue                     # строка без '='
        key="$(printf '%s' "$key" | tr -d '[:space:]')"
        case "$key" in ''|*[!A-Za-z0-9_]*) continue ;; esac  # невалидное имя
        val="${val#"${val%%[![:space:]]*}"}"                 # ведущие пробелы
        val="${val%"${val##*[![:space:]]}"}"                 # хвостовые пробелы
        case "$val" in
            \"*\") val="${val#\"}"; val="${val%\"}" ;;
            \'*\') val="${val#\'}"; val="${val%\'}" ;;
            *) val="${val%% #*}" ;;                          # инлайн-комментарий
        esac
        case "$key" in
            PG*|DBS|PGSSLMODE) export "$key=$val" ;;
        esac
    done < "$file"
}

ENV_FILE="${ENV_FILE:-$DIR/../.env}"
if [ -f "$ENV_FILE" ]; then
    load_env "$ENV_FILE"
    echo "Конфиг: $ENV_FILE"
else
    echo "Конфиг: .env не найден ($ENV_FILE) — беру значения по умолчанию"
fi

if [ -z "${PGPASSWORD:-}" ]; then
    echo "ОШИБКА: PGPASSWORD не задан (файл .env: $ENV_FILE)." >&2
    echo "Скопируйте .env.example в .env и заполните значения." >&2
    exit 1
fi

HOST="${PGHOST:-localhost}"
PORT="${PGPORT:-5432}"
USER_NAME="${PGUSER:-postgres}"
export PGPASSWORD

# ---------------------------------------------------------------------------
# Проверки окружения — понятным текстом вместо сыпавшихся сообщений pg_dump
# ---------------------------------------------------------------------------
if ! command -v pg_dump >/dev/null 2>&1; then
    echo "ОШИБКА: pg_dump не найден в PATH. Установите клиент PostgreSQL:" >&2
    echo "  Linux / WSL : sudo apt update && sudo apt install -y postgresql-client" >&2
    echo "  macOS       : brew install libpq" >&2
    echo "  Windows     : установите PostgreSQL (поставки достаточно, сервер не нужен)" >&2
    exit 1
fi

if command -v getent >/dev/null 2>&1; then
    if ! getent hosts "$HOST" >/dev/null 2>&1; then
        echo "ОШИБКА: хост \"$HOST\" не разрешается в IP (DNS)." >&2
        echo "  - включите VPN / убедитесь, что вы во внутренней сети;" >&2
        echo "  - или укажите IP-адрес сервера в PGHOST (.env);" >&2
        echo "  - или пропишите хост в /etc/hosts (в WSL — /mnt/c/Windows/System32/drivers/etc/hosts);" >&2
        echo "  - проверьте: getent hosts $HOST   либо   ping $HOST" >&2
        exit 1
    fi
fi

# ---------------------------------------------------------------------------
# Список баз: DBS="db1 db2" | DBS=all (все БД сервера) | по умолчанию — пример
# ---------------------------------------------------------------------------
if [ "${DBS:-}" = "all" ]; then
    echo ">>> список баз с сервера ($HOST:$PORT) ..."
    mapfile -t DBS_WANTED < <(psql -h "$HOST" -p "$PORT" -U "$USER_NAME" -d postgres -AtX \
        -c "SELECT datname FROM pg_database
            WHERE NOT datistemplate AND datallowconn ORDER BY datname")
    if [ "${#DBS_WANTED[@]}" -eq 0 ]; then
        echo "ОШИБКА: не удалось получить список баз (нужен psql)." >&2
        exit 1
    fi
elif [ -n "${DBS:-}" ]; then
    read -r -a DBS_WANTED <<< "$DBS"
else
    DBS_WANTED=(pulse crs schedule qual)
    echo "DBS не задан — снимаю набор дампов-примера: ${DBS_WANTED[*]}"
fi

echo "Сервер: $HOST:$PORT, пользователь: $USER_NAME"
echo "Базы  : ${DBS_WANTED[*]}"
echo "------------------------------"

total=0; ok=0; fail=0; failed=()
for db in "${DBS_WANTED[@]}"; do
    total=$((total + 1))
    out="$OUT/${db}_dump.sql"
    echo ">>> [$db] --schema-only -> $out"
    if err=$(pg_dump -h "$HOST" -p "$PORT" -U "$USER_NAME" -d "$db" \
                 --schema-only -Fp -f "$out" 2>&1); then
        size=$(stat -c %s "$out" 2>/dev/null || stat -f %z "$out" 2>/dev/null || echo 0)
        echo "    OK ($size bytes)"
        ok=$((ok + 1))
    else
        echo "    ОШИБКА pg_dump для $db:" >&2
        printf '      %s\n' "$err" >&2
        rm -f "$out"                       # не оставлять битый/пустой дамп
        fail=$((fail + 1)); failed+=("$db")
    fi
done

echo "==============================="
echo "Готово: всего $total, успешно $ok, ошибок $fail"
if [ "$fail" -gt 0 ]; then
    echo "Не выгружено: ${failed[*]}" >&2
    echo "Карта по-прежнему собирается из уже лежащих в dump/ дампов." >&2
fi
[ "$fail" -eq 0 ]
