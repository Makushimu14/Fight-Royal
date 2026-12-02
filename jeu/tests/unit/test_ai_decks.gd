extends "res://tests/test_case.gd"
# Choix du deck de l'IA : facile au hasard, les autres niveaux avec le constructeur de decks et le modèle du jeu.

const AiDecks := preload("res://scripts/ai_decks.gd")
const Builder := preload("res://scripts/deck_builder.gd")
const LeagueSim := preload("res://scripts/league_sim.gd")

var cards := {}


func before_each() -> void:
	Profile._default_profile(false)
	cards = Profile.cards


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


# Collection d'un joueur fictif avancé.
func _state() -> Dictionary:
	var st := LeagueSim.new_state(Profile.STARTER_CARDS, cards)
	var rng := _rng(7)
	for i in 400:
		LeagueSim.win_game(st, cards, rng)
	return st


func _value(deck: Array, owned: Dictionary) -> float:
	return Builder.deck_value(AiDecks.model(), deck, owned, cards)


func test_the_game_model_is_there_and_knows_every_card() -> void:
	var m := AiDecks.model()
	check(not m.is_empty(), "data/deck_model.json se charge")
	for id in cards:
		check(m["cards"].has(id), "le modèle connaît la carte (refaire le modèle après un ajout) : " + id)
	check(not (m["pairs"] as Dictionary).is_empty(), "le modèle du jeu contient les paires")


func test_the_model_file_is_exported() -> void:
	var text := FileAccess.get_file_as_string("res://export_presets.cfg")
	check(text.contains("data/deck_model.json"), "le modèle est dans les fichiers exportés")


func test_the_light_model_has_no_pairs_and_leaves_the_real_one_alone() -> void:
	var light := AiDecks.model_without_pairs()
	check((light["pairs"] as Dictionary).is_empty())
	check(not (AiDecks.model()["pairs"] as Dictionary).is_empty(), "le vrai modèle garde ses paires")
	eq(Builder.pairs_value(light, ["soldat", "archers"]), 0.0)


func test_easy_training_decks_are_left_to_chance() -> void:
	eq(AiDecks.for_training("facile", cards, 5, 0.6, {}, false, _rng(1)), {})


func test_training_decks_are_valid_and_their_forms_exist() -> void:
	for level_name in ["normale", "difficile"]:
		var built := AiDecks.for_training(level_name, cards, 5, 0.6, {}, false, _rng(3))
		var deck: Array = built["deck"]
		eq(deck.size(), 8, level_name)
		var seen := {}
		for id in deck:
			check(cards.has(id) and not seen.has(id), "carte connue et sans doublon : " + id)
			seen[id] = true
			var f: Dictionary = built["forms"][id]
			check(not bool(f["evo"]) or cards[id].has("evolution"), "évolution qui existe : " + id)
			check(not bool(f["hero"]) or cards[id].has("hero"), "héros qui existe : " + id)
		eq((built["forms"] as Dictionary).size(), 8, "les formes ne concernent que le deck")


func test_without_forms_chance_no_form_is_played() -> void:
	var built := AiDecks.for_training("difficile", cards, 5, 0.0, {}, false, _rng(4))
	for id in built["forms"]:
		check(not bool(built["forms"][id]["evo"]) and not bool(built["forms"][id]["hero"]), id)


func test_hard_decks_are_worth_more_than_normal_ones() -> void:
	var owned := {}
	for id in cards:
		owned[id] = {"level": 5, "evo": false, "hero": false}
	var hard := 0.0
	var normal := 0.0
	for s in 12:
		hard += _value(AiDecks.for_training("difficile", cards, 5, 0.0, {}, false, _rng(100 + s))["deck"], owned)
		normal += _value(AiDecks.for_training("normale", cards, 5, 0.0, {}, false, _rng(100 + s))["deck"], owned)
	check(hard > normal, "difficile %.2f contre normale %.2f" % [hard, normal])


func test_decks_vary_from_one_match_to_the_next() -> void:
	var seen := {}
	for s in 8:
		for id in AiDecks.for_training("difficile", cards, 5, 0.0, {}, false, _rng(200 + s))["deck"]:
			seen[id] = true
	check(seen.size() >= 14, "au moins 14 cartes différentes sur 8 decks : %d" % seen.size())


func test_the_same_seed_gives_the_same_deck() -> void:
	var a: Array = AiDecks.for_training("difficile", cards, 5, 0.6, {}, false, _rng(5))["deck"]
	var b: Array = AiDecks.for_training("difficile", cards, 5, 0.6, {}, false, _rng(5))["deck"]
	eq(a, b)


func test_a_buffed_card_is_played_more_by_an_adapting_ai() -> void:
	var weakest := ""
	var low := 99.0
	for id in AiDecks.model()["cards"]:
		if cards.has(id) and float(AiDecks.model()["cards"][id]["force"]) < low:
			low = float(AiDecks.model()["cards"][id]["force"])
			weakest = id
	var mult := {weakest: 3.0}
	var with_adapt := 0
	var without := 0
	for s in 10:
		if AiDecks.for_training("difficile", cards, 5, 0.0, mult, true, _rng(300 + s))["deck"].has(weakest):
			with_adapt += 1
		if AiDecks.for_training("difficile", cards, 5, 0.0, mult, false, _rng(300 + s))["deck"].has(weakest):
			without += 1
	check(with_adapt > without, "%s : %d fois avec adaptation, %d sans" % [weakest, with_adapt, without])


func test_low_elo_opponents_keep_the_simple_league_method() -> void:
	var st := _state()
	eq(AiDecks.for_league(st, cards, {}, false, 100, _rng(11)), LeagueSim.build_deck(st, {}, false, _rng(11)))


func test_strong_opponents_play_better_decks_from_their_own_collection() -> void:
	var st := _state()
	var total_new := 0.0
	var total_old := 0.0
	for s in 10:
		var deck: Array = AiDecks.for_league(st, cards, {}, false, 4500, _rng(400 + s))
		eq(deck.size(), 8)
		for id in deck:
			check(st["owned"].has(id), "carte possédée : " + id)
		total_new += _value(deck, st["owned"])
		total_old += _value(LeagueSim.build_deck(st, {}, false, _rng(400 + s)), st["owned"])
	check(total_new > total_old, "constructeur %.2f contre méthode simple %.2f" % [total_new, total_old])


func test_decks_are_better_composed_as_elo_rises() -> void:
	var st := _state()
	var low := 0.0
	var high := 0.0
	for s in 16:
		low += _value(AiDecks.for_league(st, cards, {}, false, 700, _rng(500 + s)), st["owned"])
		high += _value(AiDecks.for_league(st, cards, {}, false, 5000, _rng(500 + s)), st["owned"])
	check(high > low, "Elo 5000 : %.2f ; Elo 700 : %.2f" % [high, low])


func test_a_small_collection_is_played_whole() -> void:
	var st := LeagueSim.new_state(["soldat", "archers", "titan"], cards)
	eq(AiDecks.for_league(st, cards, {}, false, 4000, _rng(1)).size(), 3)


func test_building_a_deck_is_fast_enough_for_the_start_of_a_match() -> void:
	var t0 := Time.get_ticks_msec()
	for s in 3:
		AiDecks.for_training("difficile", cards, 5, 0.6, {}, false, _rng(600 + s))
	var ms := (Time.get_ticks_msec() - t0) / 3
	check(ms < 1000, "moins d'une seconde par deck : %d ms" % ms)


func after_each() -> void:
	Profile.match_difficulty = 1  # laissé comme avant : d'autres tests en dépendent


func test_a_training_match_uses_the_builder_decks() -> void:
	Profile.match_mode = "training"
	Profile.match_difficulty = 2
	var a = new_arena()
	var deck: Array = (a.hands[1] as Array) + (a.queues[1] as Array)
	eq(deck.size(), 8)
	for id in deck:
		check(a.levels[1].has(id) and a.forms[1].has(id), "niveau et formes de " + id)
	free_arena(a)
