# Exporte le jeu en exécutable Windows autonome : build/FightRoyal.exe (voir EXPORT.md).
# Usage : powershell -File outils/exporter_windows.ps1 [-Godot "D:\Godot\Godot_v4.7.1-stable_win64_console.exe"]
param(
    [string]$Godot = "D:\Godot\Godot_v4.7.1-stable_win64_console.exe",
    [string]$Rcedit = "D:\Godot\rcedit-x64.exe"
)
$ErrorActionPreference = "Stop"
$racine = Split-Path -Parent $PSScriptRoot
$jeu = Join-Path $racine "jeu"
$sortie = Join-Path $racine "build\FightRoyal.exe"
New-Item -ItemType Directory -Force (Split-Path $sortie) | Out-Null

& $Godot --headless --path $jeu --import | Out-Null
& $Godot --headless --path $jeu --export-release "Windows Desktop" $sortie
if (-not (Test-Path $sortie)) { throw "Export échoué : $sortie introuvable" }

# Icône et informations de version (rcedit n'est pas lié à Godot : on l'applique ici)
if (Test-Path $Rcedit) {
    & $Rcedit $sortie --set-icon (Join-Path $jeu "art\ui\icon.ico") `
        --set-version-string "ProductName" "Fight Royal" `
        --set-version-string "FileDescription" "Fight Royal" `
        --set-version-string "CompanyName" "Fight Royal" `
        --set-file-version "0.3.0.0" --set-product-version "0.3.0.0"
} else {
    Write-Warning "rcedit introuvable ($Rcedit) : l'exécutable garde l'icône par défaut de Godot."
}
Write-Host "Exécutable prêt : $sortie"
