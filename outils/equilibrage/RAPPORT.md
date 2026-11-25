# Rapport d'équilibrage

24000 matchs IA contre IA (graine 2026, niveau 1, formes non).

## Comment lire ce rapport

La force est mesurée **entre les mains de l'IA actuelle**, qui joue de façon simple :
- elle choisit au hasard une carte de sa main et la joue dès qu'elle en a l'élixir ;
- elle pose troupes et bâtiments à un endroit au hasard de son camp, sans regarder où sont les ennemis ;
- elle lance ses sorts sur une troupe au hasard, sans viser les groupes ni attendre le bon moment.

Une carte qui demande du placement ou du moment (bâtiment, sort de contrôle, soutien) est donc **sous-estimée**, et une carte qui fonce seule sur les tours est **surestimée**, car cette IA ne défend pas. Mesuré le 25/11/2026 : environ une tourelle posée sur quatre ne tire pas une seule fois.

Les verdicts sont fiables pour comparer des cartes de même rôle ; entre rôles différents, à confirmer avec une IA plus habile.

## Qualité de la mesure

- Avantage du camp bleu : 49.1 % (50 % = aucun)
- Égalités : 0.4 % ; durée moyenne : 220 s ; matchs sans aucune tour détruite : 48.3 %
- Fiabilité (accord entre deux moitiés indépendantes des matchs) : 0.98 sur 1

**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).

## Bilan

- Beaucoup trop forte : 14 cartes
- Trop forte : 11 cartes
- Correcte : 48 cartes
- Trop faible : 18 cartes
- Beaucoup trop faible : 9 cartes

## Par type

| Groupe | Cartes | Force moyenne |
|---|---|---|
| bâtiment | 11 | 37.8 |
| sort | 17 | 44.6 |
| troupe | 72 | 53.0 |

## Par rareté

| Groupe | Cartes | Force moyenne |
|---|---|---|
| commune | 34 | 47.4 |
| légendaire | 10 | 60.8 |
| rare | 36 | 49.3 |
| épique | 20 | 49.7 |

## Par coût en élixir

| Groupe | Cartes | Force moyenne |
|---|---|---|
| 1 | 1 | 54.2 |
| 2 | 11 | 44.5 |
| 3 | 32 | 46.9 |
| 4 | 30 | 49.8 |
| 5 | 15 | 51.2 |
| 6 | 9 | 62.0 |
| 7 | 2 | 64.1 |

## Les 15 plus fortes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Chevaucheur de Foudre | troupe | 4 | 80.9 | 74.4 ± 1.4 % (3834) | beaucoup trop forte |
| 2 | Lancier de Choc | troupe | 4 | 71.0 | 64.7 ± 1.5 % (3822) | beaucoup trop forte |
| 3 | Chevalier-Dragon | troupe | 6 | 70.6 | 65.4 ± 1.5 % (3830) | beaucoup trop forte |
| 4 | Chevalier Maudit | troupe | 6 | 69.9 | 64.7 ± 1.5 % (3848) | beaucoup trop forte |
| 5 | Meute de Loups | troupe | 4 | 69.7 | 63.4 ± 1.5 % (3818) | beaucoup trop forte |
| 6 | Paladin de l'Aube | troupe | 6 | 68.4 | 63.6 ± 1.5 % (3834) | beaucoup trop forte |
| 7 | Titan de Lave | troupe | 6 | 68.2 | 63.4 ± 1.5 % (3834) | beaucoup trop forte |
| 8 | Lame Fantôme | troupe | 4 | 68.1 | 62.7 ± 1.5 % (3844) | beaucoup trop forte |
| 9 | Rempart Ambulant | troupe | 5 | 66.4 | 61.9 ± 1.5 % (3846) | beaucoup trop forte |
| 10 | Cavalier Loup | troupe | 4 | 64.9 | 60.3 ± 1.6 % (3836) | beaucoup trop forte |
| 11 | Colosse Ancien | troupe | 7 | 64.5 | 60.2 ± 1.6 % (3834) | beaucoup trop forte |
| 12 | Maraudeur | troupe | 3 | 63.8 | 59.1 ± 1.6 % (3842) | beaucoup trop forte |
| 13 | Colosse de Braise | troupe | 7 | 63.8 | 59.8 ± 1.6 % (3850) | beaucoup trop forte |
| 14 | Garde royale | troupe | 4 | 62.8 | 58.8 ± 1.6 % (3818) | beaucoup trop forte |
| 15 | Impératrice des Glaces | troupe | 6 | 61.5 | 58.5 ± 1.6 % (3828) | trop forte |

## Les 15 plus faibles

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 100 | Vague Temporelle | sort | 4 | 29.2 | 35.9 ± 1.5 % (3858) | beaucoup trop faible |
| 99 | Puits Maudit | bâtiment | 4 | 30.2 | 36.0 ± 1.5 % (3822) | beaucoup trop faible |
| 98 | Totem Gardien | bâtiment | 4 | 31.4 | 36.7 ± 1.5 % (3852) | beaucoup trop faible |
| 97 | Phare Sombre | bâtiment | 4 | 31.5 | 37.1 ± 1.5 % (3866) | beaucoup trop faible |
| 96 | Bobine d'Orage | bâtiment | 4 | 34.1 | 38.6 ± 1.5 % (3828) | beaucoup trop faible |
| 95 | Pantin Écho | troupe | 3 | 35.6 | 39.6 ± 1.6 % (3828) | beaucoup trop faible |
| 94 | Tour à Flèches | bâtiment | 4 | 36.8 | 40.3 ± 1.6 % (3848) | beaucoup trop faible |
| 93 | Cri des Anciens | sort | 2 | 37.6 | 41.4 ± 1.6 % (3844) | beaucoup trop faible |
| 92 | Tour de Givre | bâtiment | 4 | 37.9 | 42.7 ± 1.6 % (3844) | beaucoup trop faible |
| 91 | Baliste | bâtiment | 3 | 38.4 | 41.6 ± 1.6 % (3820) | trop faible |
| 90 | Invasion de Rats | sort | 3 | 38.8 | 42.8 ± 1.6 % (3824) | trop faible |
| 89 | Archère du Givre | troupe | 3 | 38.9 | 42.6 ± 1.6 % (3880) | trop faible |
| 88 | Apicultrice | troupe | 3 | 38.9 | 41.9 ± 1.6 % (3840) | trop faible |
| 87 | Braisillon | troupe | 2 | 39.3 | 43.8 ± 1.6 % (3874) | trop faible |
| 86 | Tornade | sort | 3 | 39.3 | 43.0 ± 1.6 % (3862) | trop faible |

## Toutes les cartes

| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |
|---|---|---|---|---|---|---|
| 1 | Chevaucheur de Foudre | troupe | 4 | 80.9 | 74.4 ± 1.4 % (3834) | beaucoup trop forte |
| 2 | Lancier de Choc | troupe | 4 | 71.0 | 64.7 ± 1.5 % (3822) | beaucoup trop forte |
| 3 | Chevalier-Dragon | troupe | 6 | 70.6 | 65.4 ± 1.5 % (3830) | beaucoup trop forte |
| 4 | Chevalier Maudit | troupe | 6 | 69.9 | 64.7 ± 1.5 % (3848) | beaucoup trop forte |
| 5 | Meute de Loups | troupe | 4 | 69.7 | 63.4 ± 1.5 % (3818) | beaucoup trop forte |
| 6 | Paladin de l'Aube | troupe | 6 | 68.4 | 63.6 ± 1.5 % (3834) | beaucoup trop forte |
| 7 | Titan de Lave | troupe | 6 | 68.2 | 63.4 ± 1.5 % (3834) | beaucoup trop forte |
| 8 | Lame Fantôme | troupe | 4 | 68.1 | 62.7 ± 1.5 % (3844) | beaucoup trop forte |
| 9 | Rempart Ambulant | troupe | 5 | 66.4 | 61.9 ± 1.5 % (3846) | beaucoup trop forte |
| 10 | Cavalier Loup | troupe | 4 | 64.9 | 60.3 ± 1.6 % (3836) | beaucoup trop forte |
| 11 | Colosse Ancien | troupe | 7 | 64.5 | 60.2 ± 1.6 % (3834) | beaucoup trop forte |
| 12 | Maraudeur | troupe | 3 | 63.8 | 59.1 ± 1.6 % (3842) | beaucoup trop forte |
| 13 | Colosse de Braise | troupe | 7 | 63.8 | 59.8 ± 1.6 % (3850) | beaucoup trop forte |
| 14 | Garde royale | troupe | 4 | 62.8 | 58.8 ± 1.6 % (3818) | beaucoup trop forte |
| 15 | Impératrice des Glaces | troupe | 6 | 61.5 | 58.5 ± 1.6 % (3828) | trop forte |
| 16 | Le Faucheur | troupe | 5 | 60.6 | 58.2 ± 1.6 % (3842) | trop forte |
| 17 | Gladiateur au Trident | troupe | 4 | 60.5 | 56.6 ± 1.6 % (3872) | trop forte |
| 18 | Golem d'Orage | troupe | 6 | 60.5 | 56.2 ± 1.6 % (3828) | trop forte |
| 19 | Roi Fantôme | troupe | 5 | 59.6 | 58.2 ± 1.6 % (3812) | trop forte |
| 20 | Archer Fantôme | troupe | 4 | 59.5 | 57.4 ± 1.6 % (3820) | trop forte |
| 21 | Artilleur Nain | troupe | 5 | 59.0 | 55.5 ± 1.6 % (3866) | trop forte |
| 22 | Colosse de Rouille | troupe | 6 | 58.4 | 56.1 ± 1.6 % (3804) | trop forte |
| 23 | Scarabée Cuirassé | troupe | 3 | 57.8 | 55.2 ± 1.6 % (3876) | trop forte |
| 24 | Dresseur de Bêtes | troupe | 4 | 56.5 | 54.2 ± 1.6 % (3840) | trop forte |
| 25 | Soigneuse de Clairière | troupe | 3 | 56.3 | 55.1 ± 1.6 % (3820) | trop forte |
| 26 | Sapeurs | troupe | 3 | 55.0 | 53.2 ± 1.6 % (3816) | correcte |
| 27 | Samouraï | troupe | 4 | 54.8 | 53.2 ± 1.6 % (3834) | correcte |
| 28 | Géant de Glace | troupe | 6 | 54.5 | 53.1 ± 1.6 % (3820) | correcte |
| 29 | Légion d'os | troupe | 1 | 54.2 | 52.1 ± 1.6 % (3808) | correcte |
| 30 | Forgeron Vagabond | troupe | 3 | 53.8 | 51.9 ± 1.6 % (3834) | correcte |
| 31 | Météore | sort | 5 | 53.4 | 52.0 ± 1.6 % (3846) | correcte |
| 32 | Arbalétrier | troupe | 4 | 53.4 | 51.3 ± 1.6 % (3820) | correcte |
| 33 | Mage des Cendres | troupe | 5 | 53.0 | 50.6 ± 1.6 % (3842) | correcte |
| 34 | Titan de pierre | troupe | 5 | 52.1 | 51.7 ± 1.6 % (3838) | correcte |
| 35 | Sentinelle | troupe | 3 | 51.8 | 50.4 ± 1.6 % (3812) | correcte |
| 36 | Gardien de Mousse | troupe | 3 | 51.1 | 50.1 ± 1.6 % (3828) | correcte |
| 37 | Tireurs jumeaux | troupe | 3 | 50.9 | 50.4 ± 1.6 % (3828) | correcte |
| 38 | Nuage Toxique | sort | 3 | 50.9 | 49.2 ± 1.6 % (3874) | correcte |
| 39 | Lanceur de Haches | troupe | 3 | 50.7 | 51.1 ± 1.6 % (3854) | correcte |
| 40 | Meute frénétique | troupe | 2 | 50.6 | 49.9 ± 1.6 % (3882) | correcte |
| 41 | Brute | troupe | 4 | 50.5 | 49.7 ± 1.6 % (3824) | correcte |
| 42 | Gardien du Temps | troupe | 4 | 49.9 | 49.9 ± 1.6 % (3830) | correcte |
| 43 | Coup de Tonnerre | sort | 4 | 49.8 | 49.6 ± 1.6 % (3852) | correcte |
| 44 | Assassin de l'Ombre | troupe | 3 | 49.6 | 51.1 ± 1.6 % (3844) | correcte |
| 45 | Tueur de Colosses | troupe | 5 | 49.2 | 50.4 ± 1.6 % (3862) | correcte |
| 46 | Gel Soudain | sort | 2 | 49.2 | 49.7 ± 1.6 % (3838) | correcte |
| 47 | Moine des Vents | troupe | 3 | 48.8 | 49.0 ± 1.6 % (3854) | correcte |
| 48 | Boule de Roc | sort | 2 | 48.8 | 48.6 ± 1.6 % (3836) | correcte |
| 49 | Cryomancien | troupe | 4 | 48.7 | 49.2 ± 1.6 % (3842) | correcte |
| 50 | Vampire des Brumes | troupe | 4 | 48.5 | 48.0 ± 1.6 % (3826) | correcte |
| 51 | Éclair en Chaîne | sort | 3 | 48.2 | 49.0 ± 1.6 % (3848) | correcte |
| 52 | Crapaud Géant | troupe | 3 | 48.0 | 50.0 ± 1.6 % (3864) | correcte |
| 53 | Nécromancienne | troupe | 5 | 48.0 | 47.5 ± 1.6 % (3858) | correcte |
| 54 | Berserker Nordique | troupe | 3 | 47.5 | 48.1 ± 1.6 % (3850) | correcte |
| 55 | Pluie de braises | sort | 4 | 47.5 | 47.4 ± 1.6 % (3864) | correcte |
| 56 | Volée de Flèches | sort | 3 | 47.2 | 48.3 ± 1.6 % (3838) | correcte |
| 57 | Reine des Abeilles | troupe | 5 | 46.9 | 48.1 ± 1.6 % (3882) | correcte |
| 58 | Marais Gluant | sort | 2 | 46.5 | 46.0 ± 1.6 % (3836) | correcte |
| 59 | Miliciens | troupe | 3 | 46.4 | 47.9 ± 1.6 % (3856) | correcte |
| 60 | Porte-Brasier | troupe | 4 | 46.4 | 47.2 ± 1.6 % (3838) | correcte |
| 61 | Faucheuse des Marais | troupe | 4 | 46.0 | 47.3 ± 1.6 % (3800) | correcte |
| 62 | Arcaniste | troupe | 5 | 45.9 | 48.0 ± 1.6 % (3864) | correcte |
| 63 | Égide | sort | 3 | 45.9 | 47.5 ± 1.6 % (3864) | correcte |
| 64 | Épouvantail | troupe | 3 | 45.9 | 47.8 ± 1.6 % (3848) | correcte |
| 65 | Bûcheron | troupe | 3 | 45.6 | 47.8 ± 1.6 % (3818) | correcte |
| 66 | Arbre-Monde | bâtiment | 6 | 45.5 | 46.6 ± 1.6 % (3842) | correcte |
| 67 | Tempête d'Éclairs | sort | 5 | 45.5 | 47.9 ± 1.6 % (3852) | correcte |
| 68 | Nuée de Rats | troupe | 2 | 45.3 | 47.4 ± 1.6 % (3838) | correcte |
| 69 | Harponneuse | troupe | 4 | 45.2 | 46.6 ± 1.6 % (3828) | correcte |
| 70 | Frondeur | troupe | 2 | 45.1 | 46.5 ± 1.6 % (3848) | correcte |
| 71 | Caserne | bâtiment | 5 | 45.0 | 46.7 ± 1.6 % (3834) | correcte |
| 72 | Tisseuse d'Éclairs | troupe | 4 | 44.2 | 45.6 ± 1.6 % (3844) | correcte |
| 73 | Piquier | troupe | 2 | 44.2 | 47.1 ± 1.6 % (3806) | correcte |
| 74 | Autel des Âmes | bâtiment | 5 | 43.9 | 45.9 ± 1.6 % (3822) | trop faible |
| 75 | Lutins Voltigeurs | troupe | 3 | 43.6 | 45.8 ± 1.6 % (3788) | trop faible |
| 76 | Danseuse des Lames | troupe | 3 | 43.5 | 44.4 ± 1.6 % (3840) | trop faible |
| 77 | Chamane d'Orage | troupe | 4 | 43.3 | 46.4 ± 1.6 % (3838) | trop faible |
| 78 | Duelliste | troupe | 3 | 43.1 | 44.4 ± 1.6 % (3846) | trop faible |
| 79 | Torcheur | troupe | 2 | 42.6 | 45.2 ± 1.6 % (3834) | trop faible |
| 80 | Porte-Bannière | troupe | 3 | 42.1 | 45.3 ± 1.6 % (3878) | trop faible |
| 81 | Alchimiste | troupe | 4 | 41.4 | 44.0 ± 1.6 % (3844) | trop faible |
| 82 | Nid de ronces | bâtiment | 3 | 41.1 | 43.7 ± 1.6 % (3830) | trop faible |
| 83 | Source de Vie | sort | 3 | 40.9 | 44.2 ± 1.6 % (3844) | trop faible |
| 84 | Tambour de Guerre | troupe | 2 | 40.8 | 43.9 ± 1.6 % (3832) | trop faible |
| 85 | Hiver Éternel | sort | 5 | 39.6 | 42.6 ± 1.6 % (3852) | trop faible |
| 86 | Tornade | sort | 3 | 39.3 | 43.0 ± 1.6 % (3862) | trop faible |
| 87 | Braisillon | troupe | 2 | 39.3 | 43.8 ± 1.6 % (3874) | trop faible |
| 88 | Apicultrice | troupe | 3 | 38.9 | 41.9 ± 1.6 % (3840) | trop faible |
| 89 | Archère du Givre | troupe | 3 | 38.9 | 42.6 ± 1.6 % (3880) | trop faible |
| 90 | Invasion de Rats | sort | 3 | 38.8 | 42.8 ± 1.6 % (3824) | trop faible |
| 91 | Baliste | bâtiment | 3 | 38.4 | 41.6 ± 1.6 % (3820) | trop faible |
| 92 | Tour de Givre | bâtiment | 4 | 37.9 | 42.7 ± 1.6 % (3844) | beaucoup trop faible |
| 93 | Cri des Anciens | sort | 2 | 37.6 | 41.4 ± 1.6 % (3844) | beaucoup trop faible |
| 94 | Tour à Flèches | bâtiment | 4 | 36.8 | 40.3 ± 1.6 % (3848) | beaucoup trop faible |
| 95 | Pantin Écho | troupe | 3 | 35.6 | 39.6 ± 1.6 % (3828) | beaucoup trop faible |
| 96 | Bobine d'Orage | bâtiment | 4 | 34.1 | 38.6 ± 1.5 % (3828) | beaucoup trop faible |
| 97 | Phare Sombre | bâtiment | 4 | 31.5 | 37.1 ± 1.5 % (3866) | beaucoup trop faible |
| 98 | Totem Gardien | bâtiment | 4 | 31.4 | 36.7 ± 1.5 % (3852) | beaucoup trop faible |
| 99 | Puits Maudit | bâtiment | 4 | 30.2 | 36.0 ± 1.5 % (3822) | beaucoup trop faible |
| 100 | Vague Temporelle | sort | 4 | 29.2 | 35.9 ± 1.5 % (3858) | beaucoup trop faible |
