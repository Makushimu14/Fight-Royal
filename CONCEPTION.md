# Fight Royal — Document de conception (v0.1)

Jeu PC de stratégie en temps réel, 100 % solo contre IA, inspiré du fonctionnement de Clash Royale (Supercell). Aucun code n'est écrit à ce stade : ce document sert à valider les règles avant de commencer.

## 1. Choix techniques
- **Moteur : Godot 4** (gratuit, open source, licence MIT). Langage : GDScript.
- Entiers GDScript = **64 bits signés** (équivalent du `long` C#, max ≈ 9,2 × 10^18). Tous les niveaux, PV, dégâts, pièces et Elo sont stockés en `int`.
- Les stats chiffrées (PV, dégâts, vitesse) de chaque carte sont choisies par Claude, puis ajustées après les tests du joueur.
- Les cartes sont décrites par des **fichiers de données** (une ressource par carte), séparés du code, pour pouvoir en ajouter 50 à 100 sans toucher au moteur.
- Plateforme : Windows, **format paysage**, souris. Export `.exe` en un clic.
- Style graphique : proche de Clash Royale (dessin cartoon, vue 3/4). Les visuels sont produits **au fur et à mesure** ; au début, formes colorées provisoires.

## 2. Règles de base (reprises de Clash Royale)
- Arène à 2 voies séparées par une rivière avec 2 ponts. Chaque camp a 2 tours de princesse et 1 tour du roi.
- Match de 3 minutes, puis prolongation (mort subite) à nombre de tours détruites égal. Si l'égalité persiste, le camp qui a la tour avec le moins de points de vie restants (tour du roi comprise) perd. Il n'y a égalité que si les deux tours les plus faibles ont exactement les mêmes points de vie.
- **Verrouillage de la cible** : une troupe qui a commencé à attaquer garde sa cible jusqu'à ce que celle-ci soit détruite. Elle ne change pas d'agro quand une nouvelle troupe ennemie arrive. Seuls un étourdissement ou un éclair adverse (Éclair en Chaîne) la font choisir une nouvelle cible.
- **Cible des tours** : une tour garde la troupe qu'elle attaque tant qu'elle est en vie, visible et à portée, même si une autre s'approche davantage. Seuls une paralysie (étourdissement, qui arrête aussi ses tirs pendant sa durée) ou un éclair en chaîne lui font choisir de nouveau la plus proche.
- **Portée des tours** : les tours de princesse tirent dès la sortie du pont (portée de 365 pixels, 350 pour atteindre le bord du pont). La tour du roi garde 250 pixels.
- **Plateau** : chaque troupe et chaque tour affiche sa barre de vie en permanence, avec le niveau de la carte (ou de la tour du roi) à gauche.
- **Tous les sorts font des dégâts**, même ceux qui servent d'abord à soigner, protéger ou ralentir, pour que monter leur niveau ait un intérêt (un test le vérifie).
- **Sorts contre les tours** : comme dans Clash Royale, un sort n'inflige que 35 % de ses dégâts aux tours (capacité de héros du sort comprise). Les sorts trop forts au départage ont une part bien plus basse, écrite dans leur fiche (`tower_share`, de 4 % pour le Météore à 15 % pour l'Hiver Éternel) ; le menu des decks affiche les dégâts que subit une tour couronnée. Les troupes subissent les dégâts complets, et les capacités des troupes ne sont pas concernées.
- **Statistiques dans le menu des decks** : un tableau montre ce que vaut la carte au niveau actuel et, au niveau suivant, les valeurs qui montent. Il donne les dégâts, les dégâts sur une tour couronnée, les dégâts par seconde, la distance de frappe, les points de vie (la durée pour les sorts qui durent), la durée de vie des bâtiments, les effets annexes et les créatures invoquées. Les valeurs sont calculées comme en match (`card_stats.gd`). Trois onglets montrent la forme **normale**, l'**évolution** (en violet : ce qui change) et le **héros** (sa capacité, puis les statistiques de la carte), même pour une forme pas encore débloquée. Les bonus qui dépendent de la situation (élan, rage, achèvement, acharnement...) sont décrits à part et ne sont pas comptés dans les dégâts.
- **Niveaux** : les points de vie, les dégâts, les soins, les boucliers et la régénération d'une carte montent avec son niveau, évolution comprise, ainsi que les dégâts, soins, boucliers et renforts de sa capacité de héros. Le Pantin Écho copie la dernière troupe à son propre niveau. Les portées, rayons, durées, bonus en proportion et coûts ne changent pas.
- **Élixir** : 10 maximum, régénération normale puis x2 (dernière minute) puis x3 (prolongation). Départ à 5.
- **Deck de 8 cartes**, main de 4 cartes, file de cycle : la carte jouée est remplacée par la suivante.
- **Decks multiples** : le joueur prépare jusqu'à 5 decks (onglets dans l'écran de collection), chacun avec ses 8 cartes et ses formes évolution/héros choisies. Le deck sélectionné est celui utilisé en match ; une même carte peut être dans plusieurs decks. Les noms des decks se modifient et un deck peut être copié dans un autre.
- Types de cartes : troupe, bâtiment, sort.
- Rareté : commune, rare, épique, légendaire (toutes débloquées au niveau 1 quand obtenues).
- **Aucun champion.**

## 3. Évolutions et héros
- **Chaque carte possède une version évolution et une version héros** (en plus de sa version normale). Chaque fiche de carte décrit donc trois formes.
- **Aucune limite dans le deck** : les 8 cartes peuvent toutes être des évolutions ou des héros.
- **Cumul possible** : une même carte peut être à la fois évolution et héros, et profite alors des deux effets.
- **Déblocage** : les évolutions et les héros se débloquent **dans les coffres** (contenu précis des coffres à définir).
- **Coût en élixir** : comme dans Clash Royale, la carte évolution et la carte héros coûtent le même élixir que la carte normale. L'activation de la capacité du héros coûte en plus de l'élixir, avec un temps de recharge.
- **Évolution** : s'active après un nombre de cycles de la carte défini sur sa fiche (comme dans Clash Royale) et lui donne un effet permanent.
- **Héros** : capacité active qui se déclenche **en cliquant directement sur le héros dans l'arène**. Coût en élixir **et** temps de recharge. L'effet se produit **à la position du héros**.

## 4. Cartes et niveaux
- Objectif : **100 cartes** (minimum 50), toutes originales, avec des pouvoirs nouveaux. Catalogue détaillé dans un fichier séparé, par lots de 10.
- **Niveau maximal d'une carte et de la tour du roi : 2 147 483 647** (maximum d'un `int` 32 bits).
- Les stats dépendent du niveau avec une formule **linéaire** (pour ne jamais dépasser les 64 bits) :
  `stat(niveau) = base × (1 + 0,10 × (niveau − 1))`
  À valider par simulation.
- Coût d'amélioration d'une carte du niveau `n` au niveau `n+1` (propositions à ajuster) :
  - Exemplaires : `2 + floor(n^1,5 / 4)`
  - Pièces : `exemplaires × 50`
- Affichage des grands nombres abrégé (12 k, 3,4 M, 1,2 Md).

## 5. Tour du roi
- La tour du roi a un niveau propre au joueur, qui définit le niveau de référence des récompenses.
- **Montée de niveau** : la tour du roi passe au niveau suivant dès que le joueur possède **10 cartes d'un niveau au moins égal à celui de la tour du roi**.

## 6. Récompenses et coffres
Chaque **victoire** donne :
- **1 coffre 1 étoile** ;
- des **pièces** : la moitié de la somme nécessaire pour améliorer une carte du niveau de la tour du roi (ex. 50 pièces nécessaires → 25 gagnées).

Contenu des coffres :
- Chaque coffre donne des exemplaires d'une carte **tirée au hasard, y compris une carte non possédée** (elle se débloque alors au niveau 1).
- Le nombre d'exemplaires est celui requis pour améliorer une carte **du niveau de la tour du roi**. Ex. : carte niveau 1, tour niveau 3 → le nombre d'exemplaires obtenu est celui nécessaire pour passer de 3 à 4.
- **Coffres de 1 à 5 étoiles** : comme dans Clash Royale, le coffre 1 étoile obtenu après une victoire a une **probabilité de passer à 2, 3, 4 ou 5 étoiles** (tirage à l'ouverture ou à l'obtention).
  Proposition de probabilités à ajuster : 1 étoile 70 %, 2 étoiles 20 %, 3 étoiles 7 %, 4 étoiles 2,5 %, 5 étoiles 0,5 %.
- Contenu précis de chaque palier d'étoiles : à définir plus tard (plus d'étoiles = plus d'exemplaires et plus de pièces).

## 7. Classement (Elo)
- Pas de trophées, pas de récompenses de paliers. Seul compte l'**Elo**.
- Tout le monde commence à **0**. L'Elo ne peut pas descendre sous 0.
- **Après chaque victoire** : `+20 + 4 × (tours ennemies détruites) + 3 × (tes tours encore en vie)`
- **Après chaque défaite** : `−(30 − 2 × (tours ennemies détruites) − 2 × (tes tours encore en vie))`
- La tour du roi détruite compte pour 3 tours.
- Objectif d'équilibrage : un joueur à 60 % de victoires gagne environ 10 Elo par partie en moyenne et atteint **5 000 Elo en environ 500 parties**.
- **Réinitialisation** : tous les **500 parties compétitives**, l'Elo repart à 0.
- Aucun multiplicateur de difficulté en compétitif : l'adversaire est choisi selon l'Elo.

### Équilibrage à chaque nouvelle saison
Lors de la réinitialisation de saison :
- Les **3 cartes les plus utilisées** de la saison subissent un **nerf de 10 % sur leurs dégâts**.
- Les **3 cartes les moins utilisées** reçoivent un **buff de 10 % sur leurs dégâts**.
- L'**usage** est le nombre de déploiements pendant la saison, **joueur et IA confondus**. Une carte, son évolution et son héros comptent ensemble. En cas d'égalité pour la 3e ou la 4e place, on départage au hasard.
- Les effets se **cumulent d'une saison à l'autre, sans bornes** : chaque saison multiplie les dégâts de la carte par 0,9 (nerf) ou 1,1 (buff). La multiplication évite que les dégâts passent sous zéro.
- **Adaptation des IA** : les IA de niveau normal et difficile analysent les cartes devenues fortes et ajustent leurs decks en conséquence (par exemple en jouant davantage une carte buffée). L'IA facile ne s'adapte pas.

### Classement de saison
- Population fictive : **5 000 profils**. Sauvegarde : **un seul profil local**.
- **Implémentation (v1)** : chaque joueur fictif a un Elo « objectif » de fin de saison (la plupart entre 500 et 3 500, une minorité au-dessus de 5 000). Pendant la saison, son Elo progresse linéairement de 0 à cet objectif en même temps que les parties du joueur. Ses adversaires sont tirés dans cette ligue parmi les joueurs qui atteignent l'Elo du joueur cette saison (à ±100) : on prend un joueur fictif au moment où il avait cet Elo, et au moins au stade de la saison où en est le joueur, avec une limite sur son avance de parties. Un joueur qui monte très vite trouve ainsi toujours des adversaires de son Elo ; s'il dépasse toute la ligue, il affronte les meilleurs joueurs. L'affichage du classement utilise une horloge de ligue qui avance plus vite quand le joueur monte plus vite que la ligue. À la 500e partie classée, la saison se termine : place finale (1 + nombre de joueurs fictifs strictement meilleurs), équilibrage des cartes, places attribuées aux joueurs fictifs (affichées en début de partie pour le top 1 000), nouveaux objectifs (70 % de l'ancien + 30 % d'un nouveau tirage), Elo du joueur remis à 0. Le comptage d'usage ne porte que sur les parties classées. Les noms sont déduits du numéro du joueur fictif (stables et uniques). Chaque joueur fictif a aussi sa collection, qui progresse avec ses victoires (voir plus haut).
- Une **saison** correspond à une série de 500 parties compétitives (jusqu'au reset de l'Elo).
- Un **écran de classement** est consultable en permanence, avec l'historique de chaque saison : Elo final et place obtenue.
- Le jeu étant 100 % solo, le classement compare le joueur à une **population de joueurs fictifs** (profils générés avec nom, Elo et résultats de saison) : ils sont à la fois les adversaires du matchmaking et les autres entrées du classement.
- **Début de partie** : si l'adversaire a fini une saison précédente dans le **top 1000**, on affiche la place qu'il a obtenue. Sinon rien n'est affiché.

## 8. Modes de jeu
- **Compétitif** : adversaire IA de **même niveau d'Elo** (pas de triche de matchmaking). Son deck, ses niveaux de cartes et sa force dépendent de cet Elo. Compte pour l'Elo, donne coffre et pièces.
- **Entraînement** : le joueur choisit la difficulté (**facile, normal, difficile**). Ne modifie pas l'Elo.

## 9. IA
- Chaque IA a **son propre deck et ses propres niveaux de cartes**.
- Comportement : choisit la voie à attaquer, se défend par contre-attaque, gère l'élixir, utilise les capacités de héros.
- En compétitif, la force augmente avec l'Elo (réactivité, qualité du deck, niveaux).
- **Les adversaires ont leur propre collection** : chaque joueur fictif de la ligue joue ses parties, gagne ses propres coffres, débloque de nouvelles cartes, des évolutions et des héros, améliore ses cartes et fait monter son niveau de roi, avec exactement les mêmes règles que le vrai joueur (`chest_rules.gd`). Le niveau de ses cartes, de ses tours, son deck et ses formes viennent de cette collection, **pas du niveau du joueur** : un adversaire de haut Elo est aussi un adversaire de haut niveau.
- **Implémentation** : la progression d'un joueur fictif est calculée à la demande, de façon déterministe, à partir de l'état de sa collection en début de saison (`league_sim.gd`). Son taux de victoire dépend de l'Elo qu'il vise (42 % pour un joueur qui reste à 0, 60 % pour 5 000 Elo, 69 % au maximum). Chaque victoire lui donne un coffre ouvert avec les règles du joueur, puis il améliore ses cartes les moins avancées dès qu'il a assez d'exemplaires et de pièces. Sa collection est conservée d'une saison à l'autre (seul l'Elo repart à 0) ; les saisons qu'il n'a pas encore « jouées » sont rattrapées quand le joueur le rencontre. Son deck est composé de ses 8 cartes les plus avancées, avec un goût pour celles dont les formes sont débloquées, et les IA d'Elo 1 000 et plus préfèrent les cartes dont les dégâts ont été augmentés. Son délai entre deux actions passe de 4-8 s (Elo 0) à 1,3-3 s (Elo 5 000 et plus). Les collections des joueurs fictifs sont enregistrées dans un fichier séparé du profil (`<profil>_league.json`).
- L'ancien comportement (niveaux alignés sur le niveau du roi du joueur) ne sert plus que de repli si la ligue est vide, et pour l'entraînement.
- **Récompenses** : seul le mode compétitif change l'Elo et donne coffre et pièces ; l'entraînement n'a ni Elo ni récompense.

## 10. Architecture prévue (Godot)
- `data/cards/` : une ressource par carte (nom, coût, rareté, type, stats de base, évolution ou héros, capacités).
- `scenes/arena/` : arène, tours, ponts, pathfinding.
- `scenes/units/` : troupes, bâtiments, sorts, projectiles.
- `scripts/core/` : élixir, deck et cycle, règles de match, résolution des dégâts.
- `scripts/ai/` : IA adverse.
- `scripts/meta/` : collection, coffres, pièces, Elo, sauvegarde.
- `ui/` : menus, combat, collection, constructeur de deck.

## 11. Plan de développement
1. Prototype d'arène : carte, tours, ponts, élixir, 1 troupe.
2. Système de cartes basé sur les données, deck, main et cycle.
3. Combat complet (ciblage, projectiles, sorts, bâtiments).
4. IA de base (3 niveaux d'entraînement).
5. Évolutions et héros (clic sur le personnage).
6. Méta-jeu : collection, niveaux, pièces, coffres 1 étoile.
7. Mode compétitif : Elo, matchmaking IA, réinitialisation.
8. Contenu : 50 puis 100 cartes, par lots de 10.
9. Habillage visuel et audio, équilibrage par simulation.

## 12. Points ouverts
- Équilibrage de saison : comment l'IA choisit concrètement ses decks selon la force des cartes (à concevoir avec l'IA).
- Classement : quand un profil fictif « finit » sa saison (règle de simulation à définir).
- Formules de stats et de coûts, probabilités des coffres : à valider par simulation.
- Le reset à 500 parties : que fait-il d'autre que remettre l'Elo à 0 ?

## Pause

Bouton « Pause » en haut à gauche pendant un match, ou touche Échap (qui annule d'abord la carte sélectionnée, puis ouvre la pause). Le match est figé (chrono, élixir, troupes, IA) et les clics sont ignorés derrière le panneau. Le panneau propose : Reprendre (ou Échap), réglage des volumes Musique et Effets, Abandonner. L'abandon demande une confirmation, puis donne une défaite : en compétitif elle compte comme une partie perdue (Elo en baisse) ; en entraînement, rien ne change.

## Ciblage des troupes

1. Une troupe qui n'est pas en train d'attaquer vise à chaque instant la troupe ennemie la plus proche d'elle (distance jusqu'au bord) parmi celles qu'elle voit, même si elle a été posée après une autre. Sinon elle va vers les tours.
2. Une troupe qui attaque déjà (troupe ou tour) continue sur sa cible, même si une autre troupe est encore plus proche, et même si une autre la frappe. Seul l'éclair ennemi la fait changer de cible.

« En train d'attaquer » veut dire : elle a commencé à frapper sa cible et celle-ci reste à portée de coup. Dès qu'il faut de nouveau marcher, la règle 1 s'applique.

Exceptions liées aux cartes : celles qui ne visent que les tours ignorent les troupes ; le Phare Sombre attire les troupes qui n'attaquent pas encore. Une troupe à distance voit au moins aussi loin qu'elle tire.

## Pseudos des joueurs fictifs

Les 5 000 joueurs de la ligue (classement et adversaires) portent des pseudos inventés dans le style de vrais joueurs en ligne (`jeu/scripts/nicknames.gd`) : prénom et chiffres, mots collés, tirets bas, « xX_..._Xx », chiffres à la place de lettres, petites phrases. La liste est fixe : un joueur garde son pseudo d'un lancement à l'autre. Pas de doublon, 16 caractères au plus.
