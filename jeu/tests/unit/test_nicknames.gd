extends "res://tests/test_case.gd"
# Pseudos des joueurs fictifs : style de vrais joueurs en ligne, uniques et stables.

const League := preload("res://scripts/league.gd")
const Nicknames := preload("res://scripts/nicknames.gd")


func _all() -> Array:
	var out: Array = []
	for i in League.PLAYER_COUNT:
		out.append(League.name_for(i))
	return out


func test_all_players_have_a_different_nickname_even_ignoring_case() -> void:
	var seen := {}
	for n in _all():
		seen[String(n).to_lower()] = true
	eq(seen.size(), League.PLAYER_COUNT)


func test_nicknames_fit_on_screen() -> void:
	var bad := _all().filter(func(n): return String(n).length() < 3 or String(n).length() > Nicknames.MAX_LENGTH)
	eq(bad, [], "entre 3 et 16 caractères")


func test_nicknames_are_stable_between_runs() -> void:
	var first := Nicknames._build(200)
	var second := Nicknames._build(200)
	eq(first, second, "même liste à chaque lancement")
	eq(League.name_for(7), first[7])


func test_nicknames_look_like_online_players() -> void:
	var names := _all()
	var digits := 0
	var underscores := 0
	var xx := 0
	var spaced := 0
	for n in names:
		var s := String(n)
		if s.length() > 0 and RegEx.create_from_string("[0-9]").search(s) != null:
			digits += 1
		if s.contains("_"):
			underscores += 1
		if s.begins_with("xX_"):
			xx += 1
		if s.contains(" "):
			spaced += 1
	check(digits > 1000, "beaucoup de pseudos avec des chiffres : %d" % digits)
	check(underscores > 400, "des tirets bas : %d" % underscores)
	check(xx > 30, "quelques « xX_..._Xx » : %d" % xx)
	check(spaced < names.size() / 5, "les noms à plusieurs mots restent rares : %d" % spaced)


func test_training_opponents_use_nicknames() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var all := _all()
	for k in 20:
		var o: Dictionary = load("res://scripts/opponents.gd").make_opponent(500, 3, rng)
		check(all.has(o["name"]), "pseudo de la liste : " + String(o["name"]))
