extends "res://tests/test_case.gd"
# Lot 5 : 10 nouvelles cartes (50 au total) et leurs mécaniques : ricochet, charge, aura de vitesse, invocation par une
# troupe, recul, bâtiment armé, frappe retardée et zone d'exaltation.

const LOT5 := ["tisseuse", "lancier", "berserker", "banniere", "necromancienne", "moine", "paladin", "tour_fleches", "meteore", "cri_anciens"]

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func _put(team: int, id: String, pos: Vector2) -> Node:
	a.spawn(team, id, pos)
	var u: Node = a.units[a.units.size() - 1]
	u.position = pos
	return u


func _hit(u: Node, foe: Node) -> void:
	u.target = foe
	u._attack()


func _tick_zones(seconds: float) -> void:
	var left := seconds
	while left > 0.001:
		for z in a.zones:
			if z.time_left > 0.0:
				z.tick(0.1)
		left -= 0.1


func test_catalogue_contains_the_lot5_cards() -> void:
	check(a.cards.size() >= 50)
	for id in LOT5:
		check(a.cards.has(id), "carte présente : " + id)


func test_lot5_mixes_rarities_and_types() -> void:
	var rarities := {}
	var types := {}
	for id in LOT5:
		rarities[a.cards[id]["rarity"]] = true
		types[a.cards[id].get("type", "troop")] = true
	eq(rarities.size(), 4)
	eq(types.size(), 3)


func test_every_lot5_card_deploys_in_every_form() -> void:
	for id in LOT5:
		for form in [{"evo": false, "hero": false}, {"evo": true, "hero": false}, {"evo": false, "hero": true}, {"evo": true, "hero": true}]:
			a.forms[0][id] = form
			a.evo_prog[0][id] = 1
			var before: int = a.units.size()
			a.spawn(0, id, Vector2(300, 300))
			if a.cards[id].get("type", "troop") != "spell":
				check(a.units.size() > before, "%s déployée (%s)" % [id, str(form)])


func test_every_lot5_hero_can_be_activated() -> void:
	for id in LOT5:
		if a.cards[id].get("type", "troop") == "spell":
			continue
		a.forms[0][id] = {"evo": false, "hero": true}
		var u := _put(0, id, Vector2(300, 300))
		a.activate_hero(u)
		check(u.hero_cd > 0.0, "capacité activée : " + id)


# ---------- Tisseuse d'Éclairs : ricochet ----------

func test_chain_jumps_to_nearby_enemies_with_less_power() -> void:
	var w := _put(0, "tisseuse", Vector2(300, 300))
	var first := _put(1, "titan", Vector2(400, 300))
	var second := _put(1, "titan", Vector2(460, 300))
	var third := _put(1, "titan", Vector2(520, 300))
	var fourth := _put(1, "titan", Vector2(580, 300))
	var ally := _put(0, "titan", Vector2(430, 330))
	var full: float = first.hp
	_hit(w, first)
	var d1: float = full - first.hp
	var d2: float = full - second.hp
	var d3: float = full - third.hp
	check(d1 > d2 and d2 > d3 and d3 > 0.0, "de moins en moins fort : %d, %d, %d" % [d1, d2, d3])
	near(d2 / d1, 0.7, 0.01)
	eq(fourth.hp, full, "3 ennemis au plus")
	eq(ally.hp, ally.max_hp, "les alliés sont épargnés")


func test_chain_stops_when_nothing_is_close() -> void:
	var w := _put(0, "tisseuse", Vector2(300, 300))
	var first := _put(1, "titan", Vector2(400, 300))
	var far := _put(1, "titan", Vector2(700, 300))
	_hit(w, first)
	eq(far.hp, far.max_hp)


# ---------- Lancier de Choc : charge ----------

func test_charge_builds_while_walking_and_strengthens_one_hit() -> void:
	var l := _put(0, "lancier", Vector2(150, 360))
	check(not l.is_charged())
	for k in 60:
		l.tick(0.05)
	check(l.is_charged(), "élan pris en marchant : %d px" % int(l.charge_dist))
	check(l.move_speed_factor() > 1.4, "il accélère")
	var foe := _put(1, "titan", l.position + Vector2(30, 0))
	var before: float = foe.hp
	_hit(l, foe)
	var strong: float = before - foe.hp
	check(not l.is_charged(), "élan dépensé")
	before = foe.hp
	_hit(l, foe)
	near(strong / (before - foe.hp), 2.2, 0.05, "coup chargé 2,2 fois plus fort")


# ---------- Porte-Bannière : aura de vitesse ----------

func test_banner_speeds_up_nearby_allies_only() -> void:
	var b := _put(0, "banniere", Vector2(300, 300))
	var ally := _put(0, "brute", Vector2(360, 300))
	var far := _put(0, "brute", Vector2(700, 300))
	var foe := _put(1, "brute", Vector2(330, 340))
	b.tick(0.05)
	check(ally.haste_t > 0.0 and ally.haste_mult > 1.2)
	eq(far.haste_t, 0.0)
	eq(foe.haste_t, 0.0)


# ---------- Nécromancienne : invocation ----------

func test_necromancer_raises_skeletons_over_time() -> void:
	var n := _put(0, "necromancienne", Vector2(300, 300))
	var before: int = a.units.size()
	for k in 130:
		n.tick(0.05)
	check(a.units.size() >= before + 2, "des squelettes se relèvent : %d" % (a.units.size() - before))
	eq(a.units[a.units.size() - 1].team, 0)


func test_stunned_necromancer_summons_nothing() -> void:
	var n := _put(0, "necromancienne", Vector2(300, 300))
	n.stun_t = 100.0
	var before: int = a.units.size()
	for k in 130:
		n.tick(0.05)
	eq(a.units.size(), before)


func test_bramble_nest_still_spawns() -> void:
	var nest := _put(0, "nid_ronces", Vector2(300, 300))
	var before: int = a.units.size()
	for k in 100:
		nest.tick(0.05)
	check(a.units.size() > before)


# ---------- Moine des Vents : recul ----------

func test_monk_pushes_troops_back_but_not_towers_or_buildings() -> void:
	var m := _put(0, "moine", Vector2(300, 300))
	var foe := _put(1, "brute", Vector2(330, 300))
	_hit(m, foe)
	near(foe.position.x, 356.0, 0.5, "repoussé de 26 px")
	var building := _put(1, "totem", Vector2(330, 340))
	var at: Vector2 = building.position
	_hit(m, building)
	eq(building.position, at, "un bâtiment ne recule pas")
	var tower = a.towers[a.towers.size() - 1]
	var tower_at: Vector2 = tower.position
	_hit(m, tower)
	eq(tower.position, tower_at, "une tour non plus")


# ---------- Tour à Flèches : bâtiment armé ----------

func test_arrow_tower_shoots_enemies_in_range() -> void:
	var t := _put(0, "tour_fleches", Vector2(300, 300))
	var foe := _put(1, "titan", Vector2(450, 300))
	var far := _put(1, "titan", Vector2(700, 300))
	var ally := _put(0, "titan", Vector2(340, 300))
	var before: float = foe.hp
	for k in 60:
		t.tick(0.05)
	check(before - foe.hp >= 3 * float(t.d["dmg"]) - 0.1, "plusieurs flèches : %d de dégâts" % int(before - foe.hp))
	eq(far.hp, far.max_hp, "hors de portée")
	eq(ally.hp, ally.max_hp)
	eq(t.position, Vector2(300, 300), "elle ne bouge pas")


func test_other_buildings_do_not_shoot() -> void:
	for id in ["totem", "nid_ronces", "phare_sombre"]:
		eq(float(a.cards[id]["dmg"]), 0.0, id + " sans arme")


# ---------- Météore : frappe retardée ----------

func test_meteor_strikes_only_after_its_delay() -> void:
	var foe := _put(1, "titan", Vector2(500, 300))
	var ally := _put(0, "titan", Vector2(520, 300))
	a.spawn(0, "meteore", Vector2(500, 300))
	_tick_zones(1.0)
	eq(foe.hp, foe.max_hp, "rien avant l'impact")
	_tick_zones(0.6)
	near(foe.max_hp - foe.hp, float(a.cards["meteore"]["meteor_dmg"]), 0.01, "tous les dégâts à l'impact")
	eq(ally.hp, ally.max_hp)
	var after: float = foe.hp
	_tick_zones(0.5)
	eq(foe.hp, after, "un seul impact")


func test_meteor_evolution_stuns() -> void:
	a.forms[0]["meteore"] = {"evo": true, "hero": false}
	a.evo_prog[0]["meteore"] = 1
	var foe := _put(1, "titan", Vector2(500, 300))
	a.spawn(0, "meteore", Vector2(500, 300))
	_tick_zones(1.6)
	check(foe.stun_t > 0.5)


func test_meteor_damage_scales_with_level() -> void:
	var dealt: Array = []
	for level in [1, 10]:
		for z in a.zones.duplicate():
			z.queue_free()
		a.zones.clear()
		a.levels[0]["meteore"] = level
		a.spawn(0, "meteore", Vector2(500, 300))
		dealt.append(float(a.zones[a.zones.size() - 1].impact["dmg"]))
	check(dealt[1] > dealt[0] * 1.5, str(dealt))


# ---------- Cri des Anciens : exaltation ----------

func test_war_cry_boosts_allies_in_the_zone() -> void:
	var ally := _put(0, "brute", Vector2(500, 300))
	var foe := _put(1, "brute", Vector2(530, 300))
	var far := _put(0, "brute", Vector2(800, 300))
	a.spawn(0, "cri_anciens", Vector2(500, 300))
	_tick_zones(0.3)
	check(ally.attack_speed_factor() > 1.3, "attaque plus vite")
	check(ally.move_speed_factor() > 1.3, "marche plus vite")
	eq(foe.rage_t, 0.0)
	eq(far.rage_t, 0.0)


# ---------- L'IA et les sorts d'allié ----------

func test_ai_casts_offensive_spells_on_enemies() -> void:
	var mine := _put(1, "brute", Vector2(900, 300))
	var foe := _put(0, "brute", Vector2(300, 300))
	eq(a.ai_spell_targets(1, a.cards["meteore"]), [foe])
	check(mine.team == 1)


func test_ai_casts_the_war_cry_on_its_own_troops() -> void:
	var mine := _put(1, "brute", Vector2(900, 300))
	_put(1, "totem", Vector2(1000, 300))
	_put(0, "brute", Vector2(300, 300))
	eq(a.ai_spell_targets(1, a.cards["cri_anciens"]), [mine], "ses troupes, pas ses bâtiments ni l'ennemi")


func test_ai_heals_only_its_wounded_troops() -> void:
	var healthy := _put(1, "brute", Vector2(900, 300))
	var wounded := _put(1, "brute", Vector2(950, 300))
	var foe := _put(0, "brute", Vector2(300, 300))
	foe.hp = 10.0
	wounded.hp = wounded.max_hp * 0.4
	eq(a.ai_spell_targets(1, a.cards["source_vie"]), [wounded])
	wounded.hp = wounded.max_hp
	eq(a.ai_spell_targets(1, a.cards["source_vie"]), [], "personne à soigner : elle garde son sort")
	check(healthy.hp > 0.0)
