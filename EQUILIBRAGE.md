# Banc d'essai d'équilibrage

Fait jouer des milliers de matchs IA contre IA sans affichage pour mesurer la force de chaque carte. Résultat actuel : [outils/equilibrage/RAPPORT.md](outils/equilibrage/RAPPORT.md).

## Lancer une mesure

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

- Aucun côté avantagé : le camp bleu gagne 49,1 % des matchs.
- Fiabilité : 0,98 d'accord entre deux moitiés indépendantes (24 000 matchs) ; 0,86 avec 3 000 matchs.
- Sensibilité : une carte renforcée (x1,8) passe de 46 à 67, une carte affaiblie (x0,55) de 56 à 43, les autres bougent de 1,2 point en moyenne.
- La durée d'une étape de simulation ne fausse pas le classement : 0,91 d'accord entre 1/15 s et 1/30 s.

## Limites

La force est mesurée entre les mains de l'IA actuelle, qui place ses cartes au hasard et ne défend pas : voir « Comment lire ce rapport » dans le rapport. Les bâtiments et les sorts de contrôle ou de soutien sont probablement sous-estimés.

## Tests

- `jeu/tests/unit/test_bench.gd` (avec les autres tests Godot) : tirage, reproductibilité, simulation sans effets ni écriture.
- Statistiques et rapport :

```powershell
python -m unittest discover -s outils/equilibrage
```
