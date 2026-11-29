# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes non).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 50.0 % (50 % = aucun)
- Égalités : 2.2 % ; durée moyenne : 237 s ; matchs sans aucune tour détruite : 90.6 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.85 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 0 cartes
- Trop forte : 0 cartes
- Correcte : 100 cartes
- Trop faible : 0 cartes
- Beaucoup trop faible : 0 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 47.9 |
| sort | 17 | 50.3 |
| troupe | 72 | 50.3 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 50.3 |
| légendaire | 10 | 50.2 |
| rare | 36 | 49.7 |
| épique | 20 | 50.0 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 55.2 |
| 2 | 11 | 50.6 |
| 3 | 33 | 49.3 |
| 4 | 29 | 50.9 |
| 5 | 15 | 48.8 |
| 6 | 9 | 50.3 |
| 7 | 2 | 50.9 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Harponneuse | troupe | 4 | 55.9 | 55.2 ± 1.6 % (3828) | correcte |
| 2 | Boule de Roc | sort | 2 | 55.3 | 55.2 ± 1.6 % (3836) | correcte |
| 3 | Légion d'os | troupe | 1 | 55.2 | 54.2 ± 1.6 % (3808) | correcte |
| 4 | Baliste | bâtiment | 3 | 55.1 | 54.6 ± 1.6 % (3820) | correcte |
| 5 | Lame Fantôme | troupe | 4 | 55.0 | 54.8 ± 1.6 % (3844) | correcte |
| 6 | Meute frénétique | troupe | 2 | 55.0 | 55.0 ± 1.6 % (3882) | correcte |
| 7 | Dresseur de Bêtes | troupe | 4 | 54.8 | 54.4 ± 1.6 % (3840) | correcte |
| 8 | Cri des Anciens | sort | 2 | 54.8 | 54.3 ± 1.6 % (3844) | correcte |
| 9 | Mage des Cendres | troupe | 5 | 54.7 | 54.4 ± 1.6 % (3842) | correcte |
| 10 | Colosse de Braise | troupe | 7 | 54.7 | 54.6 ± 1.6 % (3850) | correcte |
| 11 | Cavalier Loup | troupe | 4 | 53.9 | 53.5 ± 1.6 % (3836) | correcte |
| 12 | Maraudeur | troupe | 3 | 53.8 | 53.5 ± 1.6 % (3842) | correcte |
| 13 | Artilleur Nain | troupe | 5 | 53.6 | 53.3 ± 1.6 % (3866) | correcte |
| 14 | Chevalier-Dragon | troupe | 6 | 53.6 | 53.7 ± 1.6 % (3830) | correcte |
| 15 | Sapeurs | troupe | 3 | 53.6 | 53.5 ± 1.6 % (3816) | correcte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Porte-Bannière | troupe | 3 | 44.4 | 44.8 ± 1.6 % (3878) | correcte |
| 99 | Tambour de Guerre | troupe | 2 | 44.5 | 44.9 ± 1.6 % (3832) | correcte |
| 98 | Géant de Glace | troupe | 6 | 44.7 | 45.0 ± 1.6 % (3820) | correcte |
| 97 | Nid de ronces | bâtiment | 3 | 45.0 | 44.7 ± 1.6 % (3830) | correcte |
| 96 | Nécromancienne | troupe | 5 | 45.2 | 44.9 ± 1.6 % (3858) | correcte |
| 95 | Pantin Écho | troupe | 3 | 45.2 | 45.4 ± 1.6 % (3828) | correcte |
| 94 | Totem Gardien | bâtiment | 4 | 45.3 | 45.7 ± 1.6 % (3852) | correcte |
| 93 | Caserne | bâtiment | 5 | 45.4 | 45.4 ± 1.6 % (3834) | correcte |
| 92 | Torcheur | troupe | 2 | 45.6 | 45.6 ± 1.6 % (3834) | correcte |
| 91 | Apicultrice | troupe | 3 | 45.7 | 45.8 ± 1.6 % (3840) | correcte |
| 90 | Reine des Abeilles | troupe | 5 | 45.8 | 46.0 ± 1.6 % (3882) | correcte |
| 89 | Bobine d'Orage | bâtiment | 4 | 46.1 | 46.2 ± 1.6 % (3828) | correcte |
| 88 | Moine des Vents | troupe | 3 | 46.1 | 46.2 ± 1.6 % (3854) | correcte |
| 87 | Autel des Âmes | bâtiment | 5 | 46.2 | 46.5 ± 1.6 % (3822) | correcte |
| 86 | Duelliste | troupe | 3 | 46.3 | 46.6 ± 1.6 % (3846) | correcte |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Harponneuse | troupe | 4 | 55.9 | 55.2 ± 1.6 % (3828) | correcte |
| 2 | Boule de Roc | sort | 2 | 55.3 | 55.2 ± 1.6 % (3836) | correcte |
| 3 | Légion d'os | troupe | 1 | 55.2 | 54.2 ± 1.6 % (3808) | correcte |
| 4 | Baliste | bâtiment | 3 | 55.1 | 54.6 ± 1.6 % (3820) | correcte |
| 5 | Lame Fantôme | troupe | 4 | 55.0 | 54.8 ± 1.6 % (3844) | correcte |
| 6 | Meute frénétique | troupe | 2 | 55.0 | 55.0 ± 1.6 % (3882) | correcte |
| 7 | Dresseur de Bêtes | troupe | 4 | 54.8 | 54.4 ± 1.6 % (3840) | correcte |
| 8 | Cri des Anciens | sort | 2 | 54.8 | 54.3 ± 1.6 % (3844) | correcte |
| 9 | Mage des Cendres | troupe | 5 | 54.7 | 54.4 ± 1.6 % (3842) | correcte |
| 10 | Colosse de Braise | troupe | 7 | 54.7 | 54.6 ± 1.6 % (3850) | correcte |
| 11 | Cavalier Loup | troupe | 4 | 53.9 | 53.5 ± 1.6 % (3836) | correcte |
| 12 | Maraudeur | troupe | 3 | 53.8 | 53.5 ± 1.6 % (3842) | correcte |
| 13 | Artilleur Nain | troupe | 5 | 53.6 | 53.3 ± 1.6 % (3866) | correcte |
| 14 | Chevalier-Dragon | troupe | 6 | 53.6 | 53.7 ± 1.6 % (3830) | correcte |
| 15 | Sapeurs | troupe | 3 | 53.6 | 53.5 ± 1.6 % (3816) | correcte |
| 16 | Tour de Givre | bâtiment | 4 | 53.6 | 53.2 ± 1.6 % (3844) | correcte |
| 17 | Garde royale | troupe | 4 | 53.4 | 53.8 ± 1.6 % (3818) | correcte |
| 18 | Lancier de Choc | troupe | 4 | 53.3 | 52.8 ± 1.6 % (3822) | correcte |
| 19 | Chevaucheur de Foudre | troupe | 4 | 53.3 | 53.3 ± 1.6 % (3834) | correcte |
| 20 | Brute | troupe | 4 | 53.1 | 52.8 ± 1.6 % (3824) | correcte |
| 21 | Météore | sort | 5 | 53.1 | 52.6 ± 1.6 % (3846) | correcte |
| 22 | Alchimiste | troupe | 4 | 53.0 | 52.8 ± 1.6 % (3844) | correcte |
| 23 | Assassin de l'Ombre | troupe | 3 | 52.9 | 52.6 ± 1.6 % (3844) | correcte |
| 24 | Gel Soudain | sort | 2 | 52.7 | 52.7 ± 1.6 % (3838) | correcte |
| 25 | Vampire des Brumes | troupe | 4 | 52.6 | 52.5 ± 1.6 % (3826) | correcte |
| 26 | Titan de Lave | troupe | 6 | 52.4 | 52.2 ± 1.6 % (3834) | correcte |
| 27 | Égide | sort | 3 | 52.3 | 52.0 ± 1.6 % (3864) | correcte |
| 28 | Chevalier Maudit | troupe | 6 | 52.2 | 52.0 ± 1.6 % (3848) | correcte |
| 29 | Archer Fantôme | troupe | 4 | 52.1 | 51.9 ± 1.6 % (3820) | correcte |
| 30 | Paladin de l'Aube | troupe | 6 | 52.0 | 52.1 ± 1.6 % (3834) | correcte |
| 31 | Frondeur | troupe | 2 | 51.9 | 51.8 ± 1.6 % (3848) | correcte |
| 32 | Samouraï | troupe | 4 | 51.8 | 51.5 ± 1.6 % (3834) | correcte |
| 33 | Lanceur de Haches | troupe | 3 | 51.7 | 52.1 ± 1.6 % (3854) | correcte |
| 34 | Impératrice des Glaces | troupe | 6 | 51.6 | 51.8 ± 1.6 % (3828) | correcte |
| 35 | Éclair en Chaîne | sort | 3 | 51.5 | 51.4 ± 1.6 % (3848) | correcte |
| 36 | Forgeron Vagabond | troupe | 3 | 51.4 | 51.6 ± 1.6 % (3834) | correcte |
| 37 | Tisseuse d'Éclairs | troupe | 4 | 51.3 | 51.6 ± 1.6 % (3844) | correcte |
| 38 | Nuage Toxique | sort | 3 | 51.1 | 50.8 ± 1.6 % (3874) | correcte |
| 39 | Arbalétrier | troupe | 4 | 51.1 | 51.3 ± 1.6 % (3820) | correcte |
| 40 | Scarabée Cuirassé | troupe | 3 | 51.1 | 51.0 ± 1.6 % (3876) | correcte |
| 41 | Marais Gluant | sort | 2 | 51.0 | 50.5 ± 1.6 % (3836) | correcte |
| 42 | Volée de Flèches | sort | 3 | 50.8 | 50.9 ± 1.6 % (3838) | correcte |
| 43 | Sentinelle | troupe | 3 | 50.7 | 50.5 ± 1.6 % (3812) | correcte |
| 44 | Pluie de braises | sort | 4 | 50.7 | 50.9 ± 1.6 % (3864) | correcte |
| 45 | Gladiateur au Trident | troupe | 4 | 50.6 | 50.4 ± 1.6 % (3872) | correcte |
| 46 | Colosse de Rouille | troupe | 6 | 50.3 | 50.0 ± 1.6 % (3804) | correcte |
| 47 | Arcaniste | troupe | 5 | 50.3 | 50.6 ± 1.6 % (3864) | correcte |
| 48 | Épouvantail | troupe | 3 | 50.2 | 50.5 ± 1.6 % (3848) | correcte |
| 49 | Berserker Nordique | troupe | 3 | 50.1 | 49.9 ± 1.6 % (3850) | correcte |
| 50 | Tireurs jumeaux | troupe | 3 | 50.0 | 50.1 ± 1.6 % (3828) | correcte |
| 51 | Gardien de Mousse | troupe | 3 | 49.9 | 50.2 ± 1.6 % (3828) | correcte |
| 52 | Faucheuse des Marais | troupe | 4 | 49.9 | 50.0 ± 1.6 % (3800) | correcte |
| 53 | Meute de Loups | troupe | 4 | 49.8 | 50.1 ± 1.6 % (3818) | correcte |
| 54 | Lutins Voltigeurs | troupe | 3 | 49.7 | 50.0 ± 1.6 % (3788) | correcte |
| 55 | Roi Fantôme | troupe | 5 | 49.7 | 50.0 ± 1.6 % (3812) | correcte |
| 56 | Piquier | troupe | 2 | 49.7 | 50.0 ± 1.6 % (3806) | correcte |
| 57 | Nuée de Rats | troupe | 2 | 49.6 | 49.4 ± 1.6 % (3838) | correcte |
| 58 | Golem d'Orage | troupe | 6 | 49.5 | 49.2 ± 1.6 % (3828) | correcte |
| 59 | Rempart Ambulant | troupe | 5 | 49.5 | 49.3 ± 1.6 % (3846) | correcte |
| 60 | Soigneuse de Clairière | troupe | 3 | 49.3 | 49.0 ± 1.6 % (3820) | correcte |
| 61 | Crapaud Géant | troupe | 3 | 49.2 | 49.4 ± 1.6 % (3864) | correcte |
| 62 | Chamane d'Orage | troupe | 4 | 49.2 | 49.6 ± 1.6 % (3838) | correcte |
| 63 | Phare Sombre | bâtiment | 3 | 48.9 | 49.0 ± 1.6 % (3866) | correcte |
| 64 | Bûcheron | troupe | 3 | 48.8 | 49.2 ± 1.6 % (3818) | correcte |
| 65 | Cryomancien | troupe | 4 | 48.6 | 48.6 ± 1.6 % (3842) | correcte |
| 66 | Vague Temporelle | sort | 4 | 48.5 | 48.8 ± 1.6 % (3858) | correcte |
| 67 | Porte-Brasier | troupe | 4 | 48.5 | 48.9 ± 1.6 % (3838) | correcte |
| 68 | Tour à Flèches | bâtiment | 4 | 48.3 | 48.1 ± 1.6 % (3848) | correcte |
| 69 | Le Faucheur | troupe | 5 | 48.1 | 48.1 ± 1.6 % (3842) | correcte |
| 70 | Gardien du Temps | troupe | 4 | 47.8 | 48.2 ± 1.6 % (3830) | correcte |
| 71 | Hiver Éternel | sort | 5 | 47.8 | 47.6 ± 1.6 % (3852) | correcte |
| 72 | Tueur de Colosses | troupe | 5 | 47.7 | 48.3 ± 1.6 % (3862) | correcte |
| 73 | Coup de Tonnerre | sort | 4 | 47.5 | 47.4 ± 1.6 % (3852) | correcte |
| 74 | Titan de pierre | troupe | 5 | 47.5 | 47.6 ± 1.6 % (3838) | correcte |
| 75 | Tornade | sort | 3 | 47.3 | 47.6 ± 1.6 % (3862) | correcte |
| 76 | Colosse Ancien | troupe | 7 | 47.2 | 47.5 ± 1.6 % (3834) | correcte |
| 77 | Archère du Givre | troupe | 3 | 47.0 | 47.5 ± 1.6 % (3880) | correcte |
| 78 | Source de Vie | sort | 3 | 46.9 | 46.7 ± 1.6 % (3844) | correcte |
| 79 | Braisillon | troupe | 2 | 46.9 | 47.3 ± 1.6 % (3874) | correcte |
| 80 | Arbre-Monde | bâtiment | 6 | 46.9 | 46.9 ± 1.6 % (3842) | correcte |
| 81 | Invasion de Rats | sort | 3 | 46.8 | 47.2 ± 1.6 % (3824) | correcte |
| 82 | Miliciens | troupe | 3 | 46.8 | 46.9 ± 1.6 % (3856) | correcte |
| 83 | Tempête d'Éclairs | sort | 5 | 46.7 | 47.0 ± 1.6 % (3852) | correcte |
| 84 | Puits Maudit | bâtiment | 4 | 46.4 | 47.0 ± 1.6 % (3822) | correcte |
| 85 | Danseuse des Lames | troupe | 3 | 46.3 | 46.3 ± 1.6 % (3840) | correcte |
| 86 | Duelliste | troupe | 3 | 46.3 | 46.6 ± 1.6 % (3846) | correcte |
| 87 | Autel des Âmes | bâtiment | 5 | 46.2 | 46.5 ± 1.6 % (3822) | correcte |
| 88 | Moine des Vents | troupe | 3 | 46.1 | 46.2 ± 1.6 % (3854) | correcte |
| 89 | Bobine d'Orage | bâtiment | 4 | 46.1 | 46.2 ± 1.6 % (3828) | correcte |
| 90 | Reine des Abeilles | troupe | 5 | 45.8 | 46.0 ± 1.6 % (3882) | correcte |
| 91 | Apicultrice | troupe | 3 | 45.7 | 45.8 ± 1.6 % (3840) | correcte |
| 92 | Torcheur | troupe | 2 | 45.6 | 45.6 ± 1.6 % (3834) | correcte |
| 93 | Caserne | bâtiment | 5 | 45.4 | 45.4 ± 1.6 % (3834) | correcte |
| 94 | Totem Gardien | bâtiment | 4 | 45.3 | 45.7 ± 1.6 % (3852) | correcte |
| 95 | Pantin Écho | troupe | 3 | 45.2 | 45.4 ± 1.6 % (3828) | correcte |
| 96 | Nécromancienne | troupe | 5 | 45.2 | 44.9 ± 1.6 % (3858) | correcte |
| 97 | Nid de ronces | bâtiment | 3 | 45.0 | 44.7 ± 1.6 % (3830) | correcte |
| 98 | Géant de Glace | troupe | 6 | 44.7 | 45.0 ± 1.6 % (3820) | correcte |
| 99 | Tambour de Guerre | troupe | 2 | 44.5 | 44.9 ± 1.6 % (3832) | correcte |
| 100 | Porte-Bannière | troupe | 3 | 44.4 | 44.8 ± 1.6 % (3878) | correcte |
