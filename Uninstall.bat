@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\mod.ps1" -Action Uninstall
pause
