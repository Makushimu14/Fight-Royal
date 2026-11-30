# Ce qui fait un bon deck

80004 matchs pour apprendre et 24000 autres, jamais vus, pour vérifier. Decks tirés au hasard parmi les 100 cartes, formes normales, IA difficile des deux côtés, niveau 1.

## Prévoir le vainqueur (matchs de vérification)

| Ce que le modèle regarde | Vainqueur bien prédit | Erreur (plus bas = mieux) |
|---|---|---|
| Rien (pile ou face) | 50,3 % | 0,6931 |
| La composition seule, sans savoir quelles cartes | 54,6 % | 0,6866 |
| La force de chaque carte | 60,0 % | 0,6643 |
| Les cartes et la composition | 60,7 % | 0,6618 |
| Les cartes, la composition et les paires | 61,3 % | 0,6566 |

Baisse de l'erreur sur les mêmes matchs, avec sa marge à 95 % (un gain plus grand que sa marge n'est pas dû au hasard) :

- Ajouter la composition aux cartes : 0,0025 ± 0,0010
- Ajouter ensuite les paires : 0,0051 ± 0,0019

## Quand le modèle voit un net écart entre les decks

Sur le quart des matchs de vérification où l'écart prévu est le plus grand, le deck préféré gagne :

| Critère | Victoires du deck préféré |
|---|---|
| Composition seule, sans savoir quelles cartes | 59,4 % (6000 matchs) |
| Force des cartes | 69,4 % (6000 matchs) |
| Cartes et composition | 69,8 % (6000 matchs) |
| Cartes, composition et paires | 72,2 % (6000 matchs) |

## Taux de victoire selon la composition (matchs d'apprentissage)

« Attendu » : le taux prévu d'après la seule force des cartes de ces decks. L'écart (en points) montre ce que la composition ajoute ou retire en plus des cartes. La dernière colonne remesure cet écart sur les matchs jamais vus, avec sa marge à 95 % : seuls les écarts en gras la dépassent (avec une quarantaine de lignes, un ou deux peuvent encore la dépasser par hasard).

### Coût moyen en élixir

| Coût moyen | Decks | Victoires | Attendu | Écart | Écart vérifié |
|---|---|---|---|---|---|
| moins de 3 | 2200 | 53,5 % | 52,4 % | +1,1 | +0,5 ± 3,8 |
| de 3 à moins de 3,5 | 28036 | 50,9 % | 51,1 % | -0,2 | +0,8 ± 1,1 |
| de 3,5 à moins de 4 | 70118 | 50,0 % | 50,0 % | +0,0 | **-0,8 ± 0,7** |
| de 4 à moins de 4,5 | 48324 | 49,5 % | 49,5 % | +0,0 | +0,3 ± 0,8 |
| 4,5 et plus | 11330 | 49,3 % | 49,3 % | +0,0 | **+1,7 ± 1,7** |

### Sorts

| Nombre | Decks | Victoires | Attendu | Écart | Écart vérifié |
|---|---|---|---|---|---|
| 0 | 33676 | 46,7 % | 49,2 % | -2,5 | **-1,8 ± 1,0** |
| 1 | 61100 | 51,0 % | 49,8 % | +1,3 | **+1,4 ± 0,7** |
| 2 | 43934 | 51,7 % | 50,4 % | +1,3 | **+1,0 ± 0,9** |
| 3 | 17100 | 49,8 % | 50,8 % | -1,0 | **-1,9 ± 1,4** |
| 4 et plus | 4198 | 44,1 % | 51,7 % | -7,6 | **-8,0 ± 2,7** |

### Bâtiments

| Nombre | Decks | Victoires | Attendu | Écart | Écart vérifié |
|---|---|---|---|---|---|
| 0 | 60514 | 52,2 % | 52,6 % | -0,4 | -0,6 ± 0,7 |
| 1 | 65364 | 50,1 % | 49,7 % | +0,4 | +0,5 ± 0,7 |
| 2 | 27666 | 47,1 % | 46,8 % | +0,3 | +0,4 ± 1,1 |
| 3 et plus | 6464 | 41,1 % | 43,3 % | -2,2 | -0,6 ± 2,2 |

### Troupes résistantes (1100 PV et plus)

| Nombre | Decks | Victoires | Attendu | Écart | Écart vérifié |
|---|---|---|---|---|---|
| 0 | 60924 | 49,3 % | 50,0 % | -0,6 | -0,4 ± 0,7 |
| 1 | 64788 | 50,9 % | 50,0 % | +0,9 | +0,6 ± 0,7 |
| 2 | 27608 | 50,1 % | 50,1 % | +0,0 | -0,4 ± 1,1 |
| 3 et plus | 6688 | 47,3 % | 49,9 % | -2,6 | -1,4 ± 2,2 |

### Troupes qui ne visent que les tours

| Nombre | Decks | Victoires | Attendu | Écart | Écart vérifié |
|---|---|---|---|---|---|
| 0 | 95802 | 49,9 % | 49,9 % | -0,0 | +0,0 ± 0,6 |
| 1 | 52700 | 50,1 % | 50,0 % | +0,0 | +0,1 ± 0,8 |
| 2 et plus | 11506 | 50,4 % | 50,3 % | +0,0 | -0,4 ± 1,7 |

### Troupes qui attaquent à distance

| Nombre | Decks | Victoires | Attendu | Écart | Écart vérifié |
|---|---|---|---|---|---|
| 0 | 20208 | 47,5 % | 49,2 % | -1,7 | **-1,5 ± 1,3** |
| 1 | 49386 | 50,0 % | 49,7 % | +0,3 | -0,2 ± 0,8 |
| 2 | 51534 | 50,7 % | 50,1 % | +0,7 | **+1,0 ± 0,8** |
| 3 | 28266 | 51,0 % | 50,6 % | +0,5 | +0,5 ± 1,1 |
| 4 et plus | 10614 | 48,5 % | 51,2 % | -2,7 | **-2,5 ± 1,7** |

### Cartes à dégâts de zone

| Nombre | Decks | Victoires | Attendu | Écart | Écart vérifié |
|---|---|---|---|---|---|
| 0 | 1630 | 40,5 % | 46,3 % | -5,8 | -1,5 ± 4,5 |
| 1 | 10728 | 45,7 % | 47,1 % | -1,4 | **-2,1 ± 1,7** |
| 2 | 30000 | 48,7 % | 48,4 % | +0,3 | **+1,1 ± 1,0** |
| 3 | 45220 | 49,9 % | 49,5 % | +0,3 | -0,3 ± 0,8 |
| 4 | 40992 | 51,5 % | 50,8 % | +0,7 | +0,5 ± 0,9 |
| 5 et plus | 31438 | 51,5 % | 52,3 % | -0,9 | -0,6 ± 1,0 |

### Cartes à 2 élixirs ou moins

| Nombre | Decks | Victoires | Attendu | Écart | Écart vérifié |
|---|---|---|---|---|---|
| 0 | 55228 | 48,9 % | 48,7 % | +0,2 | -0,2 ± 0,8 |
| 1 | 65558 | 49,8 % | 50,1 % | -0,2 | +0,2 ± 0,7 |
| 2 | 30750 | 51,4 % | 51,4 % | +0,0 | +0,0 ± 1,0 |
| 3 et plus | 8472 | 53,3 % | 52,7 % | +0,6 | -0,2 ± 2,0 |

### Cartes à 5 élixirs ou plus

| Nombre | Decks | Victoires | Attendu | Écart | Écart vérifié |
|---|---|---|---|---|---|
| 0 | 13076 | 52,2 % | 52,6 % | -0,4 | **-1,7 ± 1,6** |
| 1 | 39666 | 50,6 % | 51,0 % | -0,4 | +0,4 ± 0,9 |
| 2 | 52406 | 50,7 % | 50,0 % | +0,7 | -0,1 ± 0,8 |
| 3 | 35714 | 49,0 % | 49,1 % | -0,1 | -0,1 ± 0,9 |
| 4 et plus | 19146 | 47,2 % | 47,8 % | -0,6 | +0,6 ± 1,3 |

## Force moyenne des cartes par type

Poids moyen appris par le modèle « force de chaque carte » (0 = neutre ; positif = fait gagner).

| Type | Cartes | Force moyenne |
|---|---|---|
| Bâtiments | 11 | -0,098 |
| Sorts | 17 | +0,019 |
| Troupes | 72 | +0,010 |

## Paires les plus marquées

Pénalités essayées (erreur sur la fin des matchs d'apprentissage) : 60 → 0,6658 ; 200 → 0,6581 ; 600 → 0,6591 ; 2000 → 0,6622.

Poids appris (pénalité 200) ; à ne retenir que si les paires améliorent la prévision ci-dessus.

| Paire | Poids |
|---|---|
| harponneuse + rempart_ambulant | +0,232 |
| tisseuse + titan | +0,217 |
| archers + colosse_rouille | +0,181 |
| colosse_rouille + mage_cendres | +0,178 |
| colosse_rouille + lanceur | +0,166 |
| archers + egide | +0,158 |
| brute + hiver_eternel | +0,153 |
| soigneuse + titan_lave | +0,151 |
| chevaucheur + tour_givre | +0,151 |
| alchimiste + colosse_rouille | +0,150 |
| boule_roc + meteore | -0,150 |
| alchimiste + mage_cendres | -0,151 |
| chevaucheur + eclair_chaine | -0,179 |
| chevaucheur + lame_fantome | -0,195 |
| chevaucheur + hiver_eternel | -0,221 |
