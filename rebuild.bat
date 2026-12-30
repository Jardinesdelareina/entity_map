@echo off
REM Пересборка карты связей сущностей (Entity Map) из дампов в dump\
REM 1) при необходимости обновите дампы: bash dump\dump_databases.sh
REM 2) запустите этот файл двойным кликом или из консоли
cd /d "%~dp0"
python build_map.py %*
if errorlevel 1 goto :eof
echo.
echo Готово. Открываю карту в браузере...
start "" "%~dp0out\entity_map.html"
timeout /t 3 /nobreak >nul
