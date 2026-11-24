extends "res://tests/test_case.gd"
# Ligue de joueurs fictifs : noms, objectifs d'Elo, progression pendant la saison, places.

const League := preload("res://scripts/league.gd")

var rng := RandomNumberGenerator.new()


func before_each() -> void:
	rng.seed = 4242


func test_constants() -> void:
	eq(League.PLAYER_COUNT, 5000)
	eq(League.TOP_RANK, 1000)
	eq(League.SEASON_GAMES, Profile.RANKED_SEASON_GAMES, "la saison de la ligue suit celle du profil")


func test_names_are_unique_and_stable() -> void:
	var seen := {}
	for i in League.PLAYER_COUNT:
		var n := League.name_for(i)
		check(n != "", "nom non vide")
		seen[n] = true
	eq(seen.size(), League.PLAYER_COUNT, "5000 noms différents")
	eq(League.name_for(0), League.name_for(0))
	check(League.name_for(0) != League.name_for(1), "noms différents")


func test_target_distribution() -> void:
	var targets := League.initial_targets(League.PLAYER_COUNT, rng)
	eq(targets.size(), League.PLAYER_COUNT)
	var sum := 0
	var over_5000 := 0
	var between := 0
	for t in targets:
		check(int(t) >= 0 and int(t) <= League.MAX_ELO, "Elo borné")
		sum += int(t)
		if int(t) > 5000:
			over_5000 += 1
		if int(t) >= 500 and int(t) <= 3500:
			between += 1
	var mean := float(sum) / targets.size()
	check(mean > 1300.0 and mean < 2300.0, "Elo moyen raisonnable : %s" % str(mean))
	check(float(between) / targets.size() > 0.6, "la plupart entre 500 et 3500 : %d" % between)
	check(over_5000 > 0, "quelques joueurs au-dessus de 5000")
	check(float(over_5000) / targets.size() < 0.05, "ils restent une petite minorité : %d" % over_5000)


func test_current_elo_progression() -> void:
	eq(League.current_elo(3000, 0), 0, "tout le monde commence à 0")
	eq(League.current_elo(3000, 250), 1500, "moitié de saison")
	eq(League.current_elo(3000, 500), 3000, "fin de saison")
	eq(League.current_elo(3000, 900), 3000, "plafonné")
	eq(League.current_elo(0, 300), 0)
	check(League.current_elo(2000, 100) < League.current_elo(2000, 200), "progression croissante")


func test_rank_of() -> void:
	var values := [100, 300, 200, 300, 50]
	eq(League.rank_of(400, values), 1, "meilleur que tous")
	eq(League.rank_of(300, values), 1, "égalité : pas de joueur strictement meilleur")
	eq(League.rank_of(250, values), 3, "deux joueurs meilleurs")
	eq(League.rank_of(0, values), 6, "dernier")
	eq(League.rank_of(10, []), 1)


func test_assign_ranks() -> void:
	var targets := [100, 300, 200, 300, 50]
	var ranks := League.assign_ranks(targets)
	eq(ranks, [4, 1, 3, 2, 5], "départage par numéro")
	var big := League.initial_targets(2000, rng)
	var r2 := League.assign_ranks(big)
	var seen := {}
	for r in r2:
		seen[int(r)] = true
	eq(seen.size(), 2000, "toutes les places sont uniques")
	check(seen.has(1) and seen.has(2000), "de 1 à 2000")


func test_assign_ranks_respects_order() -> void:
	var targets := League.initial_targets(500, rng)
	var ranks := League.assign_ranks(targets)
	for i in 500:
		for j in range(i + 1, i + 6):
			if j < 500 and int(targets[i]) > int(targets[j]):
				check(ranks[i] < ranks[j], "un meilleur Elo a une meilleure place")


func test_top_indices() -> void:
	var values := [5, 9, 1, 9, 7]
	eq(League.top_indices(values, 3), [1, 3, 4])
	eq(League.top_indices(values, 99).size(), 5, "borné à la taille")
	eq(League.top_indices([], 3), [])


func test_top_one_thousand_is_a_fifth() -> void:
	var targets := League.initial_targets(League.PLAYER_COUNT, rng)
	var ranks := League.assign_ranks(targets)
	var top := 0
	for r in ranks:
		if int(r) <= League.TOP_RANK:
			top += 1
	eq(top, 1000)
	var threshold := 0
	for i in targets.size():
		if int(ranks[i]) == League.TOP_RANK:
			threshold = int(targets[i])
	check(threshold > 2000 and threshold < 4500, "le top 1000 demande un bon Elo : %d" % threshold)


func test_next_season_targets() -> void:
	var targets := League.initial_targets(1000, rng)
	var next := League.next_season_targets(targets, rng)
	eq(next.size(), 1000)
	var same := 0
	var sum_a := 0
	var sum_b := 0
	for i in 1000:
		check(int(next[i]) >= 0 and int(next[i]) <= League.MAX_ELO, "borné")
		sum_a += int(targets[i])
		sum_b += int(next[i])
		if int(next[i]) == int(targets[i]):
			same += 1
	check(absf(float(sum_a - sum_b)) / 1000.0 < 250.0, "niveau moyen conservé")
	check(same < 100, "les objectifs évoluent")
	var corr := 0
	for i in 1000:
		if (int(targets[i]) > 3000) == (int(next[i]) > 2500):
			corr += 1
	check(corr > 700, "les bons joueurs le restent en grande partie : %d" % corr)
