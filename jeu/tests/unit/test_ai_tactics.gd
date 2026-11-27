extends "res://tests/test_case.gd"
# Tactiques de l'IA contre les tours, qui gardent leur cible tant qu'on ne les paralyse pas.
# L'IA est le camp 1 (à droite) : elle attaque les tours du camp 0.

const AiBrain := preload("res://scripts/ai_brain.gd")

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()
	seed(1234)


func after_each() -> void:
	free_arena(a)


func _tower() -> Node:
	for t in a.towers:
		if t.team == 0 and t.kind == "princess" and t.position.y < 300.0:
			return t
	return null


# Une troupe de l'IA à `gap` pixels de la tour adverse du haut, avec `hp` points de vie.
func _mine(id: String, gap: float, hp: float) -> Node:
	var where: Vector2 = _tower().position + Vector2(gap, 0)
	var before: int = a.units.size()
	a.spawn(1, id, where)
	var u: Node = a.units[before]
	u.position = where
	u.max_hp = hp
	u.hp = hp
	u.shield = 0.0
	return u


func _hand(ids: Array, elixir: float = 10.0) -> void:
	a.hands[1] = ids.duplicate()
	a.queues[1] = ["soldat", "soldat", "soldat", "soldat"]
	a.elixir[1] = elixir


func _hard(weights: Dictionary = {}) -> Dictionary:
	var p: Dictionary = AiBrain.PRESETS["difficile"].duplicate(true)
	p["weights"] = weights
	return p


func _attack(slot: int, profile: Dictionary) -> Dictionary:
	var danger := AiBrain.threats(a, 1)
	return AiBrain._attack_option(a, 1, slot, AiBrain.traits(a.cards[a.hands[1][slot]]), profile, danger, false)


func test_the_ai_sees_when_a_tower_is_busy_with_its_tank() -> void:
	var tank := _mine("titan", 250.0, 2000.0)
	var lane := AiBrain.lane_of(a, _tower().position.y)
	eq(AiBrain.drawn_tank(a, 1, lane), null, "la tour ne vise encore personne")
	_tower().target = tank
	eq(AiBrain.drawn_tank(a, 1, lane), tank)
	eq(AiBrain.drawn_tank(a, 1, 1 - lane), null, "pas dans l'autre couloir")
	tank.hp = 300.0
	eq(AiBrain.drawn_tank(a, 1, lane), null, "une troupe presque morte n'occupera pas la tour longtemps")


func test_reinforcements_go_behind_the_drawn_tank_without_waiting() -> void:
	var tank := _mine("titan", 250.0, 2000.0)
	_tower().target = tank
	_hand(["archers", "soldat", "soldat", "soldat"], 4.0)
	var option := _attack(0, _hard())
	eq(option.get("why", ""), "relais")
	check(option["pos"].x > a.CX, "posés dans son camp")
	near(option["pos"].y, tank.position.y, 30.0, "dans le couloir du colosse")
	check(_attack(0, _hard({"locked_bonus": 0.0})).get("why", "") != "relais", "tactique désactivée")


func test_no_relay_when_the_tower_is_free() -> void:
	_mine("titan", 250.0, 2000.0)
	_hand(["archers", "soldat", "soldat", "soldat"], 4.0)
	check(_attack(0, _hard()).get("why", "") != "relais")


func test_a_tough_troop_opens_the_attack_and_the_fragile_one_waits() -> void:
	_hand(["archers", "titan", "soldat", "soldat"])
	var with_tactic := _attack(0, _hard({"tank_first": 1.0}))
	var without := _attack(0, _hard({"tank_first": 0.0}))
	near(without["score"] - with_tactic["score"], 1.0, 0.001, "les fragiles attendent")
	var tank_with := _attack(1, _hard({"tank_first": 1.0}))
	var tank_without := _attack(1, _hard({"tank_first": 0.0}))
	near(tank_with["score"] - tank_without["score"], 1.0, 0.001, "le colosse passe devant")


func test_a_fragile_troop_is_not_held_back_without_a_tank_in_hand() -> void:
	_hand(["archers", "soldat", "soldat", "soldat"])
	near(_attack(0, _hard({"tank_first": 1.0}))["score"], _attack(0, _hard({"tank_first": 0.0}))["score"], 0.001)


func test_stunning_a_tower_is_worth_the_shots_it_prevents() -> void:
	var tower := _tower()
	eq(AiBrain.stun_value(a, 1, tower, 2.0), 0.0, "la tour ne tire sur personne")
	tower.target = _mine("titan", 200.0, 2000.0)
	var short := AiBrain.stun_value(a, 1, tower, 0.5)
	var long := AiBrain.stun_value(a, 1, tower, 2.0)
	check(short > 0.0 and long > short * 3.0, "%.2f puis %.2f" % [short, long])
	near(long, tower.dmg * 2.0 / tower.atk / 100.0 * AiBrain.WEIGHTS["stun_pause"], 0.001)
	tower.stun_t = 1.0
	eq(AiBrain.stun_value(a, 1, tower, 2.0), 0.0, "déjà paralysée")


func test_making_the_tower_let_go_of_a_fragile_troop_is_rewarded() -> void:
	var tower := _tower()
	var fragile := _mine("archers", 300.0, 200.0)
	tower.target = fragile
	eq(AiBrain.stun_value(a, 1, tower, 0.0), 0.0, "personne pour prendre les tirs à sa place")
	_mine("titan", 120.0, 2000.0)  # plus proche : la tour le reprendra
	var value := AiBrain.stun_value(a, 1, tower, 0.0)
	check(value > 0.0, "l'éclair libère la troupe fragile")
	near(AiBrain.stun_value(a, 1, tower, 0.0, _hard({"release": 0.0})), 0.0, 0.001)


func test_a_stun_spell_is_worth_more_on_a_busy_tower() -> void:
	var tower := _tower()
	var tank := _mine("titan", 200.0, 2000.0)
	var idle := AiBrain.spell_option(a, 1, a.cards["tonnerre"])
	tower.target = tank
	var busy := AiBrain.spell_option(a, 1, a.cards["tonnerre"])
	check(busy["value"] > idle["value"], "%.2f contre %.2f" % [busy["value"], idle["value"]])
	var off := AiBrain.spell_option(a, 1, a.cards["tonnerre"], true, _hard({"stun_pause": 0.0, "release": 0.0}))
	near(off["value"], idle["value"], 0.001, "tactique désactivée")


func test_a_freed_tower_target_is_ignored() -> void:
	var tower := _tower()
	var gone := _mine("archers", 300.0, 200.0)
	tower.target = gone
	gone.hp = 0.0
	a._cleanup()
	await host.get_tree().process_frame
	eq(AiBrain.tower_target(tower), null)
	eq(AiBrain.stun_value(a, 1, tower, 2.0), 0.0)
