extends "res://tests/test_case.gd"
# L'IA connaît ses cartes au niveau où elle les joue. L'IA est le camp 1 : ses adversaires sont les troupes du camp 0.

const AiBrain := preload("res://scripts/ai_brain.gd")
const Bench := preload("res://tools/bench.gd")
const CardDB := preload("res://scripts/card_db.gd")

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()
	seed(1234)


func after_each() -> void:
	free_arena(a)


func _level(arena: Node, level: int) -> void:
	arena.king_levels = [level, level]
	for id in arena.cards:
		arena.levels[0][id] = level
		arena.levels[1][id] = level


func _put(arena: Node, team: int, id: String, pos: Vector2) -> Node:
	var before: int = arena.units.size()
	arena.spawn(team, id, pos)
	var u: Node = arena.units[before]
	u.position = pos
	return u


func test_the_ai_reads_its_cards_at_their_own_level() -> void:
	a.levels[1]["meteore"] = 11
	near(float(a.card_for(1, "meteore")["meteor_dmg"]), float(a.cards["meteore"]["meteor_dmg"]) * 2.0, 0.01)
	near(float(a.card_for(0, "meteore")["meteor_dmg"]), float(a.cards["meteore"]["meteor_dmg"]), 0.01, "l'autre camp a son propre niveau")
	a.levels[1]["meteore"] = 21
	near(float(a.card_for(1, "meteore")["meteor_dmg"]), float(a.cards["meteore"]["meteor_dmg"]) * 3.0, 0.01, "le niveau a changé")


func test_the_ai_counts_the_season_balance() -> void:
	a.dmg_mult = {"meteore": 1.5}
	near(float(a.card_for(1, "meteore")["meteor_dmg"]), float(a.cards["meteore"]["meteor_dmg"]) * 1.5, 0.01)
	a.dmg_mult = {}


func test_reading_a_card_at_its_level_never_changes_the_sheet() -> void:
	var before := str(a.cards["brute"])
	a.levels[1]["brute"] = 11
	a.card_for(1, "brute")
	eq(str(a.cards["brute"]), before)


# Au niveau 11 contre niveau 11, un sort a le même intérêt qu'au niveau 1 : l'IA le lance de la même façon.
func test_a_spell_is_worth_the_same_when_both_sides_level_up_together() -> void:
	var values: Array = []
	for level in [1, 11]:
		var arena := new_arena()
		_level(arena, level)
		for t in arena.towers:
			t.max_hp *= Profile.stat_mult(level)
			t.hp = t.max_hp
			t.dmg *= Profile.stat_mult(level)
		for i in 4:
			_put(arena, 0, "archers", Vector2(520 + i * 16, 170))
		values.append(AiBrain.spell_option(arena, 1, arena.card_for(1, "volee_fleches"))["value"])
		free_arena(arena)
	near(values[1], values[0], 0.001, "%s au niveau 1, %s au niveau 11" % [str(values[0]), str(values[1])])


func test_a_stronger_spell_than_the_enemy_troops_is_worth_more() -> void:
	for i in 4:
		_put(a, 0, "garde", Vector2(520 + i * 16, 170))
	var weak: float = AiBrain.spell_option(a, 1, a.card_for(1, "volee_fleches"))["value"]
	a.levels[1]["volee_fleches"] = 21
	var strong: float = AiBrain.spell_option(a, 1, a.card_for(1, "volee_fleches"))["value"]
	check(strong > weak, "%.2f puis %.2f" % [weak, strong])


func test_the_ai_knows_a_levelled_spell_finishes_a_tower() -> void:
	var tower: Node = null
	for t in a.towers:
		if t.team == 0 and t.kind == "princess":
			tower = t
			break
	var raw: float = float(a.cards["meteore"]["meteor_dmg"]) * a.tower_share(a.cards["meteore"])
	tower.hp = raw * 1.5  # hors d'atteinte au niveau 1
	check(AiBrain.spell_option(a, 1, a.card_for(1, "meteore"))["value"] < 12.0)
	a.levels[1]["meteore"] = 11
	var aim: Dictionary = AiBrain.spell_option(a, 1, a.card_for(1, "meteore"))
	check(aim["value"] >= 12.0, "au niveau 11, il l'achève : %.1f" % aim["value"])


func test_troop_sizes_are_read_relative_to_the_match_level() -> void:
	_level(a, 11)
	var small := _put(a, 0, "soldat", Vector2(800, 170))
	var tank := _put(a, 0, "titan", Vector2(820, 170))
	var danger := AiBrain.threats(a, 1)
	check(danger[0]["tank"], "le titan reste un colosse")
	check(not AiBrain.is_tough(small), "une troupe ordinaire ne devient pas résistante en montant de niveau")
	check(AiBrain.is_tough(tank))
	var plain: Dictionary = AiBrain.traits(a.cards["brute"])
	var levelled: Dictionary = AiBrain.hand_traits(a, 1, "brute")
	near(levelled["hp"], plain["hp"], 0.01)
	near(levelled["dps"], plain["dps"], 0.01)


func test_a_card_above_the_match_level_is_judged_stronger() -> void:
	a.levels[1]["brute"] = 11  # le reste de la partie est au niveau 1
	near(AiBrain.hand_traits(a, 1, "brute")["dps"], AiBrain.traits(a.cards["brute"])["dps"] * 2.0, 0.01)


func test_the_ai_reads_the_evolved_values_when_its_next_play_is_evolved() -> void:
	a.forms[1]["baliste"] = {"evo": true, "hero": false}
	a.evo_prog[1]["baliste"] = 0
	near(float(a.card_for(1, "baliste")["dmg"]), float(a.cards["baliste"]["dmg"]), 0.01, "pose normale d'abord")
	a.evo_prog[1]["baliste"] = 1
	near(float(a.card_for(1, "baliste")["dmg"]), float(a.cards["baliste"]["evolution"]["dmg"]), 0.01, "la suivante est évoluée")
	a.evo_prog[1]["baliste"] = 0
	near(float(a.card_for(1, "baliste")["dmg"]), float(a.cards["baliste"]["dmg"]), 0.01)
	near(float(a.card_for(0, "baliste")["dmg"]), float(a.cards["baliste"]["dmg"]), 0.01, "l'adversaire n'a pas l'évolution")


# La preuve par le jeu : à niveaux égaux, les mêmes matchs se déroulent à l'identique au niveau 1 et au niveau 11.
func test_the_tactical_ai_plays_the_same_match_at_any_equal_level() -> void:
	var cards := CardDB.load_all()
	var matches := Bench.block_matches(cards.keys(), 91, 0)
	for i in 6:
		var m: Dictionary = matches[i]
		var results: Array = []
		for level in [1, 11]:
			results.append(Bench.play(host, cards, {"decks": m["decks"], "seed": m["seed"], "level": level, "ai": ["difficile", "difficile"]}, Bench.DEFAULT_STEP))
		eq(str(results[1]["plays"]), str(results[0]["plays"]), "match %d : mêmes cartes jouées" % i)
		eq(results[1]["winner"], results[0]["winner"], "match %d : même vainqueur" % i)
		near(results[1]["duration"], results[0]["duration"], 0.001, "match %d : même durée" % i)
