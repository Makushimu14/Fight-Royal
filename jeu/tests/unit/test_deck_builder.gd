extends "res://tests/test_case.gd"
# Constructeur de decks : valeur d'un deck d'après un modèle, recherche du meilleur, variété.

const Builder := preload("res://scripts/deck_builder.gd")

const IDS := ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "s1", "s2"]


# Cartes factices : « a » à « j » sont des troupes, « s1 » et « s2 » des sorts, toutes à 3 élixirs.
func _cards() -> Dictionary:
	var out := {}
	for id in IDS:
		out[id] = {"cost": 3, "evolution": {}, "hero": {}}
	return out


# Force décroissante de « a » à « j » ; les sorts sont les plus faibles.
func _model() -> Dictionary:
	var forces := {}
	for i in IDS.size():
		var id: String = IDS[i]
		forces[id] = {"force": 1.0 - 0.1 * i, "roles": ["sorts"] if id.begins_with("s") else []}
	return {"level": 2.0, "evo": 0.3, "hero": 0.2, "cards": forces, "cost": [0.0, 0.0], "roles": {}, "pairs": {}}


func _owned(ids: Array = IDS) -> Dictionary:
	var out := {}
	for id in ids:
		out[id] = {"level": 1, "evo": false, "hero": false}
	return out


func _rng(seed_value: int = 1) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _build(model: Dictionary, owned: Dictionary, variety: float = 0.0, seed_value: int = 1) -> Array:
	var deck: Array = Builder.build(model, owned, _cards(), _rng(seed_value), variety)
	deck.sort()
	return deck


func test_without_anything_else_the_strongest_cards_are_taken() -> void:
	eq(_build(_model(), _owned()), ["a", "b", "c", "d", "e", "f", "g", "h"])


func test_only_owned_cards_are_used() -> void:
	var owned := _owned(["c", "d", "e", "f", "g", "h", "i", "j", "s1"])
	eq(_build(_model(), owned), ["c", "d", "e", "f", "g", "h", "i", "j"])


func test_a_small_collection_is_played_whole() -> void:
	eq(_build(_model(), _owned(["d", "a", "s1"])), ["a", "d", "s1"])


func test_a_level_counts_as_the_game_scales_it() -> void:
	var cards := _cards()
	var model := _model()
	var low: float = Builder.card_value(model, "j", {"level": 1}, cards["j"])
	var high: float = Builder.card_value(model, "j", {"level": 6}, cards["j"])
	near(high - low, 2.0 * log(1.5))
	var owned := _owned()
	owned["j"]["level"] = 8
	check(_build(model, owned).has("j"), "une carte faible mais très montée entre dans le deck")


func test_unlocked_forms_add_their_value() -> void:
	var cards := _cards()
	var model := _model()
	var plain: float = Builder.card_value(model, "a", {"level": 1}, cards["a"])
	near(Builder.card_value(model, "a", {"level": 1, "evo": true}, cards["a"]) - plain, 0.3)
	near(Builder.card_value(model, "a", {"level": 1, "hero": true}, cards["a"]) - plain, 0.2)
	near(Builder.card_value(model, "a", {"level": 1, "evo": true, "hero": true}, {"cost": 3}), plain, 0.001, "sans ces formes, rien")


func test_composition_brings_a_missing_spell() -> void:
	var model := _model()
	model["roles"] = {"sorts": [-2.0, 0.0, 0.0]}
	var deck := _build(model, _owned())
	eq(deck, ["a", "b", "c", "d", "e", "f", "g", "s1"], "le meilleur sort remplace la troupe la plus faible")


func test_role_counts_beyond_the_table_use_its_last_value() -> void:
	var model := _model()
	model["roles"] = {"sorts": [0.0, 1.0]}
	near(Builder.composition_value(model, ["s1", "s2"], _cards()), 1.0)
	near(Builder.composition_value(model, ["a"], _cards()), 0.0)


func test_mean_cost_is_weighed_around_its_reference() -> void:
	var model := _model()
	model["cost"] = [1.0, 2.0]
	near(Builder.composition_value(model, ["a", "b"], _cards()), -0.5 + 2.0 * 0.25)


func test_a_strong_pair_is_taken_together() -> void:
	var model := _model()
	model["pairs"] = {"i+j": 3.0}
	var deck := _build(model, _owned())
	check(deck.has("i") and deck.has("j"), str(deck))
	near(Builder.pairs_value(model, ["j", "a", "i"]), 3.0, 0.001, "quel que soit l'ordre du deck")


func test_deck_value_adds_everything() -> void:
	var model := _model()
	model["roles"] = {"sorts": [-2.0, 0.5]}
	model["pairs"] = {"a+s1": 0.25}
	near(Builder.deck_value(model, ["a", "s1"], _owned(), _cards()), 1.0 + 0.0 + 0.5 + 0.25)


func test_no_variety_always_gives_the_same_deck() -> void:
	eq(_build(_model(), _owned(), 0.0, 1), _build(_model(), _owned(), 0.0, 99))


func test_variety_changes_decks_but_keeps_them_reproducible() -> void:
	var seen := {}
	for s in 30:
		var deck := _build(_model(), _owned(), 0.3, s)
		eq(deck.size(), 8)
		eq(deck, _build(_model(), _owned(), 0.3, s), "même graine, même deck")
		seen[str(deck)] = true
	check(seen.size() > 3, "decks différents : %d" % seen.size())


func test_a_missing_model_file_gives_nothing() -> void:
	eq(Builder.load_model("res://data/absent.json"), {})


func test_every_real_card_can_be_valued_without_a_model_entry() -> void:
	var model := {"cards": {}}
	for id in Profile.cards:
		near(Builder.card_value(model, id, {"level": 1}, Profile.cards[id]), 0.0)


func test_a_bonus_pulls_a_weak_card_into_the_deck() -> void:
	var cards := _cards()
	var deck: Array = Builder.build(_model(), _owned(), cards, _rng(1), 0.0, 8, {"j": 5.0})
	check(deck.has("j"), str(deck))
	var plain: Array = Builder.build(_model(), _owned(), cards, _rng(1), 0.0, 8, {})
	check(not plain.has("j"), "sans bonus, la carte reste dehors")


func test_the_pair_table_is_symmetric() -> void:
	var model := _model()
	model["pairs"] = {"a+b": 0.5, "c+d": -0.25}
	var table: Dictionary = Builder.pair_table(model)
	near(float(table["a"]["b"]), 0.5)
	near(float(table["b"]["a"]), 0.5)
	near(Builder.pairs_value(model, ["b", "a", "d", "c"]), 0.25)
