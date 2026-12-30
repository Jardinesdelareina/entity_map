@echo off
REM Просто открывает готовую карту в браузере (Python и пересборка НЕ нужны).
REM Если out\entity_map.html нет — сначала соберите: rebuild.bat
if not exist "%~dp0out\entity_map.html" (
  echo Файл out\entity_map.html не найден. Запустите rebuild.bat для сборки.
  pause
  exit /b 1
)
start "" "%~dp0out\entity_map.html"
