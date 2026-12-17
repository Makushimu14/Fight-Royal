# Tests

Les tests unitaires sont dans `jeu/tests/unit/` (un fichier `test_*.gd` par domaine). Ils sont lancés par `jeu/tests/test_runner.tscn`.

## Importer les images (une fois, puis après chaque nouvelle illustration)

Les tests des illustrations chargent des images : Godot doit les avoir importées. Ouvrir le projet dans l'éditeur le fait, ou :

```bash
"D:/Godot/Godot_v4.7.1-stable_win64_console.exe" --headless --path "D:/projets/vibecoding/jeux vidéo/Fight Royal/jeu" --import
```

## Lancer tous les tests

```bash
"D:/Godot/Godot_v4.7.1-stable_win64_console.exe" --headless --path "D:/projets/vibecoding/jeux vidéo/Fight Royal/jeu" res://tests/test_runner.tscn
```

- Sortie : une ligne `TESTS : N tests, M vérifications, F échec(s)`, avec le détail des échecs.
- Code de sortie : 0 si tout passe, 1 sinon.
- Un seul fichier : ajouter `-- --only=profile` (filtre sur le nom du fichier).
- Le profil de test est écrit dans `user://test_profile.json` : le vrai profil du joueur n'est jamais modifié.
- Les erreurs « Parse JSON failed » et « Profil illisible » affichées pendant `test_load_corrupted_file_creates_default` sont attendues.

## Écrire un test

Créer `jeu/tests/unit/test_<domaine>.gd` avec `extends "res://tests/test_case.gd"` et des méthodes `test_*`.
Assertions : `check(condition, message)`, `eq(obtenu, attendu, message)`, `near(obtenu, attendu, marge, message)`.
`new_arena()` crée un match isolé (sans boucle physique) et `free_arena()` le détruit : à utiliser dans `before_each` / `after_each`.

## Tests de match simulé

`Godot --headless --path jeu res://scenes/main.tscn -- --autotest` joue un match complet entre deux IA, en accéléré.

## Règle de travail

Tests lancés avant chaque commit ; toute nouvelle fonctionnalité ajoute ses tests unitaires.

Les statistiques du banc d'équilibrage ont leurs propres tests, en Python : `python -m unittest discover -s outils/equilibrage` (voir EQUILIBRAGE.md). De même pour la recherche des réglages de l'IA (`python -m unittest discover -s outils/apprentissage`) et l'analyse des decks (`python -m unittest discover -s outils/decks`), voir IA.md. Le bilan des parties du joueur : `python -m unittest discover -s outils/parties` (voir EXPORT.md).
