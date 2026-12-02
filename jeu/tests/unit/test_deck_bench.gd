extends "res://tests/test_case.gd"
# Comparaison de deux façons de choisir un deck : collections communes, essais reproductibles, camps échangés.

const DeckBench := preload("res://tools/deck_bench.gd")
const Bench := preload("res://tools/bench.gd")
const CardDB := preload("res://scripts/card_db.gd")


func before_each() -> void:
	Profile._default_profile(false)


func _model() -> Dictionary:
	var forces := {}
	for id in Profile.cards:
		forces[id] = {"force": float(hash(id) % 100) / 100.0, "roles": []}
	return {"level": 2.0, "evo": 0.3, "hero": 0.2, "cards": forces}


func _setup(trial: int, scenario: String = "ligue", variety: float = 0.1) -> Dictionary:
	return DeckBench.trial_setup(trial, 5, scenario, CardDB.load_all(), Profile.STARTER_CARDS, _model(), variety)


func test_a_trial_gives_both_methods_decks_from_one_collection() -> void:
	var setup := _setup(0)
	var owned: Dictionary = setup["state"]["owned"]
	for key in ["new", "old", "again"]:
		eq(setup[key].size(), 8, key)
		for id in setup[key]:
			check(owned.has(id), "%s : carte non possédée %s" % [key, id])


func test_a_trial_depends_only_on_its_seed_and_number() -> void:
	var first := _setup(1)
	var again := _setup(1)
	for key in ["state", "new", "old", "again", "seed"]:
		eq(first[key], again[key], key)
	check(_setup(2)["state"] != first["state"], "autre essai, autre collection")


func test_the_full_scenario_owns_every_card_at_level_one() -> void:
	var owned: Dictionary = _setup(0, "complet")["state"]["owned"]
	eq(owned.size(), Profile.cards.size())
	for id in owned:
		eq(int(owned[id]["level"]), 1)
		check(not owned[id]["evo"] and not owned[id]["hero"])


func test_match_config_swaps_sides_with_the_same_cards() -> void:
	var setup := _setup(3)
	var cards := CardDB.load_all()
	var first := DeckBench.match_config(setup, 0, cards, "difficile")
	var second := DeckBench.match_config(setup, 1, cards, "difficile")
	eq(first["decks"], [setup["new"], setup["old"]])
	eq(second["decks"], [setup["old"], setup["new"]])
	eq(first["card_forms"][0], second["card_forms"][1])
	eq(first["card_levels"][0], first["card_levels"][1], "mêmes niveaux des deux côtés")
	eq(first["level"], int(setup["state"]["king"]))
	check(first["seed"] != second["seed"])


func test_a_comparison_match_can_be_played() -> void:
	var cards := CardDB.load_all()
	var result := Bench.play(host, cards, DeckBench.match_config(_setup(4), 1, cards, "difficile"), Bench.DEFAULT_STEP)
	check(result["winner"] in [-1, 0, 1])
