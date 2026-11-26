extends "res://tests/test_case.gd"
# Comme dans Clash Royale, les sorts n'infligent qu'une partie de leurs dégâts aux tours.

const AiBrain := preload("res://scripts/ai_brain.gd")
const MenuScript := preload("res://scripts/menu.gd")

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func _tower(team: int, kind: String = "princess") -> Node:
	for t in a.towers:
		if t.team == team and t.kind == kind:
			return t
	return null


func _foe(pos: Vector2) -> Node:
	var before: int = a.units.size()
	a.spawn(1, "titan", pos)
	var u: Node = a.units[before]
	u.position = pos
	u.hp = 100000.0
	return u


# Fait passer le temps des zones au sol jusqu'à leur fin.
func _run_zones(seconds: float) -> void:
	for i in int(seconds * 20.0) + 1:
		for z in a.zones:
			if z.time_left > 0.0 and z.click.is_empty():
				z.tick(0.05)


func _card(id: String) -> Dictionary:
	var data: Dictionary = a.cards[id].duplicate(true)
	data.erase("hero_ability")
	data["id"] = id
	return data


func test_the_share_is_the_clash_royale_one() -> void:
	near(a.SPELL_TOWER_DAMAGE, 0.35)


func test_a_blast_spell_hurts_towers_less_than_troops() -> void:
	var tower := _tower(1)
	var troop := _foe(tower.position + Vector2(-30, 0))
	var th: float = tower.hp
	var uh: float = troop.hp
	var dmg: float = float(a.cards["tonnerre"]["blast_dmg"])
	a.cast_spell(0, _card("tonnerre"), tower.position)
	near(uh - troop.hp, dmg, 0.01, "troupe : dégâts complets")
	near(th - tower.hp, dmg * 0.35, 0.01, "tour : 35 %")


func test_a_meteor_hurts_towers_less() -> void:
	var tower := _tower(1)
	var th: float = tower.hp
	var card := _card("meteore")
	a.cast_spell(0, card, tower.position)
	_run_zones(float(card["meteor_delay"]) + 0.2)
	near(th - tower.hp, float(card["meteor_dmg"]) * 0.35, 0.01)


func test_ground_spells_hurt_towers_less() -> void:
	for id in ["nuage_toxique", "gel_soudain", "tornade"]:
		var tower := _tower(1)
		tower.hp = tower.max_hp
		var troop := _foe(tower.position + Vector2(-30, 0))
		var th: float = tower.hp
		var uh: float = troop.hp
		a.cast_spell(0, _card(id), tower.position)
		_run_zones(20.0)
		var on_troop: float = uh - troop.hp
		check(on_troop > 0.0, id + " touche les troupes")
		near(th - tower.hp, on_troop * 0.35, on_troop * 0.03 + 0.5, id)
		a.units.erase(troop)
		troop.queue_free()
		for z in a.zones.duplicate():
			a.zones.erase(z)
			z.queue_free()


func test_the_hero_ability_of_a_spell_is_reduced_too() -> void:
	for id in ["tonnerre", "meteore"]:  # une frappe foudroyante et un embrasement
		var tower := _tower(1)
		tower.hp = tower.max_hp
		var data := _card(id)
		var hero: Dictionary = a.cards[id]["hero"]
		var mark = a.add_zone(0, tower.position, 45.0, 5.0, 0.0, Color.WHITE)
		mark.click = hero
		var th: float = tower.hp
		a._trigger_mark(mark)
		near(th - tower.hp, float(hero["dmg"]) * 0.35, 0.01, id)


func test_other_area_damage_is_not_reduced() -> void:
	var tower := _tower(1)
	var th: float = tower.hp
	a.damage_area(0, tower.position, 40.0, 100.0)
	near(th - tower.hp, 100.0, 0.01, "troupes, explosions, capacités des troupes")
	var zone = a.add_zone(0, tower.position, 40.0, 1.0, 100.0, Color.WHITE)
	zone.tick(0.5)
	near(th - tower.hp, 150.0, 0.01, "une traînée de troupe")


func test_the_ai_counts_the_reduced_damage() -> void:
	var tower := _tower(0)
	var dmg: float = float(a.cards["meteore"]["meteor_dmg"])
	tower.hp = dmg * 0.6  # un sort plein l'achèverait, pas un sort réduit
	var aim := AiBrain.spell_option(a, 1, a.cards["meteore"])
	check(aim["value"] < 12.0, "elle ne croit pas achever la tour : %.1f" % aim["value"])
	tower.hp = dmg * 0.3
	check(AiBrain.spell_option(a, 1, a.cards["meteore"])["value"] >= 12.0, "là, elle l'achève")


func test_the_card_details_tell_the_player() -> void:
	var menu = MenuScript.new()
	check(menu._stat_line(Profile.cards["meteore"], 1).contains("Contre les tours : 35 %"))
	check(not menu._stat_line(Profile.cards["egide"], 1).contains("tours"), "un sort sans dégâts n'en parle pas")
	check(not menu._stat_line(Profile.cards["brute"], 1).contains("tours"))
	menu.free()
