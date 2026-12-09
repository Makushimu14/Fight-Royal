# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 19001, niveau 1, formes évolutions seules).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 49.9 % (50 % = aucun)
- Égalités : 1.4 % ; durée moyenne : 234 s ; matchs sans aucune tour détruite : 85.6 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.84 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 0 cartes
- Trop forte : 2 cartes
- Correcte : 97 cartes
- Trop faible : 1 cartes
- Beaucoup trop faible : 0 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 48.4 |
| sort | 17 | 49.1 |
| troupe | 72 | 50.5 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 50.4 |
| légendaire | 10 | 50.0 |
| rare | 36 | 49.9 |
| épique | 20 | 49.5 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 55.4 |
| 2 | 11 | 51.2 |
| 3 | 33 | 49.7 |
| 4 | 29 | 50.1 |
| 5 | 15 | 48.4 |
| 6 | 9 | 51.0 |
| 7 | 2 | 50.4 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Golem d'Orage | troupe | 6 | 56.8 | 56.8 ± 1.6 % (3856) | trop forte |
| 2 | Meute frénétique | troupe | 2 | 56.0 | 56.1 ± 1.6 % (3838) | trop forte |
| 3 | Nuée de Rats | troupe | 2 | 55.6 | 55.3 ± 1.6 % (3816) | correcte |
| 4 | Légion d'os | troupe | 1 | 55.4 | 55.3 ± 1.6 % (3814) | correcte |
| 5 | Chevaucheur de Foudre | troupe | 4 | 55.3 | 54.9 ± 1.6 % (3812) | correcte |
| 6 | Gardien de Mousse | troupe | 3 | 55.3 | 55.0 ± 1.6 % (3818) | correcte |
| 7 | Baliste | bâtiment | 3 | 55.2 | 55.1 ± 1.6 % (3820) | correcte |
| 8 | Tour de Givre | bâtiment | 4 | 54.9 | 54.9 ± 1.6 % (3852) | correcte |
| 9 | Sapeurs | troupe | 3 | 54.6 | 54.2 ± 1.6 % (3856) | correcte |
| 10 | Colosse Ancien | troupe | 7 | 54.6 | 54.8 ± 1.6 % (3838) | correcte |
| 11 | Cri des Anciens | sort | 2 | 54.6 | 54.5 ± 1.6 % (3846) | correcte |
| 12 | Dresseur de Bêtes | troupe | 4 | 54.4 | 54.4 ± 1.6 % (3868) | correcte |
| 13 | Chevalier Maudit | troupe | 6 | 54.4 | 54.0 ± 1.6 % (3806) | correcte |
| 14 | Scarabée Cuirassé | troupe | 3 | 54.1 | 53.9 ± 1.6 % (3838) | correcte |
| 15 | Garde royale | troupe | 4 | 53.9 | 53.9 ± 1.6 % (3848) | correcte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Totem Gardien | bâtiment | 4 | 43.4 | 43.8 ± 1.6 % (3796) | trop faible |
| 99 | Apicultrice | troupe | 3 | 44.4 | 44.5 ± 1.6 % (3850) | correcte |
| 98 | Coup de Tonnerre | sort | 4 | 44.5 | 44.8 ± 1.6 % (3844) | correcte |
| 97 | Nécromancienne | troupe | 5 | 44.7 | 44.9 ± 1.6 % (3860) | correcte |
| 96 | Porte-Bannière | troupe | 3 | 45.2 | 45.5 ± 1.6 % (3838) | correcte |
| 95 | Nid de ronces | bâtiment | 3 | 45.2 | 45.3 ± 1.6 % (3844) | correcte |
| 94 | Hiver Éternel | sort | 5 | 45.3 | 45.5 ± 1.6 % (3864) | correcte |
| 93 | Tambour de Guerre | troupe | 2 | 45.4 | 45.7 ± 1.6 % (3842) | correcte |
| 92 | Éclair en Chaîne | sort | 3 | 45.8 | 45.9 ± 1.6 % (3820) | correcte |
| 91 | Tempête d'Éclairs | sort | 5 | 45.8 | 45.8 ± 1.6 % (3852) | correcte |
| 90 | Reine des Abeilles | troupe | 5 | 46.0 | 46.0 ± 1.6 % (3862) | correcte |
| 89 | Colosse de Braise | troupe | 7 | 46.1 | 46.2 ± 1.6 % (3824) | correcte |
| 88 | Volée de Flèches | sort | 3 | 46.1 | 45.8 ± 1.6 % (3806) | correcte |
| 87 | Archère du Givre | troupe | 3 | 46.2 | 46.4 ± 1.6 % (3848) | correcte |
| 86 | Pluie de braises | sort | 4 | 46.2 | 46.3 ± 1.6 % (3836) | correcte |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Golem d'Orage | troupe | 6 | 56.8 | 56.8 ± 1.6 % (3856) | trop forte |
| 2 | Meute frénétique | troupe | 2 | 56.0 | 56.1 ± 1.6 % (3838) | trop forte |
| 3 | Nuée de Rats | troupe | 2 | 55.6 | 55.3 ± 1.6 % (3816) | correcte |
| 4 | Légion d'os | troupe | 1 | 55.4 | 55.3 ± 1.6 % (3814) | correcte |
| 5 | Chevaucheur de Foudre | troupe | 4 | 55.3 | 54.9 ± 1.6 % (3812) | correcte |
| 6 | Gardien de Mousse | troupe | 3 | 55.3 | 55.0 ± 1.6 % (3818) | correcte |
| 7 | Baliste | bâtiment | 3 | 55.2 | 55.1 ± 1.6 % (3820) | correcte |
| 8 | Tour de Givre | bâtiment | 4 | 54.9 | 54.9 ± 1.6 % (3852) | correcte |
| 9 | Sapeurs | troupe | 3 | 54.6 | 54.2 ± 1.6 % (3856) | correcte |
| 10 | Colosse Ancien | troupe | 7 | 54.6 | 54.8 ± 1.6 % (3838) | correcte |
| 11 | Cri des Anciens | sort | 2 | 54.6 | 54.5 ± 1.6 % (3846) | correcte |
| 12 | Dresseur de Bêtes | troupe | 4 | 54.4 | 54.4 ± 1.6 % (3868) | correcte |
| 13 | Chevalier Maudit | troupe | 6 | 54.4 | 54.0 ± 1.6 % (3806) | correcte |
| 14 | Scarabée Cuirassé | troupe | 3 | 54.1 | 53.9 ± 1.6 % (3838) | correcte |
| 15 | Garde royale | troupe | 4 | 53.9 | 53.9 ± 1.6 % (3848) | correcte |
| 16 | Titan de pierre | troupe | 5 | 53.5 | 53.5 ± 1.6 % (3844) | correcte |
| 17 | Invasion de Rats | sort | 3 | 53.4 | 53.5 ± 1.6 % (3816) | correcte |
| 18 | Boule de Roc | sort | 2 | 53.2 | 53.4 ± 1.6 % (3852) | correcte |
| 19 | Alchimiste | troupe | 4 | 53.1 | 52.9 ± 1.6 % (3848) | correcte |
| 20 | Gel Soudain | sort | 2 | 52.8 | 52.7 ± 1.6 % (3850) | correcte |
| 21 | Forgeron Vagabond | troupe | 3 | 52.8 | 53.1 ± 1.6 % (3866) | correcte |
| 22 | Mage des Cendres | troupe | 5 | 52.4 | 52.6 ± 1.6 % (3860) | correcte |
| 23 | Lancier de Choc | troupe | 4 | 52.4 | 52.2 ± 1.6 % (3848) | correcte |
| 24 | Artilleur Nain | troupe | 5 | 52.4 | 52.4 ± 1.6 % (3840) | correcte |
| 25 | Meute de Loups | troupe | 4 | 52.3 | 52.0 ± 1.6 % (3840) | correcte |
| 26 | Marais Gluant | sort | 2 | 52.2 | 52.3 ± 1.6 % (3834) | correcte |
| 27 | Cavalier Loup | troupe | 4 | 52.2 | 52.0 ± 1.6 % (3854) | correcte |
| 28 | Lanceur de Haches | troupe | 3 | 52.2 | 52.0 ± 1.6 % (3854) | correcte |
| 29 | Égide | sort | 3 | 52.1 | 51.5 ± 1.6 % (3800) | correcte |
| 30 | Lutins Voltigeurs | troupe | 3 | 51.9 | 51.9 ± 1.6 % (3816) | correcte |
| 31 | Harponneuse | troupe | 4 | 51.9 | 51.9 ± 1.6 % (3834) | correcte |
| 32 | Chevalier-Dragon | troupe | 6 | 51.8 | 51.8 ± 1.6 % (3852) | correcte |
| 33 | Soigneuse de Clairière | troupe | 3 | 51.8 | 51.6 ± 1.6 % (3840) | correcte |
| 34 | Vampire des Brumes | troupe | 4 | 51.7 | 52.0 ± 1.6 % (3820) | correcte |
| 35 | Tisseuse d'Éclairs | troupe | 4 | 51.7 | 52.1 ± 1.6 % (3824) | correcte |
| 36 | Brute | troupe | 4 | 51.7 | 52.0 ± 1.6 % (3848) | correcte |
| 37 | Paladin de l'Aube | troupe | 6 | 51.4 | 51.5 ± 1.6 % (3840) | correcte |
| 38 | Lame Fantôme | troupe | 4 | 51.4 | 51.3 ± 1.6 % (3822) | correcte |
| 39 | Assassin de l'Ombre | troupe | 3 | 51.2 | 51.0 ± 1.6 % (3878) | correcte |
| 40 | Géant de Glace | troupe | 6 | 51.2 | 51.3 ± 1.6 % (3872) | correcte |
| 41 | Impératrice des Glaces | troupe | 6 | 51.0 | 50.8 ± 1.6 % (3822) | correcte |
| 42 | Gladiateur au Trident | troupe | 4 | 50.9 | 50.9 ± 1.6 % (3848) | correcte |
| 43 | Épouvantail | troupe | 3 | 50.5 | 50.5 ± 1.6 % (3838) | correcte |
| 44 | Sentinelle | troupe | 3 | 50.5 | 50.7 ± 1.6 % (3830) | correcte |
| 45 | Roi Fantôme | troupe | 5 | 50.2 | 50.0 ± 1.6 % (3814) | correcte |
| 46 | Arbalétrier | troupe | 4 | 50.2 | 50.0 ± 1.6 % (3838) | correcte |
| 47 | Frondeur | troupe | 2 | 50.1 | 49.8 ± 1.6 % (3830) | correcte |
| 48 | Nuage Toxique | sort | 3 | 50.1 | 49.8 ± 1.6 % (3852) | correcte |
| 49 | Arcaniste | troupe | 5 | 50.1 | 50.3 ± 1.6 % (3832) | correcte |
| 50 | Berserker Nordique | troupe | 3 | 50.1 | 50.3 ± 1.6 % (3840) | correcte |
| 51 | Porte-Brasier | troupe | 4 | 49.9 | 49.4 ± 1.6 % (3838) | correcte |
| 52 | Samouraï | troupe | 4 | 49.9 | 49.7 ± 1.6 % (3836) | correcte |
| 53 | Colosse de Rouille | troupe | 6 | 49.7 | 49.9 ± 1.6 % (3842) | correcte |
| 54 | Maraudeur | troupe | 3 | 49.7 | 49.6 ± 1.6 % (3852) | correcte |
| 55 | Moine des Vents | troupe | 3 | 49.5 | 49.7 ± 1.6 % (3872) | correcte |
| 56 | Phare Sombre | bâtiment | 3 | 49.5 | 49.9 ± 1.6 % (3866) | correcte |
| 57 | Tour à Flèches | bâtiment | 4 | 49.4 | 50.0 ± 1.6 % (3854) | correcte |
| 58 | Duelliste | troupe | 3 | 49.1 | 49.3 ± 1.6 % (3852) | correcte |
| 59 | Miliciens | troupe | 3 | 49.1 | 48.7 ± 1.6 % (3844) | correcte |
| 60 | Danseuse des Lames | troupe | 3 | 49.0 | 49.0 ± 1.6 % (3832) | correcte |
| 61 | Vague Temporelle | sort | 4 | 48.9 | 49.0 ± 1.6 % (3850) | correcte |
| 62 | Piquier | troupe | 2 | 48.8 | 48.5 ± 1.6 % (3822) | correcte |
| 63 | Archer Fantôme | troupe | 4 | 48.8 | 48.6 ± 1.6 % (3838) | correcte |
| 64 | Cryomancien | troupe | 4 | 48.7 | 48.9 ± 1.6 % (3860) | correcte |
| 65 | Rempart Ambulant | troupe | 5 | 48.7 | 49.0 ± 1.6 % (3840) | correcte |
| 66 | Chamane d'Orage | troupe | 4 | 48.5 | 48.8 ± 1.6 % (3860) | correcte |
| 67 | Tireurs jumeaux | troupe | 3 | 48.5 | 48.4 ± 1.6 % (3828) | correcte |
| 68 | Caserne | bâtiment | 5 | 48.1 | 48.6 ± 1.6 % (3850) | correcte |
| 69 | Météore | sort | 5 | 48.1 | 48.3 ± 1.6 % (3834) | correcte |
| 70 | Braisillon | troupe | 2 | 48.0 | 47.7 ± 1.6 % (3860) | correcte |
| 71 | Pantin Écho | troupe | 3 | 48.0 | 48.3 ± 1.6 % (3860) | correcte |
| 72 | Le Faucheur | troupe | 5 | 47.8 | 47.7 ± 1.6 % (3804) | correcte |
| 73 | Tornade | sort | 3 | 47.8 | 48.0 ± 1.6 % (3836) | correcte |
| 74 | Bûcheron | troupe | 3 | 47.8 | 47.5 ± 1.6 % (3832) | correcte |
| 75 | Gardien du Temps | troupe | 4 | 47.3 | 47.3 ± 1.6 % (3848) | correcte |
| 76 | Faucheuse des Marais | troupe | 4 | 47.2 | 47.3 ± 1.6 % (3844) | correcte |
| 77 | Source de Vie | sort | 3 | 47.1 | 46.7 ± 1.6 % (3852) | correcte |
| 78 | Puits Maudit | bâtiment | 4 | 47.1 | 47.1 ± 1.6 % (3820) | correcte |
| 79 | Crapaud Géant | troupe | 3 | 47.0 | 47.4 ± 1.6 % (3780) | correcte |
| 80 | Titan de Lave | troupe | 6 | 46.7 | 47.0 ± 1.6 % (3852) | correcte |
| 81 | Torcheur | troupe | 2 | 46.7 | 46.5 ± 1.6 % (3866) | correcte |
| 82 | Tueur de Colosses | troupe | 5 | 46.6 | 46.5 ± 1.6 % (3836) | correcte |
| 83 | Arbre-Monde | bâtiment | 6 | 46.4 | 46.1 ± 1.6 % (3840) | correcte |
| 84 | Bobine d'Orage | bâtiment | 4 | 46.4 | 46.2 ± 1.6 % (3836) | correcte |
| 85 | Autel des Âmes | bâtiment | 5 | 46.3 | 46.5 ± 1.6 % (3856) | correcte |
| 86 | Pluie de braises | sort | 4 | 46.2 | 46.3 ± 1.6 % (3836) | correcte |
| 87 | Archère du Givre | troupe | 3 | 46.2 | 46.4 ± 1.6 % (3848) | correcte |
| 88 | Volée de Flèches | sort | 3 | 46.1 | 45.8 ± 1.6 % (3806) | correcte |
| 89 | Colosse de Braise | troupe | 7 | 46.1 | 46.2 ± 1.6 % (3824) | correcte |
| 90 | Reine des Abeilles | troupe | 5 | 46.0 | 46.0 ± 1.6 % (3862) | correcte |
| 91 | Tempête d'Éclairs | sort | 5 | 45.8 | 45.8 ± 1.6 % (3852) | correcte |
| 92 | Éclair en Chaîne | sort | 3 | 45.8 | 45.9 ± 1.6 % (3820) | correcte |
| 93 | Tambour de Guerre | troupe | 2 | 45.4 | 45.7 ± 1.6 % (3842) | correcte |
| 94 | Hiver Éternel | sort | 5 | 45.3 | 45.5 ± 1.6 % (3864) | correcte |
| 95 | Nid de ronces | bâtiment | 3 | 45.2 | 45.3 ± 1.6 % (3844) | correcte |
| 96 | Porte-Bannière | troupe | 3 | 45.2 | 45.5 ± 1.6 % (3838) | correcte |
| 97 | Nécromancienne | troupe | 5 | 44.7 | 44.9 ± 1.6 % (3860) | correcte |
| 98 | Coup de Tonnerre | sort | 4 | 44.5 | 44.8 ± 1.6 % (3844) | correcte |
| 99 | Apicultrice | troupe | 3 | 44.4 | 44.5 ± 1.6 % (3850) | correcte |
| 100 | Totem Gardien | bâtiment | 4 | 43.4 | 43.8 ± 1.6 % (3796) | trop faible |
