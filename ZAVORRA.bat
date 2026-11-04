@echo off
title Zavorra - alleggerisci il tuo PC
cd /d "%~dp0"

if not exist "%~dp0zavorra.ps1" (
    echo.
    echo   ERRORE: manca il file zavorra.ps1
    echo   Deve trovarsi nella stessa cartella di questo file.
    echo.
    pause
    exit /b 1
)

rem fltmc e non "net session": quello fallisce se il servizio Server e' spento,
rem e la richiesta di permessi si ripeterebbe all'infinito.
fltmc >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo   Zavorra ha bisogno dei permessi di amministratore per
    echo   poter spegnere o riaccendere cio' che trova.
    echo   Conferma la finestra di Windows che sta per aprirsi...
    echo.
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

mode con: cols=100 lines=40 >nul 2>&1

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0zavorra.ps1"
