$ErrorActionPreference = "Stop"
$PackageDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$InstallDir = Join-Path $env:LOCALAPPDATA "Programs\Five Nights at Tux"
$StartMenuDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"

$Executable = Join-Path $PackageDir "FiveNightsAtTux.exe"
if (-not (Test-Path $Executable)) {
    throw "FiveNightsAtTux.exe was not found. Extract the complete ZIP before installing."
}

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
New-Item -ItemType Directory -Force -Path $StartMenuDir | Out-Null
Copy-Item -Force $Executable (Join-Path $InstallDir "FiveNightsAtTux.exe")

$Shell = New-Object -ComObject WScript.Shell
$ShortcutPath = Join-Path $StartMenuDir "Five Nights at Tux.lnk"
$Shortcut = $Shell.CreateShortcut($ShortcutPath)
$Shortcut.TargetPath = Join-Path $InstallDir "FiveNightsAtTux.exe"
$Shortcut.WorkingDirectory = $InstallDir
$Shortcut.Description = "Five Nights at Tux"
$Shortcut.Save()

Write-Host "Five Nights at Tux installed for the current Windows user."
Write-Host "Find it in the Start Menu. No administrator access was needed."
