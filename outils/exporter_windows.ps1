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

# Numéro de version : lu dans le préréglage d'export, seul endroit à modifier à chaque version
$preset = Get-Content -Raw (Join-Path $jeu "export_presets.cfg")
if ($preset -notmatch 'application/file_version="([0-9.]+)"') { throw "Version introuvable dans export_presets.cfg" }
$version = $Matches[1]

# Icône et informations de version (rcedit n'est pas lié à Godot : on l'applique ici)
if (Test-Path $Rcedit) {
    & $Rcedit $sortie --set-icon (Join-Path $jeu "art\ui\icon.ico") `
        --set-version-string "ProductName" "Fight Royal" `
        --set-version-string "FileDescription" "Fight Royal" `
        --set-version-string "CompanyName" "Fight Royal" `
        --set-file-version $version --set-product-version $version
} else {
    Write-Warning "rcedit introuvable ($Rcedit) : l'exécutable garde l'icône par défaut de Godot."
}
# Notice jointe au jeu (lancement, antivirus, sauvegardes) : à distribuer avec l'exécutable
$notice = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot "LISEZMOI.txt")
$notice = $notice.Replace("@VERSION@", $version) -replace "`r?`n", "`r`n"
[System.IO.File]::WriteAllText((Join-Path (Split-Path $sortie) "LISEZMOI.txt"), $notice, (New-Object System.Text.UTF8Encoding($true)))

Write-Host "Exécutable prêt (version $version) : $sortie"
