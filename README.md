# Fight Royal

**Français** · [English](#english)

Jeu de stratégie en temps réel pour Windows, 100 % solo contre l'ordinateur, inspiré du fonctionnement de Clash Royale. Fait avec Godot 4 (GDScript).

## Le jeu

- **Le match** : une arène à deux voies séparées par une rivière et deux ponts. Chaque camp a deux tours de princesse et une tour du roi. Le match dure 3 minutes, suivies d'une prolongation en mort subite si les tours détruites sont à égalité.
- **Élixir et cartes** : 10 élixirs au maximum, qui se remplissent plus vite dans la dernière minute puis en prolongation. Un deck de 8 cartes, une main de 4 cartes et un cycle.
- **100 cartes originales** (troupes, bâtiments, sorts), chacune en trois formes : normale, **évolution** et **héros** (capacité active, déclenchée en cliquant sur le héros).
- **Collection et decks** : jusqu'à 5 decks, niveaux de cartes et de tour du roi, tableau des statistiques au niveau actuel et au suivant.
- **Coffres** : chaque victoire donne un coffre et des pièces ; les coffres de 3 étoiles ou plus peuvent débloquer des évolutions et des héros.
- **Compétitif** : classement Elo avec saisons, position dans le classement et récompense de fin de saison.
- **Entraînement** contre une IA à trois difficultés, et un **tutoriel** guidé.
- **Français et anglais**, au choix dans Réglages (le jeu suit la langue de Windows au premier lancement).

## Jouer

1. Télécharger `FightRoyal.exe` et `LISEZMOI.txt` dans les [Releases](../../releases).
2. Double-cliquer sur `FightRoyal.exe`. Rien à installer. F11 : plein écran ou fenêtre. Échap : pause.

L'exécutable n'a pas de signature numérique (un certificat payant) : Windows ou un antivirus peut s'en méfier. `LISEZMOI.txt` explique quoi faire ; n'autorisez le jeu que si vous avez reçu le fichier d'une personne de confiance. Les sauvegardes sont dans `%APPDATA%\Godot\app_userdata\Fight Royal` ; rien n'est envoyé sur Internet.

## Construire depuis les sources

Prérequis : [Godot](https://godotengine.org) 4.7.1 (et ses modèles d'export pour fabriquer l'exécutable).

```powershell
# Lancer le jeu
Godot_v4.7.1-stable_win64.exe --path jeu

# Lancer les tests unitaires
Godot_v4.7.1-stable_win64_console.exe --headless --path jeu res://tests/test_runner.tscn

# Fabriquer l'exécutable (build/FightRoyal.exe)
powershell -File outils/exporter_windows.ps1
```

## Organisation du dépôt

| Dossier ou fichier | Contenu |
|---|---|
| `jeu/` | Le projet Godot : scènes, scripts, fiches de cartes (`data/cards`), traductions (`i18n`), tests (`tests`) |
| `outils/` | Export Windows, notice de l'exécutable, bancs d'équilibrage, apprentissage de l'IA, bilan des parties |
| `CONCEPTION.md` | Règles du jeu |
| `CARTES.md` | Catalogue des 100 cartes |
| `IA.md` | L'adversaire : choix des decks, tactique, apprentissage |
| `EQUILIBRAGE.md` | Méthode et résultats d'équilibrage |
| `LANGUES.md` | Traductions : mécanisme et ajout d'un texte |
| `EXPORT.md` | Export Windows et sauvegardes |
| `ART.md`, `SONS.md` | Images et sons |
| `tests.md` | Les tests unitaires |

Les documents de conception sont en français.

---

## English

A real-time strategy game for Windows, fully single player against the computer, inspired by how Clash Royale works. Made with Godot 4 (GDScript).

### The game

- **The match**: an arena with two lanes separated by a river and two bridges. Each side has two princess towers and a king tower. A match lasts 3 minutes, followed by sudden-death overtime if the destroyed towers are tied.
- **Elixir and cards**: up to 10 elixir, refilling faster in the last minute and again in overtime. An 8-card deck, a hand of 4 cards and a cycle.
- **100 original cards** (troops, buildings, spells), each in three forms: normal, **evolution** and **hero** (an active ability, triggered by clicking the hero).
- **Collection and decks**: up to 5 decks, card and king tower levels, a table of statistics at the current and the next level.
- **Chests**: every victory gives a chest and coins; chests of 3 stars or more can unlock evolutions and heroes.
- **Ranked**: an Elo ladder with seasons, a leaderboard position and an end-of-season reward.
- **Training** against an AI with three difficulties, and a guided **tutorial**.
- **English and French**, selectable in Settings (the game follows the language of Windows on first launch).

### Play

1. Download `FightRoyal.exe` and `LISEZMOI.txt` from the [Releases](../../releases).
2. Double-click `FightRoyal.exe`. Nothing to install. F11: full screen or window. Esc: pause.

The executable has no digital signature (a paid certificate), so Windows or an antivirus may distrust it. `LISEZMOI.txt` (French, then English) explains what to do; only allow the game if you received the file from someone you trust. Saves are stored in `%APPDATA%\Godot\app_userdata\Fight Royal`; nothing is sent over the Internet.

### Build from source

Requirements: [Godot](https://godotengine.org) 4.7.1 (and its export templates to build the executable).

```powershell
# Run the game
Godot_v4.7.1-stable_win64.exe --path jeu

# Run the unit tests
Godot_v4.7.1-stable_win64_console.exe --headless --path jeu res://tests/test_runner.tscn

# Build the executable (build/FightRoyal.exe)
powershell -File outils/exporter_windows.ps1
```

### Repository layout

| Folder or file | Content |
|---|---|
| `jeu/` | The Godot project: scenes, scripts, card files (`data/cards`), translations (`i18n`), tests (`tests`) |
| `outils/` | Windows export, the executable's notice, balancing benches, AI training, match report |
| `CONCEPTION.md` | Game rules |
| `CARTES.md` | Catalog of the 100 cards |
| `IA.md` | The opponent: deck choice, tactics, learning |
| `EQUILIBRAGE.md` | Balancing method and results |
| `LANGUES.md` | Translations: mechanism and how to add a text |
| `EXPORT.md` | Windows export and saves |
| `ART.md`, `SONS.md` | Images and sounds |
| `tests.md` | The unit tests |

The design documents are written in French.
