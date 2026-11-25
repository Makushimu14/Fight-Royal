extends "res://tests/test_case.gd"
# Matchmaking : les adversaires sont des joueurs fictifs d'Elo proche, dont la force dépend de leur Elo.

const Opponents := preload("res://scripts/opponents.gd")

var rng := RandomNumberGenerator.new()


func before_each() -> void:
	rng.seed = 31337


func test_strength_bounds() -> void:
	near(Opponents.strength(0), 0.0)
	near(Opponents.strength(2500), 0.5)
	near(Opponents.strength(5000), 1.0)
	near(Opponents.strength(99999), 1.0, 0.0001, "plafonnée")
	near(Opponents.strength(-50), 0.0, 0.0001, "jamais négative")


func test_opponent_elo_is_close_to_player() -> void:
	for i in 300:
		var o := Opponents.make_opponent(2000, 5, rng)
		check(absi(int(o["elo"]) - 2000) <= Opponents.MATCH_RANGE, "écart d'Elo borné : %d" % int(o["elo"]))


func test_opponent_elo_never_negative() -> void:
	for i in 300:
		var o := Opponents.make_opponent(0, 1, rng)
		check(int(o["elo"]) >= 0, "Elo positif ou nul")
		check(int(o["elo"]) <= Opponents.MATCH_RANGE)


func test_opponent_fields() -> void:
	var o := Opponents.make_opponent(1500, 3, rng)
	for k in ["name", "elo", "level", "gap", "form_chance"]:
		check(o.has(k), "champ " + k)
	check(String(o["name"]).length() >= 3 and String(o["name"]).length() <= 16, "pseudo de 3 à 16 caractères")
	check(o["gap"][0] < o["gap"][1], "délai minimal inférieur au délai maximal")
	check(float(o["form_chance"]) >= 0.2 and float(o["form_chance"]) <= 0.9, "chance de formes bornée")


func test_opponent_level_follows_king_level() -> void:
	for i in 200:
		var o := Opponents.make_opponent(2000, 5, rng)
		var expected := 5 + int(round(float(int(o["elo"]) - 2000) / 100.0))
		eq(int(o["level"]), expected, "niveau lié à l'écart d'Elo")
		check(absi(int(o["level"]) - 5) <= 1, "à un niveau près du joueur")


func test_opponent_level_at_least_one() -> void:
	for i in 100:
		var o := Opponents.make_opponent(0, 1, rng)
		check(int(o["level"]) >= 1)


func test_higher_elo_means_stronger_ai() -> void:
	var low_gap := 0.0
	var high_gap := 0.0
	var low_chance := 0.0
	var high_chance := 0.0
	for i in 50:
		var lo := Opponents.make_opponent(200, 3, rng)
		var hi := Opponents.make_opponent(4800, 3, rng)
		low_gap += lo["gap"][0]
		high_gap += hi["gap"][0]
		low_chance += lo["form_chance"]
		high_chance += hi["form_chance"]
	check(high_gap < low_gap, "l'IA d'Elo élevé joue plus vite")
	check(high_chance > low_chance, "l'IA d'Elo élevé utilise plus d'évolutions et de héros")


func test_names_are_varied() -> void:
	var names := {}
	for i in 60:
		names[Opponents.random_name(rng)] = true
	check(names.size() >= 20, "au moins 20 noms différents sur 60 tirages : %d" % names.size())


func test_same_seed_same_opponent() -> void:
	var r1 := RandomNumberGenerator.new()
	var r2 := RandomNumberGenerator.new()
	r1.seed = 77
	r2.seed = 77
	eq(Opponents.make_opponent(1000, 2, r1), Opponents.make_opponent(1000, 2, r2))
