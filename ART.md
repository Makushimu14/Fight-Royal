# Chaîne de production des visuels

Les personnages sont modélisés et rendus avec **Blender 5.x** en ligne de commande, puis utilisés comme images dans Godot. Une carte sans illustration garde le dessin par code (`jeu/scripts/draw_lib.gd`), ce qui permet d'illustrer les cartes au fur et à mesure.

## Résultat attendu pour chaque carte
- `jeu/art/units/<id>/dir_0.png` à `dir_7.png` : la troupe vue du dessus (52 degrés), dans 8 directions d'écran (0 droite, 1 bas-droite, 2 bas, 3 bas-gauche, 4 gauche, 5 haut-gauche, 6 haut, 7 haut-droite). 160 x 160 pixels, fond transparent.
- `jeu/art/cards/<id>.png` : l'illustration de la carte (vue de trois quarts, 256 x 256 pixels, fond transparent).

## Ajouter ou modifier un personnage
1. Créer ou modifier `outils/blender/specs/<id>.json` (l'id est celui de la carte dans `jeu/data/cards`).
2. Lancer le rendu : `bash outils/blender/render_all.sh <id>` (sans argument : tous les personnages).
3. Importer les images dans Godot : `godot --headless --path jeu --import` (ou simplement ouvrir le projet dans l'éditeur).
4. Lancer les tests (`tests.md`) : ils vérifient la fiche, les images et leur chargement.
5. Committer les fiches, les images et leurs fichiers `.import`.

Blender est cherché dans `D:\SteamLibrary\steamapps\common\Blender\blender.exe` ; une autre installation se règle avec la variable `BLENDER`.

## Plateau : fond de l'arène et tours
`outils/blender/fr_props.py` rend le décor, avec les mêmes coordonnées que le jeu (un test vérifie qu'elles correspondent à `main.gd`) :
- `jeu/art/arena/background.png` : l'arène vue de dessus (herbe, rivière, deux ponts, chemins de pierre, places du roi, arbres, fleurs), 1620 x 780 pixels pour 1080 x 520 dans le jeu.
- `jeu/art/towers/<princess|king>_<blue|red>.png` : les tours bleues et rouges, et `ruins.png` pour une tour détruite.

Commande : `blender -b -P outils/blender/fr_props.py -- --what all --out jeu/art` (`--what arena` ou `--what towers` pour une partie). Si on déplace une tour, un pont ou la rivière dans `main.gd`, il faut adapter les constantes en tête de `fr_props.py` et refaire le rendu.

## Menus
- `outils/blender/fr_menu.py` rend `jeu/art/ui/menu_bg.png` (l'arène en perspective avec ses tours et quelques personnages, 1280 x 720) et `jeu/art/ui/logo.png` (logo « FIGHT ROYAL » en lettres dorées, 900 x 240). Commande : `blender -b -P outils/blender/fr_menu.py -- --what all --out jeu/art`.
- `jeu/scripts/ui_theme.gd` définit le thème d'interface (boutons bleus, bouton principal doré, panneaux sombres à bordure dorée, pastilles) et les couleurs de rareté des cartes (commune gris-bleu, rare orange, épique violet, légendaire or). Il est appliqué à tout le menu ; un bouton principal se déclare avec `theme_type_variation = "PrimaryButton"`.
- Les cartes (menu et main de match) ont un cadre de la couleur de leur rareté, avec une pastille dans les menus.

## Bâtiments et sorts
`outils/blender/fr_props.py` rend aussi les bâtiments (image du plateau `jeu/art/buildings/<id>.png`, 192 pixels, et illustration de carte) et les sorts (illustration de carte seulement, `jeu/art/cards/<id>.png`). Commandes : `--what buildings` et `--what spells`. Un sort n'a pas d'image sur le plateau : ses zones et ses effets sont dessinés par code.

## Formes spéciales : évolution (violet) et héros (jaune)
Une troupe en forme évolution est entourée d'une aura **violette**, une troupe héros d'une aura **jaune doré** ; les deux se cumulent (doré à l'extérieur, violet à l'intérieur). L'aura se compose d'un disque lumineux sous les pieds, d'un halo teinté derrière l'image, d'une légère teinte de l'image et d'étincelles qui montent. Les cartes (main de match et menus) ont un fond teinté (violet, jaune, ou moitié-moitié), un cadre lumineux, une gemme violette pour l'évolution (éteinte tant que l'évolution n'est pas prête) et une étoile dorée pour le héros. Les couleurs sont dans `ui_theme.gd` (`FORM_EVO`, `FORM_HERO`), le dessin dans `draw_lib.gd`.

## Fiche de personnage (JSON)
| Champ | Valeurs |
|---|---|
| `id` | identifiant de la carte |
| `build` | `normal`, `heavy`, `slim` (humanoïdes), `golem` ou `ghost` (fantôme couronné) |
| `head` | `helmet`, `hood`, `bare`, `hat`, `goblin` (oreilles pointues), `flame` (cheveux de flammes), `skull` (squelette), `puppet` (pantin) |
| `weapon` | `sword`, `bow`, `crossbow`, `club`, `hammer`, `dagger`, `staff`, `none` |
| `offhand` | `shield`, `none` |
| `extras` | liste parmi `plume`, `shoulder_pads`, `cape`, `quiver`, `flask`, `moss`, `scarf`, `ribs` (côtes), `strings` (fils de marionnette) |
| `skin`, `body`, `accent`, `pants`, `boots`, `hair`, `metal`, `weapon_color`, `shield_color`, `glow`, `orb`, `flame`, `moss` | couleurs `[r, g, b]` entre 0 et 1 |
| `size`, `framing` | taille du personnage et cadrage de la caméra |

Pour ajouter une forme (arme, tête, accessoire), on l'ajoute dans `outils/blender/fr_char.py` et dans les listes de `jeu/tests/unit/test_art.gd`.

## Style
Petits personnages à grosse tête, couleurs vives avec un peu d'auto-éclairage, contours noirs par coque inversée (la méthode Freestyle ne fonctionne pas en mode ligne de commande), éclairage de dessin animé (soleil chaud, remplissage froid, contre-jour). Les sprites sont dessinés dans le jeu avec une ombre et un anneau d'équipe bleu ou rouge sous les pieds.

## Cartes illustrées
Les 100 cartes ont leur illustration : 72 troupes (8 directions sur le plateau, plus la marche et l'attaque), 11 bâtiments (une image sur le plateau) et 17 sorts (illustration de carte). Les personnages sont construits sur quatre bases : humanoïde, golem, fantôme et bête à quatre pattes (`build_beast` : rat, loup, crapaud, scarabée, cavalier sur loup, avec une marche en diagonale et un coup de gueule). L'arène, les tours et les menus sont habillés aussi. Animations et sons : voir plus bas et SONS.md.

## Animations (procédurales)

Les sprites Blender sont fixes (8 directions) ; les mouvements sont simulés à l'affichage, sans nouvelle image (`jeu/scripts/anim.gd`) :

- **Marche** : vrais cycles de marche rendus par Blender (4 images par direction, `walk_<direction>_<image>.png`) : jambes qui se croisent, pied qui se lève, corps qui rebondit ; golems qui se balancent, fantômes qui flottent. L'image est choisie selon la distance parcourue (`walk_dist`, 7 px par image) pour que les pieds ne glissent pas. Une troupe sans cycle garde l'image fixe et le rebond par code.
- **Repos** : respiration discrète.
- **Attaque** : images rendues par Blender (3 par direction, `atk_<direction>_<image>.png`) : préparation (bras ou arme levés, 0,22 s avant le coup), frappe au moment des dégâts, retour. La pose dépend de l'arme : coup d'épée, de massue ou de marteau, dagues, tir à l'arc ou à l'arbalète, bâton, coup des deux bras des golems, élan des fantômes. Les golems ont de vraies jambes ; leur marteau pivote dans la main. Ces images couvrent un cadre 1,35 fois plus large à la même échelle (`ATTACK_SCALE`, identique à `ATTACK_FRAME_SCALE` de `fr_char.py`). L'élan par code reste discret.
- **Apparition** : la troupe ou le bâtiment grandit depuis les pieds avec un léger rebond (0,32 s) et soulève un peu de poussière.
- **Mort** : silhouette qui s'écrase et s'efface, plus des débris (`fx.ghost`, `fx.burst`).
- **Tours** : secousse quand elles sont touchées, grosse gerbe de débris à leur chute.
- **Menus** : fondu d'entrée de chaque écran.

La déformation est appliquée autour des pieds ; l'ombre, l'anneau d'équipe et la barre de vie ne bougent pas. Tests : `test_anim.gd`.

Régénérer la marche : `ONLY=walk bash outils/blender/render_all.sh [id ...]` (environ 7 s par troupe, 32 images). `ONLY=attack` refait les attaques (24 images par troupe) ; `ONLY=dirs` ou `ONLY=card` pour le reste. Une nouvelle troupe a donc ses 8 directions, sa carte et sa marche en une seule commande.

## Animations des sorts

Chaque sort montre les objets qu'il représente (`jeu/scripts/spell_fx.gd`) : nuage d'orage et éclairs, rocher qui tombe et éclats, pluie de flèches plantées au sol, boules de feu et flammes, nuage toxique, cristaux et flocons, horloge aux aiguilles affolées, marais qui bouillonne, tornade et débris, boucliers au-dessus des alliés protégés, rats qui bondissent d'un égout, cor de guerre et ondes sonores, fontaine et croix de soin, météore qui fond sur sa cible. La zone au sol reste dessinée, plus discrète.

Les objets sont des images rendues par Blender (`jeu/art/fx/`, commande `--what fx` de `fr_props.py`). `SpellFx.frame()` décrit l'image à un instant donné sans rien dessiner, ce qui permet de la tester. L'animation est purement visuelle : elle ne change aucune règle, dure autant que la zone du sort et se fige pendant la pause. Un nouveau sort a besoin de sa chorégraphie dans `frame()` ; le test `test_spell_fx.gd` signale un sort qui n'en a pas.

