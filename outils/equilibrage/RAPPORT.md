# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes non).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 49.4 % (50 % = aucun)
- Égalités : 14.1 % ; durée moyenne : 233 s ; matchs sans aucune tour détruite : 80.6 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.98 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 11 cartes
- Trop forte : 11 cartes
- Correcte : 52 cartes
- Trop faible : 19 cartes
- Beaucoup trop faible : 7 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 44.1 |
| sort | 17 | 51.9 |
| troupe | 72 | 50.4 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 48.2 |
| légendaire | 10 | 51.5 |
| rare | 36 | 49.0 |
| épique | 20 | 53.8 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 53.9 |
| 2 | 11 | 42.9 |
| 3 | 32 | 47.8 |
| 4 | 30 | 52.8 |
| 5 | 15 | 53.1 |
| 6 | 9 | 50.0 |
| 7 | 2 | 53.3 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Archer Fantôme | troupe | 4 | 75.2 | 69.9 ± 1.4 % (3820) | beaucoup trop forte |
| 2 | Météore | sort | 5 | 72.0 | 66.3 ± 1.5 % (3846) | beaucoup trop forte |
| 3 | Chevaucheur de Foudre | troupe | 4 | 71.9 | 66.7 ± 1.5 % (3834) | beaucoup trop forte |
| 4 | Soigneuse de Clairière | troupe | 3 | 70.6 | 65.0 ± 1.5 % (3820) | beaucoup trop forte |
| 5 | Tempête d'Éclairs | sort | 5 | 68.4 | 65.5 ± 1.5 % (3852) | beaucoup trop forte |
| 6 | Tireurs jumeaux | troupe | 3 | 67.7 | 62.7 ± 1.5 % (3828) | beaucoup trop forte |
| 7 | Lanceur de Haches | troupe | 3 | 67.5 | 63.8 ± 1.5 % (3854) | beaucoup trop forte |
| 8 | Coup de Tonnerre | sort | 4 | 64.1 | 60.3 ± 1.6 % (3852) | beaucoup trop forte |
| 9 | Arbalétrier | troupe | 4 | 63.4 | 59.7 ± 1.6 % (3820) | beaucoup trop forte |
| 10 | Tornade | sort | 3 | 62.5 | 58.6 ± 1.6 % (3862) | beaucoup trop forte |
| 11 | Impératrice des Glaces | troupe | 6 | 62.5 | 58.6 ± 1.6 % (3828) | beaucoup trop forte |
| 12 | Cryomancien | troupe | 4 | 61.2 | 58.1 ± 1.6 % (3842) | trop forte |
| 13 | Artilleur Nain | troupe | 5 | 61.0 | 57.4 ± 1.6 % (3866) | trop forte |
| 14 | Le Faucheur | troupe | 5 | 60.5 | 58.3 ± 1.6 % (3842) | trop forte |
| 15 | Mage des Cendres | troupe | 5 | 59.4 | 56.3 ± 1.6 % (3842) | trop forte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Invasion de Rats | sort | 3 | 29.2 | 34.8 ± 1.5 % (3824) | beaucoup trop faible |
| 99 | Tambour de Guerre | troupe | 2 | 34.9 | 39.4 ± 1.6 % (3832) | beaucoup trop faible |
| 98 | Titan de pierre | troupe | 5 | 35.1 | 39.1 ± 1.5 % (3838) | beaucoup trop faible |
| 97 | Moine des Vents | troupe | 3 | 35.8 | 39.0 ± 1.5 % (3854) | beaucoup trop faible |
| 96 | Porte-Bannière | troupe | 3 | 36.9 | 40.5 ± 1.6 % (3878) | beaucoup trop faible |
| 95 | Braisillon | troupe | 2 | 37.1 | 40.7 ± 1.6 % (3874) | beaucoup trop faible |
| 94 | Autel des Âmes | bâtiment | 5 | 37.5 | 40.7 ± 1.6 % (3822) | beaucoup trop faible |
| 93 | Nuée de Rats | troupe | 2 | 38.0 | 40.8 ± 1.6 % (3838) | trop faible |
| 92 | Torcheur | troupe | 2 | 38.4 | 41.1 ± 1.6 % (3834) | trop faible |
| 91 | Lutins Voltigeurs | troupe | 3 | 38.9 | 41.4 ± 1.6 % (3788) | trop faible |
| 90 | Duelliste | troupe | 3 | 38.9 | 42.1 ± 1.6 % (3846) | trop faible |
| 89 | Géant de Glace | troupe | 6 | 39.1 | 43.0 ± 1.6 % (3820) | trop faible |
| 88 | Danseuse des Lames | troupe | 3 | 39.1 | 41.9 ± 1.6 % (3840) | trop faible |
| 87 | Miliciens | troupe | 3 | 39.2 | 42.6 ± 1.6 % (3856) | trop faible |
| 86 | Nid de ronces | bâtiment | 3 | 39.4 | 42.6 ± 1.6 % (3830) | trop faible |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Archer Fantôme | troupe | 4 | 75.2 | 69.9 ± 1.4 % (3820) | beaucoup trop forte |
| 2 | Météore | sort | 5 | 72.0 | 66.3 ± 1.5 % (3846) | beaucoup trop forte |
| 3 | Chevaucheur de Foudre | troupe | 4 | 71.9 | 66.7 ± 1.5 % (3834) | beaucoup trop forte |
| 4 | Soigneuse de Clairière | troupe | 3 | 70.6 | 65.0 ± 1.5 % (3820) | beaucoup trop forte |
| 5 | Tempête d'Éclairs | sort | 5 | 68.4 | 65.5 ± 1.5 % (3852) | beaucoup trop forte |
| 6 | Tireurs jumeaux | troupe | 3 | 67.7 | 62.7 ± 1.5 % (3828) | beaucoup trop forte |
| 7 | Lanceur de Haches | troupe | 3 | 67.5 | 63.8 ± 1.5 % (3854) | beaucoup trop forte |
| 8 | Coup de Tonnerre | sort | 4 | 64.1 | 60.3 ± 1.6 % (3852) | beaucoup trop forte |
| 9 | Arbalétrier | troupe | 4 | 63.4 | 59.7 ± 1.6 % (3820) | beaucoup trop forte |
| 10 | Tornade | sort | 3 | 62.5 | 58.6 ± 1.6 % (3862) | beaucoup trop forte |
| 11 | Impératrice des Glaces | troupe | 6 | 62.5 | 58.6 ± 1.6 % (3828) | beaucoup trop forte |
| 12 | Cryomancien | troupe | 4 | 61.2 | 58.1 ± 1.6 % (3842) | trop forte |
| 13 | Artilleur Nain | troupe | 5 | 61.0 | 57.4 ± 1.6 % (3866) | trop forte |
| 14 | Le Faucheur | troupe | 5 | 60.5 | 58.3 ± 1.6 % (3842) | trop forte |
| 15 | Mage des Cendres | troupe | 5 | 59.4 | 56.3 ± 1.6 % (3842) | trop forte |
| 16 | Rempart Ambulant | troupe | 5 | 57.8 | 55.7 ± 1.6 % (3846) | trop forte |
| 17 | Nuage Toxique | sort | 3 | 57.5 | 54.4 ± 1.6 % (3874) | trop forte |
| 18 | Crapaud Géant | troupe | 3 | 57.5 | 57.1 ± 1.6 % (3864) | trop forte |
| 19 | Hiver Éternel | sort | 5 | 57.3 | 54.5 ± 1.6 % (3852) | trop forte |
| 20 | Garde royale | troupe | 4 | 56.7 | 54.7 ± 1.6 % (3818) | trop forte |
| 21 | Pluie de braises | sort | 4 | 56.5 | 54.9 ± 1.6 % (3864) | trop forte |
| 22 | Gardien du Temps | troupe | 4 | 56.4 | 54.2 ± 1.6 % (3830) | trop forte |
| 23 | Lame Fantôme | troupe | 4 | 55.8 | 53.8 ± 1.6 % (3844) | correcte |
| 24 | Forgeron Vagabond | troupe | 3 | 54.6 | 53.6 ± 1.6 % (3834) | correcte |
| 25 | Harponneuse | troupe | 4 | 54.6 | 53.1 ± 1.6 % (3828) | correcte |
| 26 | Colosse Ancien | troupe | 7 | 53.9 | 53.6 ± 1.6 % (3834) | correcte |
| 27 | Légion d'os | troupe | 1 | 53.9 | 52.6 ± 1.6 % (3808) | correcte |
| 28 | Gladiateur au Trident | troupe | 4 | 53.8 | 54.1 ± 1.6 % (3872) | correcte |
| 29 | Meute de Loups | troupe | 4 | 53.7 | 53.7 ± 1.6 % (3818) | correcte |
| 30 | Golem d'Orage | troupe | 6 | 53.3 | 52.2 ± 1.6 % (3828) | correcte |
| 31 | Lancier de Choc | troupe | 4 | 53.3 | 52.5 ± 1.6 % (3822) | correcte |
| 32 | Tisseuse d'Éclairs | troupe | 4 | 53.3 | 52.6 ± 1.6 % (3844) | correcte |
| 33 | Colosse de Braise | troupe | 7 | 52.8 | 52.9 ± 1.6 % (3850) | correcte |
| 34 | Arcaniste | troupe | 5 | 52.7 | 52.4 ± 1.6 % (3864) | correcte |
| 35 | Frondeur | troupe | 2 | 52.6 | 52.3 ± 1.6 % (3848) | correcte |
| 36 | Samouraï | troupe | 4 | 52.5 | 51.2 ± 1.6 % (3834) | correcte |
| 37 | Scarabée Cuirassé | troupe | 3 | 52.0 | 51.2 ± 1.6 % (3876) | correcte |
| 38 | Roi Fantôme | troupe | 5 | 52.0 | 52.8 ± 1.6 % (3812) | correcte |
| 39 | Volée de Flèches | sort | 3 | 51.4 | 51.3 ± 1.6 % (3838) | correcte |
| 40 | Chevalier-Dragon | troupe | 6 | 51.2 | 51.5 ± 1.6 % (3830) | correcte |
| 41 | Sapeurs | troupe | 3 | 51.0 | 50.4 ± 1.6 % (3816) | correcte |
| 42 | Tour de Givre | bâtiment | 4 | 50.9 | 50.9 ± 1.6 % (3844) | correcte |
| 43 | Brute | troupe | 4 | 50.6 | 50.5 ± 1.6 % (3824) | correcte |
| 44 | Alchimiste | troupe | 4 | 50.5 | 49.5 ± 1.6 % (3844) | correcte |
| 45 | Baliste | bâtiment | 3 | 50.4 | 50.1 ± 1.6 % (3820) | correcte |
| 46 | Titan de Lave | troupe | 6 | 50.1 | 49.9 ± 1.6 % (3834) | correcte |
| 47 | Chamane d'Orage | troupe | 4 | 50.0 | 50.0 ± 1.6 % (3838) | correcte |
| 48 | Assassin de l'Ombre | troupe | 3 | 50.0 | 51.0 ± 1.6 % (3844) | correcte |
| 49 | Vampire des Brumes | troupe | 4 | 49.7 | 49.6 ± 1.6 % (3826) | correcte |
| 50 | Chevalier Maudit | troupe | 6 | 49.2 | 48.1 ± 1.6 % (3848) | correcte |
| 51 | Éclair en Chaîne | sort | 3 | 49.0 | 49.0 ± 1.6 % (3848) | correcte |
| 52 | Colosse de Rouille | troupe | 6 | 49.0 | 49.1 ± 1.6 % (3804) | correcte |
| 53 | Reine des Abeilles | troupe | 5 | 48.8 | 48.9 ± 1.6 % (3882) | correcte |
| 54 | Dresseur de Bêtes | troupe | 4 | 48.1 | 48.8 ± 1.6 % (3840) | correcte |
| 55 | Paladin de l'Aube | troupe | 6 | 47.8 | 49.1 ± 1.6 % (3834) | correcte |
| 56 | Arbre-Monde | bâtiment | 6 | 47.8 | 48.0 ± 1.6 % (3842) | correcte |
| 57 | Nécromancienne | troupe | 5 | 47.6 | 47.9 ± 1.6 % (3858) | correcte |
| 58 | Maraudeur | troupe | 3 | 47.4 | 47.8 ± 1.6 % (3842) | correcte |
| 59 | Boule de Roc | sort | 2 | 47.2 | 48.5 ± 1.6 % (3836) | correcte |
| 60 | Faucheuse des Marais | troupe | 4 | 46.9 | 48.0 ± 1.6 % (3800) | correcte |
| 61 | Cavalier Loup | troupe | 4 | 46.8 | 46.9 ± 1.6 % (3836) | correcte |
| 62 | Meute frénétique | troupe | 2 | 46.5 | 48.1 ± 1.6 % (3882) | correcte |
| 63 | Tueur de Colosses | troupe | 5 | 46.3 | 48.1 ± 1.6 % (3862) | correcte |
| 64 | Gel Soudain | sort | 2 | 46.0 | 47.8 ± 1.6 % (3838) | correcte |
| 65 | Tour à Flèches | bâtiment | 4 | 46.0 | 46.5 ± 1.6 % (3848) | correcte |
| 66 | Sentinelle | troupe | 3 | 46.0 | 46.6 ± 1.6 % (3812) | correcte |
| 67 | Pantin Écho | troupe | 3 | 45.9 | 46.5 ± 1.6 % (3828) | correcte |
| 68 | Puits Maudit | bâtiment | 4 | 45.9 | 47.5 ± 1.6 % (3822) | correcte |
| 69 | Source de Vie | sort | 3 | 45.9 | 46.7 ± 1.6 % (3844) | correcte |
| 70 | Archère du Givre | troupe | 3 | 45.7 | 46.6 ± 1.6 % (3880) | correcte |
| 71 | Vague Temporelle | sort | 4 | 45.1 | 45.3 ± 1.6 % (3858) | correcte |
| 72 | Apicultrice | troupe | 3 | 44.6 | 45.9 ± 1.6 % (3840) | correcte |
| 73 | Bobine d'Orage | bâtiment | 4 | 44.4 | 45.5 ± 1.6 % (3828) | correcte |
| 74 | Piquier | troupe | 2 | 44.3 | 46.7 ± 1.6 % (3806) | correcte |
| 75 | Gardien de Mousse | troupe | 3 | 43.9 | 45.4 ± 1.6 % (3828) | trop faible |
| 76 | Marais Gluant | sort | 2 | 43.9 | 44.3 ± 1.6 % (3836) | trop faible |
| 77 | Berserker Nordique | troupe | 3 | 43.7 | 45.0 ± 1.6 % (3850) | trop faible |
| 78 | Porte-Brasier | troupe | 4 | 43.5 | 45.7 ± 1.6 % (3838) | trop faible |
| 79 | Épouvantail | troupe | 3 | 43.3 | 45.5 ± 1.6 % (3848) | trop faible |
| 80 | Phare Sombre | bâtiment | 4 | 43.1 | 45.0 ± 1.6 % (3866) | trop faible |
| 81 | Cri des Anciens | sort | 2 | 43.1 | 44.8 ± 1.6 % (3844) | trop faible |
| 82 | Égide | sort | 3 | 43.0 | 45.4 ± 1.6 % (3864) | trop faible |
| 83 | Bûcheron | troupe | 3 | 42.3 | 44.4 ± 1.6 % (3818) | trop faible |
| 84 | Caserne | bâtiment | 5 | 40.5 | 42.6 ± 1.6 % (3834) | trop faible |
| 85 | Totem Gardien | bâtiment | 4 | 39.7 | 42.2 ± 1.6 % (3852) | trop faible |
| 86 | Nid de ronces | bâtiment | 3 | 39.4 | 42.6 ± 1.6 % (3830) | trop faible |
| 87 | Miliciens | troupe | 3 | 39.2 | 42.6 ± 1.6 % (3856) | trop faible |
| 88 | Danseuse des Lames | troupe | 3 | 39.1 | 41.9 ± 1.6 % (3840) | trop faible |
| 89 | Géant de Glace | troupe | 6 | 39.1 | 43.0 ± 1.6 % (3820) | trop faible |
| 90 | Duelliste | troupe | 3 | 38.9 | 42.1 ± 1.6 % (3846) | trop faible |
| 91 | Lutins Voltigeurs | troupe | 3 | 38.9 | 41.4 ± 1.6 % (3788) | trop faible |
| 92 | Torcheur | troupe | 2 | 38.4 | 41.1 ± 1.6 % (3834) | trop faible |
| 93 | Nuée de Rats | troupe | 2 | 38.0 | 40.8 ± 1.6 % (3838) | trop faible |
| 94 | Autel des Âmes | bâtiment | 5 | 37.5 | 40.7 ± 1.6 % (3822) | beaucoup trop faible |
| 95 | Braisillon | troupe | 2 | 37.1 | 40.7 ± 1.6 % (3874) | beaucoup trop faible |
| 96 | Porte-Bannière | troupe | 3 | 36.9 | 40.5 ± 1.6 % (3878) | beaucoup trop faible |
| 97 | Moine des Vents | troupe | 3 | 35.8 | 39.0 ± 1.5 % (3854) | beaucoup trop faible |
| 98 | Titan de pierre | troupe | 5 | 35.1 | 39.1 ± 1.5 % (3838) | beaucoup trop faible |
| 99 | Tambour de Guerre | troupe | 2 | 34.9 | 39.4 ± 1.6 % (3832) | beaucoup trop faible |
| 100 | Invasion de Rats | sort | 3 | 29.2 | 34.8 ± 1.5 % (3824) | beaucoup trop faible |
