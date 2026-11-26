# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes non).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 49.8 % (50 % = aucun)
- Égalités : 4.0 % ; durée moyenne : 233 s ; matchs sans aucune tour détruite : 80.5 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.97 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 9 cartes
- Trop forte : 14 cartes
- Correcte : 50 cartes
- Trop faible : 20 cartes
- Beaucoup trop faible : 7 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 43.8 |
| sort | 17 | 52.7 |
| troupe | 72 | 50.2 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 49.5 |
| légendaire | 10 | 50.9 |
| rare | 36 | 48.8 |
| épique | 20 | 52.0 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 56.2 |
| 2 | 11 | 45.2 |
| 3 | 32 | 48.2 |
| 4 | 30 | 52.7 |
| 5 | 15 | 50.1 |
| 6 | 9 | 50.7 |
| 7 | 2 | 53.2 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Météore | sort | 5 | 79.6 | 72.7 ± 1.4 % (3846) | beaucoup trop forte |
| 2 | Chevaucheur de Foudre | troupe | 4 | 76.3 | 70.0 ± 1.4 % (3834) | beaucoup trop forte |
| 3 | Coup de Tonnerre | sort | 4 | 72.8 | 66.9 ± 1.5 % (3852) | beaucoup trop forte |
| 4 | Archer Fantôme | troupe | 4 | 72.1 | 67.1 ± 1.5 % (3820) | beaucoup trop forte |
| 5 | Soigneuse de Clairière | troupe | 3 | 71.2 | 65.7 ± 1.5 % (3820) | beaucoup trop forte |
| 6 | Tireurs jumeaux | troupe | 3 | 66.1 | 61.3 ± 1.5 % (3828) | beaucoup trop forte |
| 7 | Lanceur de Haches | troupe | 3 | 65.8 | 62.8 ± 1.5 % (3854) | beaucoup trop forte |
| 8 | Boule de Roc | sort | 2 | 64.4 | 60.2 ± 1.6 % (3836) | beaucoup trop forte |
| 9 | Impératrice des Glaces | troupe | 6 | 62.9 | 58.9 ± 1.6 % (3828) | beaucoup trop forte |
| 10 | Nuage Toxique | sort | 3 | 60.7 | 56.5 ± 1.6 % (3874) | trop forte |
| 11 | Arbalétrier | troupe | 4 | 60.5 | 57.1 ± 1.6 % (3820) | trop forte |
| 12 | Rempart Ambulant | troupe | 5 | 60.1 | 57.1 ± 1.6 % (3846) | trop forte |
| 13 | Lame Fantôme | troupe | 4 | 59.5 | 56.2 ± 1.6 % (3844) | trop forte |
| 14 | Golem d'Orage | troupe | 6 | 59.5 | 55.9 ± 1.6 % (3828) | trop forte |
| 15 | Cryomancien | troupe | 4 | 59.2 | 56.7 ± 1.6 % (3842) | trop forte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Invasion de Rats | sort | 3 | 30.7 | 36.6 ± 1.5 % (3824) | beaucoup trop faible |
| 99 | Tambour de Guerre | troupe | 2 | 35.0 | 39.6 ± 1.6 % (3832) | beaucoup trop faible |
| 98 | Titan de pierre | troupe | 5 | 35.3 | 40.1 ± 1.6 % (3838) | beaucoup trop faible |
| 97 | Braisillon | troupe | 2 | 36.3 | 40.4 ± 1.6 % (3874) | beaucoup trop faible |
| 96 | Porte-Bannière | troupe | 3 | 36.4 | 40.5 ± 1.6 % (3878) | beaucoup trop faible |
| 95 | Torcheur | troupe | 2 | 37.5 | 40.6 ± 1.6 % (3834) | beaucoup trop faible |
| 94 | Moine des Vents | troupe | 3 | 37.5 | 40.8 ± 1.6 % (3854) | beaucoup trop faible |
| 93 | Nid de ronces | bâtiment | 3 | 38.1 | 41.5 ± 1.6 % (3830) | trop faible |
| 92 | Autel des Âmes | bâtiment | 5 | 38.3 | 41.7 ± 1.6 % (3822) | trop faible |
| 91 | Nuée de Rats | troupe | 2 | 38.4 | 41.8 ± 1.6 % (3838) | trop faible |
| 90 | Duelliste | troupe | 3 | 39.4 | 42.7 ± 1.6 % (3846) | trop faible |
| 89 | Lutins Voltigeurs | troupe | 3 | 39.6 | 42.7 ± 1.6 % (3788) | trop faible |
| 88 | Caserne | bâtiment | 5 | 40.1 | 42.4 ± 1.6 % (3834) | trop faible |
| 87 | Miliciens | troupe | 3 | 40.2 | 43.5 ± 1.6 % (3856) | trop faible |
| 86 | Apicultrice | troupe | 3 | 40.6 | 43.2 ± 1.6 % (3840) | trop faible |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Météore | sort | 5 | 79.6 | 72.7 ± 1.4 % (3846) | beaucoup trop forte |
| 2 | Chevaucheur de Foudre | troupe | 4 | 76.3 | 70.0 ± 1.4 % (3834) | beaucoup trop forte |
| 3 | Coup de Tonnerre | sort | 4 | 72.8 | 66.9 ± 1.5 % (3852) | beaucoup trop forte |
| 4 | Archer Fantôme | troupe | 4 | 72.1 | 67.1 ± 1.5 % (3820) | beaucoup trop forte |
| 5 | Soigneuse de Clairière | troupe | 3 | 71.2 | 65.7 ± 1.5 % (3820) | beaucoup trop forte |
| 6 | Tireurs jumeaux | troupe | 3 | 66.1 | 61.3 ± 1.5 % (3828) | beaucoup trop forte |
| 7 | Lanceur de Haches | troupe | 3 | 65.8 | 62.8 ± 1.5 % (3854) | beaucoup trop forte |
| 8 | Boule de Roc | sort | 2 | 64.4 | 60.2 ± 1.6 % (3836) | beaucoup trop forte |
| 9 | Impératrice des Glaces | troupe | 6 | 62.9 | 58.9 ± 1.6 % (3828) | beaucoup trop forte |
| 10 | Nuage Toxique | sort | 3 | 60.7 | 56.5 ± 1.6 % (3874) | trop forte |
| 11 | Arbalétrier | troupe | 4 | 60.5 | 57.1 ± 1.6 % (3820) | trop forte |
| 12 | Rempart Ambulant | troupe | 5 | 60.1 | 57.1 ± 1.6 % (3846) | trop forte |
| 13 | Lame Fantôme | troupe | 4 | 59.5 | 56.2 ± 1.6 % (3844) | trop forte |
| 14 | Golem d'Orage | troupe | 6 | 59.5 | 55.9 ± 1.6 % (3828) | trop forte |
| 15 | Cryomancien | troupe | 4 | 59.2 | 56.7 ± 1.6 % (3842) | trop forte |
| 16 | Artilleur Nain | troupe | 5 | 59.0 | 55.8 ± 1.6 % (3866) | trop forte |
| 17 | Pluie de braises | sort | 4 | 58.9 | 56.2 ± 1.6 % (3864) | trop forte |
| 18 | Le Faucheur | troupe | 5 | 58.5 | 56.7 ± 1.6 % (3842) | trop forte |
| 19 | Éclair en Chaîne | sort | 3 | 58.4 | 55.7 ± 1.6 % (3848) | trop forte |
| 20 | Garde royale | troupe | 4 | 57.4 | 55.4 ± 1.6 % (3818) | trop forte |
| 21 | Crapaud Géant | troupe | 3 | 57.2 | 56.7 ± 1.6 % (3864) | trop forte |
| 22 | Volée de Flèches | sort | 3 | 56.6 | 55.2 ± 1.6 % (3838) | trop forte |
| 23 | Légion d'os | troupe | 1 | 56.2 | 53.9 ± 1.6 % (3808) | trop forte |
| 24 | Gardien du Temps | troupe | 4 | 55.5 | 53.9 ± 1.6 % (3830) | correcte |
| 25 | Forgeron Vagabond | troupe | 3 | 55.3 | 54.1 ± 1.6 % (3834) | correcte |
| 26 | Meute de Loups | troupe | 4 | 54.8 | 54.2 ± 1.6 % (3818) | correcte |
| 27 | Mage des Cendres | troupe | 5 | 54.8 | 53.6 ± 1.6 % (3842) | correcte |
| 28 | Sapeurs | troupe | 3 | 54.2 | 52.6 ± 1.6 % (3816) | correcte |
| 29 | Colosse Ancien | troupe | 7 | 54.1 | 53.5 ± 1.6 % (3834) | correcte |
| 30 | Gladiateur au Trident | troupe | 4 | 53.4 | 53.3 ± 1.6 % (3872) | correcte |
| 31 | Assassin de l'Ombre | troupe | 3 | 53.0 | 52.9 ± 1.6 % (3844) | correcte |
| 32 | Lancier de Choc | troupe | 4 | 52.7 | 52.2 ± 1.6 % (3822) | correcte |
| 33 | Gel Soudain | sort | 2 | 52.6 | 52.3 ± 1.6 % (3838) | correcte |
| 34 | Colosse de Braise | troupe | 7 | 52.3 | 52.5 ± 1.6 % (3850) | correcte |
| 35 | Harponneuse | troupe | 4 | 52.0 | 51.1 ± 1.6 % (3828) | correcte |
| 36 | Tour de Givre | bâtiment | 4 | 51.9 | 51.5 ± 1.6 % (3844) | correcte |
| 37 | Scarabée Cuirassé | troupe | 3 | 51.9 | 51.2 ± 1.6 % (3876) | correcte |
| 38 | Samouraï | troupe | 4 | 51.3 | 50.3 ± 1.6 % (3834) | correcte |
| 39 | Baliste | bâtiment | 3 | 51.2 | 50.7 ± 1.6 % (3820) | correcte |
| 40 | Roi Fantôme | troupe | 5 | 50.9 | 52.0 ± 1.6 % (3812) | correcte |
| 41 | Chevalier-Dragon | troupe | 6 | 50.8 | 51.3 ± 1.6 % (3830) | correcte |
| 42 | Tisseuse d'Éclairs | troupe | 4 | 50.7 | 50.4 ± 1.6 % (3844) | correcte |
| 43 | Brute | troupe | 4 | 50.6 | 50.2 ± 1.6 % (3824) | correcte |
| 44 | Maraudeur | troupe | 3 | 50.5 | 49.5 ± 1.6 % (3842) | correcte |
| 45 | Titan de Lave | troupe | 6 | 50.4 | 50.1 ± 1.6 % (3834) | correcte |
| 46 | Frondeur | troupe | 2 | 50.2 | 50.7 ± 1.6 % (3848) | correcte |
| 47 | Colosse de Rouille | troupe | 6 | 50.1 | 49.8 ± 1.6 % (3804) | correcte |
| 48 | Cavalier Loup | troupe | 4 | 50.0 | 49.5 ± 1.6 % (3836) | correcte |
| 49 | Vampire des Brumes | troupe | 4 | 49.6 | 49.2 ± 1.6 % (3826) | correcte |
| 50 | Marais Gluant | sort | 2 | 49.2 | 48.2 ± 1.6 % (3836) | correcte |
| 51 | Arcaniste | troupe | 5 | 48.4 | 49.2 ± 1.6 % (3864) | correcte |
| 52 | Paladin de l'Aube | troupe | 6 | 48.3 | 48.9 ± 1.6 % (3834) | correcte |
| 53 | Faucheuse des Marais | troupe | 4 | 48.2 | 49.1 ± 1.6 % (3800) | correcte |
| 54 | Dresseur de Bêtes | troupe | 4 | 48.1 | 49.0 ± 1.6 % (3840) | correcte |
| 55 | Reine des Abeilles | troupe | 5 | 48.0 | 48.4 ± 1.6 % (3882) | correcte |
| 56 | Tornade | sort | 3 | 47.2 | 48.1 ± 1.6 % (3862) | correcte |
| 57 | Meute frénétique | troupe | 2 | 46.9 | 48.4 ± 1.6 % (3882) | correcte |
| 58 | Arbre-Monde | bâtiment | 6 | 46.8 | 47.1 ± 1.6 % (3842) | correcte |
| 59 | Nécromancienne | troupe | 5 | 46.8 | 46.4 ± 1.6 % (3858) | correcte |
| 60 | Tour à Flèches | bâtiment | 4 | 46.6 | 46.8 ± 1.6 % (3848) | correcte |
| 61 | Alchimiste | troupe | 4 | 46.4 | 46.5 ± 1.6 % (3844) | correcte |
| 62 | Chevalier Maudit | troupe | 6 | 46.4 | 46.5 ± 1.6 % (3848) | correcte |
| 63 | Chamane d'Orage | troupe | 4 | 46.4 | 47.7 ± 1.6 % (3838) | correcte |
| 64 | Pantin Écho | troupe | 3 | 45.8 | 46.5 ± 1.6 % (3828) | correcte |
| 65 | Source de Vie | sort | 3 | 45.8 | 46.7 ± 1.6 % (3844) | correcte |
| 66 | Sentinelle | troupe | 3 | 45.3 | 46.0 ± 1.6 % (3812) | correcte |
| 67 | Hiver Éternel | sort | 5 | 44.9 | 45.8 ± 1.6 % (3852) | correcte |
| 68 | Égide | sort | 3 | 44.7 | 46.5 ± 1.6 % (3864) | correcte |
| 69 | Gardien de Mousse | troupe | 3 | 44.5 | 45.8 ± 1.6 % (3828) | correcte |
| 70 | Bobine d'Orage | bâtiment | 4 | 44.3 | 45.7 ± 1.6 % (3828) | correcte |
| 71 | Épouvantail | troupe | 3 | 44.3 | 46.4 ± 1.6 % (3848) | correcte |
| 72 | Tueur de Colosses | troupe | 5 | 44.2 | 47.1 ± 1.6 % (3862) | correcte |
| 73 | Vague Temporelle | sort | 4 | 44.1 | 44.9 ± 1.6 % (3858) | correcte |
| 74 | Porte-Brasier | troupe | 4 | 44.0 | 46.2 ± 1.6 % (3838) | trop faible |
| 75 | Cri des Anciens | sort | 2 | 43.7 | 45.3 ± 1.6 % (3844) | trop faible |
| 76 | Berserker Nordique | troupe | 3 | 43.0 | 44.6 ± 1.6 % (3850) | trop faible |
| 77 | Archère du Givre | troupe | 3 | 42.9 | 44.8 ± 1.6 % (3880) | trop faible |
| 78 | Bûcheron | troupe | 3 | 42.9 | 44.6 ± 1.6 % (3818) | trop faible |
| 79 | Puits Maudit | bâtiment | 4 | 42.7 | 45.3 ± 1.6 % (3822) | trop faible |
| 80 | Piquier | troupe | 2 | 42.6 | 46.0 ± 1.6 % (3806) | trop faible |
| 81 | Tempête d'Éclairs | sort | 5 | 42.2 | 46.4 ± 1.6 % (3852) | trop faible |
| 82 | Danseuse des Lames | troupe | 3 | 41.5 | 43.7 ± 1.6 % (3840) | trop faible |
| 83 | Géant de Glace | troupe | 6 | 40.8 | 44.3 ± 1.6 % (3820) | trop faible |
| 84 | Phare Sombre | bâtiment | 4 | 40.7 | 43.3 ± 1.6 % (3866) | trop faible |
| 85 | Totem Gardien | bâtiment | 4 | 40.6 | 43.0 ± 1.6 % (3852) | trop faible |
| 86 | Apicultrice | troupe | 3 | 40.6 | 43.2 ± 1.6 % (3840) | trop faible |
| 87 | Miliciens | troupe | 3 | 40.2 | 43.5 ± 1.6 % (3856) | trop faible |
| 88 | Caserne | bâtiment | 5 | 40.1 | 42.4 ± 1.6 % (3834) | trop faible |
| 89 | Lutins Voltigeurs | troupe | 3 | 39.6 | 42.7 ± 1.6 % (3788) | trop faible |
| 90 | Duelliste | troupe | 3 | 39.4 | 42.7 ± 1.6 % (3846) | trop faible |
| 91 | Nuée de Rats | troupe | 2 | 38.4 | 41.8 ± 1.6 % (3838) | trop faible |
| 92 | Autel des Âmes | bâtiment | 5 | 38.3 | 41.7 ± 1.6 % (3822) | trop faible |
| 93 | Nid de ronces | bâtiment | 3 | 38.1 | 41.5 ± 1.6 % (3830) | trop faible |
| 94 | Moine des Vents | troupe | 3 | 37.5 | 40.8 ± 1.6 % (3854) | beaucoup trop faible |
| 95 | Torcheur | troupe | 2 | 37.5 | 40.6 ± 1.6 % (3834) | beaucoup trop faible |
| 96 | Porte-Bannière | troupe | 3 | 36.4 | 40.5 ± 1.6 % (3878) | beaucoup trop faible |
| 97 | Braisillon | troupe | 2 | 36.3 | 40.4 ± 1.6 % (3874) | beaucoup trop faible |
| 98 | Titan de pierre | troupe | 5 | 35.3 | 40.1 ± 1.6 % (3838) | beaucoup trop faible |
| 99 | Tambour de Guerre | troupe | 2 | 35.0 | 39.6 ± 1.6 % (3832) | beaucoup trop faible |
| 100 | Invasion de Rats | sort | 3 | 30.7 | 36.6 ± 1.5 % (3824) | beaucoup trop faible |
