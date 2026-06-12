@echo off
setlocal

cd /d "%~dp0"
call "%~dp0start-db.cmd"

cd /d "%~dp0filacerta-backend"
set MAVEN_USER_HOME=%CD%\.m2

echo.
echo Iniciando backend em http://localhost:8080
echo Cache Maven local: %MAVEN_USER_HOME%
echo.

call mvnw.cmd -Dmaven.repo.local=.m2\repository spring-boot:run
