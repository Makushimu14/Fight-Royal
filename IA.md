# L'IA de Fight Royal

## Les trois niveaux

| Niveau | Façon de jouer |
|---|---|
| Facile | Carte et endroit au hasard (comportement d'origine). |
| Normale | Tactique, mais réfléchit moins vite, hésite entre ses meilleures idées, vise approximativement et joue au hasard environ 3 fois sur 10. |
| Difficile | Tactique au mieux de ses capacités, sans erreurs volontaires, avec les réglages trouvés par apprentissage. |

En entraînement, le niveau change aussi celui des cartes adverses (-2, égal, +2), comme avant. En compétitif, l'adversaire joue au hasard en dessous d'environ 400 Elo, puis devient tactique et se trompe de moins en moins jusqu'à égaler la difficile vers 4 000 Elo (ses réglages se rapprochent peu à peu de ceux appris).

À cartes et niveaux égaux (1 008 matchs par affrontement, camps échangés, 27/11/2026) :

| Affrontement | Victoires de la première |
|---|---|
| Difficile contre facile | 97 % |
| Normale contre facile | 81 % |
| Difficile contre normale | 78 % |

## Ce que fait l'IA tactique (`jeu/scripts/ai_brain.gd`)

1. **Menaces** : elle évalue pour chaque couloir ce qui approche de ses tours (valeur, essaim, colosse, troupes qui foncent sur les tours) et ce qu'elle a déjà pour y répondre.
2. **Défense** : elle choisit la carte la mieux adaptée (dégâts de zone contre les essaims, gros dégâts contre les colosses, bâtiment contre les fonceurs) et la place au bon endroit (mêlée devant la menace, tireur en retrait, bâtiment ramené vers le centre).
3. **Sorts** : elle ne les lance que s'ils rapportent assez (groupe touché, tour à achever, alliés blessés ou au combat).
4. **Patience** : plus une carte reste bloquée avec l'élixir plein, moins elle est exigeante.
5. **Attaque** : elle garde son élixir, vise la tour la plus faible, fait partir les colosses de l'arrière, attaque en vagues et soutient ses troupes ; elle attaque davantage en fin de match.
6. **Départage** : à couronnes égales, la tour la plus faible décide du match. L'IA donne plus de valeur aux dégâts de sort sur la tour adverse la plus faible, ajoute un bonus en fin de match au sort qui la fait passer devant, évite de réveiller la tour du roi (elle ne compte que très abîmée), et, quand elle mène en fin de match, défend d'abord le côté de sa tour de princesse la plus faible. Les IA normale et difficile le font ; sur 6 000 matchs, cette version a battu la précédente dans 66,4 % des cas (± 1,2).

Les capacités de héros suivent les mêmes règles à tous les niveaux (voir ci-dessous).

## Les niveaux des cartes

Les IA tactiques lisent chaque carte de leur main **à son niveau réel**, équilibrage de saison compris (`card_for` dans `main.gd`). Leurs repères (« beaucoup de points de vie », « assez résistante pour une tour »...) sont rapportés à la puissance du camp, c'est-à-dire à son niveau de roi : une carte au-dessus de ce niveau est jugée plus forte.

À niveaux égaux, une partie de haut niveau se joue donc comme une partie de niveau 1 (les règles du jeu sont elles aussi proportionnelles). Vérifié le 29/11/2026 sur 1 008 matchs entre IA difficiles : au niveau 11, tous sont identiques à ceux du niveau 1 ; au niveau 7, 1 003 ont le même vainqueur (de rares écarts, probablement dus aux arrondis). Avant cette correction, l'IA lisait les valeurs du niveau 1 et le vainqueur changeait dans 40 % des matchs au niveau 11.

## Tactiques contre les tours

Une tour garde sa cible tant qu'elle n'est pas paralysée. Les IA normale et difficile s'en servent :
- **Attirer la tour** : elles ouvrent l'attaque avec une troupe résistante (1 100 PV et plus), retiennent les fragiles, et envoient les renforts derrière elle dès qu'une tour la prend pour cible.
- **Paralyser la tour** : un sort étourdissant vaut davantage quand il arrête les tirs sur leurs troupes. Un étourdissement ou un éclair vaut aussi davantage quand il fait lâcher une troupe fragile à la tour au profit d'une troupe résistante plus proche.

## Capacités de héros (`jeu/scripts/hero_brain.gd`)

L'IA ne paie une capacité que si deux conditions sont réunies à cet instant : la situation s'y prête (tableau ci-dessous), **et** ce qu'elle rapporte, estimé en élixir comme pour les sorts, vaut au moins **deux fois son coût** (réglage `hero_need`). Les zones testées sont celles où la capacité agit réellement.

| Capacité | L'IA l'utilise… |
|---|---|
| Dégâts | sur au moins deux ennemis, ou sur un seul qu'elle achève ou qui attaque une de ses tours |
| Paralysie, immobilisation, poussée, zone qui dure | sur au moins deux ennemis, ou sur un seul qui attaque une de ses troupes ou de ses tours |
| Tir de précision | si au moins la moitié de ses dégâts sert |
| Renfort | quand un des alliés concernés combat (il frappe un ennemi, ou une troupe ou une tour le frappe) |
| Hâte seule | tant qu'un des alliés concernés ne combat pas : elle n'accélère que le déplacement |
| Soin | quand un allié de la zone est sous 75 % de ses points de vie |
| Invocation, clone | dès qu'un ennemi approche |

L'estimation compte la part des points de vie que les dégâts entament (davantage s'ils achèvent) et les tours touchées ; les ennemis arrêtés, surtout ceux qui combattent ; ce que chaque allié gagne d'un renfort (la hâte seule vaut peu) ; les créatures invoquées ; les points de vie réellement soignés.

Un ennemi déjà paralysé ne compte pas pour une paralysie ; un ennemi déjà paralysé ou immobilisé ne compte pas pour une immobilisation. Ainsi la marque d'un sort qui paralyse (Hiver éternel) attend la fin de la paralysie du sort.

Avant ces règles (29/11/2026), l'IA activait toute capacité dès qu'un ennemi était assez proche : les neuf héros les plus faibles faisaient tous mieux quand elle ne s'en servait jamais. Avec elles, sur 24 000 matchs entre héros, les héros hors de la zone 44–56 passent de 21 à 16 : la Pluie de flèches des Archers (43,4 → 48,8) et le Marais gluant (43,4 → 44,6) reviennent dans la zone, mais sept héros restent trop faibles. Leur capacité a ensuite été réglée (voir EQUILIBRAGE.md).

### Rentabilité des capacités (01/12/2026)

Ces règles ne suffisaient pas : l'IA payait environ 21 capacités par match. À decks identiques, un camp avec toutes ses cartes en héros contre le même deck en formes normales ne gagnait que **19,9 %** des matchs. Ce test extrême donne :

| Réglage essayé | Activations par match | Victoires du camp tout en héros |
|---|---|---|
| Ancienne IA | 21,3 | 19,9 % ± 2,0 |
| Capacités jamais utilisées | 0 | 50,0 % ± 1,8 |
| Capacités gratuites, ancienne IA | 32,5 | 89,9 % ± 2,0 |
| Payer seulement avec la jauge presque pleine (9,7) | 1,5 | 49,2 % ± 2,0 |
| **IA actuelle (gain ≥ 2 fois le coût)** | 3,0 | **51,7 % ± 1,3** |

Les capacités sont puissantes quand elles sont gratuites, mais à leur prix elles rapportent le plus souvent moins que les cartes que le même élixir permettrait de jouer. Les exaltations d'alliés pesaient le plus : seules, elles faisaient tomber le camp à 36,1 %.

**La correction supprime le désavantage, sans donner aux héros un avantage net** (les évolutions, au même test : 66,0 %). Prix essayés au banc, **sans modifier les cartes**, avec la nouvelle IA : chaque capacité à 1 élixir de moins, jusqu'à 59,1 % ± 2,0 ; toutes à 1 élixir, jusqu'à 60,5 % ± 2,0 (exigence 2,5 dans les deux cas).

**Décision : chaque capacité coûte 1 élixir de moins** (au moins 1). Avec les nouveaux prix, l'exigence de l'IA a été remesurée (3 840 matchs par réglage, ± 1,6) :

| Exigence (gain ≥ N fois le coût) | Activations par match | Victoires du camp tout en héros |
|---|---|---|
| 1,5 | 14,2 | 57,4 % |
| **2,0 (gardée)** | 10,4 | **59,6 %** |
| 2,5 | 7,4 | 58,8 % |
| 3,0 | 5,3 | 60,0 % |

Les écarts sont inférieurs à la précision de la mesure : l'exigence reste à 2,0. Les héros ont ensuite été rééquilibrés entre eux (voir EQUILIBRAGE.md). Avec les valeurs finales, le camp tout en héros gagne **57,7 %** des matchs (± 1,6, 10,1 activations par match ; 58,2 % avec la Tornade du moine qui blesse) : les héros apportent un avantage réel, plus modéré que celui des évolutions.

Limites : l'estimation du gain est faite à la main et n'a pas été apprise capacité par capacité ; elle ne dit rien de leur intérêt pour un joueur humain, qui choisit mieux son moment.

## L'apprentissage (`outils/apprentissage`)

Les décisions de l'IA reposent sur des réglages chiffrés (`WEIGHTS` dans `ai_brain.gd`, plus l'élixir gardé et l'exigence des sorts). L'apprentissage en cherche de meilleurs par la méthode de l'entropie croisée : à chaque génération, il essaie des variantes autour des réglages actuels, chacune joue contre l'IA de départ, et il repart de la moyenne des meilleures.

```powershell
python outils/apprentissage/apprendre.py apprendre --journal apprentissage.json --generations 8 --depart-jeu --formes tout
```

```powershell
python outils/apprentissage/apprendre.py verifier apprentissage.json --matchs 6000
```

`--depart-jeu` repart de la difficile écrite dans le jeu (sans lui : des réglages choisis à la main). `--formes tout` fait jouer les évolutions et les héros aux deux camps (`evo`, `hero` ou `aucune`, la valeur par défaut). Relancer la commande avec le même journal ajoute des générations.

Le jeu ne doit pas être modifié pendant l'apprentissage : chaque match est joué avec les fichiers présents dans `jeu/`.

**Résultat du 03/12/2026** (`journal_2026-12-03.json` : 8 générations reparties de la difficile du 27/11, avec évolutions et héros) : sur des matchs jamais vus, la nouvelle difficile bat la précédente dans **54,0 %** des cas (± 1,3, 6 000 matchs), la normale dans 81,7 % (± 2,4, 1 008 matchs) et la facile dans 96,0 % (± 1,2, 1 008 matchs). Le gain est modeste. Ce sont les réglages actuels de `PRESETS["difficile"]`. Ce qui change le plus :
- elle lance ses grosses poussées avec une réserve bien plus petite, mais patiente plus longtemps ;
- ses sorts passent moins avant le reste, et elle attaque avec un peu moins d'empressement ;
- elle pose ses bâtiments plus en retrait et ses tireurs un peu moins ;
- elle tolère moins les défenses trop chères face à la menace ;
- elle attend un peu plus avant d'utiliser une capacité de héros.

Ces différences sont lues sur les réglages : l'effet de chacune n'a pas été mesuré séparément. L'équilibrage des cartes et le modèle des decks ont été mesurés avec la difficile précédente et n'ont pas été refaits.

**Résultat du 27/11/2026** (8 générations de 24 variantes, 576 matchs par variante, puis vérification sur des matchs jamais vus) : l'IA apprise bat la difficile aux réglages choisis à la main dans **64,3 %** des cas (± 1,2, 6 000 matchs). La normale garde les réglages choisis à la main (`WEIGHTS`). Ce qui changeait le plus :
- elle garde presque tout son élixir (9,7) avant d'attaquer quand rien ne la menace ;
- elle ne se défend que contre une menace plus sérieuse, et ses défenses passent moins avant le reste ;
- elle attend de meilleures occasions pour ses sorts et compte moins sur leurs petits dégâts aux tours ;
- elle place ses tireurs plus en retrait ;
- elle envoie plus volontiers des renforts derrière la troupe que vise une tour.

Limite : elle a appris contre une seule IA. Elle fait aussi mieux contre la normale et la facile, mais rien ne mesure encore son niveau contre un joueur humain.

Le choix du deck utilise le constructeur de decks (voir « Le choix du deck dans le jeu » ci-dessous), sauf au niveau facile, où il reste tiré au hasard.

## Composition des decks (`outils/decks`)

Première étape de l'apprentissage du choix du deck : **mesurer** ce qui fait un bon deck. Rien n'est encore changé dans le jeu.

Le banc d'équilibrage tire déjà les decks au hasard. Des modèles apprennent à prévoir le vainqueur sur un premier jeu de matchs, puis sont jugés sur un second, jamais vu. Les matchs bruts ne sont pas gardés dans le dépôt ; les mêmes graines les redonnent tant que le jeu ne change pas.

```powershell
python outils/equilibrage/banc.py --matchs 80000 --graine 5001 --bruts apprentissage.jsonl
```

```powershell
python outils/equilibrage/banc.py --matchs 24000 --graine 7001 --bruts verification.jsonl
```

```powershell
python outils/decks/analyse.py apprentissage.jsonl verification.jsonl --rapport outils/decks/RAPPORT_DECKS.md
```

**Résultat du 30/11/2026** (formes normales, IA difficile des deux côtés, niveau 1, détails dans `outils/decks/RAPPORT_DECKS.md`) :

| Ce que le modèle regarde | Vainqueur bien prédit | Dans le quart des matchs aux decks les plus inégaux |
|---|---|---|
| La composition seule, sans savoir quelles cartes | 54,6 % | 59,4 % |
| La force de chaque carte | 60,0 % | 69,4 % |
| Les cartes et la composition | 60,7 % | 69,8 % |
| Les cartes, la composition et les paires | 61,3 % | 72,2 % |

- **La force propre des cartes compte le plus.** Le choix actuel du deck (`Opponents.pick_deck`, `LeagueSim.build_deck`) ne la connaît pas.
- La composition et les paires ajoutent un gain plus petit, mais plus grand que sa marge d'incertitude.
- **Sorts**, l'effet de composition le plus net, par rapport à ce que les cartes laissaient prévoir : 1 ou 2 sorts, environ +1 point ; aucun, environ −2 ; 4 et plus, environ −8.
- Plus petits, retrouvés dans les deux jeux de matchs : aucun tireur, ou 4 et plus, environ −2 points ; une seule carte à dégâts de zone, environ −2.
- **Non établi :** un effet du coût moyen, des cartes peu chères ou chères, des troupes qui visent les tours, au-delà de la force des cartes. Les pénalités vues à l'apprentissage pour 3 bâtiments ou 3 troupes résistantes et plus ne dépassent pas la marge sur les matchs de vérification.
- Les paires aident ensemble à prévoir, mais chaque paire prise seule reste incertaine.
- Les 11 bâtiments sont en moyenne plus faibles que les troupes et les sorts dans ces matchs.

Limites de cette mesure : formes normales et niveau 1 seulement, contre la même IA. La force des cartes change à chaque rééquilibrage : l'analyse est alors à refaire.

### Construire un deck (`jeu/scripts/deck_builder.gd`)

Deuxième étape. Le constructeur cherche dans une collection le deck de plus grande valeur d'après un modèle : force de chaque carte, niveau, évolution et héros débloqués, et selon le modèle composition et paires. Il part des meilleures cartes puis échange une carte à la fois tant que le deck y gagne ; il repart aussi des paires les plus prometteuses, qu'un échange à la fois ne réunirait pas. Pour varier d'un match à l'autre, chaque carte reçoit un bonus ou malus tiré au hasard (réglage « variété »). Il est utilisé dans le jeu : voir « Le choix du deck dans le jeu ».

Pour apprendre ce que valent un niveau et les formes, des matchs tirent au hasard le niveau (1 à 6) et les formes de chaque carte :

```powershell
python outils/equilibrage/banc.py --mix --matchs 16000 --graine 9001 --bruts mix_apprentissage.jsonl
```

```powershell
python outils/equilibrage/banc.py --mix --matchs 4000 --graine 9101 --bruts mix_verification.jsonl
```

```powershell
python outils/decks/modele.py --apprentissage apprentissage.jsonl mix_apprentissage.jsonl --verification verification.jsonl mix_verification.jsonl --dossier modeles
```

La comparaison donne la même collection au constructeur et à la méthode actuelle, puis fait s'affronter leurs decks deux fois en échangeant les camps (`jeu/tools/deck_bench.gd`) :

```powershell
python outils/decks/comparer.py modeles/modele_paires.json --scenario complet --variete 0.1 --essais 1500 --graine 31001
```

**Résultat du 01/12/2026**, les 100 cartes au niveau 1 sans formes (la méthode actuelle y tire au hasard), IA difficile des deux côtés, 3 000 matchs par ligne :

| Modèle | Variété | Le deck construit gagne | Cartes communes à deux decks successifs |
|---|---|---|---|
| Force des cartes | 0,1 | 75,9 % ± 1,6 | 2,0 sur 8 |
| Avec la composition | 0,1 | 77,2 % ± 1,6 | 2,0 sur 8 |
| Avec la composition et les paires | 0,1 | **87,2 % ± 1,2** | 2,0 sur 8 |
| Force des cartes | 0,25 | 65,0 % ± 1,8 | 1,0 sur 8 |
| Avec la composition | 0,25 | 67,1 % ± 1,8 | 1,0 sur 8 |
| Avec la composition et les paires | 0,25 | 75,2 % ± 1,7 | 1,0 sur 8 |

- Les paires apportent bien plus en match que ce que leur faible gain de prévision laissait penser. L'écart entre composition et force seule reste dans la marge.
- La variété se règle : plus elle est grande, plus les decks changent et plus ils sont faibles.
- Avec les paires, la construction prenait 2 à 3 secondes (mesuré avec 12 processus en parallèle), contre environ 0,1 seconde sans elles. Elle a été accélérée depuis (voir « Le choix du deck dans le jeu »).
- **Pas encore mesuré :** la comparaison avec des collections de joueurs (niveaux et formes variés) face à `LeagueSim.build_deck`, ni le niveau de ces decks contre un joueur humain.

**Défaut trouvé à cette occasion : l'IA et les héros** (les modèles donnaient à un héros une valeur négative). Corrigé depuis (voir « Rentabilité des capacités », prix des capacités baissés d'un élixir, héros rééquilibrés). Les matchs à formes tirées au hasard et les modèles ont été refaits le 02/12/2026 : un héros vaut désormais un petit bonus (+0,037, contre +0,075 pour une évolution et +0,133 par niveau).

**Collections de joueurs (02/12/2026).** Scénario « ligue » : la collection d'un joueur fictif après un nombre de victoires tiré au hasard ; la méthode actuelle (`LeagueSim.build_deck`) et le constructeur piochent dans la même collection, niveaux et formes compris, et leurs decks s'affrontent deux fois en échangeant les camps (IA difficile des deux côtés, variété 0,1, 3 000 matchs par ligne) :

| Modèle | Le deck construit gagne | Cartes communes avec l'actuelle | Cartes communes entre deux decks de la même collection |
|---|---|---|---|
| Force des cartes | 62,5 % ± 1,9 | 3,0 sur 8 | 4,0 sur 8 |
| Avec la composition et les paires | **64,8 % ± 1,9** | 2,7 sur 8 | 4,0 sur 8 |

Le constructeur bat la méthode actuelle dans près de deux matchs sur trois, avec 81 à 84 cartes différentes jouées (pas de deck unique). L'avantage est plus faible que sur les 100 cartes au niveau 1 (87,2 %) : une collection réelle limite les choix, et les niveaux comptent davantage que la composition. La construction avec les paires prenait environ 2,4 s : accélérée à l'étape 3, voir ci-dessous.

## Le choix du deck dans le jeu (`jeu/scripts/ai_decks.gd`)

Troisième étape : le constructeur est utilisé par l'IA. Le modèle du jeu est `jeu/data/deck_model.json` (le modèle « paires » écrit par `outils/decks/modele.py`, copié tel quel ; il est dans le filtre d'export de `export_presets.cfg`). Sans ce fichier, tout retombe sur les anciennes méthodes.

| Situation | Deck de l'IA |
|---|---|
| Entraînement facile | tirage au hasard, comme avant |
| Entraînement normal | constructeur, variété 0,3 : un deck cohérent, pas toujours le meilleur |
| Entraînement difficile | constructeur, variété 0,1 : un des meilleurs decks, avec un peu de variété |
| Compétitif, Elo de l'adversaire sous 500 | méthode simple de la ligue (cartes les plus montées) |
| Compétitif, Elo de 500 à 5 000 | constructeur dans la collection de l'adversaire, variété de 0,5 à 0,1 selon son Elo ; les paires ne comptent qu'à partir d'une force d'adversaire de 0,5 (Elo 2 500) |

Les adversaires classés ne piochent que dans leur propre collection, avec les niveaux et formes qu'ils ont débloqués. En entraînement, l'IA a toutes les cartes au niveau de son roi ; ses évolutions et héros sont tirés avec la même chance qu'avant, pour toute la collection, de sorte que le constructeur compte ceux qui existent. L'adaptation à l'équilibrage de saison est conservée : une carte dont les dégâts ont été augmentés reçoit un bonus de 2 × ln(multiplicateur), une carte réduite un malus.

**Vitesse.** La construction avec paires prend environ 110 ms (815 ms avant optimisation, 2,4 s mesurés en parallèle) : seuls les changements de chaque échange sont recalculés, la table des paires est préparée une fois, et seules les 40 meilleures cartes servent aux échanges. Mesure de contrôle (scénario « ligue », variété 0,1, 3 000 matchs) : 64,3 % ± 1,9 contre la méthode actuelle, comme avant l'optimisation (64,8 %).

**Refaire le modèle.** La force des cartes change à chaque rééquilibrage : après un changement de cartes, refaire les matchs et le modèle (commandes de « Construire un deck »), puis copier `modele_paires.json` dans `jeu/data/deck_model.json`. Un test vérifie que le modèle connaît chaque carte du jeu.

**Modèle refait le 17/12/2026**, après le rééquilibrage des trois formes avec la nouvelle IA (voir EQUILIBRAGE.md) : 80 000 + 24 000 matchs à decks aléatoires (graines 5001 et 7001) et 16 000 + 4 000 matchs avec niveaux et formes tirés au hasard (graines 9001 et 9101). Sur les matchs jamais vus, le modèle « paires » prédit le vainqueur dans 61,6 % des cas (decks aléatoires ; 59,3 % pour la force des cartes seule) et 65,6 % (niveaux et formes tirés ; 64,5 %). Un niveau de plus vaut environ +0,13, une évolution +0,08 et un héros +0,05 sur l'échelle du modèle. Les 100 cartes au niveau 1, variété 0,1, 1 500 essais deux fois chacun : le deck construit gagne **89,8 % ± 1,2** contre la méthode actuelle (87,2 % le 01/12/2026), 0,6 carte commune sur 8 avec elle, 84 cartes différentes jouées.

**Limites.** Les décks sont mesurés contre la méthode précédente, entre IA, pas contre des joueurs humains. Les variétés par niveau (0,3 ; 0,1 ; 0,5 à 0,1) sont des choix, pas des valeurs apprises. Le deck du joueur n'est pas touché.

## Tests

`jeu/tests/unit/test_ai_brain.gd` : défense, placement, sorts, patience, attaque, niveaux, et deux affrontements réels vérifiant que la difficile et la normale battent la facile. `test_ai_tactics.gd` : les tactiques contre les tours. `test_ai_levels.gd` : l'IA aux niveaux élevés. `test_hero_ai.gd` : les capacités de héros. `test_deck_builder.gd` : le constructeur de decks. `test_ai_decks.gd` : le choix du deck de l'IA dans le jeu (modèle, niveaux, Elo, vitesse). `test_deck_bench.gd` : la comparaison de deux façons de choisir un deck. `outils/decks/test_*.py` : l'analyse, les modèles exportés et le résumé des comparaisons. `outils/apprentissage/test_apprentissage.py` : la recherche, et l'accord entre ses valeurs de départ et celles du jeu.
