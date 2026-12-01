# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes héros seuls).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 50.4 % (50 % = aucun)
- Égalités : 1.8 % ; durée moyenne : 235 s ; matchs sans aucune tour détruite : 88.6 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.86 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 0 cartes
- Trop forte : 0 cartes
- Correcte : 99 cartes
- Trop faible : 1 cartes
- Beaucoup trop faible : 0 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 48.4 |
| sort | 17 | 50.5 |
| troupe | 72 | 50.1 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 49.6 |
| légendaire | 10 | 50.6 |
| rare | 36 | 50.2 |
| épique | 20 | 50.0 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 54.1 |
| 2 | 11 | 50.1 |
| 3 | 33 | 49.0 |
| 4 | 29 | 51.0 |
| 5 | 15 | 49.0 |
| 6 | 9 | 51.0 |
| 7 | 2 | 52.8 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Colosse de Rouille | troupe | 6 | 55.5 | 55.1 ± 1.6 % (3804) | correcte |
| 2 | Rempart Ambulant | troupe | 5 | 54.9 | 54.5 ± 1.6 % (3846) | correcte |
| 3 | Colosse de Braise | troupe | 7 | 54.6 | 54.4 ± 1.6 % (3850) | correcte |
| 4 | Garde royale | troupe | 4 | 54.5 | 54.6 ± 1.6 % (3818) | correcte |
| 5 | Baliste | bâtiment | 3 | 54.3 | 54.0 ± 1.6 % (3820) | correcte |
| 6 | Boule de Roc | sort | 2 | 54.3 | 54.1 ± 1.6 % (3836) | correcte |
| 7 | Assassin de l'Ombre | troupe | 3 | 54.2 | 53.7 ± 1.6 % (3844) | correcte |
| 8 | Légion d'os | troupe | 1 | 54.1 | 53.0 ± 1.6 % (3808) | correcte |
| 9 | Lame Fantôme | troupe | 4 | 54.0 | 54.1 ± 1.6 % (3844) | correcte |
| 10 | Dresseur de Bêtes | troupe | 4 | 54.0 | 53.5 ± 1.6 % (3840) | correcte |
| 11 | Gladiateur au Trident | troupe | 4 | 53.7 | 53.5 ± 1.6 % (3872) | correcte |
| 12 | Harponneuse | troupe | 4 | 53.6 | 53.0 ± 1.6 % (3828) | correcte |
| 13 | Arbalétrier | troupe | 4 | 53.5 | 53.5 ± 1.6 % (3820) | correcte |
| 14 | Golem d'Orage | troupe | 6 | 53.4 | 53.0 ± 1.6 % (3828) | correcte |
| 15 | Lancier de Choc | troupe | 4 | 53.3 | 53.0 ± 1.6 % (3822) | correcte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Moine des Vents | troupe | 3 | 43.0 | 43.2 ± 1.6 % (3854) | trop faible |
| 99 | Tambour de Guerre | troupe | 2 | 44.2 | 44.3 ± 1.6 % (3832) | correcte |
| 98 | Géant de Glace | troupe | 6 | 44.2 | 44.3 ± 1.6 % (3820) | correcte |
| 97 | Apicultrice | troupe | 3 | 44.2 | 44.4 ± 1.6 % (3840) | correcte |
| 96 | Reine des Abeilles | troupe | 5 | 44.4 | 44.8 ± 1.6 % (3882) | correcte |
| 95 | Hiver Éternel | sort | 5 | 44.4 | 44.7 ± 1.6 % (3852) | correcte |
| 94 | Porte-Bannière | troupe | 3 | 44.5 | 45.1 ± 1.6 % (3878) | correcte |
| 93 | Caserne | bâtiment | 5 | 44.6 | 44.6 ± 1.6 % (3834) | correcte |
| 92 | Miliciens | troupe | 3 | 44.6 | 45.1 ± 1.6 % (3856) | correcte |
| 91 | Archère du Givre | troupe | 3 | 44.9 | 45.0 ± 1.6 % (3880) | correcte |
| 90 | Invasion de Rats | sort | 3 | 45.0 | 45.3 ± 1.6 % (3824) | correcte |
| 89 | Nid de ronces | bâtiment | 3 | 45.1 | 45.0 ± 1.6 % (3830) | correcte |
| 88 | Nécromancienne | troupe | 5 | 45.2 | 44.8 ± 1.6 % (3858) | correcte |
| 87 | Autel des Âmes | bâtiment | 5 | 45.8 | 46.1 ± 1.6 % (3822) | correcte |
| 86 | Crapaud Géant | troupe | 3 | 46.1 | 46.8 ± 1.6 % (3864) | correcte |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Colosse de Rouille | troupe | 6 | 55.5 | 55.1 ± 1.6 % (3804) | correcte |
| 2 | Rempart Ambulant | troupe | 5 | 54.9 | 54.5 ± 1.6 % (3846) | correcte |
| 3 | Colosse de Braise | troupe | 7 | 54.6 | 54.4 ± 1.6 % (3850) | correcte |
| 4 | Garde royale | troupe | 4 | 54.5 | 54.6 ± 1.6 % (3818) | correcte |
| 5 | Baliste | bâtiment | 3 | 54.3 | 54.0 ± 1.6 % (3820) | correcte |
| 6 | Boule de Roc | sort | 2 | 54.3 | 54.1 ± 1.6 % (3836) | correcte |
| 7 | Assassin de l'Ombre | troupe | 3 | 54.2 | 53.7 ± 1.6 % (3844) | correcte |
| 8 | Légion d'os | troupe | 1 | 54.1 | 53.0 ± 1.6 % (3808) | correcte |
| 9 | Lame Fantôme | troupe | 4 | 54.0 | 54.1 ± 1.6 % (3844) | correcte |
| 10 | Dresseur de Bêtes | troupe | 4 | 54.0 | 53.5 ± 1.6 % (3840) | correcte |
| 11 | Gladiateur au Trident | troupe | 4 | 53.7 | 53.5 ± 1.6 % (3872) | correcte |
| 12 | Harponneuse | troupe | 4 | 53.6 | 53.0 ± 1.6 % (3828) | correcte |
| 13 | Arbalétrier | troupe | 4 | 53.5 | 53.5 ± 1.6 % (3820) | correcte |
| 14 | Golem d'Orage | troupe | 6 | 53.4 | 53.0 ± 1.6 % (3828) | correcte |
| 15 | Lancier de Choc | troupe | 4 | 53.3 | 53.0 ± 1.6 % (3822) | correcte |
| 16 | Samouraï | troupe | 4 | 53.3 | 53.2 ± 1.6 % (3834) | correcte |
| 17 | Vampire des Brumes | troupe | 4 | 53.3 | 53.2 ± 1.6 % (3826) | correcte |
| 18 | Éclair en Chaîne | sort | 3 | 53.3 | 52.8 ± 1.6 % (3848) | correcte |
| 19 | Maraudeur | troupe | 3 | 53.2 | 52.7 ± 1.6 % (3842) | correcte |
| 20 | Égide | sort | 3 | 53.2 | 52.9 ± 1.6 % (3864) | correcte |
| 21 | Météore | sort | 5 | 53.1 | 52.5 ± 1.6 % (3846) | correcte |
| 22 | Tueur de Colosses | troupe | 5 | 53.0 | 53.6 ± 1.6 % (3862) | correcte |
| 23 | Chevaucheur de Foudre | troupe | 4 | 53.0 | 53.1 ± 1.6 % (3834) | correcte |
| 24 | Tour de Givre | bâtiment | 4 | 52.9 | 52.5 ± 1.6 % (3844) | correcte |
| 25 | Meute frénétique | troupe | 2 | 52.7 | 52.7 ± 1.6 % (3882) | correcte |
| 26 | Cri des Anciens | sort | 2 | 52.6 | 52.4 ± 1.6 % (3844) | correcte |
| 27 | Artilleur Nain | troupe | 5 | 52.6 | 52.5 ± 1.6 % (3866) | correcte |
| 28 | Gel Soudain | sort | 2 | 52.5 | 52.9 ± 1.6 % (3838) | correcte |
| 29 | Chevalier Maudit | troupe | 6 | 52.5 | 52.5 ± 1.6 % (3848) | correcte |
| 30 | Nuage Toxique | sort | 3 | 52.4 | 51.9 ± 1.6 % (3874) | correcte |
| 31 | Tisseuse d'Éclairs | troupe | 4 | 52.3 | 52.1 ± 1.6 % (3844) | correcte |
| 32 | Cavalier Loup | troupe | 4 | 52.3 | 51.9 ± 1.6 % (3836) | correcte |
| 33 | Volée de Flèches | sort | 3 | 52.2 | 52.1 ± 1.6 % (3838) | correcte |
| 34 | Scarabée Cuirassé | troupe | 3 | 52.1 | 51.8 ± 1.6 % (3876) | correcte |
| 35 | Soigneuse de Clairière | troupe | 3 | 52.1 | 51.6 ± 1.6 % (3820) | correcte |
| 36 | Porte-Brasier | troupe | 4 | 52.0 | 52.0 ± 1.6 % (3838) | correcte |
| 37 | Piquier | troupe | 2 | 51.9 | 52.4 ± 1.6 % (3806) | correcte |
| 38 | Mage des Cendres | troupe | 5 | 51.7 | 51.4 ± 1.6 % (3842) | correcte |
| 39 | Titan de Lave | troupe | 6 | 51.6 | 51.6 ± 1.6 % (3834) | correcte |
| 40 | Chevalier-Dragon | troupe | 6 | 51.6 | 52.1 ± 1.6 % (3830) | correcte |
| 41 | Paladin de l'Aube | troupe | 6 | 51.4 | 51.4 ± 1.6 % (3834) | correcte |
| 42 | Sentinelle | troupe | 3 | 51.4 | 51.1 ± 1.6 % (3812) | correcte |
| 43 | Sapeurs | troupe | 3 | 51.1 | 51.1 ± 1.6 % (3816) | correcte |
| 44 | Tour à Flèches | bâtiment | 4 | 51.1 | 50.9 ± 1.6 % (3848) | correcte |
| 45 | Coup de Tonnerre | sort | 4 | 51.0 | 51.1 ± 1.6 % (3852) | correcte |
| 46 | Roi Fantôme | troupe | 5 | 51.0 | 50.9 ± 1.6 % (3812) | correcte |
| 47 | Colosse Ancien | troupe | 7 | 50.9 | 50.8 ± 1.6 % (3834) | correcte |
| 48 | Brute | troupe | 4 | 50.8 | 50.5 ± 1.6 % (3824) | correcte |
| 49 | Impératrice des Glaces | troupe | 6 | 50.5 | 50.5 ± 1.6 % (3828) | correcte |
| 50 | Tireurs jumeaux | troupe | 3 | 50.5 | 50.5 ± 1.6 % (3828) | correcte |
| 51 | Pluie de braises | sort | 4 | 50.4 | 50.3 ± 1.6 % (3864) | correcte |
| 52 | Archer Fantôme | troupe | 4 | 50.3 | 50.3 ± 1.6 % (3820) | correcte |
| 53 | Épouvantail | troupe | 3 | 50.3 | 50.3 ± 1.6 % (3848) | correcte |
| 54 | Lanceur de Haches | troupe | 3 | 50.1 | 50.6 ± 1.6 % (3854) | correcte |
| 55 | Frondeur | troupe | 2 | 50.0 | 50.0 ± 1.6 % (3848) | correcte |
| 56 | Tornade | sort | 3 | 49.9 | 50.1 ± 1.6 % (3862) | correcte |
| 57 | Tempête d'Éclairs | sort | 5 | 49.8 | 50.1 ± 1.6 % (3852) | correcte |
| 58 | Lutins Voltigeurs | troupe | 3 | 49.7 | 49.8 ± 1.6 % (3788) | correcte |
| 59 | Gardien de Mousse | troupe | 3 | 49.5 | 49.7 ± 1.6 % (3828) | correcte |
| 60 | Le Faucheur | troupe | 5 | 49.4 | 49.4 ± 1.6 % (3842) | correcte |
| 61 | Alchimiste | troupe | 4 | 49.2 | 49.4 ± 1.6 % (3844) | correcte |
| 62 | Faucheuse des Marais | troupe | 4 | 49.1 | 49.2 ± 1.6 % (3800) | correcte |
| 63 | Arcaniste | troupe | 5 | 48.9 | 49.2 ± 1.6 % (3864) | correcte |
| 64 | Puits Maudit | bâtiment | 4 | 48.9 | 49.0 ± 1.6 % (3822) | correcte |
| 65 | Berserker Nordique | troupe | 3 | 48.7 | 48.4 ± 1.6 % (3850) | correcte |
| 66 | Source de Vie | sort | 3 | 48.6 | 48.8 ± 1.6 % (3844) | correcte |
| 67 | Marais Gluant | sort | 2 | 48.4 | 47.8 ± 1.6 % (3836) | correcte |
| 68 | Forgeron Vagabond | troupe | 3 | 48.4 | 48.9 ± 1.6 % (3834) | correcte |
| 69 | Braisillon | troupe | 2 | 48.3 | 48.6 ± 1.6 % (3874) | correcte |
| 70 | Nuée de Rats | troupe | 2 | 48.2 | 48.4 ± 1.6 % (3838) | correcte |
| 71 | Gardien du Temps | troupe | 4 | 48.2 | 48.5 ± 1.6 % (3830) | correcte |
| 72 | Arbre-Monde | bâtiment | 6 | 47.9 | 47.8 ± 1.6 % (3842) | correcte |
| 73 | Phare Sombre | bâtiment | 3 | 47.7 | 48.0 ± 1.6 % (3866) | correcte |
| 74 | Vague Temporelle | sort | 4 | 47.6 | 48.2 ± 1.6 % (3858) | correcte |
| 75 | Pantin Écho | troupe | 3 | 47.6 | 47.6 ± 1.6 % (3828) | correcte |
| 76 | Meute de Loups | troupe | 4 | 47.5 | 48.0 ± 1.6 % (3818) | correcte |
| 77 | Totem Gardien | bâtiment | 4 | 47.4 | 47.3 ± 1.6 % (3852) | correcte |
| 78 | Torcheur | troupe | 2 | 47.3 | 47.5 ± 1.6 % (3834) | correcte |
| 79 | Cryomancien | troupe | 4 | 47.3 | 47.5 ± 1.6 % (3842) | correcte |
| 80 | Bûcheron | troupe | 3 | 47.2 | 47.6 ± 1.6 % (3818) | correcte |
| 81 | Chamane d'Orage | troupe | 4 | 47.0 | 47.5 ± 1.6 % (3838) | correcte |
| 82 | Danseuse des Lames | troupe | 3 | 46.8 | 46.7 ± 1.6 % (3840) | correcte |
| 83 | Titan de pierre | troupe | 5 | 46.6 | 46.6 ± 1.6 % (3838) | correcte |
| 84 | Duelliste | troupe | 3 | 46.4 | 46.7 ± 1.6 % (3846) | correcte |
| 85 | Bobine d'Orage | bâtiment | 4 | 46.3 | 46.4 ± 1.6 % (3828) | correcte |
| 86 | Crapaud Géant | troupe | 3 | 46.1 | 46.8 ± 1.6 % (3864) | correcte |
| 87 | Autel des Âmes | bâtiment | 5 | 45.8 | 46.1 ± 1.6 % (3822) | correcte |
| 88 | Nécromancienne | troupe | 5 | 45.2 | 44.8 ± 1.6 % (3858) | correcte |
| 89 | Nid de ronces | bâtiment | 3 | 45.1 | 45.0 ± 1.6 % (3830) | correcte |
| 90 | Invasion de Rats | sort | 3 | 45.0 | 45.3 ± 1.6 % (3824) | correcte |
| 91 | Archère du Givre | troupe | 3 | 44.9 | 45.0 ± 1.6 % (3880) | correcte |
| 92 | Miliciens | troupe | 3 | 44.6 | 45.1 ± 1.6 % (3856) | correcte |
| 93 | Caserne | bâtiment | 5 | 44.6 | 44.6 ± 1.6 % (3834) | correcte |
| 94 | Porte-Bannière | troupe | 3 | 44.5 | 45.1 ± 1.6 % (3878) | correcte |
| 95 | Hiver Éternel | sort | 5 | 44.4 | 44.7 ± 1.6 % (3852) | correcte |
| 96 | Reine des Abeilles | troupe | 5 | 44.4 | 44.8 ± 1.6 % (3882) | correcte |
| 97 | Apicultrice | troupe | 3 | 44.2 | 44.4 ± 1.6 % (3840) | correcte |
| 98 | Géant de Glace | troupe | 6 | 44.2 | 44.3 ± 1.6 % (3820) | correcte |
| 99 | Tambour de Guerre | troupe | 2 | 44.2 | 44.3 ± 1.6 % (3832) | correcte |
| 100 | Moine des Vents | troupe | 3 | 43.0 | 43.2 ± 1.6 % (3854) | trop faible |
