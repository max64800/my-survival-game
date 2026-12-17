@echo off
setlocal
cd /d "%~dp0"
call Launch.cmd play
if errorlevel 1 pause
