extends "res://tests/test_case.gd"
# Lot 2 de cartes : mécanismes (bouclier, vulnérabilité, garde, rage, frénésie, rafale, marque, explosion, invocation,
# nid, zone de feu) et les 10 cartes avec leurs évolutions et leurs héros.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_difficulty = 1
	Profile.match_mode = "training"
	Profile.rng.seed = 55
	a = new_arena()
	a.elixir[0] = 10.0
	a.elixir[1] = 10.0


func after_each() -> void:
	free_arena(a)


func put(team: int, id: String, pos: Vector2) -> Node:
	a.spawn(team, id, pos)
	return a.units.back()


func evolved(id: String, team: int = 0) -> void:
	a.forms[team][id] = {"evo": true, "hero": false}
	a.evo_prog[team][id] = 1


func hero(id: String, team: int = 0) -> void:
	a.forms[team][id] = {"evo": false, "hero": true}


func hit(u: Node, foe: Node) -> void:
	u.target = foe
	u.cd = 0.0
	u._attack()


func count_named(n: String) -> int:
	var c := 0
	for u in a.units:
		if u.d["name"] == n:
			c += 1
	return c


# ---------- Bouclier ----------

func test_shield_absorbs_before_hp() -> void:
	var u := put(0, "soldat", Vector2(300, 300))
	near(u.shield, 250.0)
	u.take_damage(100.0)
	near(u.shield, 150.0)
	near(u.hp, 700.0)
	u.take_damage(200.0)
	near(u.shield, 0.0)
	near(u.hp, 650.0, 0.001, "le surplus passe sur les PV")


func test_base_shield_does_not_reform() -> void:
	var u := put(0, "soldat", Vector2(300, 300))
	u.take_damage(250.0)
	u.tick(20.0)
	near(u.shield, 0.0)


func test_evolved_shield_reforms_after_quiet_period() -> void:
	evolved("soldat")
	var u := put(0, "soldat", Vector2(300, 300))
	near(u.shield, 500.0)
	u.take_damage(500.0)
	u.tick(5.0)
	near(u.shield, 0.0, 0.001, "pas encore")
	u.take_damage(1.0)
	u.tick(5.0)
	near(u.shield, 0.0, 0.001, "un coup relance le délai")
	u.tick(1.5)
	near(u.shield, 500.0, 0.001, "bouclier reformé")


func test_shield_status_stacks() -> void:
	var u := put(0, "brute", Vector2(300, 300))
	u.apply_status("shield", 0.0, 300.0)
	u.apply_status("shield", 0.0, 100.0)
	near(u.shield, 400.0)
	u.take_damage(150.0)
	near(u.shield, 250.0)
	near(u.hp, 900.0)


# ---------- Statuts ----------

func test_vulnerable_increases_damage() -> void:
	var u := put(0, "brute", Vector2(300, 300))
	u.apply_status("vulnerable", 4.0, 0.2)
	u.take_damage(100.0)
	near(u.hp, 780.0)
	u.apply_status("vulnerable", 4.0, 0.1)
	near(u.vuln_mult, 0.2, 0.0001, "le bonus le plus fort est conservé")
	u.tick(5.0)
	near(u.vuln_mult, 0.0)
	u.take_damage(100.0)
	near(u.hp, 680.0, 0.001, "plus de bonus après expiration")


func test_guard_reduces_damage() -> void:
	var u := put(0, "brute", Vector2(300, 300))
	u.apply_status("guard", 3.0, 0.85)
	u.take_damage(100.0)
	near(u.hp, 815.0)
	u.apply_status("guard", 3.0, 0.2)
	u.take_damage(100.0)
	near(u.hp, 795.0, 0.001, "la meilleure protection s'applique")
	u.tick(4.0)
	near(u.guard_mult, 1.0)


func test_haste_speeds_up_movement() -> void:
	var u := put(0, "soldat", Vector2(300, 100))
	u.apply_status("haste", 5.0, 1.8)
	var p: Vector2 = u.position
	u.tick(1.0)
	near(p.distance_to(u.position), 36.0 * 1.8, 0.5)


func test_haste_and_slow_combine() -> void:
	var u := put(0, "soldat", Vector2(300, 100))
	u.apply_status("haste", 5.0, 2.0)
	u.apply_status("slow", 5.0, 0.5)
	var p: Vector2 = u.position
	u.tick(1.0)
	near(p.distance_to(u.position), 36.0, 0.5)


func test_rage_speeds_up_attacks() -> void:
	var u := put(0, "brute", Vector2(300, 300))
	u.cd = 1.0
	u.tick(0.25)
	near(u.cd, 0.75, 0.001)
	u.cd = 1.0
	u.apply_status("rage", 5.0, 2.0)
	u.tick(0.25)
	near(u.cd, 0.5, 0.001, "recharge deux fois plus rapide")


# ---------- Frénésie, rafale, rage de la Brute ----------

func test_frenzy_grows_and_is_capped() -> void:
	var u := put(0, "gobelins", Vector2(300, 300))
	var foe := put(1, "titan", Vector2(340, 300))
	near(u.frenzy_factor(), 1.0)
	for i in 5:
		hit(u, foe)
	near(u.frenzy_factor(), 1.5, 0.0001, "+10 pour cent par coup")
	for i in 20:
		hit(u, foe)
	near(u.frenzy_factor(), 2.0, 0.0001, "plafonné à x2")


func test_frenzy_speeds_up_cooldown() -> void:
	var u := put(0, "gobelins", Vector2(300, 300))
	var foe := put(1, "titan", Vector2(800, 300))
	for i in 10:
		hit(u, foe)
	u.cd = 1.0
	u.tick(0.25)
	near(u.cd, 0.5, 0.001, "x2 après 10 coups")


func test_evolved_frenzy_starts_higher() -> void:
	evolved("gobelins")
	var u := put(0, "gobelins", Vector2(300, 300))
	near(u.frenzy_factor(), 1.3)


func test_burst_every_third_attack_hits_twice() -> void:
	var dmg: float = float(a.cards["archers"]["dmg"])
	var u := put(0, "archers", Vector2(300, 300))
	var foe := put(1, "titan", Vector2(400, 300))
	var full: float = foe.hp
	hit(u, foe)
	near(foe.hp, full - dmg)
	hit(u, foe)
	near(foe.hp, full - dmg * 2.0)
	hit(u, foe)
	near(foe.hp, full - dmg * 4.0, 0.001, "la troisième attaque touche deux fois")


func test_evolved_burst_every_second_attack() -> void:
	evolved("archers")
	var dmg: float = float(a.cards["archers"]["dmg"])
	var u := put(0, "archers", Vector2(300, 300))
	var foe := put(1, "titan", Vector2(400, 300))
	var full: float = foe.hp
	hit(u, foe)
	near(foe.hp, full - dmg)
	hit(u, foe)
	near(foe.hp, full - dmg * 3.0, 0.001, "la deuxième attaque touche deux fois")


func test_enrage_below_half_hp() -> void:
	var u := put(0, "brute", Vector2(300, 300))
	check(not u.enraged(), "pas enragée à pleine santé")
	near(u.attack_speed_factor(), 1.0)
	u.hp = u.max_hp * 0.5
	check(u.enraged(), "enragée à la moitié de ses PV")
	near(u.attack_speed_factor(), 1.5)
	near(u.move_speed_factor(), 1.0, 0.0001, "pas plus rapide en forme normale")


func test_evolved_enrage_also_speeds_up_movement() -> void:
	evolved("brute")
	var u := put(0, "brute", Vector2(300, 300))
	near(u.move_speed_factor(), 1.0, 0.0001, "à pleine santé")
	u.hp = 100.0
	near(u.move_speed_factor(), 1.3)
	near(u.attack_speed_factor(), 1.5)


# ---------- Marque, aura de garde ----------

func test_mark_makes_target_vulnerable() -> void:
	var dmg: float = float(a.cards["arbaletrier"]["dmg"])
	var u := put(0, "arbaletrier", Vector2(300, 300))
	var foe := put(1, "brute", Vector2(450, 300))
	hit(u, foe)
	near(foe.hp, foe.max_hp - dmg)
	near(foe.vuln_t, 4.0)
	near(foe.vuln_mult, 0.2)
	hit(u, foe)
	near(foe.hp, foe.max_hp - dmg - dmg * 1.2, 0.001, "dégâts augmentés de 20 pour cent")


func test_evolved_mark_is_stronger() -> void:
	evolved("arbaletrier")
	var u := put(0, "arbaletrier", Vector2(300, 300))
	var foe := put(1, "brute", Vector2(450, 300))
	hit(u, foe)
	near(foe.vuln_mult, 0.35)


func test_mark_on_tower_is_harmless() -> void:
	var u := put(0, "arbaletrier", Vector2(300, 300))
	hit(u, a.towers[3])
	check(true, "pas d'erreur sur une tour")


func test_guard_aura_protects_nearby_allies() -> void:
	var g := put(0, "garde", Vector2(500, 300))
	var near_ally := put(0, "brute", Vector2(560, 300))
	var far_ally := put(0, "brute", Vector2(800, 300))
	var enemy := put(1, "brute", Vector2(560, 330))
	g.tick(0.1)
	check(near_ally.guard_t > 0.0, "allié proche protégé")
	near(near_ally.guard_mult, 0.85)
	check(g.guard_t > 0.0, "le garde se protège aussi")
	check(far_ally.guard_t <= 0.0, "allié éloigné non protégé")
	check(enemy.guard_t <= 0.0, "pas de protection pour l'ennemi")


func test_evolved_guard_aura_is_wider_and_stronger() -> void:
	var base: Dictionary = a.cards["garde"]["guard_aura"]
	var evo: Dictionary = a.cards["garde"]["evolution"]["guard_aura"]
	check(float(evo["radius"]) > float(base["radius"]), "aura plus large")
	check(float(evo["mult"]) < float(base["mult"]), "dégâts subis plus réduits")
	evolved("garde")
	var g := put(0, "garde", Vector2(500, 300))
	var ally := put(0, "brute", Vector2(500 + float(evo["radius"]) - 1.0, 300))
	g.tick(0.1)
	check(ally.guard_t > 0.0, "allié couvert par l'aura évoluée")
	near(ally.guard_mult, float(evo["mult"]))


# ---------- Mort : explosion et débris ----------

func test_skeleton_death_blast() -> void:
	var sk := put(0, "squelettes", Vector2(500, 300))
	var close := put(1, "brute", Vector2(530, 300))
	var far := put(1, "brute", Vector2(800, 300))
	sk.hp = 0.0
	a._cleanup()
	near(close.hp, close.max_hp - float(a.cards["squelettes"]["death_blast"]["dmg"]), 0.001, "explosion à la mort")
	near(far.hp, 900.0)
	eq(count_named("Légion d'os"), 2, "les autres squelettes restent")


func test_evolved_skeletons_explode_harder() -> void:
	evolved("squelettes")
	var sk := put(0, "squelettes", Vector2(500, 300))
	var foe := put(1, "brute", Vector2(530, 300))
	sk.hp = 0.0
	a._cleanup()
	var blast := float(a.cards["squelettes"]["evolution"]["death_blast"]["dmg"])
	check(blast > float(a.cards["squelettes"]["death_blast"]["dmg"]), "l'évolution renforce l'explosion")
	near(foe.hp, foe.max_hp - blast, 0.001, "explosion renforcée à la mort")


func test_blast_does_not_hurt_allies() -> void:
	var sk := put(0, "squelettes", Vector2(500, 300))
	var friend := put(0, "brute", Vector2(520, 300))
	sk.hp = 0.0
	a._cleanup()
	near(friend.hp, 900.0)


func test_titan_stomp_hits_neighbours() -> void:
	var t := put(0, "titan", Vector2(500, 300))
	var e1 := put(1, "brute", Vector2(540, 300))
	var e2 := put(1, "brute", Vector2(580, 300))
	var far := put(1, "brute", Vector2(800, 300))
	hit(t, e1)
	var left: float = 900.0 - float(a.cards["titan"]["dmg"])
	near(e1.hp, left)
	near(e2.hp, left, 0.001, "dégâts de zone")
	near(far.hp, 900.0)


func test_evolved_titan_leaves_slowing_debris() -> void:
	evolved("titan")
	var t := put(0, "titan", Vector2(500, 300))
	var foe := put(1, "brute", Vector2(520, 300))
	t.hp = 0.0
	a._cleanup()
	eq(a.zones.size(), 1)
	var z = a.zones[0]
	near(z.radius, 90.0)
	near(z.time_left, 4.0)
	near(z.slow, 0.5)
	z.tick(0.1)
	check(foe.slow_t > 0.0, "ennemi ralenti par les débris")


func test_base_titan_leaves_no_debris() -> void:
	var t := put(0, "titan", Vector2(500, 300))
	t.hp = 0.0
	a._cleanup()
	eq(a.zones.size(), 0)


# ---------- Héros : alliés ----------

func test_hero_rampart_shields_allies() -> void:
	hero("soldat")
	var h := put(0, "soldat", Vector2(500, 300))
	var ally := put(0, "brute", Vector2(560, 300))
	var far := put(0, "brute", Vector2(900, 300))
	var foe := put(1, "brute", Vector2(520, 300))
	a.activate_hero(h)
	var gift := float(a.cards["soldat"]["hero"]["statuses"][0][2])
	near(ally.shield, gift)
	near(h.shield, float(a.cards["soldat"]["shield"]) + gift, 0.001, "le héros garde son bouclier et en gagne un")
	near(far.shield, 0.0)
	near(foe.shield, 0.0)
	near(h.hero_cd, 15.0)


func test_hero_royal_shield_guards_allies() -> void:
	hero("garde")
	var h := put(0, "garde", Vector2(500, 300))
	var ally := put(0, "brute", Vector2(560, 300))
	a.activate_hero(h)
	var status: Array = a.cards["garde"]["hero"]["statuses"][0]
	near(ally.guard_t, float(status[1]))
	near(ally.guard_mult, float(status[2]))
	ally.take_damage(100.0)
	near(ally.hp, ally.max_hp - 100.0 * float(status[2]), 0.001, "les dégâts sont réduits")


func test_hero_war_cry_enrages_allies() -> void:
	hero("brute")
	var h := put(0, "brute", Vector2(500, 300))
	var ally := put(0, "soldat", Vector2(560, 300))
	var far := put(0, "soldat", Vector2(900, 300))
	a.activate_hero(h)
	near(ally.rage_t, 4.0)
	near(ally.rage_mult, 1.4)
	near(far.rage_t, 0.0)


func test_hero_pack_rush_hastes_and_enrages() -> void:
	hero("gobelins")
	var h := put(0, "gobelins", Vector2(500, 300))
	var ally := put(0, "soldat", Vector2(560, 300))
	a.activate_hero(h)
	near(ally.haste_mult, 1.5)
	near(ally.rage_mult, 1.3)
	near(ally.haste_t, 3.0)
	near(h.haste_mult, 1.5, 0.0001, "le héros en profite aussi")


func test_hero_titan_dash_is_self_only() -> void:
	hero("titan")
	var h := put(0, "titan", Vector2(500, 300))
	var ally := put(0, "brute", Vector2(550, 300))
	a.activate_hero(h)
	near(h.haste_mult, 1.8)
	near(h.haste_t, 3.0)
	near(ally.haste_t, 0.0, 0.0001, "les alliés ne sont pas touchés")


# ---------- Héros : attaques et invocations ----------

func test_hero_volley_damages_area() -> void:
	hero("archers")
	var h := put(0, "archers", Vector2(500, 300))
	var close := put(1, "brute", Vector2(580, 300))
	var far := put(1, "brute", Vector2(800, 300))
	a.activate_hero(h)
	near(close.hp, 720.0)
	near(far.hp, 900.0)


func test_hero_snipe_hits_toughest_in_range() -> void:
	hero("arbaletrier")
	var h := put(0, "arbaletrier", Vector2(300, 300))
	var tank := put(1, "brute", Vector2(400, 300))
	var weak := put(1, "squelettes", Vector2(380, 300))
	var out := put(1, "titan", Vector2(800, 300))
	a.activate_hero(h)
	near(tank.hp, 300.0, 0.001, "600 de dégâts sur le plus résistant à portée")
	near(weak.hp, weak.max_hp)
	near(out.hp, out.max_hp, 0.001, "hors de portée")


func test_hero_snipe_without_target_is_harmless() -> void:
	hero("arbaletrier")
	var h := put(0, "arbaletrier", Vector2(300, 300))
	a.activate_hero(h)
	near(h.hero_cd, 16.0)


func test_hero_bones_summons_skeletons() -> void:
	hero("squelettes")
	var h := put(0, "squelettes", Vector2(500, 300))
	var before: int = a.units.size()
	a.activate_hero(h)
	var count := int(a.cards["squelettes"]["hero"]["count"])
	eq(a.units.size(), before + count)
	var summoned := 0
	for u in a.units:
		if u.d["name"] == "Squelette":
			summoned += 1
			eq(u.team, 0)
			check(u.d.has("death_blast"), "les invoqués explosent aussi")
			check(not u.d.has("hero_ability"), "pas de héros parmi les invoqués")
	eq(summoned, count)


func test_summoned_units_belong_to_the_hero_team() -> void:
	a.forms[1]["squelettes"] = {"evo": false, "hero": true}
	var h := put(1, "squelettes", Vector2(900, 300))
	a.activate_hero(h)
	for u in a.units:
		if u.d["name"] == "Squelette":
			eq(u.team, 1)


# ---------- Pluie de braises ----------

func test_fire_rain_creates_damage_zone() -> void:
	var card: Dictionary = a.cards["pluie_braises"]
	var dps: float = float(card["zone_dps"])
	var foe := put(1, "brute", Vector2(500, 300))
	a.spawn(0, "pluie_braises", Vector2(500, 300))
	eq(a.zones.size(), 1)
	var z = a.zones[0]
	near(z.radius, float(card["zone_radius"]))
	near(z.time_left, float(card["zone_time"]))
	near(z.dps, dps)
	z.tick(1.0)
	near(foe.hp, foe.max_hp - dps)
	z.tick(2.0)
	near(foe.hp, foe.max_hp - dps * 3.0)


func test_evolved_fire_rain_is_bigger_and_longer() -> void:
	evolved("pluie_braises")
	a.spawn(0, "pluie_braises", Vector2(500, 300))
	near(a.zones[0].radius, 170.0)
	near(a.zones[0].time_left, 6.0)


func test_fire_rain_hero_leaves_clickable_burst() -> void:
	hero("pluie_braises")
	var foe := put(1, "brute", Vector2(540, 300))
	a.spawn(0, "pluie_braises", Vector2(500, 300))
	var marks := 0
	for z in a.zones:
		if not z.click.is_empty():
			marks += 1
	eq(marks, 1)
	a.elixir[0] = 5.0
	check(a._try_hero_click(Vector2(505, 300)), "clic sur la zone")
	near(a.elixir[0], 5.0 - float(a.cards["pluie_braises"]["hero"]["cost"]))
	near(foe.hp, 680.0, 0.001, "explosion de 220")


# ---------- Nid de ronces ----------

func test_nest_spawns_thorns_regularly() -> void:
	var nest := put(0, "nid_ronces", Vector2(300, 300))
	check(nest.is_building, "bâtiment")
	nest.tick(1.0)
	eq(count_named("Ronceron"), 1, "première apparition")
	nest.tick(3.9)
	eq(count_named("Ronceron"), 1, "pas avant 4 secondes")
	nest.tick(0.2)
	eq(count_named("Ronceron"), 2)
	for u in a.units:
		if u.d["name"] == "Ronceron":
			eq(u.team, 0)
			check(u.position.distance_to(nest.position) < 60.0, "apparaît près du nid")


func test_evolved_nest_spawns_faster() -> void:
	evolved("nid_ronces")
	var nest := put(0, "nid_ronces", Vector2(300, 300))
	nest.tick(1.0)
	nest.tick(2.6)
	eq(count_named("Ronceron"), 2, "toutes les 2,5 secondes")


func test_nest_expires_after_its_lifetime() -> void:
	var nest := put(0, "nid_ronces", Vector2(300, 300))
	for i in 26:
		nest.tick(1.0)
	check(nest.hp <= 0.0, "le nid disparaît après 25 s")
	check(count_named("Ronceron") >= 5, "il a produit plusieurs ronceron")


func test_hero_bloom_summons_four() -> void:
	hero("nid_ronces")
	var nest := put(0, "nid_ronces", Vector2(300, 300))
	a.activate_hero(nest)
	eq(count_named("Ronceron"), 4)


# ---------- IA et héros du lot 2 ----------

# Les tests des capacités jouent des situations minimales : l'IA n'y demande pas de rentabilité (voir test_hero_ai.gd).
func _no_demand() -> void:
	a.ai_profiles[1] = {"kind": "tactical", "weights": {"hero_need": 0.0}}


func test_ai_uses_rampart_when_enemies_are_close() -> void:
	_no_demand()
	hero("soldat", 1)
	var h := put(1, "soldat", Vector2(800, 300))
	h.hero_cd = 0.0
	var foe := put(0, "brute", Vector2(950, 300))
	foe.in_reach = true  # le combat est engagé
	foe.target = h
	a.ai_heroes(1)
	var ability: Dictionary = a.cards["soldat"]["hero"]
	near(h.shield, float(a.cards["soldat"]["shield"]) + float(ability["statuses"][0][2]))
	near(a.elixir[1], 10.0 - float(ability["cost"]))


func test_ai_uses_titan_dash_with_enemies_in_trigger_range() -> void:
	_no_demand()
	hero("titan", 1)
	var h := put(1, "titan", Vector2(800, 300))
	h.hero_cd = 0.0
	put(0, "brute", Vector2(600, 300))
	a.ai_heroes(1)
	check(h.haste_t > 0.0, "la Ruée est déclenchée par la portée de déclenchement")


func test_ai_does_not_use_hero_without_enemies() -> void:
	hero("soldat", 1)
	var h := put(1, "soldat", Vector2(800, 300))
	h.hero_cd = 0.0
	a.ai_heroes(1)
	near(a.elixir[1], 10.0)


# ---------- Les 20 cartes ----------

func test_hero_names_are_displayed() -> void:
	for id in Profile.cards:
		var h: Dictionary = Profile.cards[id]["hero"]
		check(h.has("name") or ["roots", "blizzard", "acid", "quake", "terror", "inferno", "impulse", "clone", "burst", "stasis", "heal_burst"].has(h["ability"]), "nom du héros : " + id)


func test_every_card_deploys_and_survives_a_simulation() -> void:
	var y := 120.0
	for id in Profile.cards:
		for team in 2:
			a.forms[team][id] = {"evo": true, "hero": true}
			a.evo_prog[team][id] = 1
			a.levels[team][id] = 3
			var x := 320.0 if team == 0 else 960.0
			a.spawn(team, id, Vector2(x, y))
		y += 20.0
	check(a.units.size() > 30, "nombreuses unités déployées : %d" % a.units.size())
	for i in 400:
		a.ai_heroes(0)
		a.ai_heroes(1)
		a._physics_process(0.1)
		if a.state == "over":
			break
	for u in a.units:
		check(not is_nan(u.hp) and not is_nan(u.position.x) and not is_nan(u.position.y), "valeurs valides : " + String(u.d["name"]))
		check(u.shield >= 0.0, "bouclier jamais négatif")
	check(a.state == "playing" or a.state == "over", "état de match valide")
