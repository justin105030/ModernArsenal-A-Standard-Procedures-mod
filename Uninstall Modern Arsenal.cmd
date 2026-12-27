@echo off
setlocal
title Modern Arsenal - Windows uninstaller
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Install-ModernArsenal.ps1" -Uninstall
set "result=%errorlevel%"
echo.
pause
exit /b %result%
