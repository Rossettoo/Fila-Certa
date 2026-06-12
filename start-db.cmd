@echo off
setlocal

set CONTAINER_NAME=filacerta-db
set DB_NAME=filacertadb
set DB_USER=filacerta
set DB_PASSWORD=filacerta123
set DB_PORT=5434

docker inspect %CONTAINER_NAME% >nul 2>&1
if errorlevel 1 (
    echo Criando container PostgreSQL %CONTAINER_NAME%...
    docker run --name %CONTAINER_NAME% ^
        -e POSTGRES_DB=%DB_NAME% ^
        -e POSTGRES_USER=%DB_USER% ^
        -e POSTGRES_PASSWORD=%DB_PASSWORD% ^
        -p %DB_PORT%:5432 ^
        -d postgres:15
) else (
    echo Iniciando container PostgreSQL %CONTAINER_NAME%...
    docker start %CONTAINER_NAME% >nul
)

echo.
docker ps --filter "name=%CONTAINER_NAME%"
echo.
echo Banco configurado em localhost:%DB_PORT%/%DB_NAME%
