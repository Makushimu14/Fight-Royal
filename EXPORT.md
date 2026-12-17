# Export Windows

Produit un exécutable autonome `build/FightRoyal.exe` (jeu + ressources dans un seul fichier, aucune installation de Godot requise). Le dossier `build/` est ignoré par git.

## Générer l'exécutable

```powershell
powershell -File outils/exporter_windows.ps1
```

Le script : réimporte les ressources, exporte avec le préréglage « Windows Desktop » (`jeu/export_presets.cfg`), puis applique l'icône et les informations de version avec `rcedit` (par défaut `D:\Godot\rcedit-x64.exe`). Sans rcedit, le jeu fonctionne mais garde l'icône Godot.

Prérequis : Godot 4.7.1 et ses modèles d'export (Éditeur → Gérer les modèles d'export), installés dans `%APPDATA%\Godot\export_templates\4.7.1.stable`.

## Notice jointe au jeu

Le script écrit aussi `build/LISEZMOI.txt` à partir de `outils/LISEZMOI.txt` (le numéro de version y est ajouté) : lancement, blocage possible par Windows ou un antivirus, sauvegardes, en français puis en anglais (même fichier). **Pour partager le jeu, envoyer les deux fichiers**, de préférence dans une archive zip.

L'exécutable n'est pas signé (choix : pas de certificat payant). La notice explique comment l'autoriser, mais ne peut pas empêcher un blocage.

## Contenu du préréglage

- Fiches de cartes (`data/cards/*.json`) incluses explicitement (ce ne sont pas des ressources Godot).
- `tests/*` et les fichiers `.uid` exclus.
- Sauvegardes (profil, ligue) dans `user://` : `%APPDATA%\Godot\app_userdata\Fight Royal\`, donc hors du dossier du jeu.
- Sauvegarde sûre (`safe_file.gd`) : chaque écriture passe par un fichier `.tmp`, et la version précédente est gardée en `.bak`. Si le profil est absent ou illisible au lancement, la copie est reprise et le menu le signale ; un fichier illisible est gardé en `.illisible`. Pour repartir de zéro, effacer `profile.json` **et** ses copies `.bak` et `.tmp` (de même pour `profile_league.json`).
- Affichage : plein écran au lancement, à la résolution de l'écran (1920×1080 sur un écran de cette taille). Dans Réglages : plein écran, grande fenêtre (jusqu'à 1920×1080, réduite en 16:9 si elle ne tient pas) ou petite fenêtre (1280×720) ; touche F11 pour basculer. Choix sauvegardé dans `user://display.json`.
- Langue : français ou anglais dans Réglages, ligne « Langue » ; choix sauvegardé dans `user://language.json` (voir `LANGUES.md`). Le fichier de traduction `i18n/en.json` est embarqué dans l'exécutable.
- **Lancé depuis l'éditeur Godot**, le jeu est par défaut intégré à la fenêtre de l'éditeur et ne peut alors changer ni de taille ni de mode (journal : `Embedded window only supports Windowed mode`). Pour tester l'affichage : onglet « Jeu » de l'éditeur, menu ⋮, décocher « Embed Game on Next Play », puis relancer. Le jeu l'indique dans Réglages et quand on appuie sur F11. L'exécutable exporté n'est pas concerné.
- Le jeu est conçu sur une base de 1280×720 mise à l'échelle (`canvas_items`) : textes et formes sont redessinés à la vraie résolution. Le fond du menu (1920×1080), l'arène (1620×780) et les tours (288 px) sont rendus assez grands pour la 1080p.

## Journal des parties

Chaque match terminé (entraînement et compétitif, pas le tutoriel) ajoute une ligne à `profile_parties.jsonl`, à côté du profil (`match_log.gd`) : date, mode, résultat, durée, couronnes, les deux decks (niveaux, formes, multiplicateur de dégâts) et le nombre de poses de chaque carte. Le fichier reste sur le PC, rien n'est envoyé. Un match interrompu en fermant le jeu n'est pas noté ; un abandon l'est.

Bilan (adversaires, Elo, résultats selon les cartes, avec les marges) :

```powershell
python outils/parties/bilan.py
```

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
