# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes héros seuls).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 50.2 % (50 % = aucun)
- Égalités : 1.8 % ; durée moyenne : 236 s ; matchs sans aucune tour détruite : 89.3 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.84 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 0 cartes
- Trop forte : 0 cartes
- Correcte : 98 cartes
- Trop faible : 2 cartes
- Beaucoup trop faible : 0 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 48.3 |
| sort | 17 | 50.5 |
| troupe | 72 | 50.1 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 49.7 |
| légendaire | 10 | 50.4 |
| rare | 36 | 50.2 |
| épique | 20 | 49.9 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 54.1 |
| 2 | 11 | 50.1 |
| 3 | 33 | 49.3 |
| 4 | 29 | 50.7 |
| 5 | 15 | 49.0 |
| 6 | 9 | 51.0 |
| 7 | 2 | 52.1 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Colosse de Rouille | troupe | 6 | 55.9 | 55.6 ± 1.6 % (3804) | correcte |
| 2 | Rempart Ambulant | troupe | 5 | 54.8 | 54.5 ± 1.6 % (3846) | correcte |
| 3 | Boule de Roc | sort | 2 | 54.6 | 54.4 ± 1.6 % (3836) | correcte |
| 4 | Baliste | bâtiment | 3 | 54.4 | 54.2 ± 1.6 % (3820) | correcte |
| 5 | Dresseur de Bêtes | troupe | 4 | 54.4 | 53.8 ± 1.6 % (3840) | correcte |
| 6 | Légion d'os | troupe | 1 | 54.1 | 53.1 ± 1.6 % (3808) | correcte |
| 7 | Assassin de l'Ombre | troupe | 3 | 54.0 | 53.5 ± 1.6 % (3844) | correcte |
| 8 | Garde royale | troupe | 4 | 53.9 | 54.0 ± 1.6 % (3818) | correcte |
| 9 | Lame Fantôme | troupe | 4 | 53.9 | 54.0 ± 1.6 % (3844) | correcte |
| 10 | Colosse de Braise | troupe | 7 | 53.8 | 53.6 ± 1.6 % (3850) | correcte |
| 11 | Éclair en Chaîne | sort | 3 | 53.6 | 53.1 ± 1.6 % (3848) | correcte |
| 12 | Chevaucheur de Foudre | troupe | 4 | 53.6 | 53.5 ± 1.6 % (3834) | correcte |
| 13 | Samouraï | troupe | 4 | 53.5 | 53.5 ± 1.6 % (3834) | correcte |
| 14 | Harponneuse | troupe | 4 | 53.5 | 52.9 ± 1.6 % (3828) | correcte |
| 15 | Gladiateur au Trident | troupe | 4 | 53.4 | 53.0 ± 1.6 % (3872) | correcte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Reine des Abeilles | troupe | 5 | 43.7 | 44.2 ± 1.6 % (3882) | trop faible |
| 99 | Géant de Glace | troupe | 6 | 44.0 | 44.0 ± 1.6 % (3820) | trop faible |
| 98 | Nécromancienne | troupe | 5 | 44.3 | 44.0 ± 1.6 % (3858) | correcte |
| 97 | Miliciens | troupe | 3 | 44.4 | 45.0 ± 1.6 % (3856) | correcte |
| 96 | Porte-Bannière | troupe | 3 | 44.7 | 45.2 ± 1.6 % (3878) | correcte |
| 95 | Invasion de Rats | sort | 3 | 44.9 | 45.2 ± 1.6 % (3824) | correcte |
| 94 | Tambour de Guerre | troupe | 2 | 45.0 | 45.1 ± 1.6 % (3832) | correcte |
| 93 | Caserne | bâtiment | 5 | 45.0 | 45.0 ± 1.6 % (3834) | correcte |
| 92 | Apicultrice | troupe | 3 | 45.0 | 45.2 ± 1.6 % (3840) | correcte |
| 91 | Hiver Éternel | sort | 5 | 45.1 | 45.4 ± 1.6 % (3852) | correcte |
| 90 | Archère du Givre | troupe | 3 | 45.3 | 45.5 ± 1.6 % (3880) | correcte |
| 89 | Nid de ronces | bâtiment | 3 | 45.4 | 45.4 ± 1.6 % (3830) | correcte |
| 88 | Crapaud Géant | troupe | 3 | 45.6 | 46.3 ± 1.6 % (3864) | correcte |
| 87 | Duelliste | troupe | 3 | 46.0 | 46.2 ± 1.6 % (3846) | correcte |
| 86 | Autel des Âmes | bâtiment | 5 | 46.2 | 46.4 ± 1.6 % (3822) | correcte |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Colosse de Rouille | troupe | 6 | 55.9 | 55.6 ± 1.6 % (3804) | correcte |
| 2 | Rempart Ambulant | troupe | 5 | 54.8 | 54.5 ± 1.6 % (3846) | correcte |
| 3 | Boule de Roc | sort | 2 | 54.6 | 54.4 ± 1.6 % (3836) | correcte |
| 4 | Baliste | bâtiment | 3 | 54.4 | 54.2 ± 1.6 % (3820) | correcte |
| 5 | Dresseur de Bêtes | troupe | 4 | 54.4 | 53.8 ± 1.6 % (3840) | correcte |
| 6 | Légion d'os | troupe | 1 | 54.1 | 53.1 ± 1.6 % (3808) | correcte |
| 7 | Assassin de l'Ombre | troupe | 3 | 54.0 | 53.5 ± 1.6 % (3844) | correcte |
| 8 | Garde royale | troupe | 4 | 53.9 | 54.0 ± 1.6 % (3818) | correcte |
| 9 | Lame Fantôme | troupe | 4 | 53.9 | 54.0 ± 1.6 % (3844) | correcte |
| 10 | Colosse de Braise | troupe | 7 | 53.8 | 53.6 ± 1.6 % (3850) | correcte |
| 11 | Éclair en Chaîne | sort | 3 | 53.6 | 53.1 ± 1.6 % (3848) | correcte |
| 12 | Chevaucheur de Foudre | troupe | 4 | 53.6 | 53.5 ± 1.6 % (3834) | correcte |
| 13 | Samouraï | troupe | 4 | 53.5 | 53.5 ± 1.6 % (3834) | correcte |
| 14 | Harponneuse | troupe | 4 | 53.5 | 52.9 ± 1.6 % (3828) | correcte |
| 15 | Gladiateur au Trident | troupe | 4 | 53.4 | 53.0 ± 1.6 % (3872) | correcte |
| 16 | Golem d'Orage | troupe | 6 | 53.2 | 53.0 ± 1.6 % (3828) | correcte |
| 17 | Arbalétrier | troupe | 4 | 53.2 | 53.2 ± 1.6 % (3820) | correcte |
| 18 | Meute frénétique | troupe | 2 | 53.2 | 53.3 ± 1.6 % (3882) | correcte |
| 19 | Égide | sort | 3 | 53.1 | 52.9 ± 1.6 % (3864) | correcte |
| 20 | Météore | sort | 5 | 53.1 | 52.5 ± 1.6 % (3846) | correcte |
| 21 | Tueur de Colosses | troupe | 5 | 53.1 | 53.5 ± 1.6 % (3862) | correcte |
| 22 | Maraudeur | troupe | 3 | 53.0 | 52.4 ± 1.6 % (3842) | correcte |
| 23 | Artilleur Nain | troupe | 5 | 52.8 | 52.7 ± 1.6 % (3866) | correcte |
| 24 | Chevalier Maudit | troupe | 6 | 52.7 | 52.8 ± 1.6 % (3848) | correcte |
| 25 | Cavalier Loup | troupe | 4 | 52.7 | 52.3 ± 1.6 % (3836) | correcte |
| 26 | Tour de Givre | bâtiment | 4 | 52.6 | 52.2 ± 1.6 % (3844) | correcte |
| 27 | Vampire des Brumes | troupe | 4 | 52.6 | 52.4 ± 1.6 % (3826) | correcte |
| 28 | Lancier de Choc | troupe | 4 | 52.6 | 52.4 ± 1.6 % (3822) | correcte |
| 29 | Cri des Anciens | sort | 2 | 52.5 | 52.3 ± 1.6 % (3844) | correcte |
| 30 | Gel Soudain | sort | 2 | 52.5 | 53.0 ± 1.6 % (3838) | correcte |
| 31 | Volée de Flèches | sort | 3 | 52.4 | 52.5 ± 1.6 % (3838) | correcte |
| 32 | Nuage Toxique | sort | 3 | 52.3 | 51.8 ± 1.6 % (3874) | correcte |
| 33 | Paladin de l'Aube | troupe | 6 | 52.0 | 52.1 ± 1.6 % (3834) | correcte |
| 34 | Scarabée Cuirassé | troupe | 3 | 51.9 | 51.7 ± 1.6 % (3876) | correcte |
| 35 | Tisseuse d'Éclairs | troupe | 4 | 51.9 | 51.7 ± 1.6 % (3844) | correcte |
| 36 | Sentinelle | troupe | 3 | 51.6 | 51.3 ± 1.6 % (3812) | correcte |
| 37 | Soigneuse de Clairière | troupe | 3 | 51.6 | 51.3 ± 1.6 % (3820) | correcte |
| 38 | Piquier | troupe | 2 | 51.6 | 51.9 ± 1.6 % (3806) | correcte |
| 39 | Titan de Lave | troupe | 6 | 51.6 | 51.5 ± 1.6 % (3834) | correcte |
| 40 | Porte-Brasier | troupe | 4 | 51.5 | 51.4 ± 1.6 % (3838) | correcte |
| 41 | Mage des Cendres | troupe | 5 | 51.2 | 50.8 ± 1.6 % (3842) | correcte |
| 42 | Sapeurs | troupe | 3 | 51.0 | 51.1 ± 1.6 % (3816) | correcte |
| 43 | Chevalier-Dragon | troupe | 6 | 51.0 | 51.5 ± 1.6 % (3830) | correcte |
| 44 | Roi Fantôme | troupe | 5 | 51.0 | 51.0 ± 1.6 % (3812) | correcte |
| 45 | Coup de Tonnerre | sort | 4 | 50.8 | 50.8 ± 1.6 % (3852) | correcte |
| 46 | Pluie de braises | sort | 4 | 50.7 | 50.7 ± 1.6 % (3864) | correcte |
| 47 | Moine des Vents | troupe | 3 | 50.7 | 50.7 ± 1.6 % (3854) | correcte |
| 48 | Tour à Flèches | bâtiment | 4 | 50.6 | 50.5 ± 1.6 % (3848) | correcte |
| 49 | Colosse Ancien | troupe | 7 | 50.5 | 50.4 ± 1.6 % (3834) | correcte |
| 50 | Tireurs jumeaux | troupe | 3 | 50.4 | 50.4 ± 1.6 % (3828) | correcte |
| 51 | Épouvantail | troupe | 3 | 50.4 | 50.4 ± 1.6 % (3848) | correcte |
| 52 | Brute | troupe | 4 | 50.4 | 50.1 ± 1.6 % (3824) | correcte |
| 53 | Impératrice des Glaces | troupe | 6 | 50.2 | 50.2 ± 1.6 % (3828) | correcte |
| 54 | Tempête d'Éclairs | sort | 5 | 50.1 | 50.4 ± 1.6 % (3852) | correcte |
| 55 | Archer Fantôme | troupe | 4 | 49.9 | 49.8 ± 1.6 % (3820) | correcte |
| 56 | Gardien de Mousse | troupe | 3 | 49.7 | 50.1 ± 1.6 % (3828) | correcte |
| 57 | Lanceur de Haches | troupe | 3 | 49.7 | 50.2 ± 1.6 % (3854) | correcte |
| 58 | Frondeur | troupe | 2 | 49.7 | 49.7 ± 1.6 % (3848) | correcte |
| 59 | Lutins Voltigeurs | troupe | 3 | 49.3 | 49.4 ± 1.6 % (3788) | correcte |
| 60 | Berserker Nordique | troupe | 3 | 49.2 | 49.1 ± 1.6 % (3850) | correcte |
| 61 | Tornade | sort | 3 | 49.2 | 49.4 ± 1.6 % (3862) | correcte |
| 62 | Le Faucheur | troupe | 5 | 49.0 | 49.0 ± 1.6 % (3842) | correcte |
| 63 | Alchimiste | troupe | 4 | 48.9 | 49.1 ± 1.6 % (3844) | correcte |
| 64 | Arcaniste | troupe | 5 | 48.8 | 49.1 ± 1.6 % (3864) | correcte |
| 65 | Source de Vie | sort | 3 | 48.6 | 48.9 ± 1.6 % (3844) | correcte |
| 66 | Faucheuse des Marais | troupe | 4 | 48.5 | 48.7 ± 1.6 % (3800) | correcte |
| 67 | Forgeron Vagabond | troupe | 3 | 48.5 | 48.9 ± 1.6 % (3834) | correcte |
| 68 | Puits Maudit | bâtiment | 4 | 48.5 | 48.7 ± 1.6 % (3822) | correcte |
| 69 | Marais Gluant | sort | 2 | 48.3 | 47.9 ± 1.6 % (3836) | correcte |
| 70 | Nuée de Rats | troupe | 2 | 48.2 | 48.2 ± 1.6 % (3838) | correcte |
| 71 | Braisillon | troupe | 2 | 48.2 | 48.5 ± 1.6 % (3874) | correcte |
| 72 | Arbre-Monde | bâtiment | 6 | 47.9 | 47.7 ± 1.6 % (3842) | correcte |
| 73 | Pantin Écho | troupe | 3 | 47.8 | 47.9 ± 1.6 % (3828) | correcte |
| 74 | Bûcheron | troupe | 3 | 47.8 | 48.1 ± 1.6 % (3818) | correcte |
| 75 | Gardien du Temps | troupe | 4 | 47.7 | 48.0 ± 1.6 % (3830) | correcte |
| 76 | Titan de pierre | troupe | 5 | 47.5 | 47.5 ± 1.6 % (3838) | correcte |
| 77 | Torcheur | troupe | 2 | 47.3 | 47.5 ± 1.6 % (3834) | correcte |
| 78 | Cryomancien | troupe | 4 | 47.3 | 47.4 ± 1.6 % (3842) | correcte |
| 79 | Phare Sombre | bâtiment | 3 | 47.2 | 47.5 ± 1.6 % (3866) | correcte |
| 80 | Totem Gardien | bâtiment | 4 | 47.0 | 46.9 ± 1.6 % (3852) | correcte |
| 81 | Chamane d'Orage | troupe | 4 | 46.9 | 47.4 ± 1.6 % (3838) | correcte |
| 82 | Meute de Loups | troupe | 4 | 46.9 | 47.3 ± 1.6 % (3818) | correcte |
| 83 | Vague Temporelle | sort | 4 | 46.8 | 47.4 ± 1.6 % (3858) | correcte |
| 84 | Danseuse des Lames | troupe | 3 | 46.6 | 46.6 ± 1.6 % (3840) | correcte |
| 85 | Bobine d'Orage | bâtiment | 4 | 46.3 | 46.3 ± 1.6 % (3828) | correcte |
| 86 | Autel des Âmes | bâtiment | 5 | 46.2 | 46.4 ± 1.6 % (3822) | correcte |
| 87 | Duelliste | troupe | 3 | 46.0 | 46.2 ± 1.6 % (3846) | correcte |
| 88 | Crapaud Géant | troupe | 3 | 45.6 | 46.3 ± 1.6 % (3864) | correcte |
| 89 | Nid de ronces | bâtiment | 3 | 45.4 | 45.4 ± 1.6 % (3830) | correcte |
| 90 | Archère du Givre | troupe | 3 | 45.3 | 45.5 ± 1.6 % (3880) | correcte |
| 91 | Hiver Éternel | sort | 5 | 45.1 | 45.4 ± 1.6 % (3852) | correcte |
| 92 | Apicultrice | troupe | 3 | 45.0 | 45.2 ± 1.6 % (3840) | correcte |
| 93 | Caserne | bâtiment | 5 | 45.0 | 45.0 ± 1.6 % (3834) | correcte |
| 94 | Tambour de Guerre | troupe | 2 | 45.0 | 45.1 ± 1.6 % (3832) | correcte |
| 95 | Invasion de Rats | sort | 3 | 44.9 | 45.2 ± 1.6 % (3824) | correcte |
| 96 | Porte-Bannière | troupe | 3 | 44.7 | 45.2 ± 1.6 % (3878) | correcte |
| 97 | Miliciens | troupe | 3 | 44.4 | 45.0 ± 1.6 % (3856) | correcte |
| 98 | Nécromancienne | troupe | 5 | 44.3 | 44.0 ± 1.6 % (3858) | correcte |
| 99 | Géant de Glace | troupe | 6 | 44.0 | 44.0 ± 1.6 % (3820) | trop faible |
| 100 | Reine des Abeilles | troupe | 5 | 43.7 | 44.2 ± 1.6 % (3882) | trop faible |
