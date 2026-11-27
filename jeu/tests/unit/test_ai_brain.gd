extends "res://tests/test_case.gd"
# IA tactique : défense au bon endroit avec la bonne carte, sorts rentables, élixir gardé, attaques en vagues,
# et trois niveaux nettement différents.

const AiBrain := preload("res://scripts/ai_brain.gd")
const Opponents := preload("res://scripts/opponents.gd")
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


func _put(team: int, id: String, pos: Vector2) -> Node:
	var before: int = a.units.size()
	a.spawn(team, id, pos)
	var u: Node = a.units[before]
	u.position = pos
	return u


func _hand(ids: Array, elixir: float = 10.0) -> void:
	a.hands[1] = ids.duplicate()
	a.queues[1] = ["soldat", "soldat", "soldat", "soldat"]
	a.elixir[1] = elixir


func _hard(extra: Dictionary = {}) -> Dictionary:
	var p: Dictionary = AiBrain.PRESETS["difficile"].duplicate(true)
	p.merge(extra, true)
	return p


func _decide(profile: Dictionary = {}) -> Dictionary:
	return AiBrain.decide(a, 1, _hard() if profile.is_empty() else profile)


func _id(action: Dictionary) -> String:
	return a.hands[1][int(action["slot"])]


# L'IA est le camp 1 (à droite) : sa moitié est x > 640.
func _on_own_half(pos: Vector2) -> bool:
	return pos.x > a.CX + a.BAND and a.ARENA.has_point(pos)


# ---------- Repères et lecture ----------

func test_depth_and_legal_positions_are_mirrored() -> void:
	near(AiBrain.depth_of(a, 0, Vector2(540, 200)), 100.0, 0.01)
	near(AiBrain.depth_of(a, 1, Vector2(740, 200)), 100.0, 0.01)
	eq(AiBrain.spot(a, 1, 100.0, 200.0), Vector2(740, 200))
	for team in 2:
		for p in [Vector2(0, -50), Vector2(1280, 900), Vector2(640, 300)]:
			var q := AiBrain.legal(a, team, p)
			var depth := AiBrain.depth_of(a, team, q)
			check(depth >= a.BAND + AiBrain.MARGIN - 0.1 and depth <= 480.1, "position autorisée du camp %d : %s" % [team, str(q)])


func test_threats_are_counted_per_lane() -> void:
	_put(0, "titan", Vector2(800, 170))
	for i in 4:
		_put(0, "rats", Vector2(760 + i * 12, 410))
	_put(0, "brute", Vector2(250, 410))  # loin chez lui : pas une menace
	var t := AiBrain.threats(a, 1)
	check(t[0]["tank"] and t[0]["rushers"], "colosse qui vise les tours en haut")
	check(t[1]["swarm"] and not t[1]["tank"], "essaim en bas")
	check(t[0]["value"] > 1.0 and t[1]["value"] > 1.0)
	check(not t[1]["units"].any(func(u): return u.position.x < 300), "l'ennemi lointain est ignoré")


# ---------- Défense ----------

func test_defends_in_the_attacked_lane_in_front_of_the_threat() -> void:
	var foe := _put(0, "brute", Vector2(860, 410))
	_hand(["garde", "soldat", "moine", "lancier"])
	var action := _decide()
	eq(action["why"], "défense")
	check(_on_own_half(action["pos"]), "dans son camp")
	check(absf(action["pos"].y - 410.0) < 60.0, "dans le couloir attaqué : %s" % str(action["pos"]))
	check(action["pos"].x >= foe.position.x, "entre la menace et ses tours")


func test_prefers_area_damage_against_a_swarm() -> void:
	for i in 6:
		_put(0, "rats", Vector2(840 + (i % 3) * 14, 170 + (i / 3) * 14))
	_hand(["titan", "mage_cendres", "frondeur", "chevaucheur"])
	var action := _decide()
	eq(_id(action), "mage_cendres", "dégâts de zone contre l'essaim")


func test_uses_a_luring_or_armed_building_against_a_tower_rusher() -> void:
	_put(0, "chevaucheur", Vector2(820, 170))
	_hand(["phare_sombre", "frondeur", "colosse_rouille", "nid_ronces"])
	var action := _decide()
	eq(_id(action), "phare_sombre")
	check(absf(action["pos"].y - 290.0) < absf(action["pos"].y - 170.0) + 80.0 and action["pos"].y > 175.0, "ramené vers le centre : %s" % str(action["pos"]))
	check(_on_own_half(action["pos"]))


func test_never_defends_with_a_card_that_ignores_troops_if_another_can() -> void:
	_put(0, "brute", Vector2(830, 170))
	_hand(["colosse_rouille", "soldat", "titan", "sapeurs"])
	eq(_id(_decide()), "soldat")


func test_ranged_defenders_stay_behind() -> void:
	var foe := _put(0, "brute", Vector2(760, 170))
	_hand(["frondeur", "frondeur", "frondeur", "frondeur"])
	var action := _decide()
	check(action["pos"].x > foe.position.x + 80.0, "le tireur se place en retrait : %s" % str(action["pos"]))


# ---------- Sorts ----------

func test_spell_aims_at_the_group_not_a_lone_enemy() -> void:
	_put(0, "frondeur", Vector2(300, 400))
	for i in 4:
		_put(0, "archers", Vector2(520 + i * 16, 170))
	var aim := AiBrain.spell_option(a, 1, a.cards["volee_fleches"])
	check(aim["pos"].distance_to(Vector2(540, 170)) < 80.0, "vise le groupe : %s" % str(aim["pos"]))
	check(aim["value"] > 2.0)


func test_spell_is_held_when_it_would_be_wasted() -> void:
	_put(0, "titan", Vector2(300, 400))
	_hand(["meteore", "meteore", "meteore", "meteore"], 8.0)
	var options := AiBrain.options(a, 1, _hard())
	check(options.is_empty(), "un seul ennemi bien portant : le météore attend")


func test_spell_finishes_a_dying_tower() -> void:
	var tower = null
	for t in a.towers:
		if t.team == 0 and t.kind == "princess":
			tower = t
			break
	# assez abîmée pour que le météore, réduit contre les tours, l'achève
	tower.hp = float(a.cards["meteore"]["meteor_dmg"]) * a.tower_share(a.cards["meteore"]) * 0.8
	_hand(["meteore", "soldat", "soldat", "soldat"])
	var action := _decide()
	eq(_id(action), "meteore")
	near(action["pos"].distance_to(tower.position), 0.0, 1.0)


func test_heals_only_when_allies_are_wounded() -> void:
	var one := _put(1, "titan", Vector2(800, 170))
	var two := _put(1, "titan", Vector2(840, 170))
	eq(AiBrain.spell_option(a, 1, a.cards["source_vie"])["value"], 0.0)
	one.hp = one.max_hp * 0.3
	two.hp = two.max_hp * 0.3
	var aim := AiBrain.spell_option(a, 1, a.cards["source_vie"])
	check(aim["value"] > 3.0 and aim["pos"].distance_to(Vector2(820, 170)) < 60.0)


func test_a_card_stuck_in_hand_is_eventually_played() -> void:
	_put(0, "titan", Vector2(300, 400))
	_hand(["vague_temporelle", "vague_temporelle", "vague_temporelle", "vague_temporelle"], 10.0)
	a.elapsed = 0.0
	check(AiBrain.options(a, 1, _hard()).is_empty(), "au début elle attend")
	a.elapsed = 60.0
	check(not AiBrain.options(a, 1, _hard()).is_empty(), "après une longue attente, elle la joue")
	near(AiBrain.demand(a, 1, "vague_temporelle"), 0.15, 0.001)


func test_patience_resets_when_the_card_leaves_the_hand() -> void:
	_hand(["soldat", "brute", "garde", "moine"], 10.0)
	a.elapsed = 5.0
	AiBrain.waited(a, 1, "brute")
	a.elapsed = 40.0
	near(AiBrain.waited(a, 1, "brute"), 35.0, 0.001)
	a.hands[1] = ["soldat", "titan", "garde", "moine"]
	AiBrain.waited(a, 1, "titan")
	check(not a.ai_waiting[1].has("brute"))


# ---------- Attaque et élixir ----------

func test_saves_elixir_when_nothing_happens() -> void:
	_hand(["soldat", "brute", "garde", "moine"], 5.0)
	eq(_decide(), {})


func test_attacks_when_elixir_is_high_and_reinforces_the_wave() -> void:
	_hand(["brute", "soldat", "moine", "frondeur"], 10.0)
	var first := _decide()
	check(first.has("slot") and _on_own_half(first["pos"]), "il attaque")
	check(not a.ai_push[1].is_empty(), "une vague est lancée")
	a.elixir[1] = 6.0
	var second := _decide()
	check(second.has("slot"), "un renfort suit sans attendre de refaire le plein")
	eq(AiBrain.lane_of(a, second["pos"].y), int(a.ai_push[1]["lane"]), "dans le même couloir")


func test_heavy_troop_starts_from_the_back() -> void:
	_hand(["titan", "titan", "titan", "titan"], 10.0)
	var action := _decide()
	eq(action["why"], "attaque lourde")
	check(AiBrain.depth_of(a, 1, action["pos"]) < 150.0 or AiBrain.depth_of(a, 1, action["pos"]) > 250.0)


func test_full_elixir_is_never_wasted() -> void:
	_hand(["totem", "totem", "totem", "totem"], 10.0)
	a.elapsed = 0.0
	var action := _decide()
	check(action.has("slot") or AiBrain.options(a, 1, _hard())[0]["why"] == "attente")


func test_every_card_is_placed_legally() -> void:
	_put(0, "brute", Vector2(800, 170))
	_put(0, "frondeur", Vector2(770, 180))
	_put(1, "titan", Vector2(900, 410))
	for id in a.cards:
		_hand([id, id, id, id])
		a.elapsed += 40.0
		for option in AiBrain.options(a, 1, _hard()):
			if a.cards[id].get("type", "troop") == "spell":
				check(a.ARENA.grow(60.0).has_point(option["pos"]), "sort dans l'arène : " + id)
			else:
				check(_on_own_half(option["pos"]), "%s posée dans son camp : %s" % [id, str(option["pos"])])


# ---------- Niveaux de difficulté ----------

func test_three_presets_and_easy_stays_random() -> void:
	eq(AiBrain.PRESETS.keys(), ["facile", "normale", "difficile"])
	eq(AiBrain.PRESETS["facile"]["kind"], "random")
	check(AiBrain.PRESETS["normale"]["mistake"] > AiBrain.PRESETS["difficile"]["mistake"])
	check(AiBrain.PRESETS["normale"]["think"][0] > AiBrain.PRESETS["difficile"]["think"][0], "la difficile réagit plus vite")


func test_training_difficulty_selects_the_profile() -> void:
	for diff in 3:
		Profile.match_difficulty = diff
		var arena := new_arena()
		eq(arena.ai_profiles[1], AiBrain.PRESETS[["facile", "normale", "difficile"][diff]], "difficulté %d" % diff)
		free_arena(arena)
	Profile.match_difficulty = 1


func test_ranked_opponents_get_smarter_with_their_elo() -> void:
	eq(AiBrain.for_strength(Opponents.strength(0))["kind"], "random")
	eq(AiBrain.for_strength(Opponents.strength(300))["kind"], "random", "les débutants jouent au hasard")
	var previous_mistake := 1.0
	var previous_think := 10.0
	for elo in [500, 1000, 2000, 3000, 4000, 5000, 9000]:
		var p := AiBrain.for_strength(Opponents.strength(elo))
		eq(p["kind"], "tactical")
		check(p["mistake"] <= previous_mistake and p["think"][0] <= previous_think, "plus fort à %d Elo" % elo)
		previous_mistake = p["mistake"]
		previous_think = p["think"][0]
	near(previous_mistake, 0.0, 0.001)


func test_the_strongest_opponents_play_like_the_hard_ai() -> void:
	var hard: Dictionary = AiBrain.PRESETS["difficile"]
	var top := AiBrain.for_strength(1.0)
	for key in ["think", "mistake", "top", "save", "spell_need", "aim_error"]:
		eq(str(top[key]), str(hard[key]), key)
	for name in AiBrain.WEIGHTS:
		near(AiBrain.weight(top, name), AiBrain.weight(hard, name), 0.001, name)
	var middle := AiBrain.for_strength(0.44)  # à mi-chemin
	near(AiBrain.weight(middle, "alert"), (AiBrain.WEIGHTS["alert"] + AiBrain.weight(hard, "alert")) / 2.0, 0.001)


func test_learned_weights_are_known_and_leave_the_other_levels_alone() -> void:
	for name in AiBrain.PRESETS["difficile"]["weights"]:
		check(AiBrain.WEIGHTS.has(name), "réglage inconnu : " + name)
	check(not AiBrain.PRESETS["normale"].has("weights"))


# ---------- Départage à la tour la plus faible ----------
# L'IA est le camp 1 : ses adversaires sont les tours du camp 0.

func _tower(team: int, kind: String, index: int = 0) -> Node:
	var found := 0
	for t in a.towers:
		if t.team == team and t.kind == kind:
			if found == index:
				return t
			found += 1
	return null


func _value(hit: Array, damage: float = 300.0) -> float:
	return AiBrain.tower_value(a, 1, hit, damage)


func test_damage_on_the_weakest_tower_is_worth_much_more() -> void:
	var weak := _tower(0, "princess", 0)
	var healthy := _tower(0, "princess", 1)
	weak.hp = 700.0
	check(_value([weak]) > _value([healthy]) * 3.0, "%.2f contre %.2f" % [_value([weak]), _value([healthy])])
	check(_value([healthy]) > 0.0, "abîmer l'autre tour garde un petit intérêt")


func test_waking_the_sleeping_king_is_a_bad_deal() -> void:
	var king := _tower(0, "king")
	check(_value([king]) < 0.0, "réveil : %.2f" % _value([king]))
	king.active = true
	check(_value([king]) >= 0.0 and _value([king]) < _value([_tower(0, "princess", 0)]) * 0.2)


func test_the_king_counts_once_it_becomes_the_weakest() -> void:
	var king := _tower(0, "king")
	king.active = true
	var fresh := _value([king])
	king.hp = 1200.0  # plus faible que les princesses à 1 400
	check(_value([king]) > fresh * 5.0, "%.2f contre %.2f" % [_value([king]), fresh])


func test_unequal_crowns_make_every_princess_damage_count() -> void:
	var weak := _tower(0, "princess", 0)
	var healthy := _tower(0, "princess", 1)
	weak.hp = 700.0
	_tower(1, "princess", 0).hp = 0.0  # le camp 0 a une couronne d'avance
	near(_value([healthy]), 300.0 / 380.0, 0.001)
	near(_value([weak]), _value([healthy]), 0.001, "le départage ne joue plus")


func test_taking_the_lead_late_is_worth_a_bonus() -> void:
	var enemy := _tower(0, "princess", 0)
	enemy.hp = 900.0
	_tower(1, "princess", 0).hp = 800.0  # l'IA est derrière : 800 contre 900
	var early := _value([enemy])
	a.time_left = 30.0
	var late := _value([enemy])
	check(late > early + AiBrain.WEIGHTS["flip_bonus"], "%.2f puis %.2f" % [early, late])
	_tower(1, "princess", 0).hp = 1300.0  # déjà devant : plus de bonus
	check(_value([enemy]) < late - AiBrain.WEIGHTS["flip_bonus"] + 0.1)


func test_spell_aims_at_the_weakest_tower() -> void:
	var weak := _tower(0, "princess", 1)
	weak.hp = 500.0
	var aim := AiBrain.spell_option(a, 1, a.cards["meteore"])
	near(aim["pos"].distance_to(weak.position), 0.0, 0.01)


func test_a_leading_ai_guards_its_weakest_lane_late() -> void:
	var weak := _tower(1, "princess", 1)
	weak.hp = 1000.0
	_tower(0, "princess", 0).hp = 600.0
	eq(AiBrain._guarded_lane(a, 1), -1, "pas avant la dernière minute")
	a.time_left = 40.0
	eq(AiBrain._guarded_lane(a, 1), AiBrain.lane_of(a, weak.position.y))
	eq(AiBrain._guarded_lane(a, 0), -1, "celui qui est derrière n'a rien à protéger")


func test_old_scoring_stays_available_for_comparisons() -> void:
	var king := _tower(0, "king")
	king.hp = 2000.0
	var old := AiBrain.spell_option(a, 1, a.cards["meteore"], false)
	var aware := AiBrain.spell_option(a, 1, a.cards["meteore"])
	check(old["value"] > 0.0)
	check(aware["pos"].distance_to(king.position) > 1.0, "la nouvelle IA ne vise pas le roi endormi")


# La preuve par le jeu : à cartes et niveaux égaux, l'IA la plus forte gagne nettement. Les camps sont échangés.
func _duel(first: String, second: String, count: int) -> float:
	var cards := CardDB.load_all()
	var score := 0.0
	var matches := Bench.block_matches(cards.keys(), 77, 0) + Bench.block_matches(cards.keys(), 77, 1)
	for i in count:
		var m: Dictionary = matches[i]
		var side := i % 2
		var names: Array = [first, second] if side == 0 else [second, first]
		var r := Bench.play(host, cards, {"decks": m["decks"], "seed": m["seed"], "ai": names}, Bench.DEFAULT_STEP)
		score += 1.0 if r["winner"] == side else (0.5 if r["winner"] == -1 else 0.0)
	return score / count


func test_hard_ai_clearly_beats_easy_ai() -> void:
	var rate := _duel("difficile", "facile", 24)
	check(rate >= 0.7, "la difficile gagne %d %% des matchs" % int(rate * 100))


func test_normal_ai_beats_easy_ai() -> void:
	var rate := _duel("normale", "facile", 24)
	check(rate >= 0.6, "la normale gagne %d %% des matchs" % int(rate * 100))
