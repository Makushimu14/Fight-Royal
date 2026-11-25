# Export Windows

Produit un exécutable autonome `build/FightRoyal.exe` (jeu + ressources dans un seul fichier, aucune installation de Godot requise). Le dossier `build/` est ignoré par git.

## Générer l'exécutable

```powershell
powershell -File outils/exporter_windows.ps1
```

Le script : réimporte les ressources, exporte avec le préréglage « Windows Desktop » (`jeu/export_presets.cfg`), puis applique l'icône et les informations de version avec `rcedit` (par défaut `D:\Godot\rcedit-x64.exe`). Sans rcedit, le jeu fonctionne mais garde l'icône Godot.

Prérequis : Godot 4.7.1 et ses modèles d'export (Éditeur → Gérer les modèles d'export), installés dans `%APPDATA%\Godot\export_templates\4.7.1.stable`.

## Contenu du préréglage

- Fiches de cartes (`data/cards/*.json`) incluses explicitement (ce ne sont pas des ressources Godot).
- `tests/*` et les fichiers `.uid` exclus.
- Sauvegardes (profil, ligue) dans `user://` : `%APPDATA%\Godot\app_userdata\Fight Royal\`, donc hors du dossier du jeu.
- Fenêtre 1280×720, redimensionnable (mise à l'échelle `canvas_items`).

## Icône

`jeu/art/ui/icon.png` et `icon.ico` sont générés par :

```powershell
& "D:\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path jeu --script ../outils/icone/make_icon.gd
```

## Vérifier l'export

- Démarrage : `build\FightRoyal.exe` ouvre le menu.
- Contenu du paquet : `Godot --headless --main-pack build\FightRoyal.exe res://scenes/main.tscn -- --autotest` (les exécutables exportés refusent un chemin de scène en argument).
- Configuration : tests `test_export_config.gd`.

## Version

Avant chaque PR de version, mettre à jour `application/file_version` et `application/product_version` dans `jeu/export_presets.cfg`. Le script d'export y lit le numéro : il n'y a rien d'autre à modifier.
