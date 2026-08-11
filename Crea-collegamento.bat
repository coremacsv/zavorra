@echo off
title Zavorra - crea collegamento sul Desktop
cd /d "%~dp0"

if not exist "%~dp0ZAVORRA.bat" (
    echo.
    echo   ERRORE: manca ZAVORRA.bat in questa cartella.
    echo.
    pause
    exit /b 1
)

echo.
echo   Creo un collegamento a Zavorra sul tuo Desktop.
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$s = (New-Object -ComObject WScript.Shell); $d = [Environment]::GetFolderPath('Desktop');" ^
  "$l = $s.CreateShortcut((Join-Path $d 'Zavorra.lnk'));" ^
  "$l.TargetPath = '%~dp0ZAVORRA.bat';" ^
  "$l.WorkingDirectory = '%~dp0';" ^
  "$l.Description = 'Zavorra - alleggerisci il tuo PC';" ^
  "if (Test-Path '%~dp0zavorra.ico') { $l.IconLocation = '%~dp0zavorra.ico' };" ^
  "$l.Save();" ^
  "Write-Host ''; Write-Host '  Fatto: trovi Zavorra sul Desktop.' -ForegroundColor Green"

echo.
pause
