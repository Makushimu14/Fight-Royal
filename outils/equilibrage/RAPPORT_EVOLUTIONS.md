# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes évolutions seules).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 50.4 % (50 % = aucun)
- Égalités : 1.6 % ; durée moyenne : 235 s ; matchs sans aucune tour détruite : 86.8 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.84 sur 1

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
| bâtiment | 11 | 48.9 |
| sort | 17 | 50.0 |
| troupe | 72 | 50.2 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 50.6 |
| légendaire | 10 | 50.1 |
| rare | 36 | 49.8 |
| épique | 20 | 49.5 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 54.0 |
| 2 | 11 | 51.1 |
| 3 | 33 | 49.5 |
| 4 | 29 | 50.6 |
| 5 | 15 | 48.3 |
| 6 | 9 | 50.6 |
| 7 | 2 | 49.9 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Chevaucheur de Foudre | troupe | 4 | 56.0 | 55.7 ± 1.6 % (3834) | correcte |
| 2 | Meute frénétique | troupe | 2 | 55.3 | 55.2 ± 1.6 % (3882) | correcte |
| 3 | Gardien de Mousse | troupe | 3 | 55.3 | 55.4 ± 1.6 % (3828) | correcte |
| 4 | Baliste | bâtiment | 3 | 55.2 | 54.8 ± 1.6 % (3820) | correcte |
| 5 | Cri des Anciens | sort | 2 | 55.0 | 54.4 ± 1.6 % (3844) | correcte |
| 6 | Artilleur Nain | troupe | 5 | 55.0 | 54.7 ± 1.6 % (3866) | correcte |
| 7 | Alchimiste | troupe | 4 | 54.5 | 54.1 ± 1.6 % (3844) | correcte |
| 8 | Harponneuse | troupe | 4 | 54.2 | 53.5 ± 1.6 % (3828) | correcte |
| 9 | Dresseur de Bêtes | troupe | 4 | 54.2 | 53.8 ± 1.6 % (3840) | correcte |
| 10 | Sapeurs | troupe | 3 | 54.2 | 54.1 ± 1.6 % (3816) | correcte |
| 11 | Colosse de Braise | troupe | 7 | 54.1 | 53.9 ± 1.6 % (3850) | correcte |
| 12 | Légion d'os | troupe | 1 | 54.0 | 53.3 ± 1.6 % (3808) | correcte |
| 13 | Nuée de Rats | troupe | 2 | 53.9 | 53.7 ± 1.6 % (3838) | correcte |
| 14 | Tour de Givre | bâtiment | 4 | 53.8 | 53.5 ± 1.6 % (3844) | correcte |
| 15 | Mage des Cendres | troupe | 5 | 53.7 | 53.4 ± 1.6 % (3842) | correcte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Tempête d'Éclairs | sort | 5 | 43.7 | 44.0 ± 1.6 % (3852) | trop faible |
| 99 | Pantin Écho | troupe | 3 | 44.5 | 44.7 ± 1.6 % (3828) | correcte |
| 98 | Hiver Éternel | sort | 5 | 44.9 | 44.6 ± 1.6 % (3852) | correcte |
| 97 | Porte-Bannière | troupe | 3 | 45.2 | 45.6 ± 1.6 % (3878) | correcte |
| 96 | Coup de Tonnerre | sort | 4 | 45.3 | 45.3 ± 1.6 % (3852) | correcte |
| 95 | Tambour de Guerre | troupe | 2 | 45.3 | 45.7 ± 1.6 % (3832) | correcte |
| 94 | Titan de pierre | troupe | 5 | 45.4 | 45.7 ± 1.6 % (3838) | correcte |
| 93 | Apicultrice | troupe | 3 | 45.4 | 45.7 ± 1.6 % (3840) | correcte |
| 92 | Duelliste | troupe | 3 | 45.5 | 45.9 ± 1.6 % (3846) | correcte |
| 91 | Moine des Vents | troupe | 3 | 45.6 | 45.9 ± 1.6 % (3854) | correcte |
| 90 | Colosse Ancien | troupe | 7 | 45.7 | 45.9 ± 1.6 % (3834) | correcte |
| 89 | Bobine d'Orage | bâtiment | 4 | 45.8 | 45.8 ± 1.6 % (3828) | correcte |
| 88 | Nid de ronces | bâtiment | 3 | 45.8 | 45.4 ± 1.6 % (3830) | correcte |
| 87 | Nécromancienne | troupe | 5 | 46.1 | 45.8 ± 1.6 % (3858) | correcte |
| 86 | Totem Gardien | bâtiment | 4 | 46.4 | 46.6 ± 1.6 % (3852) | correcte |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Chevaucheur de Foudre | troupe | 4 | 56.0 | 55.7 ± 1.6 % (3834) | correcte |
| 2 | Meute frénétique | troupe | 2 | 55.3 | 55.2 ± 1.6 % (3882) | correcte |
| 3 | Gardien de Mousse | troupe | 3 | 55.3 | 55.4 ± 1.6 % (3828) | correcte |
| 4 | Baliste | bâtiment | 3 | 55.2 | 54.8 ± 1.6 % (3820) | correcte |
| 5 | Cri des Anciens | sort | 2 | 55.0 | 54.4 ± 1.6 % (3844) | correcte |
| 6 | Artilleur Nain | troupe | 5 | 55.0 | 54.7 ± 1.6 % (3866) | correcte |
| 7 | Alchimiste | troupe | 4 | 54.5 | 54.1 ± 1.6 % (3844) | correcte |
| 8 | Harponneuse | troupe | 4 | 54.2 | 53.5 ± 1.6 % (3828) | correcte |
| 9 | Dresseur de Bêtes | troupe | 4 | 54.2 | 53.8 ± 1.6 % (3840) | correcte |
| 10 | Sapeurs | troupe | 3 | 54.2 | 54.1 ± 1.6 % (3816) | correcte |
| 11 | Colosse de Braise | troupe | 7 | 54.1 | 53.9 ± 1.6 % (3850) | correcte |
| 12 | Légion d'os | troupe | 1 | 54.0 | 53.3 ± 1.6 % (3808) | correcte |
| 13 | Nuée de Rats | troupe | 2 | 53.9 | 53.7 ± 1.6 % (3838) | correcte |
| 14 | Tour de Givre | bâtiment | 4 | 53.8 | 53.5 ± 1.6 % (3844) | correcte |
| 15 | Mage des Cendres | troupe | 5 | 53.7 | 53.4 ± 1.6 % (3842) | correcte |
| 16 | Vampire des Brumes | troupe | 4 | 53.6 | 53.5 ± 1.6 % (3826) | correcte |
| 17 | Invasion de Rats | sort | 3 | 53.6 | 53.7 ± 1.6 % (3824) | correcte |
| 18 | Gel Soudain | sort | 2 | 53.5 | 53.6 ± 1.6 % (3838) | correcte |
| 19 | Soigneuse de Clairière | troupe | 3 | 53.5 | 52.9 ± 1.6 % (3820) | correcte |
| 20 | Chevalier Maudit | troupe | 6 | 53.3 | 53.0 ± 1.6 % (3848) | correcte |
| 21 | Boule de Roc | sort | 2 | 53.2 | 53.1 ± 1.6 % (3836) | correcte |
| 22 | Garde royale | troupe | 4 | 53.1 | 53.4 ± 1.6 % (3818) | correcte |
| 23 | Scarabée Cuirassé | troupe | 3 | 53.0 | 52.7 ± 1.6 % (3876) | correcte |
| 24 | Marais Gluant | sort | 2 | 53.0 | 52.4 ± 1.6 % (3836) | correcte |
| 25 | Titan de Lave | troupe | 6 | 52.4 | 52.4 ± 1.6 % (3834) | correcte |
| 26 | Sentinelle | troupe | 3 | 52.4 | 52.2 ± 1.6 % (3812) | correcte |
| 27 | Lancier de Choc | troupe | 4 | 52.2 | 51.6 ± 1.6 % (3822) | correcte |
| 28 | Phare Sombre | bâtiment | 3 | 52.0 | 51.9 ± 1.6 % (3866) | correcte |
| 29 | Roi Fantôme | troupe | 5 | 51.9 | 52.0 ± 1.6 % (3812) | correcte |
| 30 | Lame Fantôme | troupe | 4 | 51.8 | 51.7 ± 1.6 % (3844) | correcte |
| 31 | Meute de Loups | troupe | 4 | 51.8 | 51.9 ± 1.6 % (3818) | correcte |
| 32 | Égide | sort | 3 | 51.8 | 51.7 ± 1.6 % (3864) | correcte |
| 33 | Lanceur de Haches | troupe | 3 | 51.6 | 51.9 ± 1.6 % (3854) | correcte |
| 34 | Arbalétrier | troupe | 4 | 51.6 | 51.5 ± 1.6 % (3820) | correcte |
| 35 | Assassin de l'Ombre | troupe | 3 | 51.6 | 51.4 ± 1.6 % (3844) | correcte |
| 36 | Impératrice des Glaces | troupe | 6 | 51.5 | 51.6 ± 1.6 % (3828) | correcte |
| 37 | Vague Temporelle | sort | 4 | 51.4 | 51.4 ± 1.6 % (3858) | correcte |
| 38 | Golem d'Orage | troupe | 6 | 51.4 | 51.2 ± 1.6 % (3828) | correcte |
| 39 | Paladin de l'Aube | troupe | 6 | 51.4 | 51.4 ± 1.6 % (3834) | correcte |
| 40 | Frondeur | troupe | 2 | 51.3 | 51.0 ± 1.6 % (3848) | correcte |
| 41 | Forgeron Vagabond | troupe | 3 | 51.2 | 51.7 ± 1.6 % (3834) | correcte |
| 42 | Nuage Toxique | sort | 3 | 51.2 | 50.8 ± 1.6 % (3874) | correcte |
| 43 | Lutins Voltigeurs | troupe | 3 | 51.2 | 51.6 ± 1.6 % (3788) | correcte |
| 44 | Pluie de braises | sort | 4 | 51.2 | 51.3 ± 1.6 % (3864) | correcte |
| 45 | Brute | troupe | 4 | 51.0 | 51.0 ± 1.6 % (3824) | correcte |
| 46 | Gladiateur au Trident | troupe | 4 | 50.6 | 50.4 ± 1.6 % (3872) | correcte |
| 47 | Chevalier-Dragon | troupe | 6 | 50.6 | 50.6 ± 1.6 % (3830) | correcte |
| 48 | Météore | sort | 5 | 50.6 | 50.2 ± 1.6 % (3846) | correcte |
| 49 | Tisseuse d'Éclairs | troupe | 4 | 50.5 | 50.9 ± 1.6 % (3844) | correcte |
| 50 | Colosse de Rouille | troupe | 6 | 50.2 | 50.3 ± 1.6 % (3804) | correcte |
| 51 | Archer Fantôme | troupe | 4 | 50.1 | 50.2 ± 1.6 % (3820) | correcte |
| 52 | Tour à Flèches | bâtiment | 4 | 50.1 | 50.1 ± 1.6 % (3848) | correcte |
| 53 | Rempart Ambulant | troupe | 5 | 50.0 | 49.9 ± 1.6 % (3846) | correcte |
| 54 | Berserker Nordique | troupe | 3 | 50.0 | 49.7 ± 1.6 % (3850) | correcte |
| 55 | Cavalier Loup | troupe | 4 | 49.8 | 49.7 ± 1.6 % (3836) | correcte |
| 56 | Maraudeur | troupe | 3 | 49.8 | 49.8 ± 1.6 % (3842) | correcte |
| 57 | Cryomancien | troupe | 4 | 49.7 | 49.9 ± 1.6 % (3842) | correcte |
| 58 | Épouvantail | troupe | 3 | 49.0 | 49.0 ± 1.6 % (3848) | correcte |
| 59 | Samouraï | troupe | 4 | 48.9 | 48.7 ± 1.6 % (3834) | correcte |
| 60 | Arcaniste | troupe | 5 | 48.8 | 49.3 ± 1.6 % (3864) | correcte |
| 61 | Gardien du Temps | troupe | 4 | 48.4 | 48.9 ± 1.6 % (3830) | correcte |
| 62 | Faucheuse des Marais | troupe | 4 | 48.4 | 48.3 ± 1.6 % (3800) | correcte |
| 63 | Tireurs jumeaux | troupe | 3 | 48.3 | 48.5 ± 1.6 % (3828) | correcte |
| 64 | Piquier | troupe | 2 | 48.2 | 48.6 ± 1.6 % (3806) | correcte |
| 65 | Archère du Givre | troupe | 3 | 48.2 | 48.7 ± 1.6 % (3880) | correcte |
| 66 | Chamane d'Orage | troupe | 4 | 48.1 | 48.6 ± 1.6 % (3838) | correcte |
| 67 | Tornade | sort | 3 | 48.0 | 48.1 ± 1.6 % (3862) | correcte |
| 68 | Volée de Flèches | sort | 3 | 48.0 | 48.2 ± 1.6 % (3838) | correcte |
| 69 | Arbre-Monde | bâtiment | 6 | 48.0 | 48.1 ± 1.6 % (3842) | correcte |
| 70 | Éclair en Chaîne | sort | 3 | 47.9 | 48.1 ± 1.6 % (3848) | correcte |
| 71 | Crapaud Géant | troupe | 3 | 47.7 | 47.6 ± 1.6 % (3864) | correcte |
| 72 | Le Faucheur | troupe | 5 | 47.7 | 47.6 ± 1.6 % (3842) | correcte |
| 73 | Porte-Brasier | troupe | 4 | 47.6 | 48.0 ± 1.6 % (3838) | correcte |
| 74 | Source de Vie | sort | 3 | 47.6 | 47.4 ± 1.6 % (3844) | correcte |
| 75 | Puits Maudit | bâtiment | 4 | 47.4 | 48.0 ± 1.6 % (3822) | correcte |
| 76 | Tueur de Colosses | troupe | 5 | 47.3 | 47.9 ± 1.6 % (3862) | correcte |
| 77 | Géant de Glace | troupe | 6 | 47.2 | 47.4 ± 1.6 % (3820) | correcte |
| 78 | Braisillon | troupe | 2 | 47.2 | 47.6 ± 1.6 % (3874) | correcte |
| 79 | Miliciens | troupe | 3 | 47.1 | 47.2 ± 1.6 % (3856) | correcte |
| 80 | Danseuse des Lames | troupe | 3 | 47.1 | 46.8 ± 1.6 % (3840) | correcte |
| 81 | Reine des Abeilles | troupe | 5 | 46.9 | 47.1 ± 1.6 % (3882) | correcte |
| 82 | Bûcheron | troupe | 3 | 46.8 | 47.2 ± 1.6 % (3818) | correcte |
| 83 | Autel des Âmes | bâtiment | 5 | 46.7 | 47.0 ± 1.6 % (3822) | correcte |
| 84 | Torcheur | troupe | 2 | 46.6 | 46.6 ± 1.6 % (3834) | correcte |
| 85 | Caserne | bâtiment | 5 | 46.6 | 46.6 ± 1.6 % (3834) | correcte |
| 86 | Totem Gardien | bâtiment | 4 | 46.4 | 46.6 ± 1.6 % (3852) | correcte |
| 87 | Nécromancienne | troupe | 5 | 46.1 | 45.8 ± 1.6 % (3858) | correcte |
| 88 | Nid de ronces | bâtiment | 3 | 45.8 | 45.4 ± 1.6 % (3830) | correcte |
| 89 | Bobine d'Orage | bâtiment | 4 | 45.8 | 45.8 ± 1.6 % (3828) | correcte |
| 90 | Colosse Ancien | troupe | 7 | 45.7 | 45.9 ± 1.6 % (3834) | correcte |
| 91 | Moine des Vents | troupe | 3 | 45.6 | 45.9 ± 1.6 % (3854) | correcte |
| 92 | Duelliste | troupe | 3 | 45.5 | 45.9 ± 1.6 % (3846) | correcte |
| 93 | Apicultrice | troupe | 3 | 45.4 | 45.7 ± 1.6 % (3840) | correcte |
| 94 | Titan de pierre | troupe | 5 | 45.4 | 45.7 ± 1.6 % (3838) | correcte |
| 95 | Tambour de Guerre | troupe | 2 | 45.3 | 45.7 ± 1.6 % (3832) | correcte |
| 96 | Coup de Tonnerre | sort | 4 | 45.3 | 45.3 ± 1.6 % (3852) | correcte |
| 97 | Porte-Bannière | troupe | 3 | 45.2 | 45.6 ± 1.6 % (3878) | correcte |
| 98 | Hiver Éternel | sort | 5 | 44.9 | 44.6 ± 1.6 % (3852) | correcte |
| 99 | Pantin Écho | troupe | 3 | 44.5 | 44.7 ± 1.6 % (3828) | correcte |
| 100 | Tempête d'Éclairs | sort | 5 | 43.7 | 44.0 ± 1.6 % (3852) | trop faible |
