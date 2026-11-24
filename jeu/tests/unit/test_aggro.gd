extends "res://tests/test_case.gd"
# Détection des cibles : une troupe à distance voit au moins aussi loin qu'elle tire.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func test_long_range_troop_targets_enemy_troop_within_its_range() -> void:
	a.spawn(0, "arbaletrier", Vector2(300, 300))
	a.spawn(1, "soldat", Vector2(300 + 195, 300))
	var shooter = a.units[0]
	var foe = a.units[1]
	var dist: float = shooter.position.distance_to(foe.position) - foe.radius_hit()
	check(dist <= float(shooter.d["range"]) + float(shooter.d["radius"]), "l'ennemi est bien à portée de tir : %s" % str(dist))
	eq(a.find_target(shooter), foe, "il vise la troupe et non une tour lointaine")


func test_all_ranged_cards_see_enemies_in_range() -> void:
	for id in a.cards:
		var c: Dictionary = a.cards[id]
		if c.get("type", "troop") != "troop" or float(c["range"]) <= 100.0 or c["targets"] != "all":
			continue
		for u in a.units.duplicate():
			u.queue_free()
		a.units.clear()
		a.spawn(0, id, Vector2(300, 300))
		var shooter = a.units[0]
		a.spawn(1, "soldat", Vector2(300 + float(c["range"]) + float(c["radius"]) - 6.0, 300))
		var foe = a.units[a.units.size() - 1]
		eq(a.find_target(shooter), foe, "%s vise un ennemi à portée" % id)


func test_distant_enemy_is_still_ignored() -> void:
	a.spawn(0, "arbaletrier", Vector2(200, 300))
	a.spawn(1, "soldat", Vector2(200 + 330, 300))
	var t = a.find_target(a.units[0])
	check(t != a.units[1], "un ennemi hors de portée et de vision est ignoré")


func test_melee_aggro_is_unchanged() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	a.spawn(1, "soldat", Vector2(300 + 175, 300))
	a.spawn(1, "soldat", Vector2(300 + 120, 300))
	var near_foe = a.units[2]
	eq(a.find_target(a.units[0]), near_foe, "le plus proche dans le rayon d'aggro")
