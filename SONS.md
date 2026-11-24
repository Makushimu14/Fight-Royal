# Sons et musique

Tout est synthétisé par code au lancement (`jeu/scripts/sfx.gd`, autoload `Sfx`) : aucun fichier audio, donc aucun droit à gérer et rien à embarquer dans l'export.

## Effets (17)

`click`, `deploy` (pose d'une carte), `hit` (corps à corps), `shoot` (troupe à distance), `tower_shoot`, `die`, `tower_fall`, `spell`, `bolt` (éclair en chaîne), `hero`, `evo`, `win`, `lose`, `draw`, `chest`, `upgrade`, `error` (élixir insuffisant).

- Un même son ne se rejoue pas avant 50 ms (mêlées), hauteur légèrement variable à chaque lecture, 14 voix simultanées.
- Sans carte son (mode headless, tests, autotest), `Sfx.enabled` est faux : rien n'est joué, mais la synthèse reste testable.

## Musique

Deux boucles composées par code (La mineur, progression Am-F-C-G sur 8 mesures) : `menu` (84 bpm, nappes et arpège doux) et `battle` (132 bpm, basse, grosse caisse, mélodie pentatonique). Elles sont composées dans un fil d'exécution pour ne pas figer le menu ; la musique démarre dès qu'elle est prête.

## Réglages

Menu principal → Réglages : curseurs Musique et Effets (0 à 100 %), via deux bus audio « Musique » et « Effets ». Sauvegardés dans `user://settings.json` (séparé du profil).

## Pour modifier

Ajouter un son : une entrée dans `SOUND_DB` (volume en dB) et un cas dans `_synth`. Les tests (`test_sfx.gd`) vérifient automatiquement que chaque son est audible, sans écrêtage et de moins de 2 s.
