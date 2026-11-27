extends "res://tests/test_case.gd"
# Lot 4 : 10 nouvelles cartes (40 au total) et les mécaniques ajoutées (vol de vie, aura de dégâts, souffle, nuage ralentissant).

const LOT4 := ["vampire", "soigneuse", "archer_fantome", "lanceur", "geant_glace", "danseuse", "colosse_braise", "puits", "tonnerre", "nuage_toxique"]

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func test_catalogue_contains_the_lot4_cards() -> void:
	check(a.cards.size() >= 40)
	for id in LOT4:
		check(a.cards.has(id), "carte présente : " + id)


func test_lot4_mixes_rarities_and_types() -> void:
	var rarities := {}
	var types := {}
	for id in LOT4:
		rarities[a.cards[id]["rarity"]] = true
		types[a.cards[id].get("type", "troop")] = true
	eq(rarities.size(), 4)
	eq(types.size(), 3)


func test_every_lot4_card_deploys_in_every_form() -> void:
	for id in LOT4:
		for form in [{"evo": false, "hero": false}, {"evo": true, "hero": false}, {"evo": false, "hero": true}, {"evo": true, "hero": true}]:
			a.forms[0][id] = form
			a.evo_prog[0][id] = 1
			var before: int = a.units.size()
			a.spawn(0, id, Vector2(300, 300))
			if a.cards[id].get("type", "troop") != "spell":
				check(a.units.size() > before, "%s déployée (%s)" % [id, str(form)])


# ---------- Vol de vie ----------

func test_vampire_heals_when_it_hits() -> void:
	a.spawn(0, "vampire", Vector2(300, 300))
	a.spawn(1, "titan", Vector2(312, 300))
	var v = a.units[0]
	v.hp = v.max_hp * 0.5
	var before: float = v.hp
	v.target = a.units[1]
	v._attack()
	check(v.hp > before + 40.0, "le vampire se soigne : %s -> %s" % [str(before), str(v.hp)])


func test_lifesteal_never_exceeds_max_hp() -> void:
	a.spawn(0, "vampire", Vector2(300, 300))
	a.spawn(1, "titan", Vector2(312, 300))
	var v = a.units[0]
	v.target = a.units[1]
	v._attack()
	near(v.hp, v.max_hp, 0.001, "PV pleins : pas de dépassement")


func test_vampire_evolution_steals_more() -> void:
	a.forms[0]["vampire"] = {"evo": true, "hero": false}
	a.evo_prog[0]["vampire"] = 1
	a.spawn(0, "vampire", Vector2(300, 300))
	near(float(a.units[0].d["lifesteal"]), 0.9, 0.001)


# ---------- Puits Maudit ----------

func test_puits_damages_nearby_enemies_only() -> void:
	a.spawn(0, "puits", Vector2(300, 300))
	a.spawn(1, "titan", Vector2(350, 300))
	a.spawn(0, "titan", Vector2(320, 300))
	a.spawn(1, "titan", Vector2(700, 300))
	var well = a.units[0]
	var near_foe = a.units[1]
	var ally = a.units[2]
	var far_foe = a.units[3]
	var hp_near: float = near_foe.hp
	var hp_ally: float = ally.hp
	var hp_far: float = far_foe.hp
	for k in 10:
		well.tick(0.1)
	check(near_foe.hp < hp_near - 20.0, "l'ennemi proche brûle : %s -> %s" % [str(hp_near), str(near_foe.hp)])
	eq(ally.hp, hp_ally, "l'allié est épargné")
	eq(far_foe.hp, hp_far, "l'ennemi éloigné est épargné")


func test_puits_evolution_widens_the_aura() -> void:
	a.forms[0]["puits"] = {"evo": true, "hero": false}
	a.evo_prog[0]["puits"] = 1
	a.spawn(0, "puits", Vector2(300, 300))
	a.spawn(1, "titan", Vector2(300 + 130, 300))
	var foe = a.units[1]
	var before: float = foe.hp
	a.units[0].tick(0.5)
	check(foe.hp < before, "aura étendue à 140")


# ---------- Coup de Tonnerre ----------

func test_tonnerre_damages_and_stuns_enemies() -> void:
	a.spawn(1, "titan", Vector2(300, 300))
	a.spawn(0, "titan", Vector2(310, 300))
	var foe = a.units[0]
	var ally = a.units[1]
	var before: float = foe.hp
	a.cast_spell(0, a.cards["tonnerre"], Vector2(300, 300))
	check(foe.hp < before, "dégâts de zone")
	check(foe.stun_t > 0.5, "étourdi")
	eq(ally.hp, ally.max_hp, "l'allié n'est pas touché")


func test_tonnerre_damage_scales_with_card_level() -> void:
	a.levels[0]["tonnerre"] = 1
	a.spawn(1, "titan", Vector2(300, 300))
	var foe = a.units[0]
	var hp0: float = foe.hp
	a.spawn(0, "tonnerre", Vector2(300, 300))
	var d1: float = hp0 - foe.hp
	foe.hp = hp0
	foe.stun_t = 0.0
	a.levels[0]["tonnerre"] = 10
	a.spawn(0, "tonnerre", Vector2(300, 300))
	var d2: float = hp0 - foe.hp
	check(d2 > d1 * 1.5, "niveau 10 plus fort que niveau 1 : %s contre %s" % [str(d2), str(d1)])


# ---------- Nuage Toxique ----------

func test_nuage_toxique_hurts_and_slows_enemies() -> void:
	a.spawn(1, "titan", Vector2(300, 300))
	var foe = a.units[0]
	var before: float = foe.hp
	a.cast_spell(0, a.cards["nuage_toxique"], Vector2(300, 300))
	for k in 10:
		for z in a.zones:
			z.tick(0.1)
	check(foe.hp < before, "empoisonné")
	check(foe.slow_t > 0.0 and foe.slow_mult <= 0.8 + 0.001, "ralenti de 20 %")


func test_fire_zone_without_slow_does_not_slow() -> void:
	a.spawn(1, "titan", Vector2(300, 300))
	var foe = a.units[0]
	a.cast_spell(0, a.cards["pluie_braises"], Vector2(300, 300))
	for k in 5:
		for z in a.zones:
			z.tick(0.1)
	eq(foe.slow_t, 0.0, "la pluie de braises ne ralentit pas")


# ---------- Troupes ----------

func test_soigneuse_heals_wounded_allies() -> void:
	a.spawn(0, "soigneuse", Vector2(300, 300))
	a.spawn(0, "titan", Vector2(340, 300))
	a.spawn(1, "titan", Vector2(340, 340))
	var healer = a.units[0]
	var ally = a.units[1]
	var foe = a.units[2]
	ally.hp = ally.max_hp * 0.5
	foe.hp = foe.max_hp * 0.5
	var ally_before: float = ally.hp
	var foe_before: float = foe.hp
	for k in 20:
		healer.tick(0.1)
	check(ally.hp > ally_before + 30.0, "allié soigné : %s -> %s" % [str(ally_before), str(ally.hp)])
	check(foe.hp <= foe_before, "l'ennemi n'est pas soigné (il peut être attaqué)")


func test_geant_glace_targets_towers_and_slows() -> void:
	a.spawn(0, "geant_glace", Vector2(300, 300))
	var g = a.units[0]
	eq(g.d["targets"], "towers")
	check(g.d.has("slow_on_hit") and g.d.has("death_zone"))


func test_danseuse_strikes_twice_every_other_attack() -> void:
	a.spawn(0, "danseuse", Vector2(300, 300))
	a.spawn(1, "titan", Vector2(312, 300))
	var d = a.units[0]
	var foe = a.units[1]
	d.target = foe
	var h0: float = foe.hp
	d._attack()
	var one: float = h0 - foe.hp
	var h1: float = foe.hp
	d._attack()
	var two: float = h1 - foe.hp
	check(two > one * 1.8, "le deuxième coup compte double : %s contre %s" % [str(two), str(one)])


func test_colosse_braise_burns_the_ground_and_explodes() -> void:
	a.spawn(0, "colosse_braise", Vector2(300, 300))
	var c = a.units[0]
	check(c.d.has("trail") and c.d.has("death_blast"))
	a.spawn(1, "soldat", Vector2(330, 300))
	var foe = a.units[1]
	var total: float = foe.hp + foe.shield
	c.hp = 0.0
	a._cleanup()
	check(foe.hp + foe.shield < total, "explosion de mort")


func test_archer_fantome_has_range_and_shield() -> void:
	a.spawn(0, "archer_fantome", Vector2(300, 300))
	var u = a.units[0]
	check(float(u.d["range"]) > 150.0)
	near(u.shield, float(a.cards["archer_fantome"]["shield"]), 0.01)
	a.spawn(1, "soldat", Vector2(300 + 190, 300))
	eq(a.find_target(u), a.units[1], "vise un ennemi à 190 px (portée 185)")
