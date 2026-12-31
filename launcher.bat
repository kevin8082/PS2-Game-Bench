@echo off
setlocal
title PS2-Game-Bench
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
set "SCRIPT_DIR=%~dp0"
set "PS1_SCRIPT=%SCRIPT_DIR%PS2-Game-Bench.ps1"
if not exist "%PS1_SCRIPT%" (
    echo [ERROR] PS2-Game-Bench.ps1 not found in "%SCRIPT_DIR%".
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1_SCRIPT%"
exit /b %errorlevel%
