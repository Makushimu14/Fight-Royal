# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes non).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 49.8 % (50 % = aucun)
- Égalités : 3.6 % ; durée moyenne : 228 s ; matchs sans aucune tour détruite : 68.2 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.98 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 13 cartes
- Trop forte : 6 cartes
- Correcte : 48 cartes
- Trop faible : 23 cartes
- Beaucoup trop faible : 10 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 43.2 |
| sort | 17 | 57.5 |
| troupe | 72 | 48.7 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 50.1 |
| légendaire | 10 | 50.1 |
| rare | 36 | 48.0 |
| épique | 20 | 51.6 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 53.7 |
| 2 | 11 | 45.8 |
| 3 | 32 | 47.8 |
| 4 | 30 | 52.3 |
| 5 | 15 | 50.7 |
| 6 | 9 | 49.2 |
| 7 | 2 | 51.5 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Météore | sort | 5 | 93.2 | 85.8 ± 1.1 % (3846) | beaucoup trop forte |
| 2 | Coup de Tonnerre | sort | 4 | 86.5 | 77.4 ± 1.3 % (3852) | beaucoup trop forte |
| 3 | Nuage Toxique | sort | 3 | 74.5 | 65.4 ± 1.5 % (3874) | beaucoup trop forte |
| 4 | Boule de Roc | sort | 2 | 74.3 | 65.6 ± 1.5 % (3836) | beaucoup trop forte |
| 5 | Archer Fantôme | troupe | 4 | 72.6 | 65.4 ± 1.5 % (3820) | beaucoup trop forte |
| 6 | Soigneuse de Clairière | troupe | 3 | 71.7 | 64.0 ± 1.5 % (3820) | beaucoup trop forte |
| 7 | Éclair en Chaîne | sort | 3 | 70.1 | 62.9 ± 1.5 % (3848) | beaucoup trop forte |
| 8 | Chevaucheur de Foudre | troupe | 4 | 69.2 | 61.9 ± 1.5 % (3834) | beaucoup trop forte |
| 9 | Pluie de braises | sort | 4 | 67.9 | 61.6 ± 1.5 % (3864) | beaucoup trop forte |
| 10 | Lanceur de Haches | troupe | 3 | 65.8 | 61.5 ± 1.5 % (3854) | beaucoup trop forte |
| 11 | Volée de Flèches | sort | 3 | 65.2 | 60.3 ± 1.6 % (3838) | beaucoup trop forte |
| 12 | Tireurs jumeaux | troupe | 3 | 63.7 | 58.0 ± 1.6 % (3828) | beaucoup trop forte |
| 13 | Impératrice des Glaces | troupe | 6 | 62.3 | 57.3 ± 1.6 % (3828) | beaucoup trop forte |
| 14 | Arbalétrier | troupe | 4 | 59.8 | 55.6 ± 1.6 % (3820) | trop forte |
| 15 | Rempart Ambulant | troupe | 5 | 59.7 | 55.9 ± 1.6 % (3846) | trop forte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Invasion de Rats | sort | 3 | 29.3 | 37.4 ± 1.5 % (3824) | beaucoup trop faible |
| 99 | Titan de pierre | troupe | 5 | 33.5 | 40.2 ± 1.6 % (3838) | beaucoup trop faible |
| 98 | Tambour de Guerre | troupe | 2 | 34.6 | 41.1 ± 1.6 % (3832) | beaucoup trop faible |
| 97 | Braisillon | troupe | 2 | 34.6 | 40.2 ± 1.5 % (3874) | beaucoup trop faible |
| 96 | Torcheur | troupe | 2 | 34.8 | 40.4 ± 1.6 % (3834) | beaucoup trop faible |
| 95 | Moine des Vents | troupe | 3 | 35.1 | 40.4 ± 1.6 % (3854) | beaucoup trop faible |
| 94 | Porte-Bannière | troupe | 3 | 35.4 | 41.0 ± 1.6 % (3878) | beaucoup trop faible |
| 93 | Nid de ronces | bâtiment | 3 | 36.9 | 42.3 ± 1.6 % (3830) | beaucoup trop faible |
| 92 | Lutins Voltigeurs | troupe | 3 | 37.6 | 42.2 ± 1.6 % (3788) | beaucoup trop faible |
| 91 | Autel des Âmes | bâtiment | 5 | 37.9 | 42.9 ± 1.6 % (3822) | beaucoup trop faible |
| 90 | Duelliste | troupe | 3 | 38.2 | 42.9 ± 1.6 % (3846) | trop faible |
| 89 | Miliciens | troupe | 3 | 38.3 | 43.8 ± 1.6 % (3856) | trop faible |
| 88 | Nuée de Rats | troupe | 2 | 38.6 | 43.0 ± 1.6 % (3838) | trop faible |
| 87 | Géant de Glace | troupe | 6 | 39.0 | 44.1 ± 1.6 % (3820) | trop faible |
| 86 | Danseuse des Lames | troupe | 3 | 39.1 | 43.2 ± 1.6 % (3840) | trop faible |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Météore | sort | 5 | 93.2 | 85.8 ± 1.1 % (3846) | beaucoup trop forte |
| 2 | Coup de Tonnerre | sort | 4 | 86.5 | 77.4 ± 1.3 % (3852) | beaucoup trop forte |
| 3 | Nuage Toxique | sort | 3 | 74.5 | 65.4 ± 1.5 % (3874) | beaucoup trop forte |
| 4 | Boule de Roc | sort | 2 | 74.3 | 65.6 ± 1.5 % (3836) | beaucoup trop forte |
| 5 | Archer Fantôme | troupe | 4 | 72.6 | 65.4 ± 1.5 % (3820) | beaucoup trop forte |
| 6 | Soigneuse de Clairière | troupe | 3 | 71.7 | 64.0 ± 1.5 % (3820) | beaucoup trop forte |
| 7 | Éclair en Chaîne | sort | 3 | 70.1 | 62.9 ± 1.5 % (3848) | beaucoup trop forte |
| 8 | Chevaucheur de Foudre | troupe | 4 | 69.2 | 61.9 ± 1.5 % (3834) | beaucoup trop forte |
| 9 | Pluie de braises | sort | 4 | 67.9 | 61.6 ± 1.5 % (3864) | beaucoup trop forte |
| 10 | Lanceur de Haches | troupe | 3 | 65.8 | 61.5 ± 1.5 % (3854) | beaucoup trop forte |
| 11 | Volée de Flèches | sort | 3 | 65.2 | 60.3 ± 1.6 % (3838) | beaucoup trop forte |
| 12 | Tireurs jumeaux | troupe | 3 | 63.7 | 58.0 ± 1.6 % (3828) | beaucoup trop forte |
| 13 | Impératrice des Glaces | troupe | 6 | 62.3 | 57.3 ± 1.6 % (3828) | beaucoup trop forte |
| 14 | Arbalétrier | troupe | 4 | 59.8 | 55.6 ± 1.6 % (3820) | trop forte |
| 15 | Rempart Ambulant | troupe | 5 | 59.7 | 55.9 ± 1.6 % (3846) | trop forte |
| 16 | Artilleur Nain | troupe | 5 | 59.2 | 55.4 ± 1.6 % (3866) | trop forte |
| 17 | Cryomancien | troupe | 4 | 58.4 | 55.7 ± 1.6 % (3842) | trop forte |
| 18 | Le Faucheur | troupe | 5 | 57.6 | 55.2 ± 1.6 % (3842) | trop forte |
| 19 | Garde royale | troupe | 4 | 56.0 | 53.8 ± 1.6 % (3818) | trop forte |
| 20 | Crapaud Géant | troupe | 3 | 55.9 | 55.6 ± 1.6 % (3864) | correcte |
| 21 | Lame Fantôme | troupe | 4 | 55.2 | 53.3 ± 1.6 % (3844) | correcte |
| 22 | Gardien du Temps | troupe | 4 | 55.1 | 53.1 ± 1.6 % (3830) | correcte |
| 23 | Mage des Cendres | troupe | 5 | 55.0 | 53.8 ± 1.6 % (3842) | correcte |
| 24 | Gel Soudain | sort | 2 | 54.8 | 53.4 ± 1.6 % (3838) | correcte |
| 25 | Forgeron Vagabond | troupe | 3 | 53.9 | 52.9 ± 1.6 % (3834) | correcte |
| 26 | Meute de Loups | troupe | 4 | 53.8 | 53.1 ± 1.6 % (3818) | correcte |
| 27 | Légion d'os | troupe | 1 | 53.7 | 51.7 ± 1.6 % (3808) | correcte |
| 28 | Golem d'Orage | troupe | 6 | 53.2 | 51.2 ± 1.6 % (3828) | correcte |
| 29 | Sapeurs | troupe | 3 | 52.5 | 51.6 ± 1.6 % (3816) | correcte |
| 30 | Harponneuse | troupe | 4 | 52.3 | 50.9 ± 1.6 % (3828) | correcte |
| 31 | Gladiateur au Trident | troupe | 4 | 52.0 | 52.1 ± 1.6 % (3872) | correcte |
| 32 | Colosse Ancien | troupe | 7 | 51.9 | 51.8 ± 1.6 % (3834) | correcte |
| 33 | Lancier de Choc | troupe | 4 | 51.2 | 51.2 ± 1.6 % (3822) | correcte |
| 34 | Colosse de Braise | troupe | 7 | 51.1 | 51.7 ± 1.6 % (3850) | correcte |
| 35 | Tour de Givre | bâtiment | 4 | 51.1 | 50.5 ± 1.6 % (3844) | correcte |
| 36 | Roi Fantôme | troupe | 5 | 50.9 | 51.7 ± 1.6 % (3812) | correcte |
| 37 | Scarabée Cuirassé | troupe | 3 | 50.9 | 50.5 ± 1.6 % (3876) | correcte |
| 38 | Frondeur | troupe | 2 | 50.7 | 51.1 ± 1.6 % (3848) | correcte |
| 39 | Brute | troupe | 4 | 50.5 | 50.3 ± 1.6 % (3824) | correcte |
| 40 | Marais Gluant | sort | 2 | 50.3 | 49.4 ± 1.6 % (3836) | correcte |
| 41 | Titan de Lave | troupe | 6 | 49.9 | 49.6 ± 1.6 % (3834) | correcte |
| 42 | Tisseuse d'Éclairs | troupe | 4 | 49.8 | 49.6 ± 1.6 % (3844) | correcte |
| 43 | Baliste | bâtiment | 3 | 49.6 | 49.6 ± 1.6 % (3820) | correcte |
| 44 | Colosse de Rouille | troupe | 6 | 49.0 | 48.8 ± 1.6 % (3804) | correcte |
| 45 | Chevalier-Dragon | troupe | 6 | 49.0 | 50.1 ± 1.6 % (3830) | correcte |
| 46 | Alchimiste | troupe | 4 | 49.0 | 48.1 ± 1.6 % (3844) | correcte |
| 47 | Samouraï | troupe | 4 | 48.7 | 48.5 ± 1.6 % (3834) | correcte |
| 48 | Arcaniste | troupe | 5 | 48.6 | 49.2 ± 1.6 % (3864) | correcte |
| 49 | Assassin de l'Ombre | troupe | 3 | 48.5 | 49.8 ± 1.6 % (3844) | correcte |
| 50 | Vampire des Brumes | troupe | 4 | 48.0 | 48.4 ± 1.6 % (3826) | correcte |
| 51 | Arbre-Monde | bâtiment | 6 | 47.9 | 47.7 ± 1.6 % (3842) | correcte |
| 52 | Tornade | sort | 3 | 47.7 | 49.1 ± 1.6 % (3862) | correcte |
| 53 | Paladin de l'Aube | troupe | 6 | 46.9 | 48.1 ± 1.6 % (3834) | correcte |
| 54 | Reine des Abeilles | troupe | 5 | 46.7 | 47.9 ± 1.6 % (3882) | correcte |
| 55 | Cavalier Loup | troupe | 4 | 46.4 | 47.4 ± 1.6 % (3836) | correcte |
| 56 | Nécromancienne | troupe | 5 | 46.1 | 46.2 ± 1.6 % (3858) | correcte |
| 57 | Faucheuse des Marais | troupe | 4 | 46.1 | 48.5 ± 1.6 % (3800) | correcte |
| 58 | Tour à Flèches | bâtiment | 4 | 45.9 | 46.3 ± 1.6 % (3848) | correcte |
| 59 | Pantin Écho | troupe | 3 | 45.8 | 46.9 ± 1.6 % (3828) | correcte |
| 60 | Meute frénétique | troupe | 2 | 45.8 | 48.3 ± 1.6 % (3882) | correcte |
| 61 | Chamane d'Orage | troupe | 4 | 45.8 | 47.8 ± 1.6 % (3838) | correcte |
| 62 | Chevalier Maudit | troupe | 6 | 45.3 | 46.1 ± 1.6 % (3848) | correcte |
| 63 | Source de Vie | sort | 3 | 45.1 | 46.5 ± 1.6 % (3844) | correcte |
| 64 | Hiver Éternel | sort | 5 | 45.0 | 46.1 ± 1.6 % (3852) | correcte |
| 65 | Dresseur de Bêtes | troupe | 4 | 45.0 | 47.5 ± 1.6 % (3840) | correcte |
| 66 | Maraudeur | troupe | 3 | 45.0 | 45.5 ± 1.6 % (3842) | correcte |
| 67 | Égide | sort | 3 | 44.1 | 46.8 ± 1.6 % (3864) | correcte |
| 68 | Bobine d'Orage | bâtiment | 4 | 43.9 | 46.1 ± 1.6 % (3828) | trop faible |
| 69 | Vague Temporelle | sort | 4 | 43.9 | 44.7 ± 1.6 % (3858) | trop faible |
| 70 | Tueur de Colosses | troupe | 5 | 43.7 | 47.3 ± 1.6 % (3862) | trop faible |
| 71 | Tempête d'Éclairs | sort | 5 | 43.6 | 47.6 ± 1.6 % (3852) | trop faible |
| 72 | Porte-Brasier | troupe | 4 | 43.1 | 46.6 ± 1.6 % (3838) | trop faible |
| 73 | Cri des Anciens | sort | 2 | 43.0 | 45.4 ± 1.6 % (3844) | trop faible |
| 74 | Gardien de Mousse | troupe | 3 | 43.0 | 45.2 ± 1.6 % (3828) | trop faible |
| 75 | Sentinelle | troupe | 3 | 42.9 | 45.2 ± 1.6 % (3812) | trop faible |
| 76 | Piquier | troupe | 2 | 42.6 | 46.6 ± 1.6 % (3806) | trop faible |
| 77 | Puits Maudit | bâtiment | 4 | 42.3 | 46.3 ± 1.6 % (3822) | trop faible |
| 78 | Épouvantail | troupe | 3 | 41.3 | 45.3 ± 1.6 % (3848) | trop faible |
| 79 | Archère du Givre | troupe | 3 | 41.3 | 44.5 ± 1.6 % (3880) | trop faible |
| 80 | Berserker Nordique | troupe | 3 | 40.7 | 43.8 ± 1.6 % (3850) | trop faible |
| 81 | Phare Sombre | bâtiment | 4 | 40.3 | 43.8 ± 1.6 % (3866) | trop faible |
| 82 | Bûcheron | troupe | 3 | 40.1 | 43.0 ± 1.6 % (3818) | trop faible |
| 83 | Apicultrice | troupe | 3 | 39.9 | 43.4 ± 1.6 % (3840) | trop faible |
| 84 | Caserne | bâtiment | 5 | 39.9 | 42.8 ± 1.6 % (3834) | trop faible |
| 85 | Totem Gardien | bâtiment | 4 | 39.6 | 43.5 ± 1.6 % (3852) | trop faible |
| 86 | Danseuse des Lames | troupe | 3 | 39.1 | 43.2 ± 1.6 % (3840) | trop faible |
| 87 | Géant de Glace | troupe | 6 | 39.0 | 44.1 ± 1.6 % (3820) | trop faible |
| 88 | Nuée de Rats | troupe | 2 | 38.6 | 43.0 ± 1.6 % (3838) | trop faible |
| 89 | Miliciens | troupe | 3 | 38.3 | 43.8 ± 1.6 % (3856) | trop faible |
| 90 | Duelliste | troupe | 3 | 38.2 | 42.9 ± 1.6 % (3846) | trop faible |
| 91 | Autel des Âmes | bâtiment | 5 | 37.9 | 42.9 ± 1.6 % (3822) | beaucoup trop faible |
| 92 | Lutins Voltigeurs | troupe | 3 | 37.6 | 42.2 ± 1.6 % (3788) | beaucoup trop faible |
| 93 | Nid de ronces | bâtiment | 3 | 36.9 | 42.3 ± 1.6 % (3830) | beaucoup trop faible |
| 94 | Porte-Bannière | troupe | 3 | 35.4 | 41.0 ± 1.6 % (3878) | beaucoup trop faible |
| 95 | Moine des Vents | troupe | 3 | 35.1 | 40.4 ± 1.6 % (3854) | beaucoup trop faible |
| 96 | Torcheur | troupe | 2 | 34.8 | 40.4 ± 1.6 % (3834) | beaucoup trop faible |
| 97 | Braisillon | troupe | 2 | 34.6 | 40.2 ± 1.5 % (3874) | beaucoup trop faible |
| 98 | Tambour de Guerre | troupe | 2 | 34.6 | 41.1 ± 1.6 % (3832) | beaucoup trop faible |
| 99 | Titan de pierre | troupe | 5 | 33.5 | 40.2 ± 1.6 % (3838) | beaucoup trop faible |
| 100 | Invasion de Rats | sort | 3 | 29.3 | 37.4 ± 1.5 % (3824) | beaucoup trop faible |
