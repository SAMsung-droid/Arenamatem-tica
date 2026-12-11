@echo off
REM Duplo clique (ou .\rodar.bat no PowerShell) para iniciar a API.
REM O goal completo ja esta escrito aqui, entao nao tem como errar o comando.
call "%~dp0mvnw.cmd" spring-boot:run
pause
