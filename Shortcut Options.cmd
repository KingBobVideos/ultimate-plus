@echo off
setlocal
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Data\Shortcuts.ps1" -Configure
if errorlevel 1 pause
