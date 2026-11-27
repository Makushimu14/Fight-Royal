# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 2026, niveau 1, formes non).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 50.1 % (50 % = aucun)
- Égalités : 2.3 % ; durée moyenne : 237 s ; matchs sans aucune tour détruite : 90.5 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.86 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 0 cartes
- Trop forte : 2 cartes
- Correcte : 96 cartes
- Trop faible : 2 cartes
- Beaucoup trop faible : 0 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 48.0 |
| sort | 17 | 50.4 |
| troupe | 72 | 50.2 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 50.1 |
| légendaire | 10 | 50.0 |
| rare | 36 | 49.9 |
| épique | 20 | 50.0 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 55.2 |
| 2 | 11 | 50.6 |
| 3 | 33 | 49.1 |
| 4 | 29 | 51.2 |
| 5 | 15 | 48.7 |
| 6 | 9 | 50.1 |
| 7 | 2 | 50.7 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Samouraï | troupe | 4 | 56.6 | 56.1 ± 1.6 % (3834) | trop forte |
| 2 | Cavalier Loup | troupe | 4 | 56.1 | 55.6 ± 1.6 % (3836) | trop forte |
| 3 | Harponneuse | troupe | 4 | 56.0 | 55.1 ± 1.6 % (3828) | correcte |
| 4 | Lame Fantôme | troupe | 4 | 55.7 | 55.3 ± 1.6 % (3844) | correcte |
| 5 | Boule de Roc | sort | 2 | 55.6 | 55.5 ± 1.6 % (3836) | correcte |
| 6 | Cri des Anciens | sort | 2 | 55.2 | 54.5 ± 1.6 % (3844) | correcte |
| 7 | Légion d'os | troupe | 1 | 55.2 | 54.2 ± 1.6 % (3808) | correcte |
| 8 | Baliste | bâtiment | 3 | 55.1 | 54.6 ± 1.6 % (3820) | correcte |
| 9 | Dresseur de Bêtes | troupe | 4 | 55.0 | 54.6 ± 1.6 % (3840) | correcte |
| 10 | Meute frénétique | troupe | 2 | 54.9 | 54.9 ± 1.6 % (3882) | correcte |
| 11 | Colosse de Braise | troupe | 7 | 54.7 | 54.4 ± 1.6 % (3850) | correcte |
| 12 | Mage des Cendres | troupe | 5 | 54.5 | 53.9 ± 1.6 % (3842) | correcte |
| 13 | Garde royale | troupe | 4 | 54.1 | 54.5 ± 1.6 % (3818) | correcte |
| 14 | Tour de Givre | bâtiment | 4 | 54.1 | 53.6 ± 1.6 % (3844) | correcte |
| 15 | Maraudeur | troupe | 3 | 53.8 | 53.4 ± 1.6 % (3842) | correcte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Lutins Voltigeurs | troupe | 3 | 42.5 | 43.1 ± 1.6 % (3788) | trop faible |
| 99 | Totem Gardien | bâtiment | 4 | 43.9 | 44.3 ± 1.6 % (3852) | trop faible |
| 98 | Porte-Bannière | troupe | 3 | 44.0 | 44.5 ± 1.6 % (3878) | correcte |
| 97 | Géant de Glace | troupe | 6 | 44.3 | 44.4 ± 1.6 % (3820) | correcte |
| 96 | Nécromancienne | troupe | 5 | 44.7 | 44.5 ± 1.6 % (3858) | correcte |
| 95 | Pantin Écho | troupe | 3 | 44.9 | 45.1 ± 1.6 % (3828) | correcte |
| 94 | Tambour de Guerre | troupe | 2 | 45.0 | 45.4 ± 1.6 % (3832) | correcte |
| 93 | Torcheur | troupe | 2 | 45.0 | 45.1 ± 1.6 % (3834) | correcte |
| 92 | Braisillon | troupe | 2 | 45.1 | 45.9 ± 1.6 % (3874) | correcte |
| 91 | Reine des Abeilles | troupe | 5 | 45.3 | 45.5 ± 1.6 % (3882) | correcte |
| 90 | Danseuse des Lames | troupe | 3 | 45.4 | 45.4 ± 1.6 % (3840) | correcte |
| 89 | Caserne | bâtiment | 5 | 45.6 | 45.7 ± 1.6 % (3834) | correcte |
| 88 | Nid de ronces | bâtiment | 3 | 45.9 | 45.4 ± 1.6 % (3830) | correcte |
| 87 | Autel des Âmes | bâtiment | 5 | 45.9 | 46.3 ± 1.6 % (3822) | correcte |
| 86 | Invasion de Rats | sort | 3 | 46.3 | 46.7 ± 1.6 % (3824) | correcte |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Samouraï | troupe | 4 | 56.6 | 56.1 ± 1.6 % (3834) | trop forte |
| 2 | Cavalier Loup | troupe | 4 | 56.1 | 55.6 ± 1.6 % (3836) | trop forte |
| 3 | Harponneuse | troupe | 4 | 56.0 | 55.1 ± 1.6 % (3828) | correcte |
| 4 | Lame Fantôme | troupe | 4 | 55.7 | 55.3 ± 1.6 % (3844) | correcte |
| 5 | Boule de Roc | sort | 2 | 55.6 | 55.5 ± 1.6 % (3836) | correcte |
| 6 | Cri des Anciens | sort | 2 | 55.2 | 54.5 ± 1.6 % (3844) | correcte |
| 7 | Légion d'os | troupe | 1 | 55.2 | 54.2 ± 1.6 % (3808) | correcte |
| 8 | Baliste | bâtiment | 3 | 55.1 | 54.6 ± 1.6 % (3820) | correcte |
| 9 | Dresseur de Bêtes | troupe | 4 | 55.0 | 54.6 ± 1.6 % (3840) | correcte |
| 10 | Meute frénétique | troupe | 2 | 54.9 | 54.9 ± 1.6 % (3882) | correcte |
| 11 | Colosse de Braise | troupe | 7 | 54.7 | 54.4 ± 1.6 % (3850) | correcte |
| 12 | Mage des Cendres | troupe | 5 | 54.5 | 53.9 ± 1.6 % (3842) | correcte |
| 13 | Garde royale | troupe | 4 | 54.1 | 54.5 ± 1.6 % (3818) | correcte |
| 14 | Tour de Givre | bâtiment | 4 | 54.1 | 53.6 ± 1.6 % (3844) | correcte |
| 15 | Maraudeur | troupe | 3 | 53.8 | 53.4 ± 1.6 % (3842) | correcte |
| 16 | Alchimiste | troupe | 4 | 53.8 | 53.5 ± 1.6 % (3844) | correcte |
| 17 | Météore | sort | 5 | 53.6 | 53.2 ± 1.6 % (3846) | correcte |
| 18 | Chevaucheur de Foudre | troupe | 4 | 53.5 | 53.4 ± 1.6 % (3834) | correcte |
| 19 | Chevalier-Dragon | troupe | 6 | 53.3 | 53.2 ± 1.6 % (3830) | correcte |
| 20 | Gel Soudain | sort | 2 | 53.2 | 53.3 ± 1.6 % (3838) | correcte |
| 21 | Lancier de Choc | troupe | 4 | 53.1 | 52.4 ± 1.6 % (3822) | correcte |
| 22 | Brute | troupe | 4 | 53.1 | 52.8 ± 1.6 % (3824) | correcte |
| 23 | Artilleur Nain | troupe | 5 | 53.1 | 52.5 ± 1.6 % (3866) | correcte |
| 24 | Égide | sort | 3 | 53.0 | 52.7 ± 1.6 % (3864) | correcte |
| 25 | Titan de Lave | troupe | 6 | 53.0 | 52.7 ± 1.6 % (3834) | correcte |
| 26 | Sapeurs | troupe | 3 | 52.9 | 52.6 ± 1.6 % (3816) | correcte |
| 27 | Assassin de l'Ombre | troupe | 3 | 52.8 | 52.4 ± 1.6 % (3844) | correcte |
| 28 | Chevalier Maudit | troupe | 6 | 52.5 | 52.4 ± 1.6 % (3848) | correcte |
| 29 | Vampire des Brumes | troupe | 4 | 52.1 | 51.9 ± 1.6 % (3826) | correcte |
| 30 | Volée de Flèches | sort | 3 | 52.1 | 52.2 ± 1.6 % (3838) | correcte |
| 31 | Lanceur de Haches | troupe | 3 | 51.9 | 52.1 ± 1.6 % (3854) | correcte |
| 32 | Frondeur | troupe | 2 | 51.8 | 51.7 ± 1.6 % (3848) | correcte |
| 33 | Gladiateur au Trident | troupe | 4 | 51.8 | 51.7 ± 1.6 % (3872) | correcte |
| 34 | Paladin de l'Aube | troupe | 6 | 51.8 | 52.0 ± 1.6 % (3834) | correcte |
| 35 | Impératrice des Glaces | troupe | 6 | 51.5 | 51.8 ± 1.6 % (3828) | correcte |
| 36 | Tisseuse d'Éclairs | troupe | 4 | 51.5 | 52.0 ± 1.6 % (3844) | correcte |
| 37 | Forgeron Vagabond | troupe | 3 | 51.5 | 51.7 ± 1.6 % (3834) | correcte |
| 38 | Sentinelle | troupe | 3 | 51.4 | 51.2 ± 1.6 % (3812) | correcte |
| 39 | Nuage Toxique | sort | 3 | 51.4 | 51.0 ± 1.6 % (3874) | correcte |
| 40 | Scarabée Cuirassé | troupe | 3 | 51.1 | 51.1 ± 1.6 % (3876) | correcte |
| 41 | Marais Gluant | sort | 2 | 51.1 | 50.5 ± 1.6 % (3836) | correcte |
| 42 | Archer Fantôme | troupe | 4 | 51.0 | 50.9 ± 1.6 % (3820) | correcte |
| 43 | Éclair en Chaîne | sort | 3 | 51.0 | 50.8 ± 1.6 % (3848) | correcte |
| 44 | Arbalétrier | troupe | 4 | 51.0 | 51.2 ± 1.6 % (3820) | correcte |
| 45 | Arcaniste | troupe | 5 | 50.4 | 50.7 ± 1.6 % (3864) | correcte |
| 46 | Nuée de Rats | troupe | 2 | 50.3 | 50.1 ± 1.6 % (3838) | correcte |
| 47 | Rempart Ambulant | troupe | 5 | 50.2 | 50.2 ± 1.6 % (3846) | correcte |
| 48 | Meute de Loups | troupe | 4 | 50.1 | 50.5 ± 1.6 % (3818) | correcte |
| 49 | Tireurs jumeaux | troupe | 3 | 50.1 | 50.2 ± 1.6 % (3828) | correcte |
| 50 | Gardien de Mousse | troupe | 3 | 49.8 | 50.0 ± 1.6 % (3828) | correcte |
| 51 | Soigneuse de Clairière | troupe | 3 | 49.6 | 49.2 ± 1.6 % (3820) | correcte |
| 52 | Piquier | troupe | 2 | 49.5 | 50.0 ± 1.6 % (3806) | correcte |
| 53 | Pluie de braises | sort | 4 | 49.5 | 49.8 ± 1.6 % (3864) | correcte |
| 54 | Roi Fantôme | troupe | 5 | 49.5 | 49.7 ± 1.6 % (3812) | correcte |
| 55 | Épouvantail | troupe | 3 | 49.5 | 49.7 ± 1.6 % (3848) | correcte |
| 56 | Vague Temporelle | sort | 4 | 49.2 | 49.4 ± 1.6 % (3858) | correcte |
| 57 | Colosse de Rouille | troupe | 6 | 49.2 | 49.0 ± 1.6 % (3804) | correcte |
| 58 | Phare Sombre | bâtiment | 3 | 49.2 | 49.4 ± 1.6 % (3866) | correcte |
| 59 | Berserker Nordique | troupe | 3 | 49.2 | 49.1 ± 1.6 % (3850) | correcte |
| 60 | Faucheuse des Marais | troupe | 4 | 49.1 | 49.3 ± 1.6 % (3800) | correcte |
| 61 | Golem d'Orage | troupe | 6 | 49.1 | 48.8 ± 1.6 % (3828) | correcte |
| 62 | Crapaud Géant | troupe | 3 | 49.0 | 49.2 ± 1.6 % (3864) | correcte |
| 63 | Tueur de Colosses | troupe | 5 | 48.7 | 49.3 ± 1.6 % (3862) | correcte |
| 64 | Cryomancien | troupe | 4 | 48.7 | 48.6 ± 1.6 % (3842) | correcte |
| 65 | Tour à Flèches | bâtiment | 4 | 48.6 | 48.5 ± 1.6 % (3848) | correcte |
| 66 | Chamane d'Orage | troupe | 4 | 48.4 | 49.0 ± 1.6 % (3838) | correcte |
| 67 | Gardien du Temps | troupe | 4 | 48.4 | 48.7 ± 1.6 % (3830) | correcte |
| 68 | Bûcheron | troupe | 3 | 48.1 | 48.5 ± 1.6 % (3818) | correcte |
| 69 | Archère du Givre | troupe | 3 | 48.0 | 48.3 ± 1.6 % (3880) | correcte |
| 70 | Hiver Éternel | sort | 5 | 47.9 | 47.9 ± 1.6 % (3852) | correcte |
| 71 | Porte-Brasier | troupe | 4 | 47.8 | 48.2 ± 1.6 % (3838) | correcte |
| 72 | Le Faucheur | troupe | 5 | 47.6 | 47.8 ± 1.6 % (3842) | correcte |
| 73 | Coup de Tonnerre | sort | 4 | 47.5 | 47.3 ± 1.6 % (3852) | correcte |
| 74 | Tornade | sort | 3 | 47.4 | 47.7 ± 1.6 % (3862) | correcte |
| 75 | Miliciens | troupe | 3 | 47.4 | 47.5 ± 1.6 % (3856) | correcte |
| 76 | Puits Maudit | bâtiment | 4 | 47.1 | 47.9 ± 1.6 % (3822) | correcte |
| 77 | Titan de pierre | troupe | 5 | 47.1 | 47.2 ± 1.6 % (3838) | correcte |
| 78 | Moine des Vents | troupe | 3 | 46.8 | 47.0 ± 1.6 % (3854) | correcte |
| 79 | Colosse Ancien | troupe | 7 | 46.8 | 47.3 ± 1.6 % (3834) | correcte |
| 80 | Tempête d'Éclairs | sort | 5 | 46.8 | 47.1 ± 1.6 % (3852) | correcte |
| 81 | Bobine d'Orage | bâtiment | 4 | 46.6 | 46.8 ± 1.6 % (3828) | correcte |
| 82 | Arbre-Monde | bâtiment | 6 | 46.6 | 46.7 ± 1.6 % (3842) | correcte |
| 83 | Source de Vie | sort | 3 | 46.5 | 46.4 ± 1.6 % (3844) | correcte |
| 84 | Apicultrice | troupe | 3 | 46.5 | 46.5 ± 1.6 % (3840) | correcte |
| 85 | Duelliste | troupe | 3 | 46.4 | 46.7 ± 1.6 % (3846) | correcte |
| 86 | Invasion de Rats | sort | 3 | 46.3 | 46.7 ± 1.6 % (3824) | correcte |
| 87 | Autel des Âmes | bâtiment | 5 | 45.9 | 46.3 ± 1.6 % (3822) | correcte |
| 88 | Nid de ronces | bâtiment | 3 | 45.9 | 45.4 ± 1.6 % (3830) | correcte |
| 89 | Caserne | bâtiment | 5 | 45.6 | 45.7 ± 1.6 % (3834) | correcte |
| 90 | Danseuse des Lames | troupe | 3 | 45.4 | 45.4 ± 1.6 % (3840) | correcte |
| 91 | Reine des Abeilles | troupe | 5 | 45.3 | 45.5 ± 1.6 % (3882) | correcte |
| 92 | Braisillon | troupe | 2 | 45.1 | 45.9 ± 1.6 % (3874) | correcte |
| 93 | Torcheur | troupe | 2 | 45.0 | 45.1 ± 1.6 % (3834) | correcte |
| 94 | Tambour de Guerre | troupe | 2 | 45.0 | 45.4 ± 1.6 % (3832) | correcte |
| 95 | Pantin Écho | troupe | 3 | 44.9 | 45.1 ± 1.6 % (3828) | correcte |
| 96 | Nécromancienne | troupe | 5 | 44.7 | 44.5 ± 1.6 % (3858) | correcte |
| 97 | Géant de Glace | troupe | 6 | 44.3 | 44.4 ± 1.6 % (3820) | correcte |
| 98 | Porte-Bannière | troupe | 3 | 44.0 | 44.5 ± 1.6 % (3878) | correcte |
| 99 | Totem Gardien | bâtiment | 4 | 43.9 | 44.3 ± 1.6 % (3852) | trop faible |
| 100 | Lutins Voltigeurs | troupe | 3 | 42.5 | 43.1 ± 1.6 % (3788) | trop faible |
