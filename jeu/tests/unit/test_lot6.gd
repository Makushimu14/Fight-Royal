extends "res://tests/test_case.gd"
# Lot 6 : 50 nouvelles cartes (100 au total), leurs mécaniques, et la montée en niveau des effets annexes.

const MainScript := preload("res://scripts/main.gd")
const LOT6 := ["piquier", "frondeur", "rats", "miliciens", "bucheron", "apicultrice", "epouvantail", "crapaud", "torcheur", "tambour",
	"sapeurs", "meute_loups", "samourai", "gladiateur", "harponneuse", "rempart_ambulant", "duelliste", "artilleur", "chamane",
	"cavalier_loup", "scarabee", "cryomancien", "porte_brasier", "maraudeur", "tueur_colosses", "lame_fantome", "arcaniste",
	"golem_orage", "reine_abeilles", "gardien_temps", "titan_lave", "dresseur", "chevalier_dragon", "faucheur", "colosse_ancien",
	"imperatrice_glaces", "baliste", "bobine_orage", "caserne", "tour_givre", "autel_ames", "arbre_monde", "boule_roc",
	"volee_fleches", "marais_gluant", "tornade", "egide", "invasion_rats", "hiver_eternel", "tempete_eclairs"]

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func _put(team: int, id: String, pos: Vector2) -> Node:
	var before: int = a.units.size()
	a.spawn(team, id, pos)
	var u: Node = a.units[before]
	u.position = pos
	return u


func _clear_units() -> void:
	for u in a.units:
		u.queue_free()
	a.units.clear()
	for z in a.zones:
		z.queue_free()
	a.zones.clear()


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


# ---------- Catalogue ----------

func test_catalogue_has_one_hundred_cards_with_unique_names() -> void:
	eq(a.cards.size(), 100)
	eq(LOT6.size(), 50)
	var names := {}
	for id in a.cards:
		names[a.cards[id]["name"]] = true
	eq(names.size(), 100, "aucun nom en double")


func test_lot6_mix_of_types_and_rarities() -> void:
	var rarities := {}
	var types := {}
	for id in LOT6:
		check(a.cards.has(id), "carte présente : " + id)
		var r: String = a.cards[id]["rarity"]
		rarities[r] = int(rarities.get(r, 0)) + 1
		var t: String = a.cards[id].get("type", "troop")
		types[t] = int(types.get(t, 0)) + 1
	eq(types, {"troop": 36, "building": 6, "spell": 8})
	check(rarities.size() == 4 and rarities["commune"] > rarities["légendaire"], str(rarities))


func test_no_two_troops_are_plain_copies() -> void:
	var seen := {}
	for id in a.cards:
		var c: Dictionary = a.cards[id]
		if c.get("type", "troop") != "troop":
			continue
		var key := str([c["cost"], c["hp"], c["dmg"], c["range"], c["speed"], c["atk_speed"], c["count"]])
		check(not seen.has(key), "mêmes caractéristiques : %s et %s" % [id, str(seen.get(key, ""))])
		seen[key] = id


func test_every_card_deploys_in_every_form() -> void:
	for id in LOT6:
		for form in [{"evo": false, "hero": false}, {"evo": true, "hero": false}, {"evo": false, "hero": true}, {"evo": true, "hero": true}]:
			_clear_units()
			a.forms[0][id] = form
			a.evo_prog[0][id] = 1
			a.spawn(0, id, Vector2(400, 300))
			if a.cards[id].get("type", "troop") != "spell":
				check(a.units.size() >= 1, "%s déployée (%s)" % [id, str(form)])


func test_every_hero_can_be_activated() -> void:
	for id in LOT6:
		if a.cards[id].get("type", "troop") == "spell":
			continue
		_clear_units()
		a.forms[0][id] = {"evo": false, "hero": true}
		var u := _put(0, id, Vector2(400, 300))
		_put(1, "titan", Vector2(450, 300))
		a.activate_hero(u)
		check(u.hero_cd > 0.0, "capacité activée : " + id)


func test_every_spell_mark_can_be_triggered() -> void:
	for id in LOT6:
		if a.cards[id].get("type", "troop") != "spell":
			continue
		_clear_units()
		a.forms[0][id] = {"evo": false, "hero": true}
		a.spawn(0, id, Vector2(500, 300))
		var mark = null
		for z in a.zones:
			if not z.click.is_empty():
				mark = z
		check(mark != null, "marque cliquable : " + id)
		if mark != null:
			a._trigger_mark(mark)


# Chaque carte du jeu vit une longue mêlée contre d'autres cartes sans valeur invalide.
func test_all_hundred_cards_fight_without_invalid_values() -> void:
	var ids: Array = a.cards.keys()
	for start in range(0, ids.size(), 10):
		_clear_units()
		for k in range(start, mini(start + 10, ids.size())):
			for team in 2:
				a.forms[team][ids[k]] = {"evo": true, "hero": true}
				a.evo_prog[team][ids[k]] = 1
				a.spawn(team, ids[k], Vector2(480.0 if team == 0 else 560.0, 120.0 + 38.0 * (k - start)))
		for step in 60:
			a.ai_heroes(0)
			a.ai_heroes(1)
			for u in a.units.duplicate():
				u.tick(0.1)
			for z in a.zones:
				if z.time_left > 0.0:
					z.tick(0.1)
			a._cleanup()
		for u in a.units:
			check(not is_nan(u.hp) and not is_nan(u.position.x) and u.shield >= 0.0, "valeurs valides : " + String(u.d["name"]))


# ---------- Nouvelles mécaniques ----------

func test_thorns_hurt_melee_attackers_only() -> void:
	var spiky := _put(1, "epouvantail", Vector2(330, 300))
	var melee := _put(0, "brute", Vector2(300, 300))
	var before: float = melee.hp
	_hit(melee, spiky)
	near(before - melee.hp, 35.0, 0.5, "piqué au corps à corps")
	var archer := _put(0, "frondeur", Vector2(250, 300))
	before = archer.hp
	_hit(archer, spiky)
	eq(archer.hp, before, "à distance : pas d'épines")


func test_execute_hits_harder_on_wounded_targets() -> void:
	var s := _put(0, "samourai", Vector2(300, 300))
	var foe := _put(1, "titan", Vector2(330, 300))
	var h: float = foe.hp
	_hit(s, foe)
	var normal: float = h - foe.hp
	foe.hp = foe.max_hp * 0.4
	h = foe.hp
	_hit(s, foe)
	near((h - foe.hp) / normal, 1.6, 0.01)


func test_stun_every_nth_hit() -> void:
	var f := _put(0, "frondeur", Vector2(300, 300))
	var foe := _put(1, "titan", Vector2(400, 300))
	for k in 3:
		_hit(f, foe)
		eq(foe.stun_t, 0.0, "coup %d : pas d'étourdissement" % (k + 1))
	_hit(f, foe)
	check(foe.stun_t > 0.4, "4e coup : étourdi")


func test_ramp_grows_on_the_same_target_and_resets() -> void:
	var m := _put(0, "arcaniste", Vector2(300, 300))
	var first := _put(1, "colosse_ancien", Vector2(420, 300))
	var dealt: Array = []
	for k in 6:
		var h: float = first.hp
		_hit(m, first)
		dealt.append(h - first.hp)
	check(dealt[1] > dealt[0] and dealt[4] > dealt[2], "dégâts croissants : " + str(dealt))
	check(dealt[5] <= dealt[0] * 3.0 + 0.1, "plafonnés à x3")
	var other := _put(1, "titan", Vector2(420, 340))
	var o: float = other.hp
	_hit(m, other)
	near(o - other.hp, dealt[0], 0.1, "nouvelle cible : on repart de zéro")


func test_pull_drags_the_target_but_not_into_the_attacker() -> void:
	var h := _put(0, "harponneuse", Vector2(300, 300))
	var foe := _put(1, "brute", Vector2(450, 300))
	_hit(h, foe)
	near(foe.position.x, 380.0, 0.5, "attiré de 70 px")
	for k in 5:
		_hit(h, foe)
	check(foe.position.x >= 300.0 + float(h.d["radius"]) + foe.radius_hit() - 0.5, "jamais au-delà du contact")
	var building := _put(1, "totem", Vector2(450, 340))
	var at: Vector2 = building.position
	_hit(h, building)
	eq(building.position, at)


func test_giant_slayer_hurts_big_targets_more() -> void:
	var s := _put(0, "tueur_colosses", Vector2(300, 300))
	var small := _put(1, "frondeur", Vector2(330, 300))
	small.hp = 100000.0
	var big := _put(1, "colosse_ancien", Vector2(330, 340))
	var hs: float = small.hp
	_hit(s, small)
	var on_small: float = hs - small.hp
	big.max_hp = 4200.0  # le bonus dépend des PV de la cible : on les fixe pour ne pas dépendre de la fiche
	big.hp = 4200.0
	var hb: float = big.hp
	_hit(s, big)
	check(hb - big.hp > on_small + 150.0, "bien plus fort contre un géant : %d contre %d" % [hb - big.hp, on_small])


func test_deploy_blast_strikes_on_arrival() -> void:
	var foe := _put(1, "titan", Vector2(420, 300))
	var ally := _put(0, "titan", Vector2(420, 340))
	a.spawn(0, "colosse_ancien", Vector2(400, 300))
	var blast: float = float(a.cards["colosse_ancien"]["deploy_blast"]["dmg"])
	check(foe.max_hp - foe.hp >= blast and foe.stun_t > 0.5, "frappe et étourdit à l'arrivée")
	eq(ally.hp, ally.max_hp)


func test_stealthed_troop_is_unseen_until_it_strikes() -> void:
	var sneaky := _put(0, "maraudeur", Vector2(300, 300))
	var watcher := _put(1, "brute", Vector2(360, 300))
	check(sneaky.stealthed)
	check(a.find_target(watcher) != sneaky, "les troupes ne le voient pas")
	eq(a.nearest_enemy_unit(1, Vector2(310, 300), 200.0), null, "les tours non plus")
	_hit(sneaky, watcher)
	check(not sneaky.stealthed, "il se découvre en frappant")
	eq(a.find_target(watcher), sneaky)


func test_area_damage_still_hurts_a_stealthed_troop() -> void:
	var sneaky := _put(0, "maraudeur", Vector2(300, 300))
	var h: float = sneaky.hp
	a.damage_area(1, Vector2(300, 300), 60.0, 50.0)
	check(sneaky.hp < h)


func test_turrets_share_splash_slow_and_chain() -> void:
	var tower := _put(0, "tour_givre", Vector2(300, 300))
	var first := _put(1, "titan", Vector2(420, 300))
	var beside := _put(1, "titan", Vector2(455, 300))
	tower.cd = 0.0
	tower.tick(0.05)
	check(first.hp < first.max_hp and beside.hp < beside.max_hp, "dégâts de zone")
	check(first.slow_t > 0.0 and beside.slow_t > 0.0, "ralentissement de zone")
	_clear_units()
	var coil := _put(0, "bobine_orage", Vector2(300, 300))
	var one := _put(1, "titan", Vector2(420, 300))
	var two := _put(1, "titan", Vector2(480, 300))
	coil.cd = 0.0
	coil.tick(0.05)
	check(one.hp < one.max_hp and two.hp < two.max_hp, "l'éclair ricoche")


func test_world_tree_heals_and_protects_allies() -> void:
	var tree := _put(0, "arbre_monde", Vector2(300, 300))
	var ally := _put(0, "titan", Vector2(360, 300))
	ally.hp = ally.max_hp * 0.5
	var h: float = ally.hp
	for k in 20:
		tree.tick(0.05)
	check(ally.hp > h + 30.0 and ally.guard_t > 0.0)


func test_troop_auras_work_while_walking() -> void:
	var bearer := _put(0, "porte_brasier", Vector2(300, 300))
	var foe := _put(1, "titan", Vector2(340, 300))
	var h: float = foe.hp
	for k in 20:
		bearer._tick_auras(0.05)
	check(foe.hp < h - 20.0, "aura brûlante d'une troupe")


# ---------- Nouveaux sorts ----------

func test_tornado_pulls_enemies_to_its_centre() -> void:
	var foe := _put(1, "brute", Vector2(600, 300))
	var ally := _put(0, "brute", Vector2(400, 300))
	a.spawn(0, "tornade", Vector2(500, 300))
	_tick_zones(1.0)
	check(foe.position.x < 520.0, "attiré vers le centre : %s" % str(foe.position))
	near(ally.position.x, 400.0, 0.1)
	check(foe.hp < foe.max_hp)


func test_aegis_shields_allied_troops_only() -> void:
	var ally := _put(0, "brute", Vector2(500, 300))
	var foe := _put(1, "brute", Vector2(520, 300))
	a.spawn(0, "egide", Vector2(500, 300))
	check(ally.shield >= 300.0)
	eq(foe.shield, 0.0)


func test_rat_invasion_summons_rats() -> void:
	a.spawn(0, "invasion_rats", Vector2(800, 300))
	eq(a.units.size(), 7)
	for u in a.units:
		eq(u.team, 0)
		check(u.has_art(), "les rats ont leurs images")


func test_ai_casts_the_aegis_on_its_own_troops() -> void:
	var mine := _put(1, "brute", Vector2(900, 300))
	_put(0, "brute", Vector2(300, 300))
	eq(a.ai_spell_targets(1, a.cards["egide"]), [mine])


# ---------- Niveaux : les effets annexes et les créatures invoquées montent aussi ----------

func test_secondary_effects_scale_with_level() -> void:
	var data := {"death_blast": {"radius": 50, "dmg": 100}, "aura_dps": {"radius": 50, "dps": 10}, "thorns": {"dmg": 20},
		"death_token": {"hp": 100, "dmg": 10}, "heal_aura": {"radius": 10, "hps": 20}}
	var original := data.duplicate(true)
	var scaled := data.duplicate()
	MainScript.scale_effects(scaled, 2.0, 1.0)
	eq(scaled["death_blast"]["dmg"], 200.0)
	eq(scaled["aura_dps"]["dps"], 20.0)
	eq(scaled["thorns"]["dmg"], 40.0)
	eq(scaled["death_token"]["hp"], 200.0)
	eq(scaled["heal_aura"]["hps"], 40.0)
	eq(scaled["death_blast"]["radius"], 50, "les rayons ne changent pas")
	eq(data, original, "les données d'origine ne sont pas modifiées")


func test_leveling_a_spawner_strengthens_its_creatures() -> void:
	var hp: Array = []
	for level in [1, 11]:
		_clear_units()
		a.levels[0]["caserne"] = level
		var barracks := _put(0, "caserne", Vector2(300, 300))
		barracks.spawn_t = 0.0
		barracks.tick(0.05)
		hp.append(a.units[a.units.size() - 1].max_hp)
	near(hp[1] / hp[0], 2.0, 0.01)


func test_level_does_not_change_the_card_catalogue() -> void:
	var before := str(a.cards["caserne"]) + str(a.cards["golem_orage"])
	a.levels[0]["caserne"] = 9
	a.levels[0]["golem_orage"] = 9
	a.spawn(0, "caserne", Vector2(300, 300))
	a.spawn(0, "golem_orage", Vector2(300, 340))
	eq(str(a.cards["caserne"]) + str(a.cards["golem_orage"]), before)
