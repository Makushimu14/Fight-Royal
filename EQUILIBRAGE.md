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

## Comparaison des deux IA (25/11/2026, 24 000 matchs chacune, avant la correction ci-dessous)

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

## Corriger des cartes (`reglage.py`)

Un **facteur** rend une carte plus forte ou plus faible : points de vie, dégâts, boucliers, effets annexes, créatures invoquées, évolution comprise, ainsi que la part copiée par le Pantin Écho et le bonus des zones d'exaltation. Le coût, la vitesse, la portée et les capacités de héros ne changent pas. Le banc mesure la fiche corrigée telle qu'elle sera écrite.

```bash
python outils/equilibrage/reglage.py regler --cartes titan,moine --journal essais.json --essais 4
python outils/equilibrage/reglage.py appliquer recettes.json
```

- `regler` enchaîne des essais et propose à chaque fois le facteur suivant, jusqu'à une force entre 45 et 55.
- Une **recette** précise la correction : `{"carte": {"facteur": 0.4, "pv": 0.6, "retouches": {"champ": valeur}}}`. `pv` règle les points de vie à part, `retouches` impose des valeurs précises (durée, rayon…).
- Une recette part des fiches actuelles : on ne l'applique qu'une fois. Les fichiers `corrections_<date>.json` gardent la trace de ce qui a été appliqué.

## Première correction (25/11/2026)

Les huit cartes jugées extrêmes par les deux IA ont été corrigées (`corrections_2026-11-25.json`). Force avant et après, sur 24 000 matchs :

| Carte | Avant | Après | Changement principal |
|---|---|---|---|
| Colosse Ancien | 95,2 | 53,9 | PV 4200 → 2440, dégâts 260 → 99, frappe d'arrivée 240 → 91 |
| Colosse de Braise | 92,5 | 52,8 | PV 3600 → 2230, dégâts 220 → 84, traînée et explosion réduites |
| Chevalier-Dragon | 82,6 | 51,2 | PV 1800 → 1030, dégâts 170 → 97 |
| Titan de Lave | 82,3 | 50,1 | PV 2600 → 1870, dégâts 180 → 77, aura 35 → 15 |
| Chevalier Maudit | 73,0 | 49,2 | PV 2100 → 1410, dégâts 190 → 130 |
| Paladin de l'Aube | 70,4 | 47,8 | PV 1900 → 1340, dégâts 165 → 115, bouclier 450 → 320 |
| Pantin Écho | 35,9 | 45,9 | PV 300 → 600, dégâts 40 → 80, copie 50 % → 85 % |
| Cri des Anciens | 29,7 | 43,1 | bonus 35 % → 63 %, rayon 130 → 185, durée 5 → 7 s |

- Pour les trois colosses (Ancien, Braise, Lave), les points de vie ont été moins réduits que les dégâts, pour qu'ils restent des colosses : en divisant tout par le même nombre, une carte à 7 aurait eu moins de points de vie que le Titan à 5.
- Le Cri des Anciens reste un peu faible malgré une forte hausse : l'IA exploite peut-être mal ce genre de sort.
- Corriger les plus fortes fait monter les cartes qui les affrontaient. Les nouvelles cartes en tête sont l'Archer Fantôme, le Météore, le Chevaucheur de Foudre et la Soigneuse : elles seraient la cible d'une deuxième passe. Il reste 48 cartes sur 100 hors de la zone « correcte » (54 avant).

Ces forces ont été mesurées avec l'ancien départage (total des PV des tours). Entre deux IA, les matchs sans tour détruite sont passés de 53 % à 81 % après la correction, ce qui n'est pas considéré comme un défaut.

## Départage à la tour la plus faible (26/11/2026)

À couronnes égales après la prolongation, le camp qui a la tour debout avec le moins de points de vie (tour du roi comprise) perd. Nouvelle mesure de référence sur 24 000 matchs, avec les mêmes fiches :

- Les huit cartes corrigées sont toutes entre 44 et 56 (Cri des Anciens 44,5, Colosse Ancien 55,4).
- Les sorts qui visent les tours changent beaucoup de valeur : Tempête d'Éclairs 68 → 42, Météore 72 → 54, Coup de Tonnerre 64 → 52. Au départage, des dégâts ne comptent plus que s'ils portent sur la tour la plus faible ou font d'une autre la plus faible, et l'IA ne le sait pas encore : elle note les dégâts de sort de la même façon sur toutes les tours.
- Égalités entre deux IA « difficile » : 24 % (14 % avec l'ancien départage). Sur 1 200 matchs vérifiés, 274 égalités : 183 sans aucune tour touchée, 90 avec des dégâts mais des tours les plus faibles à égalité, 1 autre.
- 41 cartes sur 100 sont hors de la zone « correcte ».

## IA adaptée au départage (26/11/2026)

L'IA vise désormais les tours selon la règle de fin de match (voir IA.md). Même mesure, mêmes fiches, 24 000 matchs :

| | IA d'avant | IA adaptée |
|---|---|---|
| Égalités | 24 % | 4 % |
| Matchs sans aucune tour détruite | 81 % | 68 % |
| Météore | 54 | 93 |
| Coup de Tonnerre | 52 | 86 |
| Nuage Toxique | 48 | 75 |
| Pluie de braises | 48 | 68 |
| Cartes hors de la zone « correcte » | 41 | 52 |

- Les sorts de dégâts deviennent les cartes les plus fortes (Météore, Tonnerre, Nuage Toxique, Boule de Roc en tête). Explication probable, non vérifiée à part : beaucoup de matchs se jouent au départage, et un sort abîme une tour sans que l'adversaire puisse l'en empêcher. Les sorts font ici autant de dégâts aux tours qu'aux troupes ; Clash Royale réduit les dégâts des sorts sur les tours.
- Les huit cartes corrigées restent entre 45 et 52, sauf le Cri des Anciens (43).

## Sorts réduits contre les tours (26/11/2026)

Les sorts n'infligent plus que 35 % de leurs dégâts aux tours (comme dans Clash Royale). Même mesure, 24 000 matchs :

| | Dégâts pleins | 35 % sur les tours |
|---|---|---|
| Météore | 93,2 | 79,6 |
| Coup de Tonnerre | 86,5 | 72,8 |
| Boule de Roc | 74,3 | 64,4 |
| Nuage Toxique | 74,5 | 60,7 |
| Pluie de braises | 67,9 | 58,9 |
| Éclair en Chaîne | 70,1 | 58,4 |
| Volée de Flèches | 65,2 | 56,6 |
| Moyenne des 17 sorts | 57,5 | 52,7 |
| Égalités | 3,6 % | 4,0 % |
| Matchs sans aucune tour détruite | 68 % | 80 % |
| Cartes hors de la zone « correcte » | 52 | 50 |

- Le Météore (79,6) et le Coup de Tonnerre (72,8) restent beaucoup trop forts : ils sont les prochains à corriger carte par carte.
- Les huit cartes corrigées le 25/11 sont entre 46 et 54, sauf le Cri des Anciens (43,7).

## Deuxième correction (26/11/2026)

36 fiches corrigées (`corrections_2026-11-26.json`) : les troupes et bâtiments trop forts (points de vie et dégâts réduits) et 11 sorts, qui ont reçu leur propre part de dégâts contre les tours, comme chez Supercell.

| Sort | Part contre les tours | Dégâts sur les troupes | Force avant → après |
|---|---|---|---|
| Météore | 4 % | 520 → 340 | 79,6 → 56,2 |
| Coup de Tonnerre | 4,2 % | 320 → 210 | 72,8 → 55,9 |
| Boule de Roc | 6,5 % | 230 → 150 | 64,4 → 60,3 |
| Éclair en Chaîne | 8,5 % | 240 → 145 | 58,4 → 63,7 |
| Nuage Toxique | 9 % | 45 → 27 par s | 60,7 → 62,5 |
| Marais Gluant | 9,5 % | inchangés | 49,2 → 51,1 |
| Pluie de braises | 9,5 % | 60 → 36 par s | 58,9 → 61,9 |
| Volée de Flèches | 9,5 % | 190 → 115 | 56,6 → 62,6 |
| Gel Soudain | 10 % | inchangés | 52,6 → 56,8 |
| Tornade | 13 % | inchangés | 47,2 → 50,3 |
| Hiver Éternel | 15 % | inchangés | 44,9 → 49,4 |

| Sur 24 000 matchs, IA difficile | Avant | Après |
|---|---|---|
| Cartes beaucoup trop fortes (62 et plus) | 9 | 3 |
| Cartes trop fortes (56 à 62) | 14 | 10 |
| Cartes hors de la zone « correcte » | 50 | 32 |
| Matchs sans aucune tour détruite | 80 % | 94 % |
| Égalités | 4,0 % | 7,4 % |

Les troupes et bâtiments corrigés sont tous entre 48 et 55.

Ce qui a été essayé pour les sorts :
- Réduire les dégâts de moitié ne suffisait pas : le Météore restait à 72 à 76.
- Monter le coût (Météore à 6 ou 7, Coup de Tonnerre à 5) ne suffisait pas non plus : 62 à 70. Les coûts sont donc inchangés.
- Une part de 10 % pour tous les sorts laissait le Météore et le Coup de Tonnerre à 67.
- **La force d'un sort dépend de ce que les autres font aux tours.** Beaucoup de matchs se jouent au départage : le sort qui abîme le plus une tour gagne. Baisser la part d'un sort fait remonter les autres. C'est pourquoi les cinq premiers sorts de la mesure restent entre 60 et 64 : les pousser plus bas ferait remonter le Météore et le Coup de Tonnerre.
- La mesure est moins précise qu'avant (fiabilité 0,95 contre 0,98) : les cartes sont plus proches les unes des autres.

## Troisième correction (27/11/2026)

Nouvelle mesure après trois changements : les tours gardent leur cible, l'IA les attire et les paralyse, et la difficile utilise les réglages appris (voir IA.md). 19 cartes étaient hors de la zone « correcte » (32 à la mesure précédente) ; les sorts de dégâts qui dominaient n'y étaient plus.

- 19 fiches réglées en 5 essais communs de 8 400 matchs (`corrections_2026-11-27.json`) : 17 par un facteur, Gel Soudain par sa part contre les tours (10 % → 5 %), Invasion de Rats surtout par ses rats (55 → 87 PV, 22 → 35 de dégâts).
- Deux cartes ne répondaient pas au facteur : le **Phare Sombre** coûte désormais 3 au lieu de 4 (à l'essai : 50,1, contre 45,0 en élargissant son attraction) ; la **Vague Temporelle** fait 30 dégâts par seconde (49,6, contre 41,3 avec un coût de 3).
- **Tous les sorts font des dégâts** : Cri des Anciens (15 par seconde), Source de Vie (20 par seconde) et Égide (100 au lancement) blessent désormais les ennemis, avec 10 % sur les tours.

| Carte | Avant | Après | | Carte | Avant | Après |
|---|---|---|---|---|---|---|
| Maraudeur | 63,2 | 53,8 | | Invasion de Rats | 31,1 | 46,3 |
| Sapeurs | 62,3 | 52,9 | | Vague Temporelle | 38,3 | 49,2 |
| Colosse de Rouille | 60,2 | 49,2 | | Titan de pierre | 39,5 | 47,1 |
| Roi Fantôme | 59,5 | 49,5 | | Braisillon | 41,6 | 45,1 |
| Assassin de l'Ombre | 59,5 | 52,8 | | Tambour de Guerre | 41,9 | 45,0 |
| Frondeur | 57,8 | 51,8 | | Tempête d'Éclairs | 42,2 | 46,8 |
| Rempart Ambulant | 57,3 | 50,3 | | Nuée de Rats | 42,7 | 50,3 |
| Gel Soudain | 56,3 | 53,2 | | Torcheur | 42,8 | 45,0 |
| Paladin de l'Aube | 56,0 | 51,8 | | Bobine d'Orage | 43,5 | 46,6 |
| | | | | Phare Sombre | 43,9 | 49,2 |

| Sur 24 000 matchs, IA difficile | Avant | Après |
|---|---|---|
| Cartes hors de la zone « correcte » | 19 | 4 |
| Force la plus basse et la plus haute | 31,1 à 63,2 | 42,5 à 56,6 |
| Matchs sans aucune tour détruite | 86,5 % | 90,5 % |
| Égalités | 2,5 % | 2,3 % |

Restent légèrement hors zone : Samouraï (56,6), Cavalier Loup (56,1), Totem Gardien (43,9) et Lutins Voltigeurs (42,5). La fiabilité de la mesure est plus basse (0,86 contre 0,94) : les cartes sont si proches que le hasard pèse davantage dans leur classement.

## Équilibrage par forme

Chaque forme est équilibrée **à part** : les formes normales entre elles, puis les évolutions entre elles, puis les héros entre eux. Opposer une évolution à une forme normale n'aurait pas de sens, puisqu'elle doit être meilleure. On ne passe à la forme suivante qu'après accord. Pour les évolutions et les héros, seules les valeurs propres à la forme seront modifiées, pour que les formes normales restent équilibrées.

Les mesures précédentes portaient déjà sur les seules formes normales. Elles sont faites au niveau 1 : à niveaux égaux, les règles et l'IA sont proportionnelles (voir IA.md), elles valent donc pour tous les niveaux.

### Formes normales (29/11/2026)

4 cartes étaient légèrement hors de la zone « correcte ». Trois essais communs de 12 000 matchs, puis une mesure sur 24 000 matchs (`corrections_2026-11-29.json`) :

| Carte | Avant → après | Changement |
|---|---|---|
| Samouraï | 56,6 → 51,8 | PV 900 → 840, dégâts 180 → 170 |
| Cavalier Loup | 56,1 → 53,9 | PV 950 → 890, dégâts 120 → 115, frappe d'arrivée 90 → 85 (évolution : 170 → 160) |
| Totem Gardien | 43,9 → 45,3 | PV 800 → 920 |
| Lutins Voltigeurs | 42,5 → 49,7 | PV 110 → 120, dégâts 55 → 59 |

**Les 100 cartes sont dans la zone « correcte »**, entre 44,4 et 55,9 (matchs sans tour détruite : 90,6 % ; égalités : 2,2 % ; fiabilité : 0,85). Près des bords, la précision de la mesure (environ ±1,6 point en victoires brutes) ne permet pas de les départager plus finement.

### Formes normales avec la nouvelle IA (09/12/2026)

Après le réapprentissage de l'IA (voir IA.md), une mesure sur 24 000 matchs a montré 12 cartes hors de la zone « correcte » (les 100 y étaient avant) : les grosses troupes lentes étaient devenues plus fortes, certains bâtiments plus faibles. Seules les 8 cartes les plus nettes ont été corrigées, par 5 essais communs de 12 000 matchs, puis vérifiées sur 24 000 matchs (`corrections_2026-12-09.json`). Le Colosse de Rouille, monté à 58,6 après les nerfs des autres colosses, a été corrigé dans un second temps.

| Carte | Avant → après | Changement |
|---|---|---|
| Colosse de Braise | 62,7 → 46,9 | tout × 0,80 |
| Mage des Cendres | 57,3 → 51,2 | tout × 0,90 |
| Rempart Ambulant | 56,5 → 48,4 | tout × 0,86 |
| Titan de Lave | 56,4 → 46,7 | tout × 0,89 |
| Colosse de Rouille | 58,6 → 47,9 | tout × 0,85 |
| Pantin Écho | 43,1 → 47,9 | tout × 1,115 ; copie de l'évolution portée à 100 % pour rester supérieure à celle de la forme normale (95 %) |
| Caserne | 42,1 → 49,0 | tout × 1,30 |
| Autel des Âmes | 41,0 → 45,0 | tout × 1,35 |
| Totem Gardien | 43,7 → 44,4 | aura 0,8 → 0,75, durée de vie 30 → 42 s (les points de vie n'avaient aucun effet mesurable) |

Résultat : 94 cartes dans la zone, entre 43,0 et 57,3 (fiabilité : 0,86). Restent légèrement hors zone, sans être corrigées car à moins de 1,5 point du bord, dans la marge de la mesure : Colosse Ancien, Dresseur de Bêtes, Lame Fantôme, Garde royale, Meute frénétique (trop fortes) et Nécromancienne (trop faible). Des cartes non modifiées ont bougé de 2 points d'une mesure à l'autre : les corriger une à une reviendrait à courir après le hasard. La référence (`reference.json`, `RAPPORT.md`) est cette mesure.

Les évolutions et les héros seront remesurés ensuite, après accord. Le Totem Gardien et le Pantin Écho, dont la durée ou la copie ont changé pour toutes les formes, sont à surveiller à ces étapes.

### Évolutions (29/11/2026)

Mesure « évolutions seules » (`banc.py --formes evo`) : les deux camps jouent toutes leurs cartes avec leur évolution. Au passage, l'IA a été corrigée pour lire les valeurs évoluées quand sa prochaine pose est évoluée.

Première mesure sur 24 000 matchs : 12 évolutions hors de la zone « correcte ». Deux passes d'essais communs de 12 000 matchs ont suivi, chacune vérifiée sur 24 000 matchs (`corrections_2026-11-29_evolutions.json`, rapport dans `RAPPORT_EVOLUTIONS.md`). **Seul le bloc « évolution » des fiches a changé** : les formes normales restent telles quelles.

| Carte | Avant → après | Évolution désormais |
|---|---|---|
| Dresseur de Bêtes | 60,0 → 54,2 | 2 louveteaux à 250 PV et 75 de dégâts (au lieu de 4 louveteaux) |
| Légion d'os | 59,7 → 54,0 | explosion de 36 (au lieu de 4 squelettes et d'une explosion de 56) |
| Alchimiste | 59,6 → 54,5 | flaque à 11 par seconde (au lieu de 35) |
| Gel Soudain | 58,5 → 53,5 | rayon 110 pendant 3,4 s (au lieu de 130 et 4,5 s) |
| Cri des Anciens | 57,7 → 55,0 | rayon 190 pendant 7,5 s (au lieu de 215 et 9,5 s) |
| Gardien de Mousse | 57,6 → 55,3 | régénération de 44 (au lieu de 60) |
| Baliste | 57,5 → 55,2 | un tir toutes les 1,51 s, 140 de dégâts (au lieu de 1,3 s et 150) |
| Mage des Cendres | 56,8 → 53,7 | flaque : rayon 60, 3,3 s, 36 par seconde (au lieu de 75, 4 s et 47) |
| Lutins Voltigeurs | 56,8 → 51,2 | 5 lutins (au lieu de 6) |
| Porte-Bannière | 43,9 → 45,2 | aura : rayon 195, x1,55 (au lieu de 150 et x1,4) |
| Duelliste | 43,2 → 45,5 | 630 PV et 84 de dégâts en plus de la montée jusqu'à x3 |
| Moine des Vents | 41,7 → 45,6 | 920 PV et 100 de dégâts en plus du recul renforcé |

La première passe a fait sortir un peu de la zone des cartes qui y étaient (la force d'une carte se mesure par rapport aux autres). La deuxième les a réglées :

| Carte | Évolution désormais | Force finale |
|---|---|---|
| Garde royale | aura : rayon 120, -19 % (au lieu de 150 et -25 %) | 53,1 |
| Colosse de Braise | traînée : rayon 40, 3,1 s, 18 par seconde (au lieu de 48, 4 s et 23) | 54,1 |
| Nécromancienne | un squelette toutes les 2,1 s (au lieu de 3,5 s) | 46,1 |
| Reine des Abeilles | une abeille toutes les 1,9 s (au lieu de 2,6 s) | 46,9 |
| Géant de Glace | 3 200 PV en plus de la zone de givre | 47,2 |

**99 évolutions sur 100 sont dans la zone « correcte »** (matchs sans tour détruite : 86,8 % ; égalités : 1,6 % ; fiabilité : 0,84). La seule en dehors, Tempête d'Éclairs (43,7), n'a pas été modifiée et reste à 0,3 point de la limite, moins que la précision de la mesure. D'un tirage de 12 000 matchs à l'autre, des cartes non modifiées bougent de plusieurs points : les corriger une à une reviendrait à courir après le hasard.

À noter : plusieurs évolutions n'apportent plus qu'un petit avantage (Légion d'os, Alchimiste, Gel Soudain, Cri des Anciens). Renforcer la montée en dégâts du Duelliste n'avait presque aucun effet, d'où le bonus de PV et de dégâts.

### Évolutions avec la nouvelle IA (09/12/2026)

Mesure « évolutions seules » sur 24 000 matchs après les corrections des formes normales : 99 évolutions sur 100 dans la zone « correcte » (fiabilité : 0,89). Seule celle de l'Hiver Éternel était trop faible (44,9 → 40,3).

| Carte | Avant → après | Changement |
|---|---|---|
| Hiver Éternel (évolution) | 40,3 → 45,3 | dégâts propres à l'évolution : 180 (elle héritait des 90 de la forme normale) ; rayon 175 et étourdissement 3,2 s inchangés |

Deux essais communs de 12 000 matchs (150 de dégâts : 47,1 ; 170 : 45,3 ; ces écarts sont dans la marge de la mesure), puis 180 retenu et vérifié sur 24 000 matchs (`corrections_2026-12-09_evolutions.json`). Seul le bloc évolution a changé : la forme normale reste dans sa zone.

Dans cette dernière mesure, 97 évolutions sont dans la zone (entre 43,4 et 56,8). Les trois hors zone ne sont pas corrigées : Golem d'Orage (56,8), Meute frénétique (56,0) et Totem Gardien (43,4) étaient dans la zone à la première mesure (55,7, 55,3 et 45,3), c'est donc le hasard. Le Totem Gardien (durée 42 s) et le Pantin Écho (copie 100 %), modifiés sur toutes leurs formes, tiennent : 45,3 et 46,6 à la première mesure. La référence (`reference_evolutions.json`, `RAPPORT_EVOLUTIONS.md`) est la dernière mesure.

### Héros (30/11/2026)

Mesure « héros seuls » (`banc.py --formes hero`) : les deux camps jouent toutes leurs cartes en héros. Elle a d'abord révélé deux défauts, corrigés à part :
- des effets forts ne s'arrêtaient jamais sous une aura plus faible (la Garde royale montait à 94,9) ;
- l'IA gaspillait les capacités (voir IA.md, « Capacités de héros »). Après les deux corrections, 16 héros restaient hors de la zone « correcte ».

Deux passes d'essais communs de 12 000 matchs ont suivi, chacune vérifiée sur 24 000 matchs (`corrections_2026-11-30_heros.json`, rapport dans `RAPPORT_HEROS.md`). **Seul le bloc « héros » des fiches a changé** : les formes normales et les évolutions restent telles quelles.

| Carte | Avant → après | Capacité désormais |
|---|---|---|
| Dresseur de Bêtes | 68,2 → 55,2 | 3 élixirs, 2 louveteaux à 110 PV et 33 de dégâts (au lieu de 2 élixirs, 3 à 200 et 60) |
| Chevalier Maudit | 65,6 → 52,8 | 3 élixirs, clone de 3,6 s (au lieu de 2 élixirs et 10 s) |
| Garde royale | 62,0 → 52,6 | 3 élixirs, -61 % pendant 2,3 s (au lieu de 2 élixirs, -80 % et 3 s) |
| Paladin de l'Aube | 61,9 → 53,1 | bouclier 160, -34 % pendant 2 s (au lieu de 350, -50 % et 3 s) |
| Sentinelle | 61,8 → 51,8 | 3 élixirs, bouclier 185 (au lieu de 2 élixirs et 300) |
| Meute de Loups | 60,8 → 52,2 | 4 élixirs, 2 louveteaux à 185 PV et 56 de dégâts (au lieu de 3 élixirs, 3 à 200 et 60) |
| Légion d'os | 60,7 → 55,8 | 3 élixirs, 2 squelettes à 53 PV, 30 de dégâts (au lieu de 2 élixirs, 3 à 70 et 40) |
| Scarabée Cuirassé | 58,1 → 53,8 | 72 de dégâts, 0,6 s (au lieu de 130 et 1 s) |
| Assassin de l'Ombre | 56,8 → 53,5 | 335 de dégâts (au lieu de 700) |
| Moine des Vents | 43,4 → 48,2 | 1 élixir (au lieu de 2), portée et poussée un peu plus grandes |
| Vague Temporelle | 43,2 → 46,6 | 1 élixir (au lieu de 2), 1,1 s |
| Gardien du Temps | 43,1 → 46,2 | 2 élixirs (au lieu de 3), rayon 160, 3,1 s (au lieu de 140 et 2,2 s) |
| Miliciens | 42,5 → 46,8 | 1 élixir (au lieu de 2), x1,46 pendant 5,2 s (au lieu de x1,35 et 4 s) |
| Crapaud Géant | 42,4 → 47,3 | 1 élixir (au lieu de 2), 2 s |
| Hiver Éternel | 40,6 → 45,0 | 1 élixir (au lieu de 2), rayon 150, 2 s (au lieu de 140 et 1,6 s) |
| Invasion de Rats | 40,3 → 49,4 | 1 élixir (au lieu de 2), rayon 120, 1,5 s |

La force d'une carte se mesure par rapport aux autres : en ramenant les plus fortes, la première passe a fait sortir des héros de la zone. La deuxième les a réglés :

| Carte | Avant → après | Capacité désormais |
|---|---|---|
| Samouraï | 55,0 → 54,6 | 355 de dégâts (au lieu de 500) |
| Maraudeur | 53,9 → 55,9 | 265 de dégâts (au lieu de 380) |
| Gladiateur au Trident | 55,0 → 53,9 | -51 % et x1,26 pendant 2,6 s (au lieu de -60 %, x1,3 et 3 s) |
| Lancier de Choc | 54,8 → 53,6 | vitesse x1,54 et -39 % pendant 2,3 s (au lieu de x1,7, -50 % et 3 s) |
| Chevaucheur de Foudre | 55,0 → 58,1 | vitesse x1,5 pendant 2,5 s (au lieu de x1,6 et 3 s) |
| Gel Soudain | 44,1 → 47,8 | 1 élixir (au lieu de 2), 1,6 s |

**97 héros sur 100 sont dans la zone « correcte »** (matchs sans tour détruite : 89,4 % ; égalités : 1,1 % ; fiabilité : 0,86). Restent en dehors :
- le Chevaucheur de Foudre (58,1) : sa force réagit très peu à sa capacité (entre 54,7 et 58 selon les essais, même plus chère ou plus faible), la version la moins affaiblie est donc gardée. Le Maraudeur et la Légion d'os réagissent aussi très peu ;
- la Lame Fantôme (56,5) et le Colosse de Rouille (56,1), non modifiés : l'écart est inférieur à la précision de la mesure (environ ±1,6 point).

**À vérifier en jouant.** L'IA est moins habile qu'un joueur. Plusieurs capacités ont beaucoup baissé (Dresseur de Bêtes, Meute de Loups, Légion d'os, Chevalier Maudit) et pourraient sembler trop chères. À l'inverse, les paralysies à 1 élixir pourraient être très rentables entre les mains d'un joueur qui choisit bien son moment.

### Héros : un élixir de moins (01/12/2026)

La nouvelle règle de rentabilité de l'IA (voir IA.md) montrait que les capacités, à leur ancien prix, n'apportaient aucun avantage net. **Chaque capacité coûte désormais 1 élixir de moins (au moins 1)** : 80 coûtent 1 élixir, 19 en coûtent 2, une seule en coûte 3. Les prix cités dans la section précédente sont donc ceux d'avant cette baisse.

Après la baisse, 92 héros sur 100 restaient dans la zone « correcte ». Sept ont été réglés en changeant seulement la puissance de leur capacité (4 essais de 12 000 matchs, `corrections_2026-12-01_heros.json`) :

| Carte | Force avant → après | Capacité désormais |
|---|---|---|
| Boule de Roc | 57,1 → 54,3 | 64 de dégâts, 0,3 s (au lieu de 150 et 0,6 s) |
| Colosse de Braise | 56,4 → 54,6 | 110 de dégâts, 0,7 s (au lieu de 200 et 1,2 s) |
| Baliste | 56,3 → 54,3 | 94 de dégâts (au lieu de 170) |
| Soigneuse | 56,2 → 52,1 | bouclier 150 (au lieu de 250) |
| Tisseuse | 56,2 → 52,3 | 310 de dégâts (au lieu de 550) |
| Miliciens | 43,6 → 44,6 | x1,73 pendant 8,2 s (au lieu de x1,46 et 5,2 s) |
| Bannière | 41,8 → 44,5 | x1,48 pendant 5,5 s (au lieu de x1,35 et 4 s) |

**Vérification sur 24 000 matchs : 99 héros sur 100 sont dans la zone « correcte »** (matchs sans tour détruite : 88,6 % ; égalités : 1,8 % ; fiabilité : 0,86 ; rapport dans `RAPPORT_HEROS.md`).

Restait en dehors le **Moine des Vents** (43,0). Sa Tornade a été essayée avec une poussée de plus en plus forte : il est resté entre 40 et 43. Explication probable, non testée directement : le moine combat au corps à corps et la Tornade éloigne ses propres cibles.

**Correction : la Tornade blesse désormais les troupes qu'elle repousse** (champ facultatif `dmg` de la capacité « impulsion », les bâtiments ne sont pas touchés ; les autres impulsions n'en ont pas). Dégâts essayés : 110 → 42,8 ; **200 → 48,2** (12 000 matchs chacun). Vérification sur 24 000 matchs : le Moine des Vents est à **50,7** ; seuls deux héros non modifiés sont à peine hors de la zone (Géant de Glace 44,0 et Reine des Abeilles 43,7, écart inférieur à la précision de la mesure) ; matchs sans tour détruite : 89,3 % ; fiabilité 0,84. L'IA compte ces dégâts dans la valeur de la capacité.

### Héros avec la nouvelle IA (15/12/2026)

Mesure « héros seuls » sur 24 000 matchs après les corrections précédentes : 96 héros sur 100 dans la zone « correcte » (fiabilité : 0,88). Quatre en sortaient : Golem d'Orage (56,9) et Colosse Ancien (56,5), trop forts ; Nécromancienne (42,1) et Archère du Givre (42,7), trop faibles. Quatre essais communs de 12 000 matchs, puis une vérification sur 24 000 matchs (`corrections_2026-12-15_heros.json`). **Seul le bloc « héros » des fiches a changé.**

| Carte | Avant → après | Capacité désormais |
|---|---|---|
| Golem d'Orage | 56,9 → 54,6 | séisme à 125 de dégâts (au lieu de 190) |
| Colosse Ancien | 56,5 → 53,5 | séisme à 120 de dégâts, recharge 30 s, 3 élixirs (au lieu de 240, 20 s et 2 élixirs) |
| Nécromancienne | 42,1 → 43,6 | 7 squelettes à 100 PV et 50 de dégâts, 1 élixir (au lieu de 5 à 70 et 40, 2 élixirs) |
| Archère du Givre | 42,7 → 45,7 | blizzard de rayon 220 et de 3,5 s (au lieu de 140 et 1,5 s) |

Les leviers des héros réagissent peu : le nombre de squelettes ou la durée du blizzard seuls bougeaient la force de moins d'un point. Il a fallu des changements importants (coût, recharge, force des squelettes) pour obtenir un effet net.

Résultat : 95 héros dans la zone, aucun trop fort. Cinq sont entre 43,0 et 43,8, à moins d'un point du bord, dans la marge de la mesure : Reine des Abeilles, Nid de ronces, Nécromancienne, Hiver Éternel, Tambour de Guerre. Ils ne sont pas corrigés ; la Nécromancienne, la seule retouchée, pèse aussi sa forme normale (43,0 à la dernière mesure). La référence (`reference_heros.json`, `RAPPORT_HEROS.md`) est cette mesure.

## Limites

La force est mesurée entre les mains d'une IA, moins habile qu'un joueur : voir « Comment lire ce rapport » dans le rapport.

## Tests

- `jeu/tests/unit/test_bench.gd` (avec les autres tests Godot) : tirage, reproductibilité, simulation sans effets ni écriture.
- Statistiques et rapport :

```powershell
python -m unittest discover -s outils/equilibrage
```
