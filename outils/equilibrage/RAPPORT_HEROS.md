# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 22001, niveau 1, formes héros seuls).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 49.7 % (50 % = aucun)
- Égalités : 1.8 % ; durée moyenne : 236 s ; matchs sans aucune tour détruite : 89.7 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.88 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 0 cartes
- Trop forte : 0 cartes
- Correcte : 95 cartes
- Trop faible : 5 cartes
- Beaucoup trop faible : 0 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 47.7 |
| sort | 17 | 50.5 |
| troupe | 72 | 50.2 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 49.9 |
| légendaire | 10 | 50.0 |
| rare | 36 | 50.4 |
| épique | 20 | 49.4 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 54.1 |
| 2 | 11 | 50.1 |
| 3 | 33 | 49.6 |
| 4 | 29 | 50.5 |
| 5 | 15 | 48.9 |
| 6 | 9 | 50.7 |
| 7 | 2 | 50.9 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Chevaucheur de Foudre | troupe | 4 | 55.9 | 55.8 ± 1.6 % (3834) | correcte |
| 2 | Dresseur de Bêtes | troupe | 4 | 54.8 | 54.8 ± 1.6 % (3826) | correcte |
| 3 | Golem d'Orage | troupe | 6 | 54.6 | 54.2 ± 1.6 % (3834) | correcte |
| 4 | Éclair en Chaîne | sort | 3 | 54.3 | 54.4 ± 1.6 % (3826) | correcte |
| 5 | Meute frénétique | troupe | 2 | 54.2 | 53.8 ± 1.6 % (3808) | correcte |
| 6 | Légion d'os | troupe | 1 | 54.1 | 54.2 ± 1.6 % (3838) | correcte |
| 7 | Tempête d'Éclairs | sort | 5 | 54.0 | 54.0 ± 1.6 % (3830) | correcte |
| 8 | Arbalétrier | troupe | 4 | 53.9 | 54.0 ± 1.6 % (3832) | correcte |
| 9 | Garde royale | troupe | 4 | 53.9 | 53.6 ± 1.6 % (3836) | correcte |
| 10 | Assassin de l'Ombre | troupe | 3 | 53.8 | 53.6 ± 1.6 % (3852) | correcte |
| 11 | Nuage Toxique | sort | 3 | 53.6 | 53.4 ± 1.6 % (3880) | correcte |
| 12 | Titan de pierre | troupe | 5 | 53.5 | 53.0 ± 1.6 % (3872) | correcte |
| 13 | Colosse Ancien | troupe | 7 | 53.5 | 53.4 ± 1.6 % (3830) | correcte |
| 14 | Cavalier Loup | troupe | 4 | 53.4 | 53.5 ± 1.6 % (3846) | correcte |
| 15 | Égide | sort | 3 | 53.3 | 52.5 ± 1.6 % (3828) | correcte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Reine des Abeilles | troupe | 5 | 43.0 | 43.1 ± 1.6 % (3858) | trop faible |
| 99 | Nid de ronces | bâtiment | 3 | 43.6 | 44.0 ± 1.6 % (3860) | trop faible |
| 98 | Nécromancienne | troupe | 5 | 43.6 | 44.0 ± 1.6 % (3866) | trop faible |
| 97 | Hiver Éternel | sort | 5 | 43.8 | 44.4 ± 1.6 % (3804) | trop faible |
| 96 | Tambour de Guerre | troupe | 2 | 43.8 | 43.9 ± 1.6 % (3814) | trop faible |
| 95 | Apicultrice | troupe | 3 | 44.8 | 44.9 ± 1.6 % (3882) | correcte |
| 94 | Miliciens | troupe | 3 | 45.0 | 45.1 ± 1.6 % (3866) | correcte |
| 93 | Arbre-Monde | bâtiment | 6 | 45.5 | 46.2 ± 1.6 % (3832) | correcte |
| 92 | Vague Temporelle | sort | 4 | 45.6 | 45.7 ± 1.6 % (3834) | correcte |
| 91 | Archère du Givre | troupe | 3 | 45.7 | 45.8 ± 1.6 % (3802) | correcte |
| 90 | Autel des Âmes | bâtiment | 5 | 45.9 | 46.4 ± 1.6 % (3830) | correcte |
| 89 | Porte-Bannière | troupe | 3 | 46.0 | 46.4 ± 1.6 % (3852) | correcte |
| 88 | Torcheur | troupe | 2 | 46.1 | 46.3 ± 1.6 % (3838) | correcte |
| 87 | Puits Maudit | bâtiment | 4 | 46.3 | 46.4 ± 1.6 % (3832) | correcte |
| 86 | Invasion de Rats | sort | 3 | 46.4 | 46.3 ± 1.6 % (3834) | correcte |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Chevaucheur de Foudre | troupe | 4 | 55.9 | 55.8 ± 1.6 % (3834) | correcte |
| 2 | Dresseur de Bêtes | troupe | 4 | 54.8 | 54.8 ± 1.6 % (3826) | correcte |
| 3 | Golem d'Orage | troupe | 6 | 54.6 | 54.2 ± 1.6 % (3834) | correcte |
| 4 | Éclair en Chaîne | sort | 3 | 54.3 | 54.4 ± 1.6 % (3826) | correcte |
| 5 | Meute frénétique | troupe | 2 | 54.2 | 53.8 ± 1.6 % (3808) | correcte |
| 6 | Légion d'os | troupe | 1 | 54.1 | 54.2 ± 1.6 % (3838) | correcte |
| 7 | Tempête d'Éclairs | sort | 5 | 54.0 | 54.0 ± 1.6 % (3830) | correcte |
| 8 | Arbalétrier | troupe | 4 | 53.9 | 54.0 ± 1.6 % (3832) | correcte |
| 9 | Garde royale | troupe | 4 | 53.9 | 53.6 ± 1.6 % (3836) | correcte |
| 10 | Assassin de l'Ombre | troupe | 3 | 53.8 | 53.6 ± 1.6 % (3852) | correcte |
| 11 | Nuage Toxique | sort | 3 | 53.6 | 53.4 ± 1.6 % (3880) | correcte |
| 12 | Titan de pierre | troupe | 5 | 53.5 | 53.0 ± 1.6 % (3872) | correcte |
| 13 | Colosse Ancien | troupe | 7 | 53.5 | 53.4 ± 1.6 % (3830) | correcte |
| 14 | Cavalier Loup | troupe | 4 | 53.4 | 53.5 ± 1.6 % (3846) | correcte |
| 15 | Égide | sort | 3 | 53.3 | 52.5 ± 1.6 % (3828) | correcte |
| 16 | Colosse de Rouille | troupe | 6 | 53.3 | 53.2 ± 1.6 % (3810) | correcte |
| 17 | Lancier de Choc | troupe | 4 | 53.2 | 53.2 ± 1.6 % (3820) | correcte |
| 18 | Gladiateur au Trident | troupe | 4 | 53.1 | 53.0 ± 1.6 % (3830) | correcte |
| 19 | Cri des Anciens | sort | 2 | 53.1 | 52.9 ± 1.6 % (3844) | correcte |
| 20 | Boule de Roc | sort | 2 | 53.0 | 52.8 ± 1.6 % (3844) | correcte |
| 21 | Artilleur Nain | troupe | 5 | 53.0 | 52.8 ± 1.6 % (3814) | correcte |
| 22 | Volée de Flèches | sort | 3 | 53.0 | 52.7 ± 1.6 % (3840) | correcte |
| 23 | Tour de Givre | bâtiment | 4 | 52.8 | 52.7 ± 1.6 % (3800) | correcte |
| 24 | Chevalier-Dragon | troupe | 6 | 52.7 | 52.8 ± 1.6 % (3874) | correcte |
| 25 | Piquier | troupe | 2 | 52.7 | 52.4 ± 1.6 % (3838) | correcte |
| 26 | Baliste | bâtiment | 3 | 52.7 | 52.6 ± 1.6 % (3842) | correcte |
| 27 | Samouraï | troupe | 4 | 52.7 | 52.9 ± 1.6 % (3860) | correcte |
| 28 | Porte-Brasier | troupe | 4 | 52.6 | 52.5 ± 1.6 % (3848) | correcte |
| 29 | Tueur de Colosses | troupe | 5 | 52.5 | 52.5 ± 1.6 % (3858) | correcte |
| 30 | Scarabée Cuirassé | troupe | 3 | 52.4 | 52.6 ± 1.6 % (3850) | correcte |
| 31 | Maraudeur | troupe | 3 | 52.3 | 52.4 ± 1.6 % (3850) | correcte |
| 32 | Gardien de Mousse | troupe | 3 | 52.3 | 52.3 ± 1.6 % (3842) | correcte |
| 33 | Lame Fantôme | troupe | 4 | 52.2 | 52.0 ± 1.6 % (3818) | correcte |
| 34 | Rempart Ambulant | troupe | 5 | 51.9 | 51.6 ± 1.6 % (3824) | correcte |
| 35 | Paladin de l'Aube | troupe | 6 | 51.9 | 51.6 ± 1.6 % (3870) | correcte |
| 36 | Sentinelle | troupe | 3 | 51.8 | 51.7 ± 1.6 % (3842) | correcte |
| 37 | Roi Fantôme | troupe | 5 | 51.8 | 51.7 ± 1.6 % (3830) | correcte |
| 38 | Vampire des Brumes | troupe | 4 | 51.8 | 51.5 ± 1.6 % (3850) | correcte |
| 39 | Moine des Vents | troupe | 3 | 51.8 | 51.9 ± 1.6 % (3860) | correcte |
| 40 | Chevalier Maudit | troupe | 6 | 51.7 | 52.0 ± 1.6 % (3818) | correcte |
| 41 | Harponneuse | troupe | 4 | 51.7 | 51.8 ± 1.6 % (3824) | correcte |
| 42 | Nuée de Rats | troupe | 2 | 51.6 | 51.5 ± 1.6 % (3838) | correcte |
| 43 | Forgeron Vagabond | troupe | 3 | 51.4 | 51.2 ± 1.6 % (3836) | correcte |
| 44 | Marais Gluant | sort | 2 | 51.0 | 51.1 ± 1.6 % (3862) | correcte |
| 45 | Sapeurs | troupe | 3 | 51.0 | 50.9 ± 1.6 % (3790) | correcte |
| 46 | Pluie de braises | sort | 4 | 50.8 | 50.6 ± 1.6 % (3860) | correcte |
| 47 | Tornade | sort | 3 | 50.6 | 50.1 ± 1.6 % (3866) | correcte |
| 48 | Lutins Voltigeurs | troupe | 3 | 50.6 | 50.0 ± 1.6 % (3836) | correcte |
| 49 | Gel Soudain | sort | 2 | 50.6 | 50.9 ± 1.6 % (3836) | correcte |
| 50 | Tisseuse d'Éclairs | troupe | 4 | 50.3 | 50.0 ± 1.6 % (3840) | correcte |
| 51 | Berserker Nordique | troupe | 3 | 50.3 | 50.4 ± 1.6 % (3864) | correcte |
| 52 | Impératrice des Glaces | troupe | 6 | 50.3 | 50.5 ± 1.6 % (3830) | correcte |
| 53 | Brute | troupe | 4 | 49.9 | 50.2 ± 1.6 % (3814) | correcte |
| 54 | Soigneuse de Clairière | troupe | 3 | 49.9 | 49.8 ± 1.6 % (3852) | correcte |
| 55 | Épouvantail | troupe | 3 | 49.9 | 50.1 ± 1.6 % (3836) | correcte |
| 56 | Pantin Écho | troupe | 3 | 49.5 | 49.1 ± 1.6 % (3818) | correcte |
| 57 | Bûcheron | troupe | 3 | 49.5 | 49.3 ± 1.6 % (3866) | correcte |
| 58 | Coup de Tonnerre | sort | 4 | 49.4 | 49.4 ± 1.6 % (3846) | correcte |
| 59 | Géant de Glace | troupe | 6 | 49.4 | 48.9 ± 1.6 % (3840) | correcte |
| 60 | Météore | sort | 5 | 49.4 | 49.8 ± 1.6 % (3800) | correcte |
| 61 | Alchimiste | troupe | 4 | 49.1 | 49.1 ± 1.6 % (3844) | correcte |
| 62 | Tour à Flèches | bâtiment | 4 | 48.9 | 49.2 ± 1.6 % (3854) | correcte |
| 63 | Meute de Loups | troupe | 4 | 48.9 | 48.7 ± 1.6 % (3826) | correcte |
| 64 | Mage des Cendres | troupe | 5 | 48.8 | 48.8 ± 1.6 % (3852) | correcte |
| 65 | Faucheuse des Marais | troupe | 4 | 48.6 | 48.3 ± 1.6 % (3882) | correcte |
| 66 | Duelliste | troupe | 3 | 48.6 | 49.1 ± 1.6 % (3840) | correcte |
| 67 | Archer Fantôme | troupe | 4 | 48.6 | 48.8 ± 1.6 % (3858) | correcte |
| 68 | Frondeur | troupe | 2 | 48.4 | 48.4 ± 1.6 % (3844) | correcte |
| 69 | Le Faucheur | troupe | 5 | 48.3 | 48.7 ± 1.6 % (3830) | correcte |
| 70 | Colosse de Braise | troupe | 7 | 48.3 | 48.4 ± 1.6 % (3848) | correcte |
| 71 | Lanceur de Haches | troupe | 3 | 48.2 | 48.5 ± 1.6 % (3860) | correcte |
| 72 | Chamane d'Orage | troupe | 4 | 48.1 | 48.1 ± 1.6 % (3794) | correcte |
| 73 | Source de Vie | sort | 3 | 47.6 | 47.4 ± 1.6 % (3804) | correcte |
| 74 | Arcaniste | troupe | 5 | 47.5 | 47.4 ± 1.6 % (3840) | correcte |
| 75 | Titan de Lave | troupe | 6 | 47.4 | 47.8 ± 1.6 % (3842) | correcte |
| 76 | Totem Gardien | bâtiment | 4 | 47.3 | 47.2 ± 1.6 % (3836) | correcte |
| 77 | Bobine d'Orage | bâtiment | 4 | 47.3 | 47.5 ± 1.6 % (3828) | correcte |
| 78 | Danseuse des Lames | troupe | 3 | 47.2 | 47.4 ± 1.6 % (3840) | correcte |
| 79 | Cryomancien | troupe | 4 | 47.2 | 46.9 ± 1.6 % (3870) | correcte |
| 80 | Tireurs jumeaux | troupe | 3 | 47.1 | 47.0 ± 1.6 % (3852) | correcte |
| 81 | Phare Sombre | bâtiment | 3 | 47.1 | 46.8 ± 1.6 % (3844) | correcte |
| 82 | Caserne | bâtiment | 5 | 46.9 | 47.0 ± 1.6 % (3848) | correcte |
| 83 | Gardien du Temps | troupe | 4 | 46.9 | 47.7 ± 1.6 % (3850) | correcte |
| 84 | Braisillon | troupe | 2 | 46.5 | 46.7 ± 1.6 % (3852) | correcte |
| 85 | Crapaud Géant | troupe | 3 | 46.4 | 46.6 ± 1.6 % (3856) | correcte |
| 86 | Invasion de Rats | sort | 3 | 46.4 | 46.3 ± 1.6 % (3834) | correcte |
| 87 | Puits Maudit | bâtiment | 4 | 46.3 | 46.4 ± 1.6 % (3832) | correcte |
| 88 | Torcheur | troupe | 2 | 46.1 | 46.3 ± 1.6 % (3838) | correcte |
| 89 | Porte-Bannière | troupe | 3 | 46.0 | 46.4 ± 1.6 % (3852) | correcte |
| 90 | Autel des Âmes | bâtiment | 5 | 45.9 | 46.4 ± 1.6 % (3830) | correcte |
| 91 | Archère du Givre | troupe | 3 | 45.7 | 45.8 ± 1.6 % (3802) | correcte |
| 92 | Vague Temporelle | sort | 4 | 45.6 | 45.7 ± 1.6 % (3834) | correcte |
| 93 | Arbre-Monde | bâtiment | 6 | 45.5 | 46.2 ± 1.6 % (3832) | correcte |
| 94 | Miliciens | troupe | 3 | 45.0 | 45.1 ± 1.6 % (3866) | correcte |
| 95 | Apicultrice | troupe | 3 | 44.8 | 44.9 ± 1.6 % (3882) | correcte |
| 96 | Tambour de Guerre | troupe | 2 | 43.8 | 43.9 ± 1.6 % (3814) | trop faible |
| 97 | Hiver Éternel | sort | 5 | 43.8 | 44.4 ± 1.6 % (3804) | trop faible |
| 98 | Nécromancienne | troupe | 5 | 43.6 | 44.0 ± 1.6 % (3866) | trop faible |
| 99 | Nid de ronces | bâtiment | 3 | 43.6 | 44.0 ± 1.6 % (3860) | trop faible |
| 100 | Reine des Abeilles | troupe | 5 | 43.0 | 43.1 ± 1.6 % (3858) | trop faible |
