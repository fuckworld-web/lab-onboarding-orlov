@echo off
chcp 65001 >nul
setlocal
REM Диагностика ПК. Орлов. 01.12.2026
set "REPORT=%~dp0pc_report.txt"
REM ОС, процессор, память, диск и реестр
powershell -NoProfile -Command "$ErrorActionPreference='Continue'; & { 'Диагностика компьютера'; 'Операционная система'; $o=Get-CimInstance Win32_OperatingSystem; $o.Caption; $o.Version; 'Процессор'; (Get-CimInstance Win32_Processor).Name; 'Оперативная память'; 'Всего памяти: {0:N2} ГБ' -f ($o.TotalVisibleMemorySize/1MB); 'Свободно памяти: {0:N2} ГБ' -f ($o.FreePhysicalMemory/1MB); 'Диск C'; $d=Get-CimInstance Win32_LogicalDisk -Filter 'DeviceID=''C:'''; 'Всего: {0:N2} ГБ' -f ($d.Size/1GB); 'Свободно: {0:N2} ГБ' -f ($d.FreeSpace/1GB); 'Установленные программы'; Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | Select-Object -ExpandProperty DisplayName -ErrorAction SilentlyContinue | Sort-Object -Unique } | Tee-Object -FilePath $env:REPORT"
echo Отчёт сохранён: "%REPORT%"
pause
