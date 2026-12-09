# Rapport d'équilibrage

24000 matchs IA contre IA (IA difficile, graine 16001, niveau 1, formes non).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA qui joue les matchs**. Avec l'IA « difficile » (voir IA.md), elle défend dans le couloir attaqué, choisit une carte adaptée, vise ses sorts et attaque en vagues.

Elle reste moins habile qu'un joueur : elle ne retient pas le jeu de l'adversaire, n'anticipe pas ses cartes et ne prépare pas de combinaisons. Une carte qui demande ce genre de finesse peut être sous-estimée.

Les verdicts les plus sûrs sont ceux qui restent les mêmes quand on change d'IA : voir « Comparaison des deux IA » dans EQUILIBRAGE.md.

## Qualité de la mesure

- Avantage du camp bleu : 50.3 % (50 % = aucun)
- Égalités : 2.1 % ; durée moyenne : 236 s ; matchs sans aucune tour détruite : 89.6 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.86 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 0 cartes
- Trop forte : 5 cartes
- Correcte : 94 cartes
- Trop faible : 1 cartes
- Beaucoup trop faible : 0 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 47.4 |
| sort | 17 | 49.3 |
| troupe | 72 | 50.6 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 50.5 |
| légendaire | 10 | 49.4 |
| rare | 36 | 49.7 |
| épique | 20 | 49.8 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 54.2 |
| 2 | 11 | 50.9 |
| 3 | 33 | 49.7 |
| 4 | 29 | 50.5 |
| 5 | 15 | 48.6 |
| 6 | 9 | 50.1 |
| 7 | 2 | 51.6 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Meute frénétique | troupe | 2 | 57.4 | 57.1 ± 1.6 % (3822) | trop forte |
| 2 | Garde royale | troupe | 4 | 56.8 | 56.8 ± 1.6 % (3824) | trop forte |
| 3 | Lame Fantôme | troupe | 4 | 56.6 | 56.2 ± 1.6 % (3820) | trop forte |
| 4 | Dresseur de Bêtes | troupe | 4 | 56.4 | 56.1 ± 1.6 % (3834) | trop forte |
| 5 | Colosse Ancien | troupe | 7 | 56.3 | 55.9 ± 1.6 % (3848) | trop forte |
| 6 | Titan de pierre | troupe | 5 | 55.5 | 54.9 ± 1.6 % (3828) | correcte |
| 7 | Harponneuse | troupe | 4 | 55.2 | 54.3 ± 1.6 % (3852) | correcte |
| 8 | Scarabée Cuirassé | troupe | 3 | 54.9 | 54.2 ± 1.6 % (3806) | correcte |
| 9 | Chevaucheur de Foudre | troupe | 4 | 54.6 | 53.6 ± 1.6 % (3844) | correcte |
| 10 | Cri des Anciens | sort | 2 | 54.5 | 53.9 ± 1.6 % (3878) | correcte |
| 11 | Baliste | bâtiment | 3 | 54.3 | 54.4 ± 1.6 % (3876) | correcte |
| 12 | Légion d'os | troupe | 1 | 54.2 | 53.8 ± 1.6 % (3854) | correcte |
| 13 | Assassin de l'Ombre | troupe | 3 | 54.0 | 53.9 ± 1.6 % (3850) | correcte |
| 14 | Tour de Givre | bâtiment | 4 | 53.8 | 53.4 ± 1.6 % (3876) | correcte |
| 15 | Golem d'Orage | troupe | 6 | 53.8 | 53.7 ± 1.6 % (3832) | correcte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Nécromancienne | troupe | 5 | 43.0 | 43.8 ± 1.6 % (3822) | trop faible |
| 99 | Arbre-Monde | bâtiment | 6 | 44.1 | 44.0 ± 1.6 % (3830) | correcte |
| 98 | Nid de ronces | bâtiment | 3 | 44.2 | 44.4 ± 1.6 % (3838) | correcte |
| 97 | Totem Gardien | bâtiment | 4 | 44.4 | 44.2 ± 1.6 % (3842) | correcte |
| 96 | Autel des Âmes | bâtiment | 5 | 45.0 | 45.5 ± 1.6 % (3846) | correcte |
| 95 | Apicultrice | troupe | 3 | 45.1 | 45.4 ± 1.6 % (3838) | correcte |
| 94 | Hiver Éternel | sort | 5 | 45.2 | 45.3 ± 1.6 % (3840) | correcte |
| 93 | Reine des Abeilles | troupe | 5 | 45.5 | 45.9 ± 1.6 % (3858) | correcte |
| 92 | Puits Maudit | bâtiment | 4 | 45.5 | 45.8 ± 1.6 % (3824) | correcte |
| 91 | Miliciens | troupe | 3 | 45.7 | 45.6 ± 1.6 % (3814) | correcte |
| 90 | Vague Temporelle | sort | 4 | 46.0 | 46.3 ± 1.6 % (3870) | correcte |
| 89 | Gardien du Temps | troupe | 4 | 46.0 | 46.6 ± 1.6 % (3864) | correcte |
| 88 | Porte-Bannière | troupe | 3 | 46.1 | 46.1 ± 1.6 % (3814) | correcte |
| 87 | Bobine d'Orage | bâtiment | 4 | 46.1 | 46.1 ± 1.6 % (3822) | correcte |
| 86 | Braisillon | troupe | 2 | 46.3 | 46.5 ± 1.6 % (3840) | correcte |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Meute frénétique | troupe | 2 | 57.4 | 57.1 ± 1.6 % (3822) | trop forte |
| 2 | Garde royale | troupe | 4 | 56.8 | 56.8 ± 1.6 % (3824) | trop forte |
| 3 | Lame Fantôme | troupe | 4 | 56.6 | 56.2 ± 1.6 % (3820) | trop forte |
| 4 | Dresseur de Bêtes | troupe | 4 | 56.4 | 56.1 ± 1.6 % (3834) | trop forte |
| 5 | Colosse Ancien | troupe | 7 | 56.3 | 55.9 ± 1.6 % (3848) | trop forte |
| 6 | Titan de pierre | troupe | 5 | 55.5 | 54.9 ± 1.6 % (3828) | correcte |
| 7 | Harponneuse | troupe | 4 | 55.2 | 54.3 ± 1.6 % (3852) | correcte |
| 8 | Scarabée Cuirassé | troupe | 3 | 54.9 | 54.2 ± 1.6 % (3806) | correcte |
| 9 | Chevaucheur de Foudre | troupe | 4 | 54.6 | 53.6 ± 1.6 % (3844) | correcte |
| 10 | Cri des Anciens | sort | 2 | 54.5 | 53.9 ± 1.6 % (3878) | correcte |
| 11 | Baliste | bâtiment | 3 | 54.3 | 54.4 ± 1.6 % (3876) | correcte |
| 12 | Légion d'os | troupe | 1 | 54.2 | 53.8 ± 1.6 % (3854) | correcte |
| 13 | Assassin de l'Ombre | troupe | 3 | 54.0 | 53.9 ± 1.6 % (3850) | correcte |
| 14 | Tour de Givre | bâtiment | 4 | 53.8 | 53.4 ± 1.6 % (3876) | correcte |
| 15 | Golem d'Orage | troupe | 6 | 53.8 | 53.7 ± 1.6 % (3832) | correcte |
| 16 | Boule de Roc | sort | 2 | 53.8 | 53.3 ± 1.6 % (3852) | correcte |
| 17 | Gladiateur au Trident | troupe | 4 | 53.5 | 53.5 ± 1.6 % (3828) | correcte |
| 18 | Sapeurs | troupe | 3 | 53.5 | 53.8 ± 1.6 % (3874) | correcte |
| 19 | Égide | sort | 3 | 53.0 | 53.1 ± 1.6 % (3830) | correcte |
| 20 | Artilleur Nain | troupe | 5 | 53.0 | 52.8 ± 1.6 % (3854) | correcte |
| 21 | Meute de Loups | troupe | 4 | 52.9 | 52.1 ± 1.6 % (3840) | correcte |
| 22 | Nuage Toxique | sort | 3 | 52.8 | 52.9 ± 1.6 % (3842) | correcte |
| 23 | Cavalier Loup | troupe | 4 | 52.7 | 52.6 ± 1.6 % (3870) | correcte |
| 24 | Brute | troupe | 4 | 52.6 | 52.2 ± 1.6 % (3846) | correcte |
| 25 | Tisseuse d'Éclairs | troupe | 4 | 52.6 | 52.8 ± 1.6 % (3826) | correcte |
| 26 | Sentinelle | troupe | 3 | 52.5 | 52.4 ± 1.6 % (3838) | correcte |
| 27 | Géant de Glace | troupe | 6 | 52.2 | 52.5 ± 1.6 % (3840) | correcte |
| 28 | Alchimiste | troupe | 4 | 52.1 | 52.2 ± 1.6 % (3816) | correcte |
| 29 | Berserker Nordique | troupe | 3 | 52.1 | 52.6 ± 1.6 % (3846) | correcte |
| 30 | Samouraï | troupe | 4 | 52.1 | 51.7 ± 1.6 % (3822) | correcte |
| 31 | Forgeron Vagabond | troupe | 3 | 52.0 | 51.7 ± 1.6 % (3822) | correcte |
| 32 | Nuée de Rats | troupe | 2 | 52.0 | 51.9 ± 1.6 % (3878) | correcte |
| 33 | Paladin de l'Aube | troupe | 6 | 51.9 | 51.8 ± 1.6 % (3848) | correcte |
| 34 | Lancier de Choc | troupe | 4 | 51.8 | 52.0 ± 1.6 % (3816) | correcte |
| 35 | Chevalier-Dragon | troupe | 6 | 51.8 | 51.9 ± 1.6 % (3836) | correcte |
| 36 | Maraudeur | troupe | 3 | 51.8 | 51.8 ± 1.6 % (3844) | correcte |
| 37 | Chevalier Maudit | troupe | 6 | 51.7 | 52.3 ± 1.6 % (3852) | correcte |
| 38 | Météore | sort | 5 | 51.3 | 51.2 ± 1.6 % (3820) | correcte |
| 39 | Gardien de Mousse | troupe | 3 | 51.3 | 50.5 ± 1.6 % (3860) | correcte |
| 40 | Mage des Cendres | troupe | 5 | 51.2 | 51.0 ± 1.6 % (3836) | correcte |
| 41 | Lutins Voltigeurs | troupe | 3 | 51.2 | 51.6 ± 1.6 % (3840) | correcte |
| 42 | Lanceur de Haches | troupe | 3 | 51.1 | 51.1 ± 1.6 % (3808) | correcte |
| 43 | Piquier | troupe | 2 | 51.0 | 50.3 ± 1.6 % (3840) | correcte |
| 44 | Vampire des Brumes | troupe | 4 | 50.9 | 50.6 ± 1.6 % (3838) | correcte |
| 45 | Marais Gluant | sort | 2 | 50.8 | 50.7 ± 1.6 % (3836) | correcte |
| 46 | Frondeur | troupe | 2 | 50.7 | 50.1 ± 1.6 % (3854) | correcte |
| 47 | Impératrice des Glaces | troupe | 6 | 50.7 | 51.4 ± 1.6 % (3872) | correcte |
| 48 | Arcaniste | troupe | 5 | 50.5 | 50.4 ± 1.6 % (3868) | correcte |
| 49 | Crapaud Géant | troupe | 3 | 50.2 | 50.0 ± 1.6 % (3866) | correcte |
| 50 | Épouvantail | troupe | 3 | 50.2 | 50.0 ± 1.6 % (3820) | correcte |
| 51 | Soigneuse de Clairière | troupe | 3 | 50.0 | 49.9 ± 1.6 % (3836) | correcte |
| 52 | Bûcheron | troupe | 3 | 49.9 | 50.2 ± 1.6 % (3850) | correcte |
| 53 | Gel Soudain | sort | 2 | 49.9 | 49.9 ± 1.6 % (3828) | correcte |
| 54 | Volée de Flèches | sort | 3 | 49.8 | 49.8 ± 1.6 % (3830) | correcte |
| 55 | Éclair en Chaîne | sort | 3 | 49.6 | 49.3 ± 1.6 % (3834) | correcte |
| 56 | Archer Fantôme | troupe | 4 | 49.3 | 49.7 ± 1.6 % (3842) | correcte |
| 57 | Tireurs jumeaux | troupe | 3 | 49.0 | 49.2 ± 1.6 % (3814) | correcte |
| 58 | Caserne | bâtiment | 5 | 49.0 | 49.4 ± 1.6 % (3842) | correcte |
| 59 | Roi Fantôme | troupe | 5 | 48.7 | 49.0 ± 1.6 % (3846) | correcte |
| 60 | Faucheuse des Marais | troupe | 4 | 48.6 | 48.7 ± 1.6 % (3846) | correcte |
| 61 | Rempart Ambulant | troupe | 5 | 48.4 | 48.6 ± 1.6 % (3846) | correcte |
| 62 | Pluie de braises | sort | 4 | 48.1 | 48.3 ± 1.6 % (3814) | correcte |
| 63 | Danseuse des Lames | troupe | 3 | 48.1 | 48.4 ± 1.6 % (3846) | correcte |
| 64 | Chamane d'Orage | troupe | 4 | 48.1 | 48.5 ± 1.6 % (3832) | correcte |
| 65 | Tueur de Colosses | troupe | 5 | 48.0 | 48.2 ± 1.6 % (3850) | correcte |
| 66 | Duelliste | troupe | 3 | 48.0 | 48.1 ± 1.6 % (3852) | correcte |
| 67 | Pantin Écho | troupe | 3 | 47.9 | 47.9 ± 1.6 % (3812) | correcte |
| 68 | Colosse de Rouille | troupe | 6 | 47.9 | 47.8 ± 1.6 % (3826) | correcte |
| 69 | Cryomancien | troupe | 4 | 47.7 | 47.5 ± 1.6 % (3846) | correcte |
| 70 | Tour à Flèches | bâtiment | 4 | 47.7 | 48.2 ± 1.6 % (3842) | correcte |
| 71 | Moine des Vents | troupe | 3 | 47.7 | 47.6 ± 1.6 % (3824) | correcte |
| 72 | Le Faucheur | troupe | 5 | 47.4 | 47.4 ± 1.6 % (3836) | correcte |
| 73 | Arbalétrier | troupe | 4 | 47.3 | 47.4 ± 1.6 % (3808) | correcte |
| 74 | Porte-Brasier | troupe | 4 | 47.3 | 47.5 ± 1.6 % (3852) | correcte |
| 75 | Tambour de Guerre | troupe | 2 | 47.1 | 47.8 ± 1.6 % (3812) | correcte |
| 76 | Tornade | sort | 3 | 47.0 | 47.0 ± 1.6 % (3870) | correcte |
| 77 | Phare Sombre | bâtiment | 3 | 47.0 | 47.3 ± 1.6 % (3848) | correcte |
| 78 | Tempête d'Éclairs | sort | 5 | 46.9 | 47.1 ± 1.6 % (3868) | correcte |
| 79 | Archère du Givre | troupe | 3 | 46.9 | 46.5 ± 1.6 % (3828) | correcte |
| 80 | Colosse de Braise | troupe | 7 | 46.9 | 47.8 ± 1.6 % (3870) | correcte |
| 81 | Coup de Tonnerre | sort | 4 | 46.8 | 47.0 ± 1.6 % (3838) | correcte |
| 82 | Titan de Lave | troupe | 6 | 46.7 | 46.6 ± 1.6 % (3828) | correcte |
| 83 | Torcheur | troupe | 2 | 46.5 | 46.5 ± 1.6 % (3844) | correcte |
| 84 | Invasion de Rats | sort | 3 | 46.5 | 47.1 ± 1.6 % (3856) | correcte |
| 85 | Source de Vie | sort | 3 | 46.5 | 46.5 ± 1.6 % (3800) | correcte |
| 86 | Braisillon | troupe | 2 | 46.3 | 46.5 ± 1.6 % (3840) | correcte |
| 87 | Bobine d'Orage | bâtiment | 4 | 46.1 | 46.1 ± 1.6 % (3822) | correcte |
| 88 | Porte-Bannière | troupe | 3 | 46.1 | 46.1 ± 1.6 % (3814) | correcte |
| 89 | Gardien du Temps | troupe | 4 | 46.0 | 46.6 ± 1.6 % (3864) | correcte |
| 90 | Vague Temporelle | sort | 4 | 46.0 | 46.3 ± 1.6 % (3870) | correcte |
| 91 | Miliciens | troupe | 3 | 45.7 | 45.6 ± 1.6 % (3814) | correcte |
| 92 | Puits Maudit | bâtiment | 4 | 45.5 | 45.8 ± 1.6 % (3824) | correcte |
| 93 | Reine des Abeilles | troupe | 5 | 45.5 | 45.9 ± 1.6 % (3858) | correcte |
| 94 | Hiver Éternel | sort | 5 | 45.2 | 45.3 ± 1.6 % (3840) | correcte |
| 95 | Apicultrice | troupe | 3 | 45.1 | 45.4 ± 1.6 % (3838) | correcte |
| 96 | Autel des Âmes | bâtiment | 5 | 45.0 | 45.5 ± 1.6 % (3846) | correcte |
| 97 | Totem Gardien | bâtiment | 4 | 44.4 | 44.2 ± 1.6 % (3842) | correcte |
| 98 | Nid de ronces | bâtiment | 3 | 44.2 | 44.4 ± 1.6 % (3838) | correcte |
| 99 | Arbre-Monde | bâtiment | 6 | 44.1 | 44.0 ± 1.6 % (3830) | correcte |
| 100 | Nécromancienne | troupe | 5 | 43.0 | 43.8 ± 1.6 % (3822) | trop faible |
