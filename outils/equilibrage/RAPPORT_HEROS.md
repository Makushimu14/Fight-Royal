# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes héros seuls).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 49.9 % (50 % = aucun)
- Égalités : 1.1 % ; durée moyenne : 235 s ; matchs sans aucune tour détruite : 89.4 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.86 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 0 cartes
- Trop forte : 3 cartes
- Correcte : 97 cartes
- Trop faible : 0 cartes
- Beaucoup trop faible : 0 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 48.4 |
| sort | 17 | 48.6 |
| troupe | 72 | 50.6 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 50.0 |
| légendaire | 10 | 50.6 |
| rare | 36 | 50.0 |
| épique | 20 | 49.7 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 55.8 |
| 2 | 11 | 50.8 |
| 3 | 33 | 49.7 |
| 4 | 29 | 50.2 |
| 5 | 15 | 48.6 |
| 6 | 9 | 50.6 |
| 7 | 2 | 52.5 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Chevaucheur de Foudre | troupe | 4 | 58.1 | 58.3 ± 1.6 % (3834) | trop forte |
| 2 | Lame Fantôme | troupe | 4 | 56.5 | 56.5 ± 1.6 % (3844) | trop forte |
| 3 | Colosse de Rouille | troupe | 6 | 56.1 | 56.1 ± 1.6 % (3804) | trop forte |
| 4 | Colosse de Braise | troupe | 7 | 56.0 | 55.6 ± 1.6 % (3850) | correcte |
| 5 | Maraudeur | troupe | 3 | 55.9 | 55.5 ± 1.6 % (3842) | correcte |
| 6 | Légion d'os | troupe | 1 | 55.8 | 54.8 ± 1.6 % (3808) | correcte |
| 7 | Nuée de Rats | troupe | 2 | 55.3 | 55.1 ± 1.6 % (3838) | correcte |
| 8 | Dresseur de Bêtes | troupe | 4 | 55.2 | 54.6 ± 1.6 % (3840) | correcte |
| 9 | Meute frénétique | troupe | 2 | 55.0 | 54.7 ± 1.6 % (3882) | correcte |
| 10 | Samouraï | troupe | 4 | 54.6 | 54.8 ± 1.6 % (3834) | correcte |
| 11 | Lutins Voltigeurs | troupe | 3 | 54.4 | 54.5 ± 1.6 % (3788) | correcte |
| 12 | Sapeurs | troupe | 3 | 54.2 | 53.9 ± 1.6 % (3816) | correcte |
| 13 | Gladiateur au Trident | troupe | 4 | 53.9 | 53.2 ± 1.6 % (3872) | correcte |
| 14 | Scarabée Cuirassé | troupe | 3 | 53.8 | 53.3 ± 1.6 % (3876) | correcte |
| 15 | Tueur de Colosses | troupe | 5 | 53.8 | 54.0 ± 1.6 % (3862) | correcte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Archère du Givre | troupe | 3 | 44.7 | 45.2 ± 1.6 % (3880) | correcte |
| 99 | Bobine d'Orage | bâtiment | 4 | 44.9 | 44.8 ± 1.6 % (3828) | correcte |
| 98 | Hiver Éternel | sort | 5 | 45.0 | 45.3 ± 1.6 % (3852) | correcte |
| 97 | Marais Gluant | sort | 2 | 45.0 | 44.6 ± 1.6 % (3836) | correcte |
| 96 | Porte-Bannière | troupe | 3 | 45.1 | 45.7 ± 1.6 % (3878) | correcte |
| 95 | Phare Sombre | bâtiment | 3 | 45.1 | 45.5 ± 1.6 % (3866) | correcte |
| 94 | Tambour de Guerre | troupe | 2 | 45.1 | 45.3 ± 1.6 % (3832) | correcte |
| 93 | Nécromancienne | troupe | 5 | 45.4 | 45.4 ± 1.6 % (3858) | correcte |
| 92 | Arcaniste | troupe | 5 | 45.7 | 45.9 ± 1.6 % (3864) | correcte |
| 91 | Titan de pierre | troupe | 5 | 45.7 | 46.0 ± 1.6 % (3838) | correcte |
| 90 | Forgeron Vagabond | troupe | 3 | 45.7 | 46.4 ± 1.6 % (3834) | correcte |
| 89 | Puits Maudit | bâtiment | 4 | 45.8 | 45.9 ± 1.6 % (3822) | correcte |
| 88 | Géant de Glace | troupe | 6 | 45.9 | 45.8 ± 1.6 % (3820) | correcte |
| 87 | Gardien du Temps | troupe | 4 | 46.2 | 46.9 ± 1.6 % (3830) | correcte |
| 86 | Harponneuse | troupe | 4 | 46.5 | 46.3 ± 1.6 % (3828) | correcte |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Chevaucheur de Foudre | troupe | 4 | 58.1 | 58.3 ± 1.6 % (3834) | trop forte |
| 2 | Lame Fantôme | troupe | 4 | 56.5 | 56.5 ± 1.6 % (3844) | trop forte |
| 3 | Colosse de Rouille | troupe | 6 | 56.1 | 56.1 ± 1.6 % (3804) | trop forte |
| 4 | Colosse de Braise | troupe | 7 | 56.0 | 55.6 ± 1.6 % (3850) | correcte |
| 5 | Maraudeur | troupe | 3 | 55.9 | 55.5 ± 1.6 % (3842) | correcte |
| 6 | Légion d'os | troupe | 1 | 55.8 | 54.8 ± 1.6 % (3808) | correcte |
| 7 | Nuée de Rats | troupe | 2 | 55.3 | 55.1 ± 1.6 % (3838) | correcte |
| 8 | Dresseur de Bêtes | troupe | 4 | 55.2 | 54.6 ± 1.6 % (3840) | correcte |
| 9 | Meute frénétique | troupe | 2 | 55.0 | 54.7 ± 1.6 % (3882) | correcte |
| 10 | Samouraï | troupe | 4 | 54.6 | 54.8 ± 1.6 % (3834) | correcte |
| 11 | Lutins Voltigeurs | troupe | 3 | 54.4 | 54.5 ± 1.6 % (3788) | correcte |
| 12 | Sapeurs | troupe | 3 | 54.2 | 53.9 ± 1.6 % (3816) | correcte |
| 13 | Gladiateur au Trident | troupe | 4 | 53.9 | 53.2 ± 1.6 % (3872) | correcte |
| 14 | Scarabée Cuirassé | troupe | 3 | 53.8 | 53.3 ± 1.6 % (3876) | correcte |
| 15 | Tueur de Colosses | troupe | 5 | 53.8 | 54.0 ± 1.6 % (3862) | correcte |
| 16 | Lancier de Choc | troupe | 4 | 53.6 | 53.6 ± 1.6 % (3822) | correcte |
| 17 | Assassin de l'Ombre | troupe | 3 | 53.5 | 53.1 ± 1.6 % (3844) | correcte |
| 18 | Boule de Roc | sort | 2 | 53.4 | 53.3 ± 1.6 % (3836) | correcte |
| 19 | Braisillon | troupe | 2 | 53.2 | 53.4 ± 1.6 % (3874) | correcte |
| 20 | Baliste | bâtiment | 3 | 53.1 | 53.0 ± 1.6 % (3820) | correcte |
| 21 | Paladin de l'Aube | troupe | 6 | 53.1 | 52.7 ± 1.6 % (3834) | correcte |
| 22 | Piquier | troupe | 2 | 53.0 | 53.4 ± 1.6 % (3806) | correcte |
| 23 | Chevalier Maudit | troupe | 6 | 52.8 | 52.7 ± 1.6 % (3848) | correcte |
| 24 | Garde royale | troupe | 4 | 52.6 | 53.0 ± 1.6 % (3818) | correcte |
| 25 | Rempart Ambulant | troupe | 5 | 52.5 | 52.5 ± 1.6 % (3846) | correcte |
| 26 | Nid de ronces | bâtiment | 3 | 52.4 | 52.0 ± 1.6 % (3830) | correcte |
| 27 | Vampire des Brumes | troupe | 4 | 52.4 | 52.2 ± 1.6 % (3826) | correcte |
| 28 | Meute de Loups | troupe | 4 | 52.2 | 52.5 ± 1.6 % (3818) | correcte |
| 29 | Tisseuse d'Éclairs | troupe | 4 | 52.1 | 51.8 ± 1.6 % (3844) | correcte |
| 30 | Golem d'Orage | troupe | 6 | 51.9 | 51.6 ± 1.6 % (3828) | correcte |
| 31 | Sentinelle | troupe | 3 | 51.8 | 51.8 ± 1.6 % (3812) | correcte |
| 32 | Cavalier Loup | troupe | 4 | 51.7 | 51.6 ± 1.6 % (3836) | correcte |
| 33 | Tour de Givre | bâtiment | 4 | 51.5 | 51.1 ± 1.6 % (3844) | correcte |
| 34 | Frondeur | troupe | 2 | 51.2 | 51.0 ± 1.6 % (3848) | correcte |
| 35 | Torcheur | troupe | 2 | 51.0 | 51.2 ± 1.6 % (3834) | correcte |
| 36 | Chevalier-Dragon | troupe | 6 | 51.0 | 51.3 ± 1.6 % (3830) | correcte |
| 37 | Pantin Écho | troupe | 3 | 51.0 | 50.9 ± 1.6 % (3828) | correcte |
| 38 | Porte-Brasier | troupe | 4 | 50.9 | 50.9 ± 1.6 % (3838) | correcte |
| 39 | Le Faucheur | troupe | 5 | 50.7 | 50.7 ± 1.6 % (3842) | correcte |
| 40 | Roi Fantôme | troupe | 5 | 50.7 | 50.7 ± 1.6 % (3812) | correcte |
| 41 | Soigneuse de Clairière | troupe | 3 | 50.5 | 50.4 ± 1.6 % (3820) | correcte |
| 42 | Épouvantail | troupe | 3 | 50.2 | 50.1 ± 1.6 % (3848) | correcte |
| 43 | Tireurs jumeaux | troupe | 3 | 50.0 | 49.9 ± 1.6 % (3828) | correcte |
| 44 | Volée de Flèches | sort | 3 | 50.0 | 50.1 ± 1.6 % (3838) | correcte |
| 45 | Duelliste | troupe | 3 | 49.9 | 49.8 ± 1.6 % (3846) | correcte |
| 46 | Arbalétrier | troupe | 4 | 49.9 | 49.8 ± 1.6 % (3820) | correcte |
| 47 | Météore | sort | 5 | 49.9 | 49.6 ± 1.6 % (3846) | correcte |
| 48 | Lanceur de Haches | troupe | 3 | 49.9 | 50.4 ± 1.6 % (3854) | correcte |
| 49 | Égide | sort | 3 | 49.9 | 49.6 ± 1.6 % (3864) | correcte |
| 50 | Pluie de braises | sort | 4 | 49.8 | 49.4 ± 1.6 % (3864) | correcte |
| 51 | Nuage Toxique | sort | 3 | 49.8 | 49.6 ± 1.6 % (3874) | correcte |
| 52 | Alchimiste | troupe | 4 | 49.6 | 49.6 ± 1.6 % (3844) | correcte |
| 53 | Titan de Lave | troupe | 6 | 49.5 | 49.5 ± 1.6 % (3834) | correcte |
| 54 | Invasion de Rats | sort | 3 | 49.4 | 49.6 ± 1.6 % (3824) | correcte |
| 55 | Tour à Flèches | bâtiment | 4 | 49.3 | 49.5 ± 1.6 % (3848) | correcte |
| 56 | Mage des Cendres | troupe | 5 | 49.3 | 49.0 ± 1.6 % (3842) | correcte |
| 57 | Éclair en Chaîne | sort | 3 | 49.2 | 49.0 ± 1.6 % (3848) | correcte |
| 58 | Colosse Ancien | troupe | 7 | 49.1 | 49.1 ± 1.6 % (3834) | correcte |
| 59 | Brute | troupe | 4 | 49.0 | 48.6 ± 1.6 % (3824) | correcte |
| 60 | Gardien de Mousse | troupe | 3 | 48.8 | 49.0 ± 1.6 % (3828) | correcte |
| 61 | Tornade | sort | 3 | 48.7 | 49.1 ± 1.6 % (3862) | correcte |
| 62 | Danseuse des Lames | troupe | 3 | 48.7 | 48.5 ± 1.6 % (3840) | correcte |
| 63 | Cri des Anciens | sort | 2 | 48.7 | 48.7 ± 1.6 % (3844) | correcte |
| 64 | Arbre-Monde | bâtiment | 6 | 48.6 | 48.3 ± 1.6 % (3842) | correcte |
| 65 | Berserker Nordique | troupe | 3 | 48.5 | 48.6 ± 1.6 % (3850) | correcte |
| 66 | Reine des Abeilles | troupe | 5 | 48.4 | 48.4 ± 1.6 % (3882) | correcte |
| 67 | Tempête d'Éclairs | sort | 5 | 48.2 | 48.5 ± 1.6 % (3852) | correcte |
| 68 | Archer Fantôme | troupe | 4 | 48.2 | 48.4 ± 1.6 % (3820) | correcte |
| 69 | Moine des Vents | troupe | 3 | 48.2 | 48.2 ± 1.6 % (3854) | correcte |
| 70 | Caserne | bâtiment | 5 | 48.1 | 48.3 ± 1.6 % (3834) | correcte |
| 71 | Artilleur Nain | troupe | 5 | 48.0 | 48.1 ± 1.6 % (3866) | correcte |
| 72 | Gel Soudain | sort | 2 | 47.8 | 48.1 ± 1.6 % (3838) | correcte |
| 73 | Cryomancien | troupe | 4 | 47.8 | 47.9 ± 1.6 % (3842) | correcte |
| 74 | Source de Vie | sort | 3 | 47.7 | 47.8 ± 1.6 % (3844) | correcte |
| 75 | Bûcheron | troupe | 3 | 47.7 | 48.0 ± 1.6 % (3818) | correcte |
| 76 | Coup de Tonnerre | sort | 4 | 47.6 | 47.7 ± 1.6 % (3852) | correcte |
| 77 | Crapaud Géant | troupe | 3 | 47.3 | 47.7 ± 1.6 % (3864) | correcte |
| 78 | Apicultrice | troupe | 3 | 47.3 | 47.2 ± 1.6 % (3840) | correcte |
| 79 | Autel des Âmes | bâtiment | 5 | 47.2 | 47.0 ± 1.6 % (3822) | correcte |
| 80 | Impératrice des Glaces | troupe | 6 | 47.1 | 47.4 ± 1.6 % (3828) | correcte |
| 81 | Faucheuse des Marais | troupe | 4 | 46.9 | 46.9 ± 1.6 % (3800) | correcte |
| 82 | Totem Gardien | bâtiment | 4 | 46.8 | 46.9 ± 1.6 % (3852) | correcte |
| 83 | Miliciens | troupe | 3 | 46.8 | 46.9 ± 1.6 % (3856) | correcte |
| 84 | Chamane d'Orage | troupe | 4 | 46.7 | 47.0 ± 1.6 % (3838) | correcte |
| 85 | Vague Temporelle | sort | 4 | 46.6 | 47.3 ± 1.6 % (3858) | correcte |
| 86 | Harponneuse | troupe | 4 | 46.5 | 46.3 ± 1.6 % (3828) | correcte |
| 87 | Gardien du Temps | troupe | 4 | 46.2 | 46.9 ± 1.6 % (3830) | correcte |
| 88 | Géant de Glace | troupe | 6 | 45.9 | 45.8 ± 1.6 % (3820) | correcte |
| 89 | Puits Maudit | bâtiment | 4 | 45.8 | 45.9 ± 1.6 % (3822) | correcte |
| 90 | Forgeron Vagabond | troupe | 3 | 45.7 | 46.4 ± 1.6 % (3834) | correcte |
| 91 | Titan de pierre | troupe | 5 | 45.7 | 46.0 ± 1.6 % (3838) | correcte |
| 92 | Arcaniste | troupe | 5 | 45.7 | 45.9 ± 1.6 % (3864) | correcte |
| 93 | Nécromancienne | troupe | 5 | 45.4 | 45.4 ± 1.6 % (3858) | correcte |
| 94 | Tambour de Guerre | troupe | 2 | 45.1 | 45.3 ± 1.6 % (3832) | correcte |
| 95 | Phare Sombre | bâtiment | 3 | 45.1 | 45.5 ± 1.6 % (3866) | correcte |
| 96 | Porte-Bannière | troupe | 3 | 45.1 | 45.7 ± 1.6 % (3878) | correcte |
| 97 | Marais Gluant | sort | 2 | 45.0 | 44.6 ± 1.6 % (3836) | correcte |
| 98 | Hiver Éternel | sort | 5 | 45.0 | 45.3 ± 1.6 % (3852) | correcte |
| 99 | Bobine d'Orage | bâtiment | 4 | 44.9 | 44.8 ± 1.6 % (3828) | correcte |
| 100 | Archère du Givre | troupe | 3 | 44.7 | 45.2 ± 1.6 % (3880) | correcte |
