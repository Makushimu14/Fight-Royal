# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes non).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 49.8 % (50 % = aucun)
- Égalités : 23.8 % ; durée moyenne : 233 s ; matchs sans aucune tour détruite : 80.6 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.98 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 6 cartes
- Trop forte : 15 cartes
- Correcte : 59 cartes
- Trop faible : 17 cartes
- Beaucoup trop faible : 3 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 44.9 |
| sort | 17 | 47.3 |
| troupe | 72 | 51.3 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 48.5 |
| légendaire | 10 | 51.8 |
| rare | 36 | 49.7 |
| épique | 20 | 52.0 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 55.3 |
| 2 | 11 | 44.7 |
| 3 | 32 | 48.4 |
| 4 | 30 | 52.6 |
| 5 | 15 | 50.2 |
| 6 | 9 | 51.4 |
| 7 | 2 | 54.1 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Chevaucheur de Foudre | troupe | 4 | 75.4 | 71.4 ± 1.4 % (3834) | beaucoup trop forte |
| 2 | Archer Fantôme | troupe | 4 | 72.6 | 69.2 ± 1.5 % (3820) | beaucoup trop forte |
| 3 | Soigneuse de Clairière | troupe | 3 | 68.9 | 64.9 ± 1.5 % (3820) | beaucoup trop forte |
| 4 | Lanceur de Haches | troupe | 3 | 66.0 | 63.5 ± 1.5 % (3854) | beaucoup trop forte |
| 5 | Tireurs jumeaux | troupe | 3 | 64.4 | 60.9 ± 1.6 % (3828) | beaucoup trop forte |
| 6 | Impératrice des Glaces | troupe | 6 | 62.3 | 59.3 ± 1.6 % (3828) | beaucoup trop forte |
| 7 | Rempart Ambulant | troupe | 5 | 61.0 | 58.8 ± 1.6 % (3846) | trop forte |
| 8 | Arbalétrier | troupe | 4 | 60.9 | 58.0 ± 1.6 % (3820) | trop forte |
| 9 | Le Faucheur | troupe | 5 | 60.3 | 58.7 ± 1.6 % (3842) | trop forte |
| 10 | Artilleur Nain | troupe | 5 | 59.6 | 56.6 ± 1.6 % (3866) | trop forte |
| 11 | Tornade | sort | 3 | 59.6 | 56.9 ± 1.6 % (3862) | trop forte |
| 12 | Cryomancien | troupe | 4 | 58.4 | 56.3 ± 1.6 % (3842) | trop forte |
| 13 | Garde royale | troupe | 4 | 58.3 | 56.5 ± 1.6 % (3818) | trop forte |
| 14 | Lame Fantôme | troupe | 4 | 57.5 | 55.2 ± 1.6 % (3844) | trop forte |
| 15 | Crapaud Géant | troupe | 3 | 57.5 | 56.6 ± 1.6 % (3864) | trop forte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Invasion de Rats | sort | 3 | 31.2 | 35.5 ± 1.5 % (3824) | beaucoup trop faible |
| 99 | Tambour de Guerre | troupe | 2 | 36.6 | 39.7 ± 1.6 % (3832) | beaucoup trop faible |
| 98 | Titan de pierre | troupe | 5 | 38.0 | 41.1 ± 1.6 % (3838) | beaucoup trop faible |
| 97 | Autel des Âmes | bâtiment | 5 | 38.2 | 40.8 ± 1.6 % (3822) | trop faible |
| 96 | Braisillon | troupe | 2 | 38.4 | 41.6 ± 1.6 % (3874) | trop faible |
| 95 | Moine des Vents | troupe | 3 | 38.8 | 41.0 ± 1.6 % (3854) | trop faible |
| 94 | Porte-Bannière | troupe | 3 | 39.5 | 42.0 ± 1.6 % (3878) | trop faible |
| 93 | Nuée de Rats | troupe | 2 | 40.1 | 42.0 ± 1.6 % (3838) | trop faible |
| 92 | Lutins Voltigeurs | troupe | 3 | 40.1 | 42.2 ± 1.6 % (3788) | trop faible |
| 91 | Torcheur | troupe | 2 | 40.4 | 42.3 ± 1.6 % (3834) | trop faible |
| 90 | Totem Gardien | bâtiment | 4 | 40.4 | 41.7 ± 1.6 % (3852) | trop faible |
| 89 | Nid de ronces | bâtiment | 3 | 40.6 | 42.5 ± 1.6 % (3830) | trop faible |
| 88 | Caserne | bâtiment | 5 | 40.7 | 42.4 ± 1.6 % (3834) | trop faible |
| 87 | Miliciens | troupe | 3 | 40.8 | 43.1 ± 1.6 % (3856) | trop faible |
| 86 | Duelliste | troupe | 3 | 41.0 | 43.3 ± 1.6 % (3846) | trop faible |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Chevaucheur de Foudre | troupe | 4 | 75.4 | 71.4 ± 1.4 % (3834) | beaucoup trop forte |
| 2 | Archer Fantôme | troupe | 4 | 72.6 | 69.2 ± 1.5 % (3820) | beaucoup trop forte |
| 3 | Soigneuse de Clairière | troupe | 3 | 68.9 | 64.9 ± 1.5 % (3820) | beaucoup trop forte |
| 4 | Lanceur de Haches | troupe | 3 | 66.0 | 63.5 ± 1.5 % (3854) | beaucoup trop forte |
| 5 | Tireurs jumeaux | troupe | 3 | 64.4 | 60.9 ± 1.6 % (3828) | beaucoup trop forte |
| 6 | Impératrice des Glaces | troupe | 6 | 62.3 | 59.3 ± 1.6 % (3828) | beaucoup trop forte |
| 7 | Rempart Ambulant | troupe | 5 | 61.0 | 58.8 ± 1.6 % (3846) | trop forte |
| 8 | Arbalétrier | troupe | 4 | 60.9 | 58.0 ± 1.6 % (3820) | trop forte |
| 9 | Le Faucheur | troupe | 5 | 60.3 | 58.7 ± 1.6 % (3842) | trop forte |
| 10 | Artilleur Nain | troupe | 5 | 59.6 | 56.6 ± 1.6 % (3866) | trop forte |
| 11 | Tornade | sort | 3 | 59.6 | 56.9 ± 1.6 % (3862) | trop forte |
| 12 | Cryomancien | troupe | 4 | 58.4 | 56.3 ± 1.6 % (3842) | trop forte |
| 13 | Garde royale | troupe | 4 | 58.3 | 56.5 ± 1.6 % (3818) | trop forte |
| 14 | Lame Fantôme | troupe | 4 | 57.5 | 55.2 ± 1.6 % (3844) | trop forte |
| 15 | Crapaud Géant | troupe | 3 | 57.5 | 56.6 ± 1.6 % (3864) | trop forte |
| 16 | Mage des Cendres | troupe | 5 | 57.0 | 54.9 ± 1.6 % (3842) | trop forte |
| 17 | Golem d'Orage | troupe | 6 | 57.0 | 55.2 ± 1.6 % (3828) | trop forte |
| 18 | Forgeron Vagabond | troupe | 3 | 57.0 | 55.5 ± 1.6 % (3834) | trop forte |
| 19 | Gardien du Temps | troupe | 4 | 56.6 | 55.1 ± 1.6 % (3830) | trop forte |
| 20 | Meute de Loups | troupe | 4 | 56.5 | 55.7 ± 1.6 % (3818) | trop forte |
| 21 | Scarabée Cuirassé | troupe | 3 | 56.3 | 54.9 ± 1.6 % (3876) | trop forte |
| 22 | Colosse Ancien | troupe | 7 | 55.4 | 54.8 ± 1.6 % (3834) | correcte |
| 23 | Légion d'os | troupe | 1 | 55.3 | 53.7 ± 1.6 % (3808) | correcte |
| 24 | Gladiateur au Trident | troupe | 4 | 55.2 | 55.1 ± 1.6 % (3872) | correcte |
| 25 | Lancier de Choc | troupe | 4 | 54.4 | 53.2 ± 1.6 % (3822) | correcte |
| 26 | Hiver Éternel | sort | 5 | 54.4 | 52.7 ± 1.6 % (3852) | correcte |
| 27 | Samouraï | troupe | 4 | 53.9 | 52.7 ± 1.6 % (3834) | correcte |
| 28 | Météore | sort | 5 | 53.5 | 52.5 ± 1.6 % (3846) | correcte |
| 29 | Sapeurs | troupe | 3 | 53.2 | 51.9 ± 1.6 % (3816) | correcte |
| 30 | Tour de Givre | bâtiment | 4 | 53.2 | 52.6 ± 1.6 % (3844) | correcte |
| 31 | Assassin de l'Ombre | troupe | 3 | 53.1 | 53.1 ± 1.6 % (3844) | correcte |
| 32 | Harponneuse | troupe | 4 | 52.8 | 52.2 ± 1.6 % (3828) | correcte |
| 33 | Colosse de Braise | troupe | 7 | 52.8 | 52.8 ± 1.6 % (3850) | correcte |
| 34 | Baliste | bâtiment | 3 | 52.7 | 52.1 ± 1.6 % (3820) | correcte |
| 35 | Roi Fantôme | troupe | 5 | 52.7 | 53.4 ± 1.6 % (3812) | correcte |
| 36 | Colosse de Rouille | troupe | 6 | 52.6 | 52.1 ± 1.6 % (3804) | correcte |
| 37 | Titan de Lave | troupe | 6 | 52.5 | 51.7 ± 1.6 % (3834) | correcte |
| 38 | Coup de Tonnerre | sort | 4 | 51.8 | 51.1 ± 1.6 % (3852) | correcte |
| 39 | Vampire des Brumes | troupe | 4 | 51.5 | 50.8 ± 1.6 % (3826) | correcte |
| 40 | Arcaniste | troupe | 5 | 51.5 | 51.8 ± 1.6 % (3864) | correcte |
| 41 | Frondeur | troupe | 2 | 51.3 | 51.2 ± 1.6 % (3848) | correcte |
| 42 | Brute | troupe | 4 | 51.3 | 50.8 ± 1.6 % (3824) | correcte |
| 43 | Tisseuse d'Éclairs | troupe | 4 | 51.2 | 51.0 ± 1.6 % (3844) | correcte |
| 44 | Chevalier-Dragon | troupe | 6 | 50.7 | 51.0 ± 1.6 % (3830) | correcte |
| 45 | Cavalier Loup | troupe | 4 | 50.6 | 50.1 ± 1.6 % (3836) | correcte |
| 46 | Maraudeur | troupe | 3 | 50.1 | 50.2 ± 1.6 % (3842) | correcte |
| 47 | Boule de Roc | sort | 2 | 49.6 | 50.2 ± 1.6 % (3836) | correcte |
| 48 | Dresseur de Bêtes | troupe | 4 | 49.6 | 49.7 ± 1.6 % (3840) | correcte |
| 49 | Paladin de l'Aube | troupe | 6 | 49.3 | 49.9 ± 1.6 % (3834) | correcte |
| 50 | Meute frénétique | troupe | 2 | 49.2 | 49.8 ± 1.6 % (3882) | correcte |
| 51 | Chamane d'Orage | troupe | 4 | 49.1 | 49.5 ± 1.6 % (3838) | correcte |
| 52 | Chevalier Maudit | troupe | 6 | 48.9 | 48.2 ± 1.6 % (3848) | correcte |
| 53 | Alchimiste | troupe | 4 | 48.7 | 48.6 ± 1.6 % (3844) | correcte |
| 54 | Reine des Abeilles | troupe | 5 | 48.5 | 48.7 ± 1.6 % (3882) | correcte |
| 55 | Gel Soudain | sort | 2 | 48.4 | 49.4 ± 1.6 % (3838) | correcte |
| 56 | Nuage Toxique | sort | 3 | 48.3 | 47.4 ± 1.6 % (3874) | correcte |
| 57 | Sentinelle | troupe | 3 | 48.0 | 48.2 ± 1.6 % (3812) | correcte |
| 58 | Tueur de Colosses | troupe | 5 | 47.9 | 49.2 ± 1.6 % (3862) | correcte |
| 59 | Pluie de braises | sort | 4 | 47.6 | 48.0 ± 1.6 % (3864) | correcte |
| 60 | Arbre-Monde | bâtiment | 6 | 47.3 | 47.9 ± 1.6 % (3842) | correcte |
| 61 | Nécromancienne | troupe | 5 | 47.1 | 47.4 ± 1.6 % (3858) | correcte |
| 62 | Faucheuse des Marais | troupe | 4 | 47.1 | 47.7 ± 1.6 % (3800) | correcte |
| 63 | Volée de Flèches | sort | 3 | 47.1 | 48.3 ± 1.6 % (3838) | correcte |
| 64 | Tour à Flèches | bâtiment | 4 | 47.0 | 47.3 ± 1.6 % (3848) | correcte |
| 65 | Source de Vie | sort | 3 | 46.6 | 47.2 ± 1.6 % (3844) | correcte |
| 66 | Berserker Nordique | troupe | 3 | 46.5 | 46.7 ± 1.6 % (3850) | correcte |
| 67 | Marais Gluant | sort | 2 | 46.4 | 45.8 ± 1.6 % (3836) | correcte |
| 68 | Pantin Écho | troupe | 3 | 46.4 | 46.7 ± 1.6 % (3828) | correcte |
| 69 | Puits Maudit | bâtiment | 4 | 46.4 | 47.7 ± 1.6 % (3822) | correcte |
| 70 | Piquier | troupe | 2 | 46.3 | 47.9 ± 1.6 % (3806) | correcte |
| 71 | Vague Temporelle | sort | 4 | 46.0 | 46.4 ± 1.6 % (3858) | correcte |
| 72 | Épouvantail | troupe | 3 | 46.0 | 47.1 ± 1.6 % (3848) | correcte |
| 73 | Gardien de Mousse | troupe | 3 | 45.7 | 46.6 ± 1.6 % (3828) | correcte |
| 74 | Porte-Brasier | troupe | 4 | 45.7 | 46.8 ± 1.6 % (3838) | correcte |
| 75 | Bobine d'Orage | bâtiment | 4 | 44.8 | 45.5 ± 1.6 % (3828) | correcte |
| 76 | Apicultrice | troupe | 3 | 44.7 | 45.7 ± 1.6 % (3840) | correcte |
| 77 | Cri des Anciens | sort | 2 | 44.5 | 45.0 ± 1.6 % (3844) | correcte |
| 78 | Archère du Givre | troupe | 3 | 44.5 | 45.6 ± 1.6 % (3880) | correcte |
| 79 | Égide | sort | 3 | 44.4 | 46.0 ± 1.6 % (3864) | correcte |
| 80 | Bûcheron | troupe | 3 | 44.0 | 45.5 ± 1.6 % (3818) | correcte |
| 81 | Éclair en Chaîne | sort | 3 | 43.1 | 44.7 ± 1.6 % (3848) | trop faible |
| 82 | Phare Sombre | bâtiment | 4 | 43.1 | 44.6 ± 1.6 % (3866) | trop faible |
| 83 | Tempête d'Éclairs | sort | 5 | 42.2 | 45.6 ± 1.6 % (3852) | trop faible |
| 84 | Danseuse des Lames | troupe | 3 | 42.1 | 43.3 ± 1.6 % (3840) | trop faible |
| 85 | Géant de Glace | troupe | 6 | 42.0 | 44.3 ± 1.6 % (3820) | trop faible |
| 86 | Duelliste | troupe | 3 | 41.0 | 43.3 ± 1.6 % (3846) | trop faible |
| 87 | Miliciens | troupe | 3 | 40.8 | 43.1 ± 1.6 % (3856) | trop faible |
| 88 | Caserne | bâtiment | 5 | 40.7 | 42.4 ± 1.6 % (3834) | trop faible |
| 89 | Nid de ronces | bâtiment | 3 | 40.6 | 42.5 ± 1.6 % (3830) | trop faible |
| 90 | Totem Gardien | bâtiment | 4 | 40.4 | 41.7 ± 1.6 % (3852) | trop faible |
| 91 | Torcheur | troupe | 2 | 40.4 | 42.3 ± 1.6 % (3834) | trop faible |
| 92 | Lutins Voltigeurs | troupe | 3 | 40.1 | 42.2 ± 1.6 % (3788) | trop faible |
| 93 | Nuée de Rats | troupe | 2 | 40.1 | 42.0 ± 1.6 % (3838) | trop faible |
| 94 | Porte-Bannière | troupe | 3 | 39.5 | 42.0 ± 1.6 % (3878) | trop faible |
| 95 | Moine des Vents | troupe | 3 | 38.8 | 41.0 ± 1.6 % (3854) | trop faible |
| 96 | Braisillon | troupe | 2 | 38.4 | 41.6 ± 1.6 % (3874) | trop faible |
| 97 | Autel des Âmes | bâtiment | 5 | 38.2 | 40.8 ± 1.6 % (3822) | trop faible |
| 98 | Titan de pierre | troupe | 5 | 38.0 | 41.1 ± 1.6 % (3838) | beaucoup trop faible |
| 99 | Tambour de Guerre | troupe | 2 | 36.6 | 39.7 ± 1.6 % (3832) | beaucoup trop faible |
| 100 | Invasion de Rats | sort | 3 | 31.2 | 35.5 ± 1.5 % (3824) | beaucoup trop faible |
