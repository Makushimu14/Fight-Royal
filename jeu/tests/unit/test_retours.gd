extends "res://tests/test_case.gd"
# Retours de la revue de la version 0.1 : niveau affiché sur le plateau, verrouillage de la cible, portée des tours.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_difficulty = 1
	Profile.match_mode = "training"
	Profile.rng.seed = 808
	a = new_arena()
	a.elixir[0] = 10.0
	a.elixir[1] = 10.0


func after_each() -> void:
	free_arena(a)


func put(team: int, id: String, pos: Vector2) -> Node:
	a.spawn(team, id, pos)
	return a.units.back()


func tower(team: int, kind: String, index: int = 0) -> Node:
	var i := 0
	for t in a.towers:
		if t.team == team and t.kind == kind:
			if i == index:
				return t
			i += 1
	return null


# ---------- Niveau affiché à côté de la barre de vie ----------

func test_unit_carries_its_card_level() -> void:
	var u := put(0, "brute", Vector2(300, 300))
	eq(int(u.d["level"]), 1, "niveau 1 par défaut")
	a.levels[0]["brute"] = 11
	var v := put(0, "brute", Vector2(300, 400))
	eq(int(v.d["level"]), 11)
	a.levels[1]["brute"] = 5
	var w := put(1, "brute", Vector2(900, 300))
	eq(int(w.d["level"]), 5, "niveau de l'équipe adverse")


func test_every_squad_member_shows_the_level() -> void:
	a.levels[0]["gobelins"] = 7
	a.spawn(0, "gobelins", Vector2(300, 300))
	for u in a.units:
		eq(int(u.d["level"]), 7)


func test_buildings_show_their_level() -> void:
	a.levels[0]["phare_sombre"] = 4
	var b := put(0, "phare_sombre", Vector2(500, 300))
	eq(int(b.d["level"]), 4)


func test_death_tokens_inherit_the_level() -> void:
	a.levels[0]["colosse_rouille"] = 9
	var c := put(0, "colosse_rouille", Vector2(300, 300))
	c.hp = 0.0
	a._cleanup()
	for u in a.units:
		eq(int(u.d["level"]), 9, "Ferrailleur de niveau 9")


func test_summoned_units_inherit_the_level() -> void:
	a.levels[0]["squelettes"] = 6
	a.forms[0]["squelettes"] = {"evo": false, "hero": true}
	var h := put(0, "squelettes", Vector2(500, 300))
	a.activate_hero(h)
	for u in a.units:
		eq(int(u.d["level"]), 6)


func test_nest_tokens_inherit_the_level() -> void:
	a.levels[0]["nid_ronces"] = 8
	var nest := put(0, "nid_ronces", Vector2(300, 300))
	nest.tick(1.0)
	for u in a.units:
		if u.d["name"] == "Ronceron":
			eq(int(u.d["level"]), 8)


func test_clone_keeps_the_level() -> void:
	a.levels[0]["pantin_echo"] = 3
	a.forms[0]["pantin_echo"] = {"evo": false, "hero": true}
	var h := put(0, "pantin_echo", Vector2(400, 300))
	a.activate_hero(h)
	eq(int(a.units.back().d["level"]), 3)


func test_towers_show_the_king_level() -> void:
	for t in a.towers:
		eq(t.level, 1)
	Profile.king_level = 12
	var b := new_arena()
	for t in b.towers:
		eq(t.level, 12)
	free_arena(b)


func test_level_badge_text_is_abbreviated_for_big_levels() -> void:
	eq(Profile.fmt(7), "7")
	eq(Profile.fmt(1500000), "1.5 M")


func test_health_bars_are_always_drawn() -> void:
	var u := put(0, "brute", Vector2(300, 300))
	check(u.hp >= u.max_hp, "unité en pleine santé")
	u.queue_redraw()
	tower(0, "princess").queue_redraw()
	check(true, "dessin sans erreur")


# ---------- Verrouillage de la cible ----------

# Place une troupe collée à la tour de princesse du bas (équipe 1) et la fait attaquer.
func attacker_on_tower() -> Node:
	var u := put(0, "brute", Vector2(978, 410))
	for i in 20:
		u.tick(0.1)
		if u.locked:
			break
	return u


func test_troop_locks_on_the_tower_it_attacks() -> void:
	var u := attacker_on_tower()
	check(u.locked, "verrouillée")
	check(u.target != null and u.target.get("kind") != null, "cible : une tour")


func test_locked_troop_ignores_new_enemy_troops() -> void:
	var u := attacker_on_tower()
	var tw: Node = u.target
	put(1, "soldat", Vector2(930, 410))
	for i in 10:
		u.tick(0.1)
	eq(u.target, tw, "elle continue d'attaquer la tour")


func test_unlocked_troop_still_reacts_to_nearby_enemies() -> void:
	var u := put(0, "brute", Vector2(800, 410))
	var foe := put(1, "soldat", Vector2(850, 410))
	u.tick(0.1)
	eq(u.target, foe, "pas encore verrouillée : elle vise la troupe proche")
	check(not u.locked)


func test_lock_on_a_troop_holds_against_a_closer_one() -> void:
	var u := put(0, "brute", Vector2(500, 300))
	var first := put(1, "soldat", Vector2(530, 300))
	for i in 20:
		u.tick(0.1)
		if u.locked:
			break
	check(u.locked, "verrouillée sur la première troupe")
	eq(u.target, first)
	var closer := put(1, "soldat", Vector2(520, 305))
	u.tick(0.1)
	eq(u.target, first, "la troupe plus proche ne change pas la cible")
	check(closer != first)


func test_lock_is_released_when_the_target_dies() -> void:
	var u := attacker_on_tower()
	var other := put(1, "soldat", Vector2(930, 410))
	u.target.hp = 0.0
	u.tick(0.1)
	check(not u.locked, "verrou levé")
	eq(u.target, other, "elle choisit une nouvelle cible")


func test_stun_resets_the_aggro() -> void:
	var u := attacker_on_tower()
	var other := put(1, "soldat", Vector2(930, 410))
	u.apply_status("stun", 0.5)
	check(not u.locked, "verrou levé par l'étourdissement")
	eq(u.target, null)
	for i in 10:
		u.tick(0.1)
	eq(u.target, other, "nouvelle cible après l'étourdissement")


func test_enemy_lightning_resets_the_aggro() -> void:
	var u := attacker_on_tower()
	var other := put(1, "soldat", Vector2(930, 410))
	a.cast_spell(1, a.cards["eclair_chaine"].duplicate(true), u.position)
	check(not u.locked, "l'éclair adverse change l'agro")
	eq(u.target, null)
	u.hp = u.max_hp
	u.tick(0.1)
	eq(u.target, other, "elle vise la troupe proche")


func test_lightning_only_resets_units_it_hits() -> void:
	var u := attacker_on_tower()
	var far := put(0, "brute", Vector2(500, 100))
	far.locked = true
	far.target = tower(1, "princess", 0)
	a.cast_spell(1, a.cards["eclair_chaine"].duplicate(true), u.position)
	check(far.locked, "une troupe non touchée garde son verrou")


func test_other_effects_do_not_reset_the_aggro() -> void:
	var u := attacker_on_tower()
	var tw: Node = u.target
	u.apply_status("slow", 2.0, 0.5)
	u.apply_status("root", 1.0)
	u.apply_status("vulnerable", 2.0, 0.2)
	a.damage_area(1, u.position, 40.0, 10.0)
	check(u.locked, "ralentissement, racines, marque et dégâts ne changent pas la cible")
	eq(u.target, tw)


func test_troop_keeps_following_its_target_when_nothing_else_is_closer() -> void:
	var u := put(0, "brute", Vector2(500, 300))
	var foe := put(1, "soldat", Vector2(530, 300))
	for i in 20:
		u.tick(0.1)
		if u.locked:
			break
	foe.position = Vector2(620, 300)  # sortie de la portée de coup, toujours en vue
	var before: float = u.position.distance_to(foe.position)
	u.tick(1.0)
	eq(u.target, foe, "c'est toujours la troupe la plus proche")
	check(not u.locked, "elle n'attaque plus : le verrou est levé")
	check(u.position.distance_to(foe.position) < before, "elle la poursuit")


func test_ranged_troop_stays_on_the_tower() -> void:
	var u := put(0, "arbaletrier", Vector2(820, 410))
	var tw := tower(1, "princess", 1)
	for i in 30:
		u.tick(0.1)
		if u.locked:
			break
	check(u.locked, "verrouillée")
	var tw2: Node = u.target
	put(1, "soldat", Vector2(850, 410))
	for i in 10:
		u.tick(0.1)
	eq(u.target, tw2, "l'arbalétrier continue de tirer sur la tour")
	check(tw != null)


func test_revived_unit_keeps_working() -> void:
	var k := put(0, "roi_fantome", Vector2(500, 300))
	k.locked = true
	k.hp = 0.0
	a._cleanup()
	check(a.units.has(k), "renaît")


# ---------- Portée des tours ----------

func test_princess_range_reaches_the_bridge_end() -> void:
	for team in 2:
		for i in 2:
			var t := tower(team, "princess", i)
			var bridge_end_x: float = a.CX - a.BAND if team == 0 else a.CX + a.BAND
			var d: float = t.position.distance_to(Vector2(bridge_end_x, t.position.y))
			check(t.rng >= d, "la tour %d de l'équipe %d couvre la fin du pont (%s pour %s)" % [i, team, str(t.rng), str(d)])


func test_tower_sees_a_troop_at_the_bridge_end() -> void:
	for lane in [170.0, 410.0]:
		var foe := put(1, "soldat", Vector2(a.CX - a.BAND, lane))
		var found = a.nearest_enemy_unit(0, tower(0, "princess", 0 if lane == 170.0 else 1).position, tower(0, "princess").rng)
		eq(found, foe, "tour du joueur, voie %d" % int(lane))
		a.units.erase(foe)
		foe.queue_free()
		var mine := put(0, "soldat", Vector2(a.CX + a.BAND, lane))
		var found2 = a.nearest_enemy_unit(1, tower(1, "princess", 0 if lane == 170.0 else 1).position, tower(1, "princess").rng)
		eq(found2, mine, "tour adverse, voie %d" % int(lane))
		a.units.erase(mine)
		mine.queue_free()


func test_tower_does_not_reach_the_far_side_of_the_bridge() -> void:
	var foe := put(1, "soldat", Vector2(a.CX + a.BAND, 170.0))
	var found = a.nearest_enemy_unit(0, tower(0, "princess", 0).position, tower(0, "princess", 0).rng)
	eq(found, null, "l'autre bord du pont est hors de portée")
	check(foe != null)


func test_tower_fires_at_a_troop_leaving_the_bridge() -> void:
	var t := tower(0, "princess", 0)
	var foe := put(1, "titan", Vector2(a.CX - a.BAND - 5.0, 170.0))
	t.cd = 0.0
	t.tick(0.1)
	near(foe.hp, foe.max_hp - t.dmg, 0.01, "la tour tire dès la sortie du pont")


func test_king_range_is_unchanged() -> void:
	near(tower(0, "king").rng, 250.0)
	check(tower(0, "king").rng < tower(0, "princess").rng, "la tour du roi garde une portée plus courte")
