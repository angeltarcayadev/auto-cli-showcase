@echo off
rem Instala auto sin pelear con la política de ejecución de Windows.
cd /d "%~dp0"
set "PS=pwsh"
where pwsh >nul 2>nul || set "PS=powershell"
%PS% -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%~dp0' -Recurse -File | Unblock-File; Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force; & '%~dp0instalar.ps1' -Terminal"
echo.
pause
