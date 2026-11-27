extends "res://tests/test_case.gd"
# Menu des decks : les statistiques affichées sont ce que la carte vaut vraiment en match.

const CardStats := preload("res://scripts/card_stats.gd")

const DAMAGE := "Dégâts par coup"
const TOWER := "Dégâts sur tour couronnée"
const PER_SECOND := "Dégâts par seconde"
const REACH := "Distance de frappe"
const HP := "Points de vie"

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


# Valeur affichée pour la carte elle-même (sans le détail des créatures invoquées).
func _shown(id: String, label: String, level: int = 1, balance: float = 1.0) -> String:
	for row in CardStats.rows(Profile.cards[id], Profile.stat_mult(level), balance):
		if row.has("title"):
			break
		if row["label"] == label:
			return row["value"]
	return ""


func _put(team: int, id: String, pos: Vector2) -> Node:
	var before: int = a.units.size()
	a.spawn(team, id, pos)
	var u: Node = a.units[before]
	u.position = pos
	return u


func _tower(team: int) -> Node:
	for t in a.towers:
		if t.team == team and t.kind == "princess":
			return t
	return null


func test_every_card_shows_its_damage_and_its_damage_to_crown_towers() -> void:
	for id in Profile.cards:
		var damage := 0
		var tower := 0
		for row in CardStats.rows(Profile.cards[id], 1.0):
			var label: String = row.get("label", "")
			if label.begins_with("Dégâts") and label != TOWER and label != "Dégâts de zone, rayon":
				damage += 1
			if label == TOWER:
				tower += 1
			check(row.has("title") or str(row["value"]) != "", "%s : ligne vide (%s)" % [id, label])
		check(damage > 0 and tower > 0, "%s : dégâts %d, sur les tours %d" % [id, damage, tower])


func test_troops_and_buildings_show_hit_points_and_spells_do_not() -> void:
	for id in Profile.cards:
		var card: Dictionary = Profile.cards[id]
		if card.get("type", "troop") == "spell":
			eq(_shown(id, HP), "", id)
			if card.has("zone_time"):
				check(_shown(id, "Durée") != "", id + " : durée")
		else:
			check(_shown(id, HP) != "", id + " : points de vie")
		if card.get("type", "troop") == "building":
			check(_shown(id, "Durée de vie") != "", id + " : durée de vie")


func test_a_ranged_troop_shows_its_reach_and_a_melee_one_says_contact() -> void:
	eq(_shown("archers", REACH), str(int(Profile.cards["archers"]["range"])))
	eq(_shown("brute", REACH), "au contact")


func test_shown_troop_values_are_the_ones_played_at_that_level() -> void:
	a.levels[0]["brute"] = 11
	a.dmg_mult = {"brute": 1.5}
	var u := _put(0, "brute", Vector2(400, 300))
	eq(_shown("brute", HP, 11, 1.5), CardStats.amount(u.max_hp))
	eq(_shown("brute", DAMAGE, 11, 1.5), CardStats.amount(u.d["dmg"]))
	eq(_shown("brute", PER_SECOND, 11, 1.5), CardStats.amount(float(u.d["dmg"]) / float(u.d["atk_speed"])))
	a.dmg_mult = {}


func test_a_troop_hurts_a_crown_tower_by_the_amount_shown() -> void:
	var u := _put(0, "brute", Vector2(400, 300))
	var tower := _tower(1)
	var before: float = tower.hp
	u.target = tower
	u.cd = 0.0
	u._attack()
	eq(CardStats.amount(before - tower.hp), _shown("brute", TOWER))
	eq(_shown("brute", TOWER), _shown("brute", DAMAGE), "les troupes font les mêmes dégâts aux tours")


func test_armed_buildings_do_not_aim_at_towers() -> void:
	eq(_shown("baliste", TOWER), "non visée")
	check(_shown("baliste", DAMAGE) != "aucun")


func test_a_double_strike_counts_in_damage_per_second() -> void:
	var card: Dictionary = Profile.cards["archers"]
	var plain: float = float(card["dmg"]) / float(card["atk_speed"])
	near(CardStats.damage_per_second(card), plain * (1.0 + 1.0 / float(card["burst"]["every"])), 0.001)


func test_several_troops_also_show_what_they_do_together() -> void:
	var card: Dictionary = Profile.cards["rats"]
	eq(_shown("rats", "Nombre"), str(int(card["count"])))
	eq(_shown("rats", "Par seconde à %d" % int(card["count"])), CardStats.amount(CardStats.damage_per_second(card) * int(card["count"])))


func test_explosions_and_shields_follow_the_game() -> void:
	a.levels[0]["sapeurs"] = 11
	var u := _put(0, "sapeurs", Vector2(400, 300))
	eq(_shown("sapeurs", "Explosion à sa mort", 11), CardStats.amount(u.d["death_blast"]["dmg"]))
	a.levels[0]["paladin"] = 11
	var knight := _put(0, "paladin", Vector2(400, 200))
	eq(_shown("paladin", "Bouclier", 11), CardStats.amount(knight.shield))


func test_a_zone_spell_shows_total_and_per_second_damage() -> void:
	var cloud: Dictionary = Profile.cards["nuage_toxique"]
	var total: float = float(cloud["zone_dps"]) * float(cloud["zone_time"])
	eq(_shown("nuage_toxique", "Dégâts au total"), CardStats.amount(total))
	eq(_shown("nuage_toxique", TOWER), CardStats.amount(total * a.tower_share(cloud)))
	eq(_shown("nuage_toxique", PER_SECOND), CardStats.amount(cloud["zone_dps"]))


func test_summoners_detail_the_creature_they_bring() -> void:
	for id in ["caserne", "colosse_rouille", "invasion_rats"]:
		var card: Dictionary = Profile.cards[id]
		var token: Dictionary = card.get("spawn_token", card.get("death_token", card.get("summon_token", {})))
		var rows: Array = CardStats.rows(card, Profile.stat_mult(11))
		var titles: Array = rows.filter(func(r): return r.has("title"))
		eq(titles.size(), 1, id)
		check(str(titles[0]["title"]).contains(str(token["name"])), id)
		var after: Array = rows.slice(rows.find(titles[0]) + 1)
		var hits: Array = after.filter(func(r): return r["label"] == DAMAGE)
		eq(hits[0]["value"], CardStats.amount(float(token["dmg"]) * Profile.stat_mult(11)), id)


func test_the_deck_menu_shows_the_table_and_only_what_the_next_level_raises() -> void:
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.selected_id = "soldat"
	menu.show_collection()
	var box: Node = menu.content.find_child("Stats", true, false)
	check(box != null, "le tableau est là")
	var texts: Array = box.find_children("*", "Label", true, false).map(func(l): return l.text)
	var level: int = Profile.level_of("soldat")
	check(texts.has(_shown("soldat", HP, level)), "valeur actuelle")
	check(texts.has(_shown("soldat", HP, level + 1)), "valeur au niveau suivant")
	var reach: int = texts.find(REACH)
	eq(texts[reach + 2], "", "la distance ne monte pas avec le niveau")
	host.remove_child(menu)
	menu.free()


# ---------- Boucliers et régénération : ils montent avec le niveau ----------

const GROWTH := 2.0  # niveau 11 : le double du niveau 1


func test_every_troop_shield_grows_with_the_level_even_evolved() -> void:
	var found := 0
	for id in a.cards:
		var card: Dictionary = a.cards[id]
		if not card.has("shield"):
			continue
		found += 1
		a.levels[0][id] = 11
		near(_put(0, id, Vector2(400, 300)).shield, float(card["shield"]) * GROWTH, 0.01, id)
		a.forms[0][id] = {"evo": true, "hero": false}
		a.evo_prog[0][id] = 99
		var evolved := _put(0, id, Vector2(400, 200))
		var expected: float = float(card["evolution"].get("shield", card["shield"])) * GROWTH
		near(evolved.shield, expected, 0.01, id + " évoluée")
		near(evolved.shield_max, expected, 0.01, id + " : le bouclier se reforme entier")
	check(found >= 7, "cartes à bouclier : %d" % found)


func test_regeneration_grows_with_the_level_even_evolved() -> void:
	for id in ["gardien_mousse", "soigneuse"]:
		var card: Dictionary = a.cards[id]
		a.levels[0][id] = 11
		var u := _put(0, id, Vector2(400, 300))
		near(float(u.d["regen"]), float(card["regen"]) * GROWTH, 0.01, id)
		u.hp = u.max_hp * 0.5
		u.idle_t = 10.0
		var before: float = u.hp
		u.tick(0.5)
		var around := 1.5 if card.has("regen_share") else 1.0  # son soin aux alliés la touche aussi
		near(u.hp - before, float(card["regen"]) * GROWTH * around * 0.5, 0.01, id + " : soin réel")
		a.forms[0][id] = {"evo": true, "hero": false}
		a.evo_prog[0][id] = 99
		near(float(_put(0, id, Vector2(400, 200)).d["regen"]), float(card["evolution"]["regen"]) * GROWTH, 0.01, id + " évoluée")


func test_the_healing_around_is_what_a_fighting_healer_gets() -> void:
	var u := _put(0, "soigneuse", Vector2(400, 300))
	u.hp = u.max_hp * 0.5
	u.idle_t = 0.0  # en combat : seul le soin partagé agit
	var before: float = u.hp
	u.tick(0.5)
	eq(CardStats.amount((u.hp - before) * 2.0), _shown("soigneuse", "Soins autour d'elle, par seconde"))


func test_range_and_timers_do_not_grow_with_the_level() -> void:
	var card: Dictionary = a.cards["soigneuse"]
	a.levels[0]["soigneuse"] = 11
	near(float(_put(0, "soigneuse", Vector2(400, 300)).d["regen_share"]), float(card["regen_share"]), 0.001, "rayon du soin partagé")


func test_the_season_balance_leaves_shields_alone() -> void:
	a.dmg_mult = {"paladin": 1.5}
	near(_put(0, "paladin", Vector2(400, 300)).shield, float(a.cards["paladin"]["shield"]), 0.01)
	a.dmg_mult = {}


func test_the_menu_shows_the_shield_and_regeneration_raised_by_the_next_level() -> void:
	for pair in [["paladin", "Bouclier"], ["soigneuse", "Se soigne hors combat, par seconde"], ["soigneuse", "Soins autour d'elle, par seconde"]]:
		check(_shown(pair[0], pair[1], 1) != _shown(pair[0], pair[1], 2), pair[0])


# ---------- Capacités de héros et copie du Pantin Écho : au niveau de la carte ----------

# La capacité telle qu'elle est jouée au niveau 11 (portée par la troupe ou par la zone cliquable du sort).
func _played_hero(id: String) -> Dictionary:
	var arena := new_arena()
	arena.levels[0][id] = 11
	arena.forms[0][id] = {"evo": false, "hero": true}
	var units_before: int = arena.units.size()
	arena.spawn(0, id, Vector2(400, 300))
	var out: Dictionary = {}
	if arena.cards[id].get("type", "troop") == "spell":
		for z in arena.zones:
			if not z.click.is_empty():
				out = z.click.duplicate(true)
	else:
		out = arena.units[units_before].d["hero_ability"].duplicate(true)
	free_arena(arena)
	return out


func test_every_hero_ability_grows_with_the_level_of_its_card() -> void:
	var raised := 0
	for id in a.cards:
		if not a.cards[id].has("hero"):
			continue
		var base: Dictionary = a.cards[id]["hero"]
		var played := _played_hero(id)
		for k in ["dmg", "dps", "heal"]:
			if base.has(k):
				near(float(played[k]), float(base[k]) * GROWTH, 0.01, "%s : %s" % [id, k])
				raised += 1
		for i in base.get("statuses", []).size():
			var status: Array = base["statuses"][i]
			var expected: float = float(status[2]) * (GROWTH if status[0] == "shield" else 1.0)
			near(float(played["statuses"][i][2]), expected, 0.01, "%s : %s" % [id, status[0]])
		if base.has("token"):
			near(float(played["token"]["hp"]), float(base["token"]["hp"]) * GROWTH, 0.01, id + " : renfort, PV")
			near(float(played["token"]["dmg"]), float(base["token"]["dmg"]) * GROWTH, 0.01, id + " : renfort, dégâts")
		for k in ["radius", "time", "cost", "cooldown", "push", "count"]:
			if base.has(k):
				near(float(played[k]), float(base[k]), 0.001, "%s : %s ne change pas" % [id, k])
	check(raised > 20, "capacités renforcées : %d" % raised)


func test_a_hero_strike_deals_the_raised_damage() -> void:
	a.levels[0]["arbaletrier"] = 11
	a.forms[0]["arbaletrier"] = {"evo": false, "hero": true}
	var hero := _put(0, "arbaletrier", Vector2(300, 300))
	var tank := _put(1, "titan", Vector2(400, 300))
	var before: float = tank.hp
	a.activate_hero(hero)
	near(before - tank.hp, float(a.cards["arbaletrier"]["hero"]["dmg"]) * GROWTH, 0.01)


func test_playing_a_hero_never_changes_the_card_sheet() -> void:
	var before := str(a.cards["arbaletrier"]["hero"])
	_played_hero("arbaletrier")
	a.levels[0]["arbaletrier"] = 11
	_put(0, "arbaletrier", Vector2(300, 300))
	eq(str(a.cards["arbaletrier"]["hero"]), before)


func test_the_echo_copies_the_last_troop_at_its_own_level() -> void:
	var frac: float = a.cards["pantin_echo"]["echo_frac"]
	a.levels[0]["pantin_echo"] = 11
	_put(0, "paladin", Vector2(300, 300))  # la troupe copiée est au niveau 1
	var echo := _put(0, "pantin_echo", Vector2(400, 300))
	var source: Dictionary = a.cards["paladin"]
	near(echo.max_hp, float(source["hp"]) * GROWTH * frac, 0.01, "points de vie")
	near(float(echo.d["dmg"]), float(source["dmg"]) * GROWTH * frac, 0.01, "dégâts")
	near(echo.shield, float(source["shield"]) * GROWTH, 0.01, "bouclier")


func test_the_echo_follows_its_own_season_balance() -> void:
	a.dmg_mult = {"pantin_echo": 1.5}
	_put(0, "brute", Vector2(300, 300))
	var echo := _put(0, "pantin_echo", Vector2(400, 300))
	near(float(echo.d["dmg"]), float(a.cards["brute"]["dmg"]) * 1.5 * float(a.cards["pantin_echo"]["echo_frac"]), 0.01)
	a.dmg_mult = {}

