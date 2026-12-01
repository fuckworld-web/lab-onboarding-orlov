$ErrorActionPreference = 'Stop'
function Value($action) { try { $v = & $action; if ($null -eq $v -or "$v" -eq '') { 'Данные получить не удалось' } else { $v } } catch { 'Данные получить не удалось' } }
"Дата: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
'Сбор сведений о системе'
Value { (Get-CimInstance Win32_OperatingSystem).Caption }
Value { (Get-CimInstance Win32_OperatingSystem).Version }
Value { (Get-CimInstance Win32_Processor).Name }
Value { $o=Get-CimInstance Win32_OperatingSystem; 'Память всего: {0:N2} ГБ; свободно: {1:N2} ГБ' -f ($o.TotalVisibleMemorySize/1MB),($o.FreePhysicalMemory/1MB) }
Value { $d=Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"; if (!$d) { throw 'No disk' }; 'Диск C: {0:N2} ГБ; свободно: {1:N2} ГБ' -f ($d.Size/1GB),($d.FreeSpace/1GB) }
'Опрос реестра'
$tmp = [IO.Path]::GetTempFileName()
try {
  $apps = @(Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | ForEach-Object DisplayName | Where-Object { $_ } | Sort-Object -Unique)
  if ($env:AUDIT_TEST -eq '1') { $apps = @($apps | Where-Object { $_ -notmatch '7-Zip|WinRAR|WinZip' }) + 'Steam TEST' }
  $apps | Set-Content -LiteralPath $tmp -Encoding UTF8
  $apps = @(Get-Content -LiteralPath $tmp)
  'Установленные программы'; $apps
  if (!$apps.Count) { 'Список пуст: результаты поиска не подтверждены.' }
  $required = [ordered]@{'Офис'='Office|LibreOffice|OpenOffice|МойОфис';'Браузер'='Chrome|Firefox|Edge|Яндекс';'PDF'='Acrobat|Foxit|SumatraPDF';'Архиватор'='7-Zip|WinRAR|WinZip';'Антивирус'='Defender|Kaspersky|ESET|Dr.Web'}
  $suggest = @{'Офис'='LibreOffice';'Браузер'='Firefox';'PDF'='SumatraPDF';'Архиватор'='7-Zip';'Антивирус'='проверить Microsoft Defender'}
  $n=0
  'Базовое ПО'
  foreach ($k in $required.Keys) { $hits=@($apps -match $required[$k]); if ($hits.Count) { "$k : найдено $($hits -join ', ')" } else { "$k : не обнаружено в реестре; рекомендуется $($suggest[$k])"; $n++ } }
  'Edge и Defender могут быть системными компонентами; отсутствие в реестре не доказывает отсутствие в системе.'
  'ПО для дополнительной проверки'
  $groups=[ordered]@{'Игры'='Steam|Epic Games|GOG|Origin|Ubisoft|Battle.net|Riot|game|gaming';'Торренты'='torrent|Vuze';'Мессенджеры'='Discord|Telegram|WhatsApp|Viber|Skype';'Развлечения'='Wallpaper Engine|OBS|Soundpad|VLC'}
  foreach ($k in $groups.Keys) { $hits=@($apps -match $groups[$k]); if ($hits.Count) { "$k : проверить $($hits -join ', ')"; $n += $hits.Count } else { "$k : не найдено" } }
  'Рекомендации к проверке, не к удалению. Дата последнего использования не определяется.'
  "Категорий базового ПО: $($required.Count); рекомендаций: $n"
} finally { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
