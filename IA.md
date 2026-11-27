# L'IA de Fight Royal

## Les trois niveaux

| Niveau | Façon de jouer |
|---|---|
| Facile | Carte et endroit au hasard (comportement d'origine). |
| Normale | Tactique, mais réfléchit moins vite, hésite entre ses meilleures idées, vise approximativement et joue au hasard environ 3 fois sur 10. |
| Difficile | Tactique au mieux de ses capacités, sans erreurs volontaires. |

En entraînement, le niveau change aussi celui des cartes adverses (-2, égal, +2), comme avant. En compétitif, l'adversaire joue au hasard en dessous d'environ 400 Elo, puis devient tactique et se trompe de moins en moins jusqu'à égaler la difficile vers 4 000 Elo.

À cartes et niveaux égaux (environ 1 000 matchs par affrontement, camps échangés, 26/11/2026) :

| Affrontement | Victoires de la première |
|---|---|
| Difficile contre facile | 90 % |
| Normale contre facile | 82 % |
| Difficile contre normale | 61 % |

## Ce que fait l'IA tactique (`jeu/scripts/ai_brain.gd`)

1. **Menaces** : elle évalue pour chaque couloir ce qui approche de ses tours (valeur, essaim, colosse, troupes qui foncent sur les tours) et ce qu'elle a déjà pour y répondre.
2. **Défense** : elle choisit la carte la mieux adaptée (dégâts de zone contre les essaims, gros dégâts contre les colosses, bâtiment contre les fonceurs) et la place au bon endroit (mêlée devant la menace, tireur en retrait, bâtiment ramené vers le centre).
3. **Sorts** : elle ne les lance que s'ils rapportent assez (groupe touché, tour à achever, alliés blessés ou au combat).
4. **Patience** : plus une carte reste bloquée avec l'élixir plein, moins elle est exigeante.
5. **Attaque** : elle garde son élixir, vise la tour la plus faible, fait partir les colosses de l'arrière, attaque en vagues et soutient ses troupes ; elle attaque davantage en fin de match.
6. **Départage** : à couronnes égales, la tour la plus faible décide du match. L'IA donne plus de valeur aux dégâts de sort sur la tour adverse la plus faible, ajoute un bonus en fin de match au sort qui la fait passer devant, évite de réveiller la tour du roi (elle ne compte que très abîmée), et, quand elle mène en fin de match, défend d'abord le côté de sa tour de princesse la plus faible. Les IA normale et difficile le font ; sur 6 000 matchs, cette version a battu la précédente dans 66,4 % des cas (± 1,2).

Les capacités de héros sont déclenchées comme auparavant, à tous les niveaux.

## La suite : l'apprentissage

L'IA tactique est réglée par un **profil** (délai de réflexion, erreurs, élixir gardé, exigence des sorts, précision) et par les notes données aux cartes. Le banc d'essai peut faire s'affronter deux réglages sur des milliers de matchs (`--duel`) : c'est la base prévue pour apprendre de meilleurs réglages, puis le choix des decks. Le choix du deck est encore tiré au hasard (avec une préférence pour les cartes renforcées par l'équilibrage de saison).

## Tactiques contre les tours

Une tour garde sa cible tant qu'elle n'est pas paralysée. Les IA normale et difficile s'en servent :
- **Attirer la tour** : elles ouvrent l'attaque avec une troupe résistante (1 100 PV et plus), retiennent les fragiles, et envoient les renforts derrière elle dès qu'une tour la prend pour cible.
- **Paralyser la tour** : un sort étourdissant vaut davantage quand il arrête les tirs sur leurs troupes. Un étourdissement ou un éclair vaut aussi davantage quand il fait lâcher une troupe fragile à la tour au profit d'une troupe résistante plus proche.

## Tests

`jeu/tests/unit/test_ai_brain.gd` : défense, placement, sorts, patience, attaque, niveaux, et deux affrontements réels vérifiant que la difficile et la normale battent la facile.
