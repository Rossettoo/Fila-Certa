@echo off
setlocal

cd /d "%~dp0"

call "%~dp0start-db.cmd"
if errorlevel 1 exit /b 1

start "FilaCerta Backend" cmd /k ""%~dp0start-backend.cmd""
timeout /t 8 /nobreak >nul
start "FilaCerta Frontend" cmd /k ""%~dp0start-frontend.cmd""

echo.
echo Projeto iniciando em janelas separadas:
echo Backend:  http://localhost:8080
echo Frontend: http://localhost:4200
