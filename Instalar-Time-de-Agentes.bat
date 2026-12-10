@echo off
REM Instalador do Time de Agentes Local v1.0.0 (Windows)
REM Dois cliques aqui instalam/verificam tudo e abrem o aplicativo.
REM O trabalho real esta em Instalar-Time-de-Agentes.ps1.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Instalar-Time-de-Agentes.ps1"
if errorlevel 1 (
  echo.
  echo A instalacao parou com erro. Veja a mensagem acima.
  pause
)
