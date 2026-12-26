@echo off
setlocal
title Modern Arsenal - Windows installer
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Install-ModernArsenal.ps1"
set "result=%errorlevel%"
echo.
pause
exit /b %result%
