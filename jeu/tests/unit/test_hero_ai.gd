extends "res://tests/test_case.gd"
# Usage des capacités de héros par l'IA : elle ne dépense son élixir que si la capacité rapporte assez.
# Les premiers tests vérifient les situations qui s'y prêtent, sans exigence de rentabilité ; les derniers, la rentabilité.

const HeroBrain := preload("res://scripts/hero_brain.gd")
const AiBrain := preload("res://scripts/ai_brain.gd")

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()
	a.elixir[0] = 10.0
	a.elixir[1] = 10.0
	_demand(0.0)


# Exigence de rentabilité de l'IA du camp 1.
func _demand(need: float) -> void:
	var profile: Dictionary = AiBrain.PRESETS["difficile"].duplicate(true)
	profile["weights"]["hero_need"] = need
	a.ai_profiles[1] = profile


func after_each() -> void:
	free_arena(a)


func _put(team: int, id: String, pos: Vector2) -> Node:
	a.spawn(team, id, pos)
	return a.units.back()


# Troupe héroïque du camp 1, prête à utiliser sa capacité.
func _hero(id: String) -> Node:
	a.forms[1][id] = {"evo": false, "hero": true}
	var u := _put(1, id, Vector2(800, 300))
	for other in a.units:
		other.hero_cd = 0.0
	return u


func _hits(u: Node, victim) -> void:
	u.in_reach = true
	u.target = victim


func _tower(team: int) -> Node:
	for t in a.towers:
		if t.team == team:
			return t
	return null


# La capacité est-elle utilisée à cet instant ?
func _used(u: Node) -> bool:
	a.elixir[1] = 10.0
	u.hero_cd = 0.0
	a.ai_heroes(1)
	return a.elixir[1] < 10.0


# Sort héroïque du camp 1 lancé en `pos` ; renvoie sa marque.
func _mark(id: String, pos: Vector2):
	a.forms[1][id] = {"evo": false, "hero": true}
	a.spawn(1, id, pos)
	for z in a.zones:
		if not z.click.is_empty():
			return z
	return null


func _triggered(z) -> bool:
	a.elixir[1] = 10.0
	a.ai_heroes(1)
	return a.elixir[1] < 10.0


# ---------- Dégâts ----------

func test_area_damage_is_not_used_outside_its_real_area() -> void:
	var h := _hero("archers")
	var radius := float(h.d["hero_ability"]["radius"])
	_put(0, "brute", h.position + Vector2(-radius - 40.0, 0))
	_put(0, "brute", h.position + Vector2(-radius - 40.0, 40))
	check(not _used(h), "ennemis à portée de déclenchement mais hors de la zone de dégâts")


func test_area_damage_needs_two_enemies_a_kill_or_a_tower_attacker() -> void:
	var h := _hero("archers")
	var foe := _put(0, "titan", h.position + Vector2(-60, 0))
	check(not _used(h), "un seul ennemi en pleine santé : on attend")
	_hits(foe, h)
	check(not _used(h), "il frappe une troupe, pas une tour : on attend encore")
	_hits(foe, _tower(1))
	check(_used(h), "il attaque une tour")
	foe.in_reach = false
	foe.hp = 50.0
	check(_used(h), "la capacité l'achève")
	foe.hp = foe.max_hp
	_put(0, "titan", h.position + Vector2(-60, 30))
	check(_used(h), "deux ennemis dans la zone")


# ---------- Paralysie, immobilisation, poussée ----------

func test_control_waits_for_two_enemies_or_an_attacker() -> void:
	var h := _hero("roi_fantome")
	var foe := _put(0, "brute", h.position + Vector2(-60, 0))
	check(not _used(h), "un seul ennemi qui n'attaque pas")
	_hits(foe, h)
	check(_used(h), "il attaque une de ses troupes")


func test_control_ignores_enemies_already_stunned() -> void:
	var h := _hero("roi_fantome")
	var one := _put(0, "brute", h.position + Vector2(-60, 0))
	var two := _put(0, "brute", h.position + Vector2(-60, 40))
	one.apply_status("stun", 2.0)
	two.apply_status("stun", 2.0)
	check(not _used(h), "paralyser des ennemis déjà paralysés ne rapporte rien")
	one.stun_t = 0.0
	two.stun_t = 0.0
	check(_used(h), "deux ennemis libres")


func test_roots_ignore_enemies_already_rooted() -> void:
	var h := _hero("crapaud")
	var one := _put(0, "brute", h.position + Vector2(-60, 0))
	var two := _put(0, "brute", h.position + Vector2(-60, 40))
	one.apply_status("root", 2.0)
	check(not _used(h), "un seul ennemi encore libre, qui n'attaque pas")
	one.root_t = 0.0
	check(two.root_t <= 0.0 and _used(h), "deux ennemis libres")


func test_push_does_not_count_buildings() -> void:
	var h := _hero("moine")
	_put(0, "brute", h.position + Vector2(-60, 0))
	_put(0, "tour_givre", h.position + Vector2(-60, 50))
	check(not _used(h), "un bâtiment ne se pousse pas")
	_put(0, "brute", h.position + Vector2(-60, -50))
	check(_used(h), "deux troupes à repousser")


# ---------- Tir de précision ----------

func test_snipe_is_not_wasted_on_a_small_target() -> void:
	var h := _hero("assassin")
	var foe := _put(0, "titan", h.position + Vector2(-100, 0))
	var dmg := float(h.d["hero_ability"]["dmg"])
	foe.hp = dmg * 0.2
	check(not _used(h), "la cible ne prendrait qu'une petite part du tir")
	foe.hp = dmg * 0.8
	check(_used(h), "le tir sert presque entièrement")


# ---------- Renforts ----------

func test_buff_waits_until_a_concerned_ally_fights() -> void:
	var h := _hero("soldat")
	var foe := _put(0, "brute", h.position + Vector2(-150, 0))
	check(not _used(h), "personne ne combat")
	_hits(foe, h)
	check(_used(h), "un ennemi le frappe")
	foe.in_reach = false
	_hits(h, foe)
	check(_used(h), "le héros frappe un ennemi")


func test_buff_counts_an_ally_shot_by_a_tower() -> void:
	var h := _hero("soldat")
	_put(0, "brute", h.position + Vector2(-150, 0))
	_tower(0).target = h
	check(_used(h), "la tour adverse lui tire dessus")


func test_buff_ignores_fighters_out_of_reach() -> void:
	var h := _hero("soldat")
	var foe := _put(0, "brute", h.position + Vector2(-150, 0))
	var far := _put(1, "brute", h.position + Vector2(0, 260))
	_hits(far, foe)
	check(not _used(h), "l'allié qui combat est hors de la zone du renfort")


func test_haste_alone_is_used_to_advance_not_during_the_fight() -> void:
	var h := _hero("titan")
	var foe := _put(0, "brute", h.position + Vector2(-150, 0))
	_hits(h, foe)
	check(not _used(h), "la hâte n'accélère pas les attaques")
	h.in_reach = false
	check(_used(h), "elle sert à rejoindre l'ennemi")


# ---------- Invocations ----------

func test_summon_is_still_used_as_soon_as_an_enemy_approaches() -> void:
	var h := _hero("meute_loups")
	check(not _used(h), "aucun ennemi")
	_put(0, "brute", h.position + Vector2(-100, 0))
	check(_used(h), "un ennemi approche")


# ---------- Sorts héroïques ----------

func test_stasis_mark_waits_for_the_first_stun_to_end() -> void:
	var one := _put(0, "titan", Vector2(500, 300))
	var two := _put(0, "titan", Vector2(530, 300))
	var z = _mark("hiver_eternel", Vector2(515, 300))
	check(one.stun_t > 0.0 and two.stun_t > 0.0, "le sort paralyse d'abord")
	check(not _triggered(z), "la marque attend la fin de cette paralysie")
	one.stun_t = 0.0
	two.stun_t = 0.0
	check(_triggered(z), "puis elle paralyse de nouveau")
	check(one.stun_t > 0.0, "la capacité agit")


func test_stasis_mark_is_kept_for_a_lone_walking_enemy() -> void:
	var z = _mark("vague_temporelle", Vector2(500, 300))
	var foe := _put(0, "brute", Vector2(500, 300))
	check(not _triggered(z), "un seul ennemi qui marche")
	_hits(foe, _tower(1))
	check(_triggered(z), "il attaque une tour")


func test_heal_mark_waits_for_an_injured_ally() -> void:
	var z = _mark("egide", Vector2(500, 300))
	var ally := _put(1, "titan", Vector2(500, 300))
	_put(0, "brute", Vector2(530, 300))
	check(not _triggered(z), "personne à soigner")
	ally.hp = ally.max_hp * 0.4
	check(_triggered(z), "un allié est blessé")
	check(ally.hp > ally.max_hp * 0.4, "il est soigné")


func test_a_triggered_mark_is_not_paid_twice() -> void:
	var z = _mark("vague_temporelle", Vector2(500, 300))
	_put(0, "brute", Vector2(500, 300))
	_put(0, "brute", Vector2(530, 300))
	check(_triggered(z))
	check(not _triggered(z), "la marque est consommée")


# ---------- Rentabilité ----------

func test_an_ability_must_be_worth_its_price() -> void:
	var profile := {"weights": {"hero_need": 2.0}}
	check(not HeroBrain.pays_off(profile, 3.9, 2.0))
	check(HeroBrain.pays_off(profile, 4.0, 2.0))
	check(HeroBrain.pays_off({"weights": {"hero_need": 0.0}}, 0.0, 2.0), "sans exigence")


func test_every_tactical_level_demands_a_return() -> void:
	for profile in [AiBrain.PRESETS["normale"], AiBrain.PRESETS["facile"]]:
		near(AiBrain.weight(profile, "hero_need"), AiBrain.WEIGHTS["hero_need"])
	# la difficile a sa valeur apprise, et les adversaires classés se situent entre les deux
	var hard := AiBrain.weight(AiBrain.PRESETS["difficile"], "hero_need")
	var middle := AiBrain.weight(AiBrain.for_strength(0.5), "hero_need")
	check(middle >= minf(hard, AiBrain.WEIGHTS["hero_need"]) and middle <= maxf(hard, AiBrain.WEIGHTS["hero_need"]), str(middle))
	check(AiBrain.WEIGHTS["hero_need"] >= 1.0 and hard >= 1.0)


func test_a_small_gain_is_not_paid_for() -> void:
	var h := _hero("roi_fantome")
	var foe := _put(0, "brute", h.position + Vector2(-60, 0))
	_hits(foe, h)
	_demand(AiBrain.WEIGHTS["hero_need"])
	check(not _used(h), "arrêter un seul ennemi ne vaut pas le prix")
	_demand(0.0)
	check(_used(h), "la situation s'y prête pourtant")


func test_a_big_gain_is_paid_for() -> void:
	var h := _hero("archers")
	_demand(AiBrain.WEIGHTS["hero_need"])
	for i in 12:
		var foe := _put(0, "titan", h.position + Vector2(-50.0 - 3.0 * i, 4.0 * i))
		foe.hp = 20.0
	check(HeroBrain.value(a, h) >= float(h.d["hero_ability"]["cost"]) * AiBrain.WEIGHTS["hero_need"], str(HeroBrain.value(a, h)))
	check(_used(h), "la capacité achève tout un groupe")


func test_damage_is_worth_more_on_more_and_weaker_enemies() -> void:
	var h := _hero("archers")
	near(HeroBrain.value(a, h), 0.0, 0.001, "personne à toucher")
	var foe := _put(0, "titan", h.position + Vector2(-60, 0))
	var one: float = HeroBrain.value(a, h)
	check(one > 0.0)
	foe.hp = 20.0
	var finished: float = HeroBrain.value(a, h)
	_put(0, "titan", h.position + Vector2(-60, 30))
	check(HeroBrain.value(a, h) > finished, "un ennemi de plus")


func test_control_is_worth_more_against_an_enemy_in_combat() -> void:
	var h := _hero("roi_fantome")
	var foe := _put(0, "brute", h.position + Vector2(-60, 0))
	var walking: float = HeroBrain.value(a, h)
	_hits(foe, h)
	check(HeroBrain.value(a, h) > walking)
	foe.apply_status("stun", 2.0)
	near(HeroBrain.value(a, h), 0.0, 0.001, "déjà paralysé")


func test_a_tornado_that_hurts_is_worth_more() -> void:
	var h := _hero("moine")
	_put(0, "brute", h.position + Vector2(-60, 0))
	_put(0, "brute", h.position + Vector2(-60, 50))
	h.d["hero_ability"] = h.d["hero_ability"].duplicate()
	h.d["hero_ability"].erase("dmg")
	var pushed: float = HeroBrain.value(a, h)
	h.d["hero_ability"]["dmg"] = 150.0
	check(HeroBrain.value(a, h) > pushed, "repousser et blesser vaut plus que repousser")


func test_a_lone_haste_is_worth_very_little() -> void:
	var h := _hero("titan")
	_put(0, "brute", h.position + Vector2(-150, 0))
	var cost := float(h.d["hero_ability"]["cost"])
	check(HeroBrain.value(a, h) < cost, "accélérer un seul héros : %s" % str(HeroBrain.value(a, h)))


func test_a_heal_mark_is_worth_what_it_really_heals() -> void:
	var z = _mark("egide", Vector2(500, 300))
	var ally := _put(1, "titan", Vector2(500, 300))
	near(HeroBrain.mark_value(a, z), 0.0, 0.001, "personne n'est blessé")
	ally.hp = ally.max_hp - 10.0
	var small: float = HeroBrain.mark_value(a, z)
	ally.hp = ally.max_hp * 0.2
	check(HeroBrain.mark_value(a, z) > small)


func test_every_hero_ability_has_a_value() -> void:
	for id in Profile.cards:
		if String(Profile.cards[id].get("type", "troop")) == "spell":
			continue
		var h := _hero(id)
		var foe := _put(0, "titan", h.position + Vector2(-40, 0))
		_hits(foe, h)
		h.hp = h.max_hp * 0.5
		check(HeroBrain.value(a, h) > 0.0, "%s (%s)" % [id, h.d["hero_ability"]["ability"]])
		free_arena(a)
		before_each()
