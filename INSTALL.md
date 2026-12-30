# Entity Map — переносимость и запуск на другой машине

Инструкция для случая, когда каталог [`entity-map/`](.) передан другому
человеку (архивом, в git, по сети). Каталог **автономен**: код, шаблон,
vendored-библиотека и дампы схем (`dump/`) лежат внутри него, пути внутри
скриптов относительные.

## 1. Смотреть карту — ничего ставить не нужно

Достаточно браузера: откройте [`out/entity_map.html`](out/entity_map.html)
двойным кликом (или [`open_map.bat`](open_map.bat)). Файл самодостаточен:
`vis-network` встроена в HTML, карта работает офлайн, сервер не нужен.

## 2. Пересобрать карту — нужен только Python

Требуется **Python 3.8+**, сторонние пакеты не нужны (только стандартная
библиотека), `pip install` не выполняется:

```bat
winget install Python.Python.3.12      :: Windows, если Python отсутствует
rebuild.bat                            :: пересборка + автооткрытие в браузере
```

Linux / macOS:

```bash
bash rebuild.sh
```

Дампы схем уже лежат в [`dump/`](dump) — выгружать их не требуется.

## 3. Обновить дампы — нужен bash + psql + доступ к БД

Дополнительно требуются **bash** (в Windows — Git Bash), клиент PostgreSQL
(`psql`, `pg_dump`) и сетевой доступ к серверу БД. Учётные данные — в файле
`.env` (он в [`.gitignore`](.gitignore)):

```bash
cp .env.example .env                   # Windows: copy .env.example .env
# заполнить PGPASSWORD
cd dump && bash dump_databases.sh && cd .. && bash rebuild.sh
```

Если `.env` нет, `dump_databases.sh` сообщит об этом и выйдет, ничего не
испортив. Сборка и просмотр карты от отсутствия `.env` не зависят.

## 4. Итоговая сводка требований

| Задача | Windows | Linux / macOS |
|---|---|---|
| Открыть карту | браузер | браузер |
| Пересобрать карту | Python 3.8+ | Python 3.8+ |
| Обновить дампы | Git Bash + psql/pg_dump + `.env` | bash + psql/pg_dump + `.env` |

## 5. Варианты упаковки

**Без Docker** (рекомендуется, порог входа ниже):

* отдать/выложить `out/entity_map.html` — один файл, работает у всех;
* опубликовать `out/` как статику (GitHub/GitLab Pages, Intranet) — ссылка
  вместо установки, обновление по push;
* `pyinstaller -F build_map.py` → один `build_map.exe` (~12–15 МБ) для
  пересборки на машинах без Python (учесть реакции антивируса/SmartScreen);
* portable-дистрибутив Python в том же архиве.

**С Docker** (нужен Docker Desktop / WSL2 на Windows — это тяжелее, чем
установить Python):

| Вариант | Суть | Размер |
|---|---|---|
| D1 | `python:3.12-slim`: сборка на `docker build`, раздача `python -m http.server 8080` | ~150 МБ |
| D2 | multi-stage: сборка на slim → раздача `nginx:alpine` | ~15 МБ |
| D3 | compose: карта + сервис обновления дампов на `postgres:16-alpine` (`pg_dump`) | +5 МБ |
| D4 | CLI-образ без сервера: `CMD python build_map.py`, артефакты volume-ом | ~150 МБ |

Пример D2:

```dockerfile
FROM python:3.12-slim AS build
WORKDIR /src
COPY . .
RUN python build_map.py

FROM nginx:alpine
COPY --from=build /src/out/ /usr/share/nginx/html/
```

```bash
docker build -t entity-map . && docker run --rm -p 8080:80
# → http://localhost:8080/entity_map.html
```

Важно: дамп-файлы — схема внутренних БД, поэтому публичный Docker Hub для
такого образа не подходит; `.env` в образ копироваться не должен
(исключить через `.dockerignore`).

**Рекомендация:** основной канал — статика (`out/entity_map.html` / Pages),
для пересобирающих — Python. Docker оправдан, только если карту нужно
раздавать как постоянный сервис.
