@echo off
rem Creates a "Sony XM6" desktop shortcut for the folder this file is in.
setlocal DisableDelayedExpansion
set "SP_DIR=%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $d=$env:SP_DIR.TrimEnd('\'); $f=Join-Path $d 'SonyPanel-XM6.ps1'; $i=Join-Path $d 'headphone.ico'; if (-not (Test-Path -LiteralPath $f)) { Write-Host 'SonyPanel-XM6.ps1 not found. Extract the ZIP first and keep all files together.'; Write-Host 'SonyPanel-XM6.ps1 tidak ditemukan. Ekstrak ZIP dulu dan simpan semua file di satu folder.'; exit 1 }; $l=Join-Path ([Environment]::GetFolderPath('Desktop')) 'Sony XM6.lnk'; $s=(New-Object -ComObject WScript.Shell).CreateShortcut($l); $s.TargetPath=Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'; $s.Arguments='-STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ' + [char]34 + $f + [char]34; $s.WorkingDirectory=$d; $s.WindowStyle=7; if (Test-Path -LiteralPath $i) { $s.IconLocation=$i + ',0' }; $s.Save(); Write-Host 'Done. Shortcut Sony XM6 is on your desktop.'; Write-Host 'Selesai. Shortcut Sony XM6 ada di desktop.'"
echo.
pause
