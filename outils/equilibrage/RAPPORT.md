# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes non).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 49.4 % (50 % = aucun)
- Égalités : 6.8 % ; durée moyenne : 214 s ; matchs sans aucune tour détruite : 53.1 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.99 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 12 cartes
- Trop forte : 9 cartes
- Correcte : 46 cartes
- Trop faible : 17 cartes
- Beaucoup trop faible : 16 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 42.9 |
| sort | 17 | 48.2 |
| troupe | 72 | 50.7 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 45.7 |
| légendaire | 10 | 66.8 |
| rare | 36 | 46.6 |
| épique | 20 | 52.0 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 53.4 |
| 2 | 11 | 40.3 |
| 3 | 32 | 45.3 |
| 4 | 30 | 50.1 |
| 5 | 15 | 50.4 |
| 6 | 9 | 60.7 |
| 7 | 2 | 93.8 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Colosse Ancien | troupe | 7 | 95.2 | 87.8 ± 1.0 % (3834) | beaucoup trop forte |
| 2 | Colosse de Braise | troupe | 7 | 92.5 | 83.1 ± 1.2 % (3850) | beaucoup trop forte |
| 3 | Chevalier-Dragon | troupe | 6 | 82.6 | 72.1 ± 1.4 % (3830) | beaucoup trop forte |
| 4 | Titan de Lave | troupe | 6 | 82.3 | 71.4 ± 1.4 % (3834) | beaucoup trop forte |
| 5 | Chevalier Maudit | troupe | 6 | 73.0 | 64.2 ± 1.5 % (3848) | beaucoup trop forte |
| 6 | Archer Fantôme | troupe | 4 | 72.2 | 63.7 ± 1.5 % (3820) | beaucoup trop forte |
| 7 | Paladin de l'Aube | troupe | 6 | 70.4 | 63.9 ± 1.5 % (3834) | beaucoup trop forte |
| 8 | Soigneuse de Clairière | troupe | 3 | 67.0 | 59.7 ± 1.6 % (3820) | beaucoup trop forte |
| 9 | Météore | sort | 5 | 66.5 | 59.7 ± 1.6 % (3846) | beaucoup trop forte |
| 10 | Tireurs jumeaux | troupe | 3 | 64.5 | 58.2 ± 1.6 % (3828) | beaucoup trop forte |
| 11 | Lanceur de Haches | troupe | 3 | 64.3 | 59.0 ± 1.6 % (3854) | beaucoup trop forte |
| 12 | Arbalétrier | troupe | 4 | 62.2 | 56.7 ± 1.6 % (3820) | beaucoup trop forte |
| 13 | Impératrice des Glaces | troupe | 6 | 60.4 | 56.2 ± 1.6 % (3828) | trop forte |
| 14 | Chevaucheur de Foudre | troupe | 4 | 60.4 | 56.9 ± 1.6 % (3834) | trop forte |
| 15 | Tempête d'Éclairs | sort | 5 | 60.4 | 57.6 ± 1.6 % (3852) | trop forte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Invasion de Rats | sort | 3 | 27.4 | 35.9 ± 1.5 % (3824) | beaucoup trop faible |
| 99 | Cri des Anciens | sort | 2 | 29.7 | 37.9 ± 1.5 % (3844) | beaucoup trop faible |
| 98 | Moine des Vents | troupe | 3 | 33.1 | 39.6 ± 1.5 % (3854) | beaucoup trop faible |
| 97 | Braisillon | troupe | 2 | 33.4 | 39.8 ± 1.5 % (3874) | beaucoup trop faible |
| 96 | Titan de pierre | troupe | 5 | 33.6 | 41.0 ± 1.6 % (3838) | beaucoup trop faible |
| 95 | Porte-Bannière | troupe | 3 | 35.0 | 42.1 ± 1.6 % (3878) | beaucoup trop faible |
| 94 | Tambour de Guerre | troupe | 2 | 35.1 | 41.5 ± 1.6 % (3832) | beaucoup trop faible |
| 93 | Pantin Écho | troupe | 3 | 35.9 | 41.0 ± 1.6 % (3828) | beaucoup trop faible |
| 92 | Géant de Glace | troupe | 6 | 35.9 | 41.7 ± 1.6 % (3820) | beaucoup trop faible |
| 91 | Nid de ronces | bâtiment | 3 | 35.9 | 41.8 ± 1.6 % (3830) | beaucoup trop faible |
| 90 | Lutins Voltigeurs | troupe | 3 | 36.2 | 41.6 ± 1.6 % (3788) | beaucoup trop faible |
| 89 | Torcheur | troupe | 2 | 36.4 | 42.1 ± 1.6 % (3834) | beaucoup trop faible |
| 88 | Danseuse des Lames | troupe | 3 | 36.9 | 41.7 ± 1.6 % (3840) | beaucoup trop faible |
| 87 | Autel des Âmes | bâtiment | 5 | 37.0 | 43.5 ± 1.6 % (3822) | beaucoup trop faible |
| 86 | Nuée de Rats | troupe | 2 | 37.0 | 42.5 ± 1.6 % (3838) | beaucoup trop faible |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Colosse Ancien | troupe | 7 | 95.2 | 87.8 ± 1.0 % (3834) | beaucoup trop forte |
| 2 | Colosse de Braise | troupe | 7 | 92.5 | 83.1 ± 1.2 % (3850) | beaucoup trop forte |
| 3 | Chevalier-Dragon | troupe | 6 | 82.6 | 72.1 ± 1.4 % (3830) | beaucoup trop forte |
| 4 | Titan de Lave | troupe | 6 | 82.3 | 71.4 ± 1.4 % (3834) | beaucoup trop forte |
| 5 | Chevalier Maudit | troupe | 6 | 73.0 | 64.2 ± 1.5 % (3848) | beaucoup trop forte |
| 6 | Archer Fantôme | troupe | 4 | 72.2 | 63.7 ± 1.5 % (3820) | beaucoup trop forte |
| 7 | Paladin de l'Aube | troupe | 6 | 70.4 | 63.9 ± 1.5 % (3834) | beaucoup trop forte |
| 8 | Soigneuse de Clairière | troupe | 3 | 67.0 | 59.7 ± 1.6 % (3820) | beaucoup trop forte |
| 9 | Météore | sort | 5 | 66.5 | 59.7 ± 1.6 % (3846) | beaucoup trop forte |
| 10 | Tireurs jumeaux | troupe | 3 | 64.5 | 58.2 ± 1.6 % (3828) | beaucoup trop forte |
| 11 | Lanceur de Haches | troupe | 3 | 64.3 | 59.0 ± 1.6 % (3854) | beaucoup trop forte |
| 12 | Arbalétrier | troupe | 4 | 62.2 | 56.7 ± 1.6 % (3820) | beaucoup trop forte |
| 13 | Impératrice des Glaces | troupe | 6 | 60.4 | 56.2 ± 1.6 % (3828) | trop forte |
| 14 | Chevaucheur de Foudre | troupe | 4 | 60.4 | 56.9 ± 1.6 % (3834) | trop forte |
| 15 | Tempête d'Éclairs | sort | 5 | 60.4 | 57.6 ± 1.6 % (3852) | trop forte |
| 16 | Coup de Tonnerre | sort | 4 | 59.7 | 56.5 ± 1.6 % (3852) | trop forte |
| 17 | Cryomancien | troupe | 4 | 59.3 | 56.1 ± 1.6 % (3842) | trop forte |
| 18 | Artilleur Nain | troupe | 5 | 58.8 | 53.8 ± 1.6 % (3866) | trop forte |
| 19 | Le Faucheur | troupe | 5 | 57.4 | 54.0 ± 1.6 % (3842) | trop forte |
| 20 | Tornade | sort | 3 | 57.2 | 54.4 ± 1.6 % (3862) | trop forte |
| 21 | Garde royale | troupe | 4 | 56.0 | 53.7 ± 1.6 % (3818) | trop forte |
| 22 | Mage des Cendres | troupe | 5 | 55.6 | 51.4 ± 1.6 % (3842) | correcte |
| 23 | Gardien du Temps | troupe | 4 | 54.1 | 53.2 ± 1.6 % (3830) | correcte |
| 24 | Forgeron Vagabond | troupe | 3 | 53.6 | 51.9 ± 1.6 % (3834) | correcte |
| 25 | Rempart Ambulant | troupe | 5 | 53.6 | 52.3 ± 1.6 % (3846) | correcte |
| 26 | Légion d'os | troupe | 1 | 53.4 | 52.7 ± 1.6 % (3808) | correcte |
| 27 | Crapaud Géant | troupe | 3 | 53.2 | 53.8 ± 1.6 % (3864) | correcte |
| 28 | Nuage Toxique | sort | 3 | 53.1 | 50.0 ± 1.6 % (3874) | correcte |
| 29 | Hiver Éternel | sort | 5 | 52.3 | 50.1 ± 1.6 % (3852) | correcte |
| 30 | Pluie de braises | sort | 4 | 51.8 | 51.5 ± 1.6 % (3864) | correcte |
| 31 | Frondeur | troupe | 2 | 51.5 | 50.9 ± 1.6 % (3848) | correcte |
| 32 | Gladiateur au Trident | troupe | 4 | 51.1 | 51.5 ± 1.6 % (3872) | correcte |
| 33 | Roi Fantôme | troupe | 5 | 51.0 | 51.3 ± 1.6 % (3812) | correcte |
| 34 | Meute de Loups | troupe | 4 | 50.9 | 51.1 ± 1.6 % (3818) | correcte |
| 35 | Arcaniste | troupe | 5 | 50.9 | 51.0 ± 1.6 % (3864) | correcte |
| 36 | Lancier de Choc | troupe | 4 | 50.6 | 50.3 ± 1.6 % (3822) | correcte |
| 37 | Harponneuse | troupe | 4 | 50.6 | 51.4 ± 1.6 % (3828) | correcte |
| 38 | Samouraï | troupe | 4 | 50.3 | 50.4 ± 1.6 % (3834) | correcte |
| 39 | Baliste | bâtiment | 3 | 49.9 | 49.8 ± 1.6 % (3820) | correcte |
| 40 | Golem d'Orage | troupe | 6 | 49.7 | 49.7 ± 1.6 % (3828) | correcte |
| 41 | Lame Fantôme | troupe | 4 | 49.6 | 49.7 ± 1.6 % (3844) | correcte |
| 42 | Scarabée Cuirassé | troupe | 3 | 49.4 | 49.7 ± 1.6 % (3876) | correcte |
| 43 | Volée de Flèches | sort | 3 | 49.1 | 49.6 ± 1.6 % (3838) | correcte |
| 44 | Alchimiste | troupe | 4 | 49.0 | 49.3 ± 1.6 % (3844) | correcte |
| 45 | Tour de Givre | bâtiment | 4 | 49.0 | 50.6 ± 1.6 % (3844) | correcte |
| 46 | Tisseuse d'Éclairs | troupe | 4 | 48.7 | 50.5 ± 1.6 % (3844) | correcte |
| 47 | Arbre-Monde | bâtiment | 6 | 48.6 | 48.3 ± 1.6 % (3842) | correcte |
| 48 | Assassin de l'Ombre | troupe | 3 | 48.4 | 50.2 ± 1.6 % (3844) | correcte |
| 49 | Brute | troupe | 4 | 48.2 | 48.6 ± 1.6 % (3824) | correcte |
| 50 | Chamane d'Orage | troupe | 4 | 47.6 | 49.4 ± 1.6 % (3838) | correcte |
| 51 | Vampire des Brumes | troupe | 4 | 47.5 | 49.0 ± 1.6 % (3826) | correcte |
| 52 | Nécromancienne | troupe | 5 | 47.5 | 47.3 ± 1.6 % (3858) | correcte |
| 53 | Éclair en Chaîne | sort | 3 | 47.2 | 48.6 ± 1.6 % (3848) | correcte |
| 54 | Sapeurs | troupe | 3 | 46.6 | 48.0 ± 1.6 % (3816) | correcte |
| 55 | Reine des Abeilles | troupe | 5 | 46.4 | 48.0 ± 1.6 % (3882) | correcte |
| 56 | Dresseur de Bêtes | troupe | 4 | 46.2 | 47.8 ± 1.6 % (3840) | correcte |
| 57 | Gel Soudain | sort | 2 | 45.4 | 47.9 ± 1.6 % (3838) | correcte |
| 58 | Tour à Flèches | bâtiment | 4 | 45.4 | 46.1 ± 1.6 % (3848) | correcte |
| 59 | Source de Vie | sort | 3 | 45.4 | 48.0 ± 1.6 % (3844) | correcte |
| 60 | Cavalier Loup | troupe | 4 | 45.0 | 46.9 ± 1.6 % (3836) | correcte |
| 61 | Tueur de Colosses | troupe | 5 | 45.0 | 47.9 ± 1.6 % (3862) | correcte |
| 62 | Faucheuse des Marais | troupe | 4 | 44.9 | 47.3 ± 1.6 % (3800) | correcte |
| 63 | Boule de Roc | sort | 2 | 44.9 | 47.3 ± 1.6 % (3836) | correcte |
| 64 | Puits Maudit | bâtiment | 4 | 44.5 | 46.9 ± 1.6 % (3822) | correcte |
| 65 | Archère du Givre | troupe | 3 | 44.5 | 46.8 ± 1.6 % (3880) | correcte |
| 66 | Maraudeur | troupe | 3 | 44.4 | 45.9 ± 1.6 % (3842) | correcte |
| 67 | Vague Temporelle | sort | 4 | 44.3 | 47.3 ± 1.6 % (3858) | correcte |
| 68 | Sentinelle | troupe | 3 | 43.8 | 46.4 ± 1.6 % (3812) | trop faible |
| 69 | Apicultrice | troupe | 3 | 43.7 | 46.1 ± 1.6 % (3840) | trop faible |
| 70 | Meute frénétique | troupe | 2 | 43.6 | 45.1 ± 1.6 % (3882) | trop faible |
| 71 | Colosse de Rouille | troupe | 6 | 43.5 | 46.6 ± 1.6 % (3804) | trop faible |
| 72 | Marais Gluant | sort | 2 | 43.0 | 44.8 ± 1.6 % (3836) | trop faible |
| 73 | Gardien de Mousse | troupe | 3 | 42.7 | 45.0 ± 1.6 % (3828) | trop faible |
| 74 | Piquier | troupe | 2 | 42.7 | 46.1 ± 1.6 % (3806) | trop faible |
| 75 | Porte-Brasier | troupe | 4 | 42.7 | 45.6 ± 1.6 % (3838) | trop faible |
| 76 | Épouvantail | troupe | 3 | 42.2 | 46.0 ± 1.6 % (3848) | trop faible |
| 77 | Berserker Nordique | troupe | 3 | 41.5 | 44.6 ± 1.6 % (3850) | trop faible |
| 78 | Bobine d'Orage | bâtiment | 4 | 41.4 | 44.9 ± 1.6 % (3828) | trop faible |
| 79 | Égide | sort | 3 | 41.3 | 45.8 ± 1.6 % (3864) | trop faible |
| 80 | Phare Sombre | bâtiment | 4 | 41.1 | 45.3 ± 1.6 % (3866) | trop faible |
| 81 | Bûcheron | troupe | 3 | 41.0 | 45.7 ± 1.6 % (3818) | trop faible |
| 82 | Duelliste | troupe | 3 | 39.7 | 43.4 ± 1.6 % (3846) | trop faible |
| 83 | Caserne | bâtiment | 5 | 39.5 | 42.9 ± 1.6 % (3834) | trop faible |
| 84 | Totem Gardien | bâtiment | 4 | 39.2 | 43.0 ± 1.6 % (3852) | trop faible |
| 85 | Miliciens | troupe | 3 | 37.2 | 43.2 ± 1.6 % (3856) | beaucoup trop faible |
| 86 | Nuée de Rats | troupe | 2 | 37.0 | 42.5 ± 1.6 % (3838) | beaucoup trop faible |
| 87 | Autel des Âmes | bâtiment | 5 | 37.0 | 43.5 ± 1.6 % (3822) | beaucoup trop faible |
| 88 | Danseuse des Lames | troupe | 3 | 36.9 | 41.7 ± 1.6 % (3840) | beaucoup trop faible |
| 89 | Torcheur | troupe | 2 | 36.4 | 42.1 ± 1.6 % (3834) | beaucoup trop faible |
| 90 | Lutins Voltigeurs | troupe | 3 | 36.2 | 41.6 ± 1.6 % (3788) | beaucoup trop faible |
| 91 | Nid de ronces | bâtiment | 3 | 35.9 | 41.8 ± 1.6 % (3830) | beaucoup trop faible |
| 92 | Géant de Glace | troupe | 6 | 35.9 | 41.7 ± 1.6 % (3820) | beaucoup trop faible |
| 93 | Pantin Écho | troupe | 3 | 35.9 | 41.0 ± 1.6 % (3828) | beaucoup trop faible |
| 94 | Tambour de Guerre | troupe | 2 | 35.1 | 41.5 ± 1.6 % (3832) | beaucoup trop faible |
| 95 | Porte-Bannière | troupe | 3 | 35.0 | 42.1 ± 1.6 % (3878) | beaucoup trop faible |
| 96 | Titan de pierre | troupe | 5 | 33.6 | 41.0 ± 1.6 % (3838) | beaucoup trop faible |
| 97 | Braisillon | troupe | 2 | 33.4 | 39.8 ± 1.5 % (3874) | beaucoup trop faible |
| 98 | Moine des Vents | troupe | 3 | 33.1 | 39.6 ± 1.5 % (3854) | beaucoup trop faible |
| 99 | Cri des Anciens | sort | 2 | 29.7 | 37.9 ± 1.5 % (3844) | beaucoup trop faible |
| 100 | Invasion de Rats | sort | 3 | 27.4 | 35.9 ± 1.5 % (3824) | beaucoup trop faible |
