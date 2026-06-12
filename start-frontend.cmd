@echo off
setlocal

cd /d "%~dp0filacerta-frontend"

if not exist node_modules (
    echo Instalando dependencias do frontend...
    call npm install
    if errorlevel 1 exit /b 1
)

echo.
echo Iniciando frontend em http://localhost:4200
echo.

call npm start
