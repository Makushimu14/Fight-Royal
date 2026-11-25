# Banc d'essai d'équilibrage

Fait jouer des milliers de matchs IA contre IA sans affichage pour mesurer la force de chaque carte. Résultat actuel : [outils/equilibrage/RAPPORT.md](outils/equilibrage/RAPPORT.md).

## Lancer une mesure

Par défaut, les deux camps jouent avec l'IA « difficile » (`--ia facile|normale|difficile`). Pour mesurer la force des IA entre elles : `python outils/equilibrage/banc.py --matchs 1000 --duel difficile,facile`.

Depuis la racine du projet (Python 3, sans bibliothèque à installer) :

```powershell
python outils/equilibrage/banc.py --matchs 24000 --sortie outils/equilibrage/reference.json
```

```powershell
python outils/equilibrage/rapport.py outils/equilibrage/reference.json outils/equilibrage/RAPPORT.md
```

Avec 12 processus sur 16 cœurs, 24 000 matchs prennent environ 20 minutes ; 3 000 matchs (environ 2 min 30) suffisent pour un premier avis. Autres options : `--graine`, `--processus`, `--formes` (évolutions et héros), `--niveau`, `--pas`, `--bruts` (chaque match), `--godot`.

## Essayer une correction sans toucher aux fiches

Créer un fichier `{"carte": facteur}`, par exemple `{"chevaucheur": 0.85, "totem": 1.2}`, puis ajouter `--reglages essai.json`. Le facteur multiplie points de vie, dégâts, soins, boucliers, effets annexes et créatures invoquées ; pour un sort sans valeur de ce genre, il change sa durée. Le coût, la vitesse et la portée ne changent pas.

## Méthode

- **Mode simulation** (`main.gd`, `sim_config`) : les deux camps sont joués par la même IA, sans dessin, sons ni effets, sans attendre le temps réel (environ 0,25 s par match). Les règles sont celles du jeu. Niveaux égaux, cartes de base (sans l'équilibrage de saison). Le banc n'écrit jamais dans la sauvegarde du joueur.
- **Tirage équitable** (`jeu/tools/bench.gd`) : à chaque bloc, les 100 cartes sont mélangées en decks de 8 qui s'affrontent ; chaque affiche est rejouée en échangeant les camps.
- **Reproductible** : même graine, mêmes résultats.
- **Force** (`outils/equilibrage/stats.py`) : régression logistique sur tous les matchs, qui retire l'effet des cartes alliées et adverses. 50 = dans la moyenne.

## Vérifications du banc (25/11/2026)

- Aucun côté avantagé : le camp bleu gagne 49,4 % des matchs.
- Fiabilité : 0,99 d'accord entre deux moitiés indépendantes (24 000 matchs, IA difficile) ; environ 0,8 avec 1 200 matchs.
- Les trois dernières vérifications ci-dessous ont été faites avec la première IA.
- Sensibilité : une carte renforcée (x1,8) passe de 46 à 67, une carte affaiblie (x0,55) de 56 à 43, les autres bougent de 1,2 point en moyenne.
- La durée d'une étape de simulation ne fausse pas le classement : 0,91 d'accord entre 1/15 s et 1/30 s.

## Comparaison des deux IA (25/11/2026, 24 000 matchs chacune)

La première mesure utilisait l'IA au hasard, la seconde l'IA tactique « difficile » (rapport actuel). Les deux ne s'accordent qu'à 0,59 : la façon de jouer change beaucoup la force des cartes.

| Moyenne | IA au hasard | IA difficile |
|---|---|---|
| Bâtiments | 37,8 | 42,9 |
| Sorts | 44,6 | 48,2 |
| Troupes | 53,0 | 50,7 |

- Cartes surévaluées par l'IA au hasard, qui ne défendait pas : Chevaucheur de Foudre 81 → 60, Lancier de Choc 71 → 51, Meute de Loups 70 → 51, Cavalier Loup 65 → 45.
- Cartes sous-évaluées : Vague Temporelle 29 → 44, Puits Maudit 30 → 45, Tornade 39 → 57.
- **Trop fortes avec les deux IA** (verdict le plus sûr) : Colosse Ancien, Colosse de Braise, Chevalier-Dragon, Titan de Lave, Chevalier Maudit, Paladin de l'Aube.
- **Trop faibles avec les deux IA** : Pantin Écho, Cri des Anciens.

## Limites

La force est mesurée entre les mains d'une IA, moins habile qu'un joueur : voir « Comment lire ce rapport » dans le rapport.

## Tests

- `jeu/tests/unit/test_bench.gd` (avec les autres tests Godot) : tirage, reproductibilité, simulation sans effets ni écriture.
- Statistiques et rapport :

```powershell
python -m unittest discover -s outils/equilibrage
```
