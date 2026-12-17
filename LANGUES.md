# Langues du jeu

Le jeu existe en **français** (langue d'origine) et en **anglais**. Le choix se fait dans Réglages, ligne « Langue » ; il est sauvegardé dans `user://language.json`. Au premier lancement, la langue de Windows décide : français si Windows est en français, anglais pour toute autre langue.

## Comment ça marche

- Tous les textes du code sont écrits **en français** et passent par `tr("...")`. Le français est donc le texte de référence et s'affiche tel quel.
- L'anglais est cherché dans `jeu/i18n/en.json`, un fichier « texte français → texte anglais ». Un texte sans traduction reste en français : rien ne casse.
- `jeu/scripts/lang.gd` (autoload `Lang`) lit le fichier, l'ajoute au système de traduction de Godot, applique la langue et la sauvegarde. La langue de repli de Godot est le français (`project.godot`), sinon un texte français sans traduction s'afficherait en anglais.
- Dans une classe qui n'est pas un nœud (pas de `tr()`), on écrit `TranslationServer.translate("...")`.
- Un texte choisi à un endroit et traduit plus loin, à l'affichage (la raison de fin de partie, par exemple), est marqué `Lang.mark("...")` : il reste tel quel (le journal des parties le garde en français), mais le test de traduction le voit.
- Les noms des langues (« Français », « English ») sont écrits dans leur langue et ne sont jamais traduits.
- Les pseudos des joueurs fictifs ne sont pas traduits.
- Les documents de conception (`CONCEPTION.md`, `IA.md`, …) restent en français.

## Ajouter ou modifier un texte

1. Écrire le texte en français dans le code : `label.text = tr("Mon texte")`. Un texte avec des valeurs se traduit **avant** le formatage : `tr("Coffres (%d)") % nombre`.
2. Ajouter la ligne `"Mon texte": "My text"` dans `jeu/i18n/en.json`. Les marques de format (`%d`, `%s`, …) doivent être les mêmes des deux côtés.
3. Lancer les tests : `test_lang.gd` échoue si un `tr("...")` du code manque dans le fichier anglais, si une traduction n'est plus utilisée par le code, ou si les marques de format diffèrent.

**Limite du test :** il ne voit que les textes déjà entourés de `tr()`, `Lang.mark()` ou listés comme constantes. Un texte français oublié passe inaperçu : il faut parcourir chaque écran en anglais (captures avec `--lang=en`) et chercher les textes restés en français.

Un texte gardé dans une constante (tableau de libellés, par exemple) est traduit au moment de l'affichage (`tr(Display.LABELS[i])`) ; `test_lang.gd` (`_constant_texts`) liste ces constantes pour vérifier leur traduction.

## Captures dans une langue

```powershell
"D:/Godot/Godot_v4.7.1-stable_win64.exe" --path jeu res://scenes/menu.tscn -- --settings --lang=en --shot=reglages_en.png
```

`--lang=fr` ou `--lang=en` ne sert qu'aux captures ; les tests et les captures restent en français sans lui, et ne lisent jamais la langue sauvegardée.

## Avancement

- [x] Fondations : choix de la langue, fichier de traduction, test de complétude, écran Réglages.
- [x] Menus et écrans de jeu : menu principal, compétitif, classement, coffres, collection et deck (hors fiches de cartes), pause, affichage en match, fin de match. Restent en français jusqu'à l'étape 3 : noms des cartes, des héros et des créatures, lignes de statistiques.
- [x] Cartes : 100 noms, 87 capacités de héros, 8 créatures et capacités génériques, toutes les lignes de statistiques (virgule en français, point en anglais via `Lang.decimal`). Les noms viennent des fiches `data/cards/*.json` : le test les lit pour vérifier qu'aucun n'est sans traduction. Les noms longs rétrécissent sur les tuiles au lieu d'être coupés.
- [x] Tutoriel (9 étapes, boutons, noms de cartes cités) ; les avertissements et messages avaient été traduits avec les écrans à l'étape 2 (revue des textes restants par recherche : aucun oubli).
- [x] Finition : `LISEZMOI.txt` bilingue (français puis anglais), `EXPORT.md`, captures en anglais de tous les écrans du menu (principal, compétitif, classement, coffres, collection et fiches, réglages), du match, de la pause et du tutoriel.
