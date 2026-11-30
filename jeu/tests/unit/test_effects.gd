extends "res://tests/test_case.gd"
# Effets chiffrés (protection, hâte, rage, ralentissement, vulnérabilité) : chacun garde sa propre durée.
# Un effet fort et bref ne doit pas être prolongé par un effet faible réappliqué en continu (aura).

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func _unit() -> Node:
	a.spawn(0, "brute", Vector2(500, 300))
	return a.units.back()


# Réapplique l'effet faible comme une aura (0,3 s à chaque image) pendant `seconds`.
func _aura(u: Node, kind: String, val: float, seconds: float) -> void:
	for i in int(round(seconds * 10.0)):
		u.apply_status(kind, 0.3, val)
		u.tick(0.1)


func _check_fades(kind: String, strong: float, weak: float) -> void:
	var u := _unit()
	var field := "vuln" if kind == "vulnerable" else kind
	u.apply_status(kind, 0.3, weak)
	u.apply_status(kind, 2.0, strong)
	_aura(u, kind, weak, 1.5)
	near(float(u.get(field + "_mult")), strong, 0.0001, "%s : l'effet fort agit pendant sa durée" % kind)
	_aura(u, kind, weak, 1.0)
	near(float(u.get(field + "_mult")), weak, 0.0001, "%s : après sa durée, il ne reste que l'aura" % kind)
	check(float(u.get(field + "_t")) > 0.0, "%s : l'aura agit toujours" % kind)


func test_a_strong_guard_ends_even_under_a_weaker_aura() -> void:
	_check_fades("guard", 0.2, 0.85)


func test_a_strong_haste_ends_even_under_a_weaker_aura() -> void:
	_check_fades("haste", 1.8, 1.25)


func test_a_strong_rage_ends_even_under_a_weaker_aura() -> void:
	_check_fades("rage", 1.6, 1.2)


func test_a_strong_slow_ends_even_under_a_weaker_aura() -> void:
	_check_fades("slow", 0.2, 0.7)


func test_a_strong_vulnerability_ends_even_under_a_weaker_one() -> void:
	_check_fades("vulnerable", 0.35, 0.1)


func test_a_longer_weaker_effect_takes_over_then_everything_ends() -> void:
	var u := _unit()
	u.apply_status("guard", 1.0, 0.2)
	u.apply_status("guard", 3.0, 0.6)
	near(u.guard_mult, 0.2, 0.0001, "le plus fort d'abord")
	near(u.guard_t, 1.0, 0.0001, "pour sa seule durée")
	u.tick(1.5)
	near(u.guard_mult, 0.6, 0.0001, "puis le plus faible, qui dure plus")
	near(u.guard_t, 1.5, 0.0001)
	u.tick(1.6)
	near(u.guard_t, 0.0)
	near(u.guard_mult, 1.0)


func test_the_same_effect_applied_again_lasts_longer_without_stacking() -> void:
	var u := _unit()
	u.apply_status("haste", 2.0, 1.5)
	u.apply_status("haste", 4.0, 1.5)
	near(u.haste_mult, 1.5)
	near(u.haste_t, 4.0)
	u.apply_status("haste", 1.0, 1.5)
	near(u.haste_t, 4.0, 0.0001, "une réapplication plus courte ne raccourcit pas")


func test_the_royal_shield_of_the_guard_hero_ends() -> void:
	a.forms[0]["garde"] = {"evo": false, "hero": true}
	a.spawn(0, "garde", Vector2(500, 300))
	var g: Node = a.units.back()
	var h: Dictionary = g.d["hero_ability"]
	var strong := float(h["statuses"][0][2])
	var weak := float(g.d["guard_aura"]["mult"])
	g.tick(0.1)
	a.activate_hero(g)
	near(g.guard_mult, strong, 0.0001, "Bouclier du roi actif")
	for i in int(round((float(h["statuses"][0][1]) + 1.0) * 10.0)):
		g.tick(0.1)
	near(g.guard_mult, weak, 0.0001, "il ne reste que l'aura normale")
