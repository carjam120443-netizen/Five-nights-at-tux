$ErrorActionPreference = "Stop"
$InstallDir = Join-Path $env:LOCALAPPDATA "Programs\Five Nights at Tux"
$ShortcutPath = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Five Nights at Tux.lnk"

Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $InstallDir
Remove-Item -Force -ErrorAction SilentlyContinue $ShortcutPath

Write-Host "Five Nights at Tux has been removed for the current Windows user."
