# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes non).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 49.8 % (50 % = aucun)
- Égalités : 7.4 % ; durée moyenne : 238 s ; matchs sans aucune tour détruite : 94.1 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.95 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 3 cartes
- Trop forte : 10 cartes
- Correcte : 68 cartes
- Trop faible : 18 cartes
- Beaucoup trop faible : 1 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 46.8 |
| sort | 17 | 52.2 |
| troupe | 72 | 50.0 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 50.2 |
| légendaire | 10 | 50.7 |
| rare | 36 | 49.3 |
| épique | 20 | 50.5 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 52.8 |
| 2 | 11 | 47.8 |
| 3 | 32 | 49.2 |
| 4 | 30 | 51.8 |
| 5 | 15 | 48.8 |
| 6 | 9 | 50.3 |
| 7 | 2 | 53.7 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Éclair en Chaîne | sort | 3 | 63.7 | 61.9 ± 1.5 % (3848) | beaucoup trop forte |
| 2 | Volée de Flèches | sort | 3 | 62.6 | 61.4 ± 1.5 % (3838) | beaucoup trop forte |
| 3 | Nuage Toxique | sort | 3 | 62.5 | 60.1 ± 1.5 % (3874) | beaucoup trop forte |
| 4 | Pluie de braises | sort | 4 | 61.9 | 60.7 ± 1.5 % (3864) | trop forte |
| 5 | Boule de Roc | sort | 2 | 60.3 | 59.6 ± 1.6 % (3836) | trop forte |
| 6 | Samouraï | troupe | 4 | 57.3 | 56.0 ± 1.6 % (3834) | trop forte |
| 7 | Vampire des Brumes | troupe | 4 | 57.2 | 56.2 ± 1.6 % (3826) | trop forte |
| 8 | Gel Soudain | sort | 2 | 56.8 | 56.3 ± 1.6 % (3838) | trop forte |
| 9 | Frondeur | troupe | 2 | 56.6 | 56.0 ± 1.6 % (3848) | trop forte |
| 10 | Harponneuse | troupe | 4 | 56.4 | 55.6 ± 1.6 % (3828) | trop forte |
| 11 | Météore | sort | 5 | 56.2 | 54.7 ± 1.6 % (3846) | trop forte |
| 12 | Baliste | bâtiment | 3 | 56.1 | 55.2 ± 1.6 % (3820) | trop forte |
| 13 | Colosse de Braise | troupe | 7 | 56.1 | 55.4 ± 1.6 % (3850) | trop forte |
| 14 | Coup de Tonnerre | sort | 4 | 55.9 | 54.4 ± 1.6 % (3852) | correcte |
| 15 | Maraudeur | troupe | 3 | 55.9 | 54.3 ± 1.6 % (3842) | correcte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Invasion de Rats | sort | 3 | 33.4 | 36.2 ± 1.5 % (3824) | beaucoup trop faible |
| 99 | Braisillon | troupe | 2 | 38.0 | 39.6 ± 1.5 % (3874) | trop faible |
| 98 | Titan de pierre | troupe | 5 | 38.1 | 39.6 ± 1.6 % (3838) | trop faible |
| 97 | Tambour de Guerre | troupe | 2 | 38.2 | 39.7 ± 1.6 % (3832) | trop faible |
| 96 | Nuée de Rats | troupe | 2 | 40.2 | 41.7 ± 1.6 % (3838) | trop faible |
| 95 | Torcheur | troupe | 2 | 40.4 | 41.3 ± 1.6 % (3834) | trop faible |
| 94 | Autel des Âmes | bâtiment | 5 | 41.2 | 43.1 ± 1.6 % (3822) | trop faible |
| 93 | Géant de Glace | troupe | 6 | 41.4 | 42.3 ± 1.6 % (3820) | trop faible |
| 92 | Porte-Bannière | troupe | 3 | 41.5 | 43.0 ± 1.6 % (3878) | trop faible |
| 91 | Totem Gardien | bâtiment | 4 | 41.7 | 42.5 ± 1.6 % (3852) | trop faible |
| 90 | Lutins Voltigeurs | troupe | 3 | 42.0 | 43.4 ± 1.6 % (3788) | trop faible |
| 89 | Moine des Vents | troupe | 3 | 42.2 | 43.6 ± 1.6 % (3854) | trop faible |
| 88 | Phare Sombre | bâtiment | 4 | 43.2 | 44.3 ± 1.6 % (3866) | trop faible |
| 87 | Miliciens | troupe | 3 | 43.3 | 44.7 ± 1.6 % (3856) | trop faible |
| 86 | Nid de ronces | bâtiment | 3 | 43.4 | 43.8 ± 1.6 % (3830) | trop faible |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Éclair en Chaîne | sort | 3 | 63.7 | 61.9 ± 1.5 % (3848) | beaucoup trop forte |
| 2 | Volée de Flèches | sort | 3 | 62.6 | 61.4 ± 1.5 % (3838) | beaucoup trop forte |
| 3 | Nuage Toxique | sort | 3 | 62.5 | 60.1 ± 1.5 % (3874) | beaucoup trop forte |
| 4 | Pluie de braises | sort | 4 | 61.9 | 60.7 ± 1.5 % (3864) | trop forte |
| 5 | Boule de Roc | sort | 2 | 60.3 | 59.6 ± 1.6 % (3836) | trop forte |
| 6 | Samouraï | troupe | 4 | 57.3 | 56.0 ± 1.6 % (3834) | trop forte |
| 7 | Vampire des Brumes | troupe | 4 | 57.2 | 56.2 ± 1.6 % (3826) | trop forte |
| 8 | Gel Soudain | sort | 2 | 56.8 | 56.3 ± 1.6 % (3838) | trop forte |
| 9 | Frondeur | troupe | 2 | 56.6 | 56.0 ± 1.6 % (3848) | trop forte |
| 10 | Harponneuse | troupe | 4 | 56.4 | 55.6 ± 1.6 % (3828) | trop forte |
| 11 | Météore | sort | 5 | 56.2 | 54.7 ± 1.6 % (3846) | trop forte |
| 12 | Baliste | bâtiment | 3 | 56.1 | 55.2 ± 1.6 % (3820) | trop forte |
| 13 | Colosse de Braise | troupe | 7 | 56.1 | 55.4 ± 1.6 % (3850) | trop forte |
| 14 | Coup de Tonnerre | sort | 4 | 55.9 | 54.4 ± 1.6 % (3852) | correcte |
| 15 | Maraudeur | troupe | 3 | 55.9 | 54.3 ± 1.6 % (3842) | correcte |
| 16 | Assassin de l'Ombre | troupe | 3 | 55.8 | 54.9 ± 1.6 % (3844) | correcte |
| 17 | Tisseuse d'Éclairs | troupe | 4 | 55.5 | 55.0 ± 1.6 % (3844) | correcte |
| 18 | Brute | troupe | 4 | 55.5 | 54.6 ± 1.6 % (3824) | correcte |
| 19 | Cavalier Loup | troupe | 4 | 55.0 | 54.0 ± 1.6 % (3836) | correcte |
| 20 | Roi Fantôme | troupe | 5 | 54.9 | 53.9 ± 1.6 % (3812) | correcte |
| 21 | Sapeurs | troupe | 3 | 54.6 | 53.4 ± 1.6 % (3816) | correcte |
| 22 | Titan de Lave | troupe | 6 | 54.4 | 52.6 ± 1.6 % (3834) | correcte |
| 23 | Colosse de Rouille | troupe | 6 | 53.9 | 52.6 ± 1.6 % (3804) | correcte |
| 24 | Alchimiste | troupe | 4 | 53.7 | 53.2 ± 1.6 % (3844) | correcte |
| 25 | Gladiateur au Trident | troupe | 4 | 53.5 | 53.0 ± 1.6 % (3872) | correcte |
| 26 | Tour de Givre | bâtiment | 4 | 53.4 | 52.3 ± 1.6 % (3844) | correcte |
| 27 | Garde royale | troupe | 4 | 53.3 | 53.1 ± 1.6 % (3818) | correcte |
| 28 | Mage des Cendres | troupe | 5 | 53.3 | 52.7 ± 1.6 % (3842) | correcte |
| 29 | Archer Fantôme | troupe | 4 | 53.0 | 52.8 ± 1.6 % (3820) | correcte |
| 30 | Légion d'os | troupe | 1 | 52.8 | 51.6 ± 1.6 % (3808) | correcte |
| 31 | Dresseur de Bêtes | troupe | 4 | 52.4 | 51.7 ± 1.6 % (3840) | correcte |
| 32 | Lanceur de Haches | troupe | 3 | 52.3 | 52.7 ± 1.6 % (3854) | correcte |
| 33 | Meute frénétique | troupe | 2 | 52.1 | 52.0 ± 1.6 % (3882) | correcte |
| 34 | Impératrice des Glaces | troupe | 6 | 52.1 | 52.0 ± 1.6 % (3828) | correcte |
| 35 | Chevalier-Dragon | troupe | 6 | 52.0 | 52.1 ± 1.6 % (3830) | correcte |
| 36 | Soigneuse de Clairière | troupe | 3 | 52.0 | 51.2 ± 1.6 % (3820) | correcte |
| 37 | Scarabée Cuirassé | troupe | 3 | 51.8 | 52.1 ± 1.6 % (3876) | correcte |
| 38 | Artilleur Nain | troupe | 5 | 51.8 | 51.6 ± 1.6 % (3866) | correcte |
| 39 | Gardien du Temps | troupe | 4 | 51.6 | 51.5 ± 1.6 % (3830) | correcte |
| 40 | Cryomancien | troupe | 4 | 51.5 | 50.8 ± 1.6 % (3842) | correcte |
| 41 | Lancier de Choc | troupe | 4 | 51.4 | 50.6 ± 1.6 % (3822) | correcte |
| 42 | Golem d'Orage | troupe | 6 | 51.4 | 50.6 ± 1.6 % (3828) | correcte |
| 43 | Chevaucheur de Foudre | troupe | 4 | 51.4 | 50.8 ± 1.6 % (3834) | correcte |
| 44 | Chamane d'Orage | troupe | 4 | 51.4 | 51.2 ± 1.6 % (3838) | correcte |
| 45 | Colosse Ancien | troupe | 7 | 51.3 | 52.0 ± 1.6 % (3834) | correcte |
| 46 | Arcaniste | troupe | 5 | 51.3 | 51.6 ± 1.6 % (3864) | correcte |
| 47 | Le Faucheur | troupe | 5 | 51.3 | 51.4 ± 1.6 % (3842) | correcte |
| 48 | Sentinelle | troupe | 3 | 51.2 | 50.7 ± 1.6 % (3812) | correcte |
| 49 | Marais Gluant | sort | 2 | 51.1 | 50.5 ± 1.6 % (3836) | correcte |
| 50 | Rempart Ambulant | troupe | 5 | 51.1 | 50.7 ± 1.6 % (3846) | correcte |
| 51 | Lame Fantôme | troupe | 4 | 51.1 | 51.1 ± 1.6 % (3844) | correcte |
| 52 | Crapaud Géant | troupe | 3 | 51.0 | 51.8 ± 1.6 % (3864) | correcte |
| 53 | Tour à Flèches | bâtiment | 4 | 50.7 | 49.9 ± 1.6 % (3848) | correcte |
| 54 | Tireurs jumeaux | troupe | 3 | 50.4 | 49.9 ± 1.6 % (3828) | correcte |
| 55 | Tornade | sort | 3 | 50.3 | 50.9 ± 1.6 % (3862) | correcte |
| 56 | Tueur de Colosses | troupe | 5 | 50.2 | 50.6 ± 1.6 % (3862) | correcte |
| 57 | Faucheuse des Marais | troupe | 4 | 50.2 | 50.7 ± 1.6 % (3800) | correcte |
| 58 | Chevalier Maudit | troupe | 6 | 50.1 | 49.7 ± 1.6 % (3848) | correcte |
| 59 | Paladin de l'Aube | troupe | 6 | 49.6 | 49.7 ± 1.6 % (3834) | correcte |
| 60 | Arbalétrier | troupe | 4 | 49.6 | 49.7 ± 1.6 % (3820) | correcte |
| 61 | Hiver Éternel | sort | 5 | 49.4 | 49.7 ± 1.6 % (3852) | correcte |
| 62 | Porte-Brasier | troupe | 4 | 49.2 | 49.9 ± 1.6 % (3838) | correcte |
| 63 | Meute de Loups | troupe | 4 | 49.0 | 49.7 ± 1.6 % (3818) | correcte |
| 64 | Berserker Nordique | troupe | 3 | 48.9 | 49.0 ± 1.6 % (3850) | correcte |
| 65 | Bûcheron | troupe | 3 | 48.7 | 49.0 ± 1.6 % (3818) | correcte |
| 66 | Forgeron Vagabond | troupe | 3 | 48.6 | 49.5 ± 1.6 % (3834) | correcte |
| 67 | Reine des Abeilles | troupe | 5 | 48.4 | 48.6 ± 1.6 % (3882) | correcte |
| 68 | Arbre-Monde | bâtiment | 6 | 48.0 | 47.9 ± 1.6 % (3842) | correcte |
| 69 | Bobine d'Orage | bâtiment | 4 | 47.9 | 48.4 ± 1.6 % (3828) | correcte |
| 70 | Épouvantail | troupe | 3 | 47.8 | 48.2 ± 1.6 % (3848) | correcte |
| 71 | Nécromancienne | troupe | 5 | 47.4 | 47.2 ± 1.6 % (3858) | correcte |
| 72 | Piquier | troupe | 2 | 47.3 | 48.1 ± 1.6 % (3806) | correcte |
| 73 | Gardien de Mousse | troupe | 3 | 47.2 | 47.5 ± 1.6 % (3828) | correcte |
| 74 | Archère du Givre | troupe | 3 | 47.0 | 47.6 ± 1.6 % (3880) | correcte |
| 75 | Apicultrice | troupe | 3 | 46.9 | 46.7 ± 1.6 % (3840) | correcte |
| 76 | Source de Vie | sort | 3 | 45.9 | 46.6 ± 1.6 % (3844) | correcte |
| 77 | Puits Maudit | bâtiment | 4 | 45.6 | 46.8 ± 1.6 % (3822) | correcte |
| 78 | Pantin Écho | troupe | 3 | 45.5 | 45.9 ± 1.6 % (3828) | correcte |
| 79 | Danseuse des Lames | troupe | 3 | 45.2 | 45.7 ± 1.6 % (3840) | correcte |
| 80 | Cri des Anciens | sort | 2 | 45.1 | 45.4 ± 1.6 % (3844) | correcte |
| 81 | Vague Temporelle | sort | 4 | 44.1 | 45.1 ± 1.6 % (3858) | correcte |
| 82 | Duelliste | troupe | 3 | 44.0 | 45.2 ± 1.6 % (3846) | trop faible |
| 83 | Égide | sort | 3 | 44.0 | 44.8 ± 1.6 % (3864) | trop faible |
| 84 | Caserne | bâtiment | 5 | 43.9 | 44.1 ± 1.6 % (3834) | trop faible |
| 85 | Tempête d'Éclairs | sort | 5 | 43.6 | 45.5 ± 1.6 % (3852) | trop faible |
| 86 | Nid de ronces | bâtiment | 3 | 43.4 | 43.8 ± 1.6 % (3830) | trop faible |
| 87 | Miliciens | troupe | 3 | 43.3 | 44.7 ± 1.6 % (3856) | trop faible |
| 88 | Phare Sombre | bâtiment | 4 | 43.2 | 44.3 ± 1.6 % (3866) | trop faible |
| 89 | Moine des Vents | troupe | 3 | 42.2 | 43.6 ± 1.6 % (3854) | trop faible |
| 90 | Lutins Voltigeurs | troupe | 3 | 42.0 | 43.4 ± 1.6 % (3788) | trop faible |
| 91 | Totem Gardien | bâtiment | 4 | 41.7 | 42.5 ± 1.6 % (3852) | trop faible |
| 92 | Porte-Bannière | troupe | 3 | 41.5 | 43.0 ± 1.6 % (3878) | trop faible |
| 93 | Géant de Glace | troupe | 6 | 41.4 | 42.3 ± 1.6 % (3820) | trop faible |
| 94 | Autel des Âmes | bâtiment | 5 | 41.2 | 43.1 ± 1.6 % (3822) | trop faible |
| 95 | Torcheur | troupe | 2 | 40.4 | 41.3 ± 1.6 % (3834) | trop faible |
| 96 | Nuée de Rats | troupe | 2 | 40.2 | 41.7 ± 1.6 % (3838) | trop faible |
| 97 | Tambour de Guerre | troupe | 2 | 38.2 | 39.7 ± 1.6 % (3832) | trop faible |
| 98 | Titan de pierre | troupe | 5 | 38.1 | 39.6 ± 1.6 % (3838) | trop faible |
| 99 | Braisillon | troupe | 2 | 38.0 | 39.6 ± 1.5 % (3874) | trop faible |
| 100 | Invasion de Rats | sort | 3 | 33.4 | 36.2 ± 1.5 % (3824) | beaucoup trop faible |
