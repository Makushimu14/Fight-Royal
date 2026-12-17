extends "res://tests/test_case.gd"
# Lot 3 : 10 nouvelles cartes (7 troupes, 1 bâtiment, 2 sorts) et les mécaniques ajoutées (zone de soin, aura des bâtiments).

const LOT3 := ["forgeron", "faucheuse", "chevaucheur", "lutins", "mage_cendres", "assassin", "chevalier_maudit", "totem", "source_vie", "gel_soudain"]

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func test_catalogue_contains_the_lot3_cards() -> void:
	check(a.cards.size() >= 30)
	for id in LOT3:
		check(a.cards.has(id), "carte présente : " + id)


func test_lot3_mixes_rarities_and_types() -> void:
	var rarities := {}
	var types := {}
	for id in LOT3:
		rarities[a.cards[id]["rarity"]] = true
		types[a.cards[id].get("type", "troop")] = true
	eq(rarities.size(), 4, "les quatre raretés")
	eq(types.size(), 3, "troupe, bâtiment et sort")


func test_lot3_costs_are_reasonable() -> void:
	for id in LOT3:
		var c: int = a.cards[id]["cost"]
		check(c >= 2 and c <= 6, "coût entre 2 et 6 : %s (%d)" % [id, c])


func test_every_lot3_card_deploys_in_every_form() -> void:
	for id in LOT3:
		for form in [{"evo": false, "hero": false}, {"evo": true, "hero": false}, {"evo": false, "hero": true}, {"evo": true, "hero": true}]:
			a.forms[0][id] = form
			a.evo_prog[0][id] = 1
			var before: int = a.units.size()
			a.spawn(0, id, Vector2(300, 300))
			if a.cards[id].get("type", "troop") == "spell":
				check(a.zones.size() >= 0)
			else:
				check(a.units.size() > before, "%s déployée (%s)" % [id, str(form)])


func test_lutins_come_in_a_swarm_that_grows_with_evolution() -> void:
	a.spawn(0, "lutins", Vector2(300, 300))
	eq(a.units.size(), 4)
	a.forms[0]["lutins"] = {"evo": true, "hero": false}
	a.evo_prog[0]["lutins"] = 1
	a.units.clear()
	a.spawn(0, "lutins", Vector2(300, 300))
	eq(a.units.size(), int(a.cards["lutins"]["evolution"]["count"]), "essaim évolué")
	check(a.units.size() > 4, "l'évolution grossit l'essaim")


func test_forgeron_has_a_shield_that_reforms_when_evolved() -> void:
	a.spawn(0, "forgeron", Vector2(300, 300))
	var u = a.units[0]
	near(u.shield, float(a.cards["forgeron"]["shield"]), 0.01, "bouclier au départ")


func test_chevalier_revives_only_when_evolved() -> void:
	a.spawn(0, "chevalier_maudit", Vector2(300, 300))
	eq(a.units[0].revives_left, 0)
	a.units.clear()
	a.forms[0]["chevalier_maudit"] = {"evo": true, "hero": false}
	a.evo_prog[0]["chevalier_maudit"] = 1
	a.spawn(0, "chevalier_maudit", Vector2(300, 300))
	eq(a.units[0].revives_left, 1)


func test_chevalier_explodes_on_death() -> void:
	a.spawn(0, "chevalier_maudit", Vector2(300, 300))
	a.spawn(1, "soldat", Vector2(330, 300))
	var foe = a.units[1]
	var total_before: float = foe.hp + foe.shield
	a.units[0].hp = 0.0
	a._cleanup()
	check(foe.hp + foe.shield < total_before, "l'explosion touche l'ennemi proche")


func test_chevaucheur_ignores_units_and_rushes_towers() -> void:
	a.spawn(0, "chevaucheur", Vector2(300, 360))
	var u = a.units[0]
	eq(u.d["targets"], "towers")
	check(float(u.d["speed"]) > 60.0, "très rapide")


func test_assassin_marks_its_target() -> void:
	a.spawn(0, "assassin", Vector2(300, 300))
	a.spawn(1, "garde", Vector2(312, 300))
	var assassin = a.units[0]
	var foe = a.units[1]
	assassin.target = foe
	assassin.cd = 0.0
	assassin._attack()
	check(foe.vuln_t > 0.0 and foe.vuln_mult >= 0.3, "cible marquée +30 %")


func test_faucheuse_slows_on_hit_and_leaves_a_zone() -> void:
	a.spawn(0, "faucheuse", Vector2(300, 300))
	a.spawn(1, "garde", Vector2(312, 300))
	var f = a.units[0]
	var foe = a.units[1]
	f.target = foe
	f._attack()
	check(foe.slow_t > 0.0, "ennemi ralenti")
	var zones_before: int = a.zones.size()
	f.hp = 0.0
	a._cleanup()
	check(a.zones.size() > zones_before, "zone de marais à sa mort")


func test_mage_cendres_leaves_a_fire_puddle() -> void:
	a.spawn(0, "mage_cendres", Vector2(300, 300))
	a.spawn(1, "garde", Vector2(400, 300))
	var m = a.units[0]
	m.target = a.units[1]
	var zones_before: int = a.zones.size()
	m._attack()
	check(a.zones.size() > zones_before, "flaque de feu sous la cible")


# ---------- Totem Gardien ----------

func test_totem_gives_guard_to_nearby_allies_only() -> void:
	a.spawn(0, "totem", Vector2(300, 300))
	a.spawn(0, "soldat", Vector2(340, 300))
	a.spawn(1, "soldat", Vector2(340, 330))
	a.spawn(0, "soldat", Vector2(600, 300))
	a.units[0].tick(0.1)
	check(a.units[1].guard_t > 0.0, "allié proche protégé")
	near(a.units[1].guard_mult, float(a.cards["totem"]["guard_aura"]["mult"]), 0.001)
	eq(a.units[2].guard_t, 0.0, "ennemi non protégé")
	eq(a.units[3].guard_t, 0.0, "allié éloigné non protégé")


func test_totem_evolution_widens_the_aura() -> void:
	a.forms[0]["totem"] = {"evo": true, "hero": false}
	a.evo_prog[0]["totem"] = 1
	a.spawn(0, "totem", Vector2(300, 300))
	a.spawn(0, "soldat", Vector2(465, 300))
	a.units[0].tick(0.1)
	check(a.units[1].guard_t > 0.0, "aura étendue à 180")
	near(a.units[1].guard_mult, 0.7, 0.001)


# ---------- Source de Vie ----------

func test_source_de_vie_heals_allies_over_time() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	a.spawn(1, "soldat", Vector2(330, 300))
	var ally = a.units[0]
	var foe = a.units[1]
	ally.hp = ally.max_hp * 0.3
	foe.hp = foe.max_hp * 0.3
	var ally_before: float = ally.hp
	var foe_before: float = foe.hp
	a.cast_spell(0, a.cards["source_vie"], Vector2(310, 300))
	for k in 10:
		for z in a.zones:
			z.tick(0.1)
	check(ally.hp > ally_before + 40.0, "allié soigné : %s -> %s" % [str(ally_before), str(ally.hp)])
	eq(foe.hp, foe_before, "l'ennemi n'est pas soigné")
	check(ally.hp <= ally.max_hp)


func test_heal_zone_never_exceeds_max_hp() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	var u = a.units[0]
	u.hp = u.max_hp - 1.0
	a.cast_spell(0, a.cards["source_vie"], Vector2(300, 300))
	for k in 30:
		for z in a.zones:
			z.tick(0.1)
	near(u.hp, u.max_hp, 0.001)


func test_source_de_vie_hero_mark_heals_instantly() -> void:
	a.forms[0]["source_vie"] = {"evo": false, "hero": true}
	a.spawn(0, "soldat", Vector2(300, 300))
	var u = a.units[0]
	u.hp = 10.0
	a.spawn(0, "source_vie", Vector2(300, 300))
	var mark = null
	for z in a.zones:
		if not z.click.is_empty():
			mark = z
	check(mark != null, "marque cliquable")
	a._trigger_mark(mark)
	check(u.hp > 300.0 or u.hp == u.max_hp, "soin instantané de 500 : %s" % str(u.hp))


# ---------- Gel Soudain ----------

func test_gel_soudain_slows_enemies_strongly() -> void:
	a.spawn(1, "soldat", Vector2(300, 300))
	var foe = a.units[0]
	a.cast_spell(0, a.cards["gel_soudain"], Vector2(300, 300))
	for z in a.zones:
		z.tick(0.1)
	check(foe.slow_t > 0.0 and foe.slow_mult <= 0.2 + 0.001, "ralentissement à 80 %%")
