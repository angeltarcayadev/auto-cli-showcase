@echo off
rem Publica auto-cli: repo privado, versión, release y repo publico. Se puede repetir sin problema.
cd /d "%~dp0"
set "PS=pwsh"
where pwsh >nul 2>nul || set "PS=powershell"
%PS% -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%~dp0' -Recurse -File | Unblock-File; & '%~dp0tools\publicar.ps1'"
echo.
pause
