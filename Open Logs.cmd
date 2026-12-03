@echo off
setlocal
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Data\OpenLogs.ps1"
if errorlevel 1 pause
