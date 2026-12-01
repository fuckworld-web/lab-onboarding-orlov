@echo off
chcp 65001 >nul
setlocal DisableDelayedExpansion
REM Орлов. Аудит ПК. 01.12.2026
set "REPORT=%~dp0pc_report.txt"
type nul > "%REPORT%"
call :log "Начало аудита"
REM PowerShell собирает данные и анализирует реестр; поток сохраняется и отображается.
powershell -NoProfile -Command "& '%~dp0audit.ps1' | Tee-Object -FilePath $env:REPORT -Append"
call :log "Отчёт сохранён: %REPORT%"
pause
exit /b
:log
setlocal EnableDelayedExpansion
set "line=%~1"
echo(!line!
>>"!REPORT!" echo(!line!
endlocal
exit /b
