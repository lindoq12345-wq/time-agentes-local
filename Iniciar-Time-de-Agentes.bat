@echo off
cd /d "%~dp0"
python app.py
if errorlevel 1 (
  echo.
  echo Nao foi possivel iniciar. Confira se Python 3 esta instalado.
  pause
)
