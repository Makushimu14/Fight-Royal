extends "res://tests/test_case.gd"
# Menu des decks : onglets des formes normale, évolution et héros.

const CardStats := preload("res://scripts/card_stats.gd")

const GROWTH := 2.0  # niveau 11 : le double du niveau 1
const DAMAGE := "Dégâts par coup"
const TOWER := "Dégâts sur tour couronnée"

var a: Node
var menu: Control


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()
	menu = null


func after_each() -> void:
	if menu != null:
		host.remove_child(menu)
		menu.free()
	free_arena(a)


# Première ligne portant ce libellé (dans l'onglet héros, celles de la capacité viennent d'abord).
func _value(rows: Array, label: String) -> String:
	for row in rows:
		if row.get("label", "") == label:
			return row["value"]
	return ""


func _rows(id: String, form: String, level: int = 1) -> Array:
	return CardStats.rows(a.cards[id], Profile.stat_mult(level), 1.0, form)


func _evolved(id: String, pos: Vector2, level: int = 1) -> Node:
	a.levels[0][id] = level
	a.forms[0][id] = {"evo": true, "hero": false}
	a.evo_prog[0][id] = 99
	var before: int = a.units.size()
	a.spawn(0, id, pos)
	var u: Node = a.units[before]
	u.position = pos
	return u


func _tower(team: int) -> Node:
	for t in a.towers:
		if t.team == team and t.kind == "princess":
			return t
	return null


func test_values_replaced_by_an_evolution_grow_with_the_level() -> void:
	var u := _evolved("baliste", Vector2(400, 300), 11)
	var raw: float = a.cards["baliste"]["evolution"]["dmg"]
	near(float(u.d["dmg"]), raw * GROWTH, 0.01, "la Baliste évoluée suit son niveau")
	eq(_value(_rows("baliste", "evo", 11), DAMAGE), CardStats.amount(raw * GROWTH))


func test_evolved_stats_are_the_ones_played() -> void:
	for id in a.cards:
		var card: Dictionary = a.cards[id]
		if card.get("type", "troop") == "spell" or card.has("echo_frac"):
			continue
		var u := _evolved(id, Vector2(400, 300), 11)
		var rows := _rows(id, "evo", 11)
		eq(_value(rows, "Points de vie"), CardStats.amount(u.max_hp), id + " : points de vie")
		if float(u.d.get("dmg", 0.0)) > 0.0:
			eq(_value(rows, DAMAGE), CardStats.amount(u.d["dmg"]), id + " : dégâts")
		if u.shield_max > 0.0:
			eq(_value(rows, "Bouclier"), CardStats.amount(u.shield_max), id + " : bouclier")
		for other in a.units.duplicate():
			a.units.erase(other)
			other.free()


# Chaque changement apporté par une évolution doit se voir : sinon son onglet cacherait ce qu'elle vaut.
func test_every_change_of_every_evolution_shows_in_the_table() -> void:
	var seen := 0
	for id in a.cards:
		var card: Dictionary = a.cards[id]
		var plain := str(CardStats.rows(card, 1.0))
		for key in card["evolution"]:
			# « cycles » est écrit au-dessus du tableau ; « area » double le rayon ; « revive_hp » accompagne « revives »
			if key in ["cycles", "area", "revive_hp"]:
				continue
			var changed: Dictionary = card.duplicate(true)
			changed[key] = card["evolution"][key]
			check(str(CardStats.rows(changed, 1.0)) != plain, "%s : « %s » invisible" % [id, key])
			seen += 1
		check(str(CardStats.rows(card, 1.0, 1.0, "evo")) != plain, id + " : onglet identique au normal")
	check(seen > 100, "changements vérifiés : %d" % seen)


func test_reading_a_form_never_changes_the_card_sheet() -> void:
	var before := str(a.cards["baliste"])
	_rows("baliste", "evo", 11)
	_rows("baliste", "hero", 11)
	eq(str(a.cards["baliste"]), before)


func test_every_hero_tab_gives_the_cost_the_ability_and_the_normal_stats() -> void:
	for id in a.cards:
		var hero: Dictionary = a.cards[id]["hero"]
		var rows := _rows(id, "hero")
		eq(_value(rows, "Coût d'activation"), "%d élixir" % int(hero["cost"]), id)
		var split: int = -1
		for i in rows.size():
			if str(rows[i].get("title", "")).begins_with("La carte garde"):
				split = i
		check(split > 1, id + " : la capacité puis la carte")
		eq(str(rows.slice(split + 1)), str(_rows(id, "normal")), id + " : statistiques normales")
		var own: Array = rows.slice(0, split)
		check(own.size() > 2, id + " : la capacité dit ce qu'elle fait")
		if hero.has("dmg") or hero.has("dps"):
			check(_value(own, TOWER) != "", id + " : dégâts sur les tours")


func test_hero_values_follow_the_level() -> void:
	var base: float = a.cards["arbaletrier"]["hero"]["dmg"]
	eq(_value(_rows("arbaletrier", "hero", 11), "Dégâts"), CardStats.amount(base * GROWTH))


func test_a_troop_hero_strike_hurts_a_tower_by_the_amount_shown() -> void:
	var id := ""
	for card in a.cards:
		if a.cards[card]["hero"]["ability"] == "volley":
			id = card
			break
	a.forms[0][id] = {"evo": false, "hero": true}
	var tower := _tower(1)
	var count: int = a.units.size()
	a.spawn(0, id, tower.position)
	var u: Node = a.units[count]
	u.position = tower.position
	var before: float = tower.hp
	a.activate_hero(u)
	eq(CardStats.amount(before - tower.hp), _value(_rows(id, "hero"), TOWER), id)


func test_a_spell_hero_zone_hurts_a_tower_by_the_reduced_amount_shown() -> void:
	a.forms[0]["meteore"] = {"evo": false, "hero": true}
	var tower := _tower(1)
	a.spawn(0, "meteore", tower.position)
	var mark: Node = null
	for z in a.zones:
		if not z.click.is_empty():
			mark = z
	var before: float = tower.hp
	a._trigger_mark(mark)
	eq(CardStats.amount(before - tower.hp), _value(_rows("meteore", "hero"), TOWER))


# ---------- Le menu ----------

func _open_menu(id: String) -> void:
	menu = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.selected_id = id
	menu.show_collection()


func _tab(key: String) -> Button:
	return menu.content.find_child("Tab_" + key, true, false)


func _texts() -> String:
	return "\n".join(menu.content.find_children("*", "Label", true, false).map(func(l): return l.text))


func test_the_three_tabs_switch_the_table() -> void:
	_open_menu("soldat")
	for key in CardStats.FORMS:
		check(_tab(key) != null and not _tab(key).disabled, key)
	check(not _texts().contains("Coût d'activation"))
	_tab("hero").pressed.emit()
	check(_texts().contains("Coût d'activation"), "onglet héros")
	_tab("evo").pressed.emit()
	check(_texts().contains("violet : ce qui change"), "onglet évolution")
	check(not _texts().contains("Coût d'activation"))
	_tab("normal").pressed.emit()
	check(not _texts().contains("violet"))


func test_a_locked_form_can_still_be_read() -> void:
	_open_menu("soldat")
	Profile.owned["soldat"]["evo"] = false
	_tab("evo").pressed.emit()
	check(_texts().contains("(à débloquer)"))
	check(menu.content.find_child("Stats", true, false) != null)


func test_the_chosen_tab_stays_when_another_card_is_picked() -> void:
	_open_menu("soldat")
	_tab("hero").pressed.emit()
	menu.selected_id = Profile.deck[1]
	menu.show_collection()
	check(_texts().contains("Coût d'activation"), "on compare les héros d'une carte à l'autre")


func test_the_switches_that_play_a_form_stay_above_the_tabs() -> void:
	Profile.owned["soldat"]["evo"] = true
	_open_menu("soldat")
	var switches: Node = menu.content.find_child("FormSwitches", true, false)
	var tabs: Node = menu.content.find_child("StatTabs", true, false)
	eq(switches.get_child_count(), 2)
	check(switches.get_index() < tabs.get_parent().get_index(), "au-dessus des onglets")
	var evolution: CheckButton = switches.get_child(0)
	var wanted: bool = not Profile.form_on("soldat", "evo")
	evolution.toggled.emit(wanted)
	eq(Profile.form_on("soldat", "evo"), wanted)


func test_only_the_evolution_tab_marks_what_changes() -> void:
	_open_menu("soldat")
	var violet := func() -> int:
		var count := 0
		for l in menu.content.find_child("Stats", true, false).find_children("*", "Label", true, false):
			if l.get_theme_color("font_color").is_equal_approx(menu.EVO_COLOR):
				count += 1
		return count
	eq(violet.call(), 0)
	_tab("evo").pressed.emit()
	check(violet.call() > 0)
