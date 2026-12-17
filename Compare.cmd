@echo off
setlocal
cd /d "%~dp0"
call Launch.cmd compare
if errorlevel 1 pause
