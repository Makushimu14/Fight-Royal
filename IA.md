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

L'IA ne dépense son élixir que si la capacité rapporte quelque chose à cet instant. Les zones testées sont celles où la capacité agit réellement.

| Capacité | L'IA l'utilise… |
|---|---|
| Dégâts | sur au moins deux ennemis, ou sur un seul qu'elle achève ou qui attaque une de ses tours |
| Paralysie, immobilisation, poussée, zone qui dure | sur au moins deux ennemis, ou sur un seul qui attaque une de ses troupes ou de ses tours |
| Tir de précision | si au moins la moitié de ses dégâts sert |
| Renfort | quand un des alliés concernés combat (il frappe un ennemi, ou une troupe ou une tour le frappe) |
| Hâte seule | tant qu'un des alliés concernés ne combat pas : elle n'accélère que le déplacement |
| Soin | quand un allié de la zone est sous 75 % de ses points de vie |
| Invocation, clone | dès qu'un ennemi approche |

Un ennemi déjà paralysé ne compte pas pour une paralysie ; un ennemi déjà paralysé ou immobilisé ne compte pas pour une immobilisation. Ainsi la marque d'un sort qui paralyse (Hiver éternel) attend la fin de la paralysie du sort.

Avant ces règles (29/11/2026), l'IA activait toute capacité dès qu'un ennemi était assez proche : les neuf héros les plus faibles faisaient tous mieux quand elle ne s'en servait jamais. Avec elles, sur 24 000 matchs entre héros, les héros hors de la zone 44–56 passent de 21 à 16 : la Pluie de flèches des Archers (43,4 → 48,8) et le Marais gluant (43,4 → 44,6) reviennent dans la zone, mais sept héros restent trop faibles. Leur capacité a ensuite été réglée (voir EQUILIBRAGE.md).

## L'apprentissage (`outils/apprentissage`)

Les décisions de l'IA reposent sur des réglages chiffrés (`WEIGHTS` dans `ai_brain.gd`, plus l'élixir gardé et l'exigence des sorts). L'apprentissage en cherche de meilleurs par la méthode de l'entropie croisée : à chaque génération, il essaie des variantes autour des réglages actuels, chacune joue contre l'IA de départ, et il repart de la moyenne des meilleures.

```powershell
python outils/apprentissage/apprendre.py apprendre --journal apprentissage.json --generations 8
```

```powershell
python outils/apprentissage/apprendre.py verifier apprentissage.json --matchs 6000
```

Le jeu ne doit pas être modifié pendant l'apprentissage : chaque match est joué avec les fichiers présents dans `jeu/`.

**Résultat du 27/11/2026** (8 générations de 24 variantes, 576 matchs par variante, puis vérification sur des matchs jamais vus) : l'IA apprise bat la difficile aux réglages choisis à la main dans **64,3 %** des cas (± 1,2, 6 000 matchs). Ses réglages sont ceux de la difficile (`PRESETS["difficile"]`) ; la normale garde les réglages choisis à la main (`WEIGHTS`). Ce qui change le plus :
- elle garde presque tout son élixir (9,7) avant d'attaquer quand rien ne la menace ;
- elle ne se défend que contre une menace plus sérieuse, et ses défenses passent moins avant le reste ;
- elle attend de meilleures occasions pour ses sorts et compte moins sur leurs petits dégâts aux tours ;
- elle place ses tireurs plus en retrait ;
- elle envoie plus volontiers des renforts derrière la troupe que vise une tour.

Limite : elle a appris contre une seule IA. Elle fait aussi mieux contre la normale et la facile, mais rien ne mesure encore son niveau contre un joueur humain.

Le choix du deck n'est pas encore appris dans le jeu (voir « Composition des decks » ci-dessous) : il est tiré au hasard en entraînement, avec une préférence pour les cartes renforcées par l'équilibrage de saison ; en classé, l'adversaire prend dans sa collection surtout ses cartes les mieux montées.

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

Limites : formes normales et niveau 1 seulement, contre la même IA ; un deck construit exprès pour être fort n'a pas encore été essayé. La force des cartes change à chaque rééquilibrage : l'analyse est alors à refaire.

## Tests

`jeu/tests/unit/test_ai_brain.gd` : défense, placement, sorts, patience, attaque, niveaux, et deux affrontements réels vérifiant que la difficile et la normale battent la facile. `test_ai_tactics.gd` : les tactiques contre les tours. `test_ai_levels.gd` : l'IA aux niveaux élevés. `test_hero_ai.gd` : les capacités de héros. `outils/apprentissage/test_apprentissage.py` : la recherche, et l'accord entre ses valeurs de départ et celles du jeu.
