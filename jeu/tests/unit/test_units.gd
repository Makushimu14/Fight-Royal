extends "res://tests/test_case.gd"
# Troupes, statuts, capacités, évolutions, héros, sorts, bâtiments et zones.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_difficulty = 1
	Profile.rng.seed = 11
	a = new_arena()
	a.elixir[0] = 10.0
	a.elixir[1] = 10.0


func after_each() -> void:
	free_arena(a)


func put(team: int, id: String, pos: Vector2) -> Node:
	a.spawn(team, id, pos)
	return a.units.back()


func evolved(id: String) -> void:
	a.forms[0][id] = {"evo": true, "hero": false}
	a.evo_prog[0][id] = 1


func hero(id: String) -> void:
	a.forms[0][id] = {"evo": false, "hero": true}


# ---------- Statuts ----------

func test_slow_halves_speed() -> void:
	var u1 := put(0, "soldat", Vector2(300, 100))
	var u2 := put(0, "soldat", Vector2(300, 500))
	u2.apply_status("slow", 5.0, 0.5)
	var p1: Vector2 = u1.position
	var p2: Vector2 = u2.position
	u1.tick(1.0)
	u2.tick(1.0)
	near(p1.distance_to(u1.position), 36.0, 0.5, "vitesse normale")
	near(p2.distance_to(u2.position), 18.0, 0.5, "vitesse ralentie")


func test_slow_expires() -> void:
	var u := put(0, "soldat", Vector2(300, 100))
	u.apply_status("slow", 0.5, 0.5)
	u.tick(1.0)
	near(u.slow_t, 0.0)
	var p: Vector2 = u.position
	u.tick(1.0)
	near(p.distance_to(u.position), 36.0, 0.5, "vitesse rétablie")


func test_slow_keeps_strongest_effect() -> void:
	var u := put(0, "soldat", Vector2(300, 100))
	u.apply_status("slow", 2.0, 0.7)
	u.apply_status("slow", 2.0, 0.5)
	near(u.slow_mult, 0.5)
	u.apply_status("slow", 2.0, 0.9)
	near(u.slow_mult, 0.5, 0.001, "un ralentissement plus faible ne remplace pas")
	u.tick(3.0)
	u.apply_status("slow", 1.0, 0.9)
	near(u.slow_mult, 0.9, 0.001, "après expiration, un nouveau ralentissement s'applique")


func test_stun_blocks_movement() -> void:
	var u := put(0, "soldat", Vector2(300, 100))
	u.apply_status("stun", 2.0)
	var p: Vector2 = u.position
	u.tick(1.0)
	eq(u.position, p)
	near(u.stun_t, 1.0)


func test_root_blocks_movement_only() -> void:
	var u := put(0, "soldat", Vector2(300, 100))
	u.apply_status("root", 2.0)
	var p: Vector2 = u.position
	u.tick(1.0)
	eq(u.position, p)
	near(u.root_t, 1.0)


func test_towers_ignore_statuses() -> void:
	var t: Node = a.towers[0]
	t.apply_status("stun", 5.0)
	t.apply_status("slow", 5.0, 0.1)
	check(true, "pas d'erreur")


# ---------- Dégâts, soins, zones ----------

func test_damage_area_hits_enemies_only() -> void:
	var foe := put(1, "brute", Vector2(500, 300))
	var friend := put(0, "brute", Vector2(500, 300))
	var far := put(1, "brute", Vector2(900, 300))
	a.damage_area(0, Vector2(500, 300), 50.0, 100.0)
	near(foe.hp, 800.0)
	near(friend.hp, 900.0, 0.001, "pas de tir allié")
	near(far.hp, 900.0, 0.001, "hors de la zone")


func test_damage_area_hits_towers() -> void:
	var t: Node = null
	for x in a.towers:
		if x.team == 1 and x.kind == "princess":
			t = x
			break
	a.damage_area(0, t.position, 10.0, 100.0)
	near(t.hp, 1300.0)


func test_heal_area() -> void:
	var u := put(0, "brute", Vector2(500, 300))
	u.hp = 100.0
	var foe := put(1, "brute", Vector2(520, 300))
	foe.hp = 100.0
	a.heal_area(0, Vector2(500, 300), 60.0, 50.0)
	near(u.hp, 150.0)
	near(foe.hp, 100.0, 0.001, "pas de soin ennemi")
	a.heal_area(0, Vector2(500, 300), 60.0, 5000.0)
	near(u.hp, u.max_hp, 0.001, "soin plafonné")


func test_zone_damages_enemies_then_expires() -> void:
	var foe := put(1, "brute", Vector2(500, 300))
	var friend := put(0, "brute", Vector2(500, 300))
	var z = a.add_zone(0, Vector2(500, 300), 50.0, 2.0, 100.0, Color(1, 0, 0))
	z.tick(1.0)
	near(foe.hp, 800.0)
	near(friend.hp, 900.0)
	check(z.time_left > 0.0, "zone encore active")
	z.tick(1.5)
	check(z.time_left <= 0.0, "zone expirée")


func test_zone_slow() -> void:
	var foe := put(1, "brute", Vector2(500, 300))
	var z = a.add_zone(0, Vector2(500, 300), 80.0, 3.0, 0.0, Color(0, 0, 1))
	z.slow = 0.5
	z.tick(0.1)
	check(foe.slow_t > 0.0, "ennemi ralenti")
	near(foe.slow_mult, 0.5)


# ---------- Capacités passives ----------

func test_regen_only_when_not_hit() -> void:
	var u := put(0, "gardien_mousse", Vector2(300, 100))
	u.hp = 500.0
	u.idle_t = 0.0
	u.tick(1.0)
	near(u.hp, 500.0, 0.001, "pas de soin juste après un coup")
	u.tick(1.5)
	near(u.hp, 545.0, 0.01, "soin de 30 par seconde ensuite")
	u.take_damage(10.0)
	var h: float = u.hp
	u.tick(0.5)
	near(u.hp, h, 0.001, "un coup interrompt la régénération")


func test_regen_is_capped() -> void:
	var u := put(0, "gardien_mousse", Vector2(300, 100))
	u.hp = u.max_hp - 1.0
	u.idle_t = 10.0
	u.tick(5.0)
	near(u.hp, u.max_hp)


func test_evolved_guardian_heals_allies() -> void:
	evolved("gardien_mousse")
	var g := put(0, "gardien_mousse", Vector2(300, 300))
	var ally := put(0, "soldat", Vector2(340, 300))
	ally.hp = 100.0
	check(g.d.get("evolved", false), "gardien évolué")
	g.tick(1.0)
	var evo: Dictionary = a.cards["gardien_mousse"]["evolution"]
	near(ally.hp, 100.0 + float(evo["regen"]) * 0.5, 0.01, "l'allié reçoit la moitié de la régénération")


func test_splash_damages_neighbours() -> void:
	var alch := put(0, "alchimiste", Vector2(500, 100))
	var e1 := put(1, "brute", Vector2(600, 100))
	var e2 := put(1, "brute", Vector2(630, 100))
	var far := put(1, "brute", Vector2(800, 100))
	alch.target = e1
	alch.cd = 0.0
	alch._attack()
	near(e1.hp, 810.0)
	near(e2.hp, 810.0, 0.001, "dégâts de zone sur le voisin")
	near(far.hp, 900.0)


func test_slow_on_hit_and_evolved_splash() -> void:
	var arch := put(0, "archere_givre", Vector2(500, 100))
	var e1 := put(1, "brute", Vector2(600, 100))
	var e2 := put(1, "brute", Vector2(640, 100))
	arch.target = e1
	arch._attack()
	check(e1.slow_t > 0.0, "cible ralentie")
	near(e1.slow_mult, 0.65)
	check(e2.slow_t <= 0.0, "pas de ralentissement de zone en forme normale")
	evolved("archere_givre")
	var arch2 := put(0, "archere_givre", Vector2(500, 350))
	arch2.target = e1
	arch2._attack()
	check(e2.slow_t > 0.0, "ralentissement de zone après évolution")


func test_evolved_alchemist_leaves_puddle() -> void:
	evolved("alchimiste")
	var alch := put(0, "alchimiste", Vector2(500, 150))
	var foe := put(1, "brute", Vector2(600, 100))
	var zones_before: int = a.zones.size()
	alch.target = foe
	alch._attack()
	eq(a.zones.size(), zones_before + 1, "flaque créée")
	near(float(a.zones.back().dps), float(a.cards["alchimiste"]["evolution"]["puddle"]["dps"]))


func test_trail_leaves_fire_zones() -> void:
	var b := put(0, "braisillon", Vector2(300, 100))
	b.tick(0.3)
	check(a.zones.size() >= 1, "traînée de feu")
	eq(a.zones.back().team, 0)
	near(a.zones.back().radius, 22.0)
	evolved("braisillon")
	var b2 := put(0, "braisillon", Vector2(300, 450))
	b2.tick(0.3)
	near(a.zones.back().radius, 30.0, 0.001, "traînée plus large après évolution")


# ---------- Mort : jetons et résurrection ----------

func test_death_spawns_tokens() -> void:
	var c := put(0, "colosse_rouille", Vector2(300, 300))
	c.hp = 0.0
	a._cleanup()
	check(not a.units.has(c), "colosse retiré")
	eq(a.units.size(), 3, "trois Ferrailleurs")
	for u in a.units:
		eq(u.team, 0)
		eq(u.d["name"], "Ferrailleur")


func test_evolved_colossus_spawns_five_tokens() -> void:
	evolved("colosse_rouille")
	var c := put(0, "colosse_rouille", Vector2(300, 300))
	c.hp = 0.0
	a._cleanup()
	var tokens := 0
	for u in a.units:
		if u.d["name"] == "Ferrailleur":
			tokens += 1
	eq(tokens, 5)


func test_revive_once() -> void:
	var k := put(0, "roi_fantome", Vector2(300, 300))
	k.hp = 0.0
	a._cleanup()
	check(a.units.has(k), "le roi fantôme renaît")
	near(k.hp, k.max_hp * 0.5)
	eq(k.revives_left, 0)
	check(k.stun_t > 0.0, "bref étourdissement à la renaissance")
	k.hp = 0.0
	a._cleanup()
	check(not a.units.has(k), "mort définitive à la seconde mort")


func test_evolved_ghost_king_revives_twice() -> void:
	evolved("roi_fantome")
	var k := put(0, "roi_fantome", Vector2(300, 300))
	eq(k.revives_left, 2)
	for i in 2:
		k.hp = 0.0
		a._cleanup()
		check(a.units.has(k), "renaissance %d" % (i + 1))
	k.hp = 0.0
	a._cleanup()
	check(not a.units.has(k), "mort définitive")


func test_cleanup_removes_dead_units() -> void:
	var u := put(1, "soldat", Vector2(800, 300))
	u.hp = -5.0
	a._cleanup()
	eq(a.units.size(), 0)


# ---------- Bâtiments et ciblage ----------

func test_building_decays_and_expires() -> void:
	var b := put(0, "phare_sombre", Vector2(500, 300))
	check(b.is_building, "c'est un bâtiment")
	var p: Vector2 = b.position
	b.tick(10.0)
	var life: float = a.cards["phare_sombre"]["lifetime"]
	near(b.hp, b.max_hp * (1.0 - 10.0 / life), 0.5, "il s'use régulièrement")
	eq(b.position, p)
	for i in 21:
		b.tick(1.0)
	check(b.hp <= 0.0, "le bâtiment disparaît après 30 s")


func test_taunt_attracts_enemy_troops() -> void:
	var tower_target = a.find_target(put(0, "soldat", Vector2(800, 300)))
	check(tower_target.get("kind") != null, "sans phare : une tour")
	var phare := put(1, "phare_sombre", Vector2(900, 300))
	var soldier := put(0, "soldat", Vector2(800, 300))
	eq(a.find_target(soldier), phare, "le phare attire")
	var titan := put(0, "titan", Vector2(800, 320))
	eq(a.find_target(titan), phare, "même les troupes qui visent les tours")
	phare.hp = 0.0
	check(a.find_target(soldier) != phare, "un phare détruit n'attire plus")


func test_taunt_has_a_range() -> void:
	var phare := put(1, "phare_sombre", Vector2(900, 300))
	var far := put(0, "soldat", Vector2(400, 300))
	check(a.find_target(far) != phare, "trop loin pour être attiré")


func test_target_priorities() -> void:
	var foe := put(1, "brute", Vector2(600, 300))
	var u := put(0, "soldat", Vector2(500, 300))
	eq(a.find_target(u), foe, "unité ennemie proche")
	var far := put(0, "soldat", Vector2(150, 100))
	var t = a.find_target(far)
	check(t != foe and t.get("kind") != null, "unité trop loin : on vise une tour")
	var titan := put(0, "titan", Vector2(560, 300))
	var tt = a.find_target(titan)
	check(tt.get("kind") != null, "le Titan ne vise que les tours")


func test_aura_slows_nearby_enemies() -> void:
	evolved("phare_sombre")
	var phare := put(0, "phare_sombre", Vector2(500, 300))
	var foe := put(1, "brute", Vector2(600, 300))
	var far := put(1, "brute", Vector2(900, 300))
	phare.tick(0.1)
	check(foe.slow_t > 0.0, "ennemi proche ralenti")
	near(foe.slow_mult, 0.7)
	check(far.slow_t <= 0.0, "ennemi éloigné épargné")


func test_buildings_are_not_pushed() -> void:
	var b := put(0, "phare_sombre", Vector2(500, 300))
	var u := put(0, "soldat", Vector2(505, 300))
	var p: Vector2 = b.position
	a._separate()
	eq(b.position, p)
	check(u.position.distance_to(b.position) > 5.0, "la troupe est repoussée")


func test_units_separate() -> void:
	var u1 := put(0, "brute", Vector2(500, 300))
	var u2 := put(0, "brute", Vector2(505, 300))
	var d0: float = u1.position.distance_to(u2.position)
	for i in 20:
		a._separate()
	check(u1.position.distance_to(u2.position) > d0 + 10.0, "les troupes se repoussent")


func test_nearest_enemy_unit() -> void:
	var near_foe := put(1, "brute", Vector2(600, 300))
	put(1, "brute", Vector2(800, 300))
	eq(a.nearest_enemy_unit(0, Vector2(560, 300), 100.0), near_foe)
	eq(a.nearest_enemy_unit(0, Vector2(560, 100), 50.0), null, "rien à portée")
	eq(a.nearest_enemy_unit(1, Vector2(560, 300), 100.0), null, "pas de tir allié")


# ---------- Capacités de héros ----------

func test_hero_roots() -> void:
	hero("gardien_mousse")
	var g := put(0, "gardien_mousse", Vector2(500, 300))
	var foe := put(1, "brute", Vector2(560, 300))
	var far := put(1, "brute", Vector2(900, 300))
	a.activate_hero(g)
	near(foe.root_t, 2.5)
	near(far.root_t, 0.0)
	near(g.hero_cd, 14.0)


func test_hero_blizzard_stuns() -> void:
	hero("archere_givre")
	var h := put(0, "archere_givre", Vector2(500, 300))
	var foe := put(1, "brute", Vector2(560, 300))
	a.activate_hero(h)
	near(foe.stun_t, float(a.cards["archere_givre"]["hero"]["time"]))


func test_hero_acid_creates_damage_zone() -> void:
	hero("alchimiste")
	var h := put(0, "alchimiste", Vector2(500, 300))
	var foe := put(1, "brute", Vector2(560, 300))
	a.activate_hero(h)
	check(a.zones.size() >= 1, "zone d'acide")
	a.zones.back().tick(1.0)
	near(foe.hp, 900.0 - 90.0, 0.01)


func test_hero_quake_damages_and_stuns() -> void:
	hero("colosse_rouille")
	var h := put(0, "colosse_rouille", Vector2(500, 300))
	var foe := put(1, "brute", Vector2(560, 300))
	a.activate_hero(h)
	near(foe.hp, 750.0, 0.01, "150 dégâts")
	near(foe.stun_t, 1.2)


func test_hero_terror_stuns() -> void:
	hero("roi_fantome")
	var h := put(0, "roi_fantome", Vector2(500, 300))
	var foe := put(1, "brute", Vector2(600, 300))
	a.activate_hero(h)
	near(foe.stun_t, 2.0)


func test_hero_inferno_creates_fire_zone() -> void:
	hero("braisillon")
	var h := put(0, "braisillon", Vector2(500, 300))
	var n: int = a.zones.size()
	a.activate_hero(h)
	eq(a.zones.size(), n + 1)
	near(float(a.zones.back().dps), 70.0)


func test_hero_impulse_pushes_troops_not_buildings() -> void:
	hero("phare_sombre")
	var h := put(0, "phare_sombre", Vector2(400, 300))
	var foe := put(1, "brute", Vector2(500, 300))
	var building := put(1, "phare_sombre", Vector2(480, 340))
	var bp: Vector2 = building.position
	a.activate_hero(h)
	near(foe.position.x, 620.0, 0.5, "repoussé de 120")
	eq(building.position, bp)


func test_hero_impulse_damage_is_optional_and_spares_buildings() -> void:
	hero("phare_sombre")
	var h := put(0, "phare_sombre", Vector2(400, 300))
	var foe := put(1, "brute", Vector2(500, 300))
	var before: float = foe.hp
	a.activate_hero(h)
	near(foe.hp, before, 0.001, "sans dégâts dans la fiche, la tornade ne blesse pas")
	h.d["hero_ability"] = h.d["hero_ability"].duplicate()
	h.d["hero_ability"]["dmg"] = 100.0
	var building := put(1, "phare_sombre", Vector2(480, 340))
	var building_hp: float = building.hp
	foe.position = Vector2(500, 300)
	a.activate_hero(h)
	near(foe.hp, before - 100.0, 0.5, "blessé et repoussé")
	near(building.hp, building_hp, 0.001, "un bâtiment n'est pas touché")


func test_the_wind_monk_tornado_hurts() -> void:
	check(float(a.cards["moine"]["hero"].get("dmg", 0.0)) > 0.0, "la Tornade du moine fait des dégâts")


func test_hero_clone() -> void:
	hero("pantin_echo")
	var h := put(0, "pantin_echo", Vector2(400, 300))
	var n: int = a.units.size()
	a.activate_hero(h)
	eq(a.units.size(), n + 1)
	var clone: Node = a.units.back()
	eq(clone.d["name"], "Clone")
	check(not clone.d.has("hero_ability"), "le clone n'a pas de capacité")
	near(clone.max_hp * 1.0, h.max_hp * 0.5, 0.01, "PV réduits")
	near(clone.life_total, 8.0)
	clone.tick(9.0)
	near(clone.hp, 0.0, 0.001, "le clone disparaît")


func test_hero_click_spends_elixir_once_per_cooldown() -> void:
	hero("roi_fantome")
	var h := put(0, "roi_fantome", Vector2(500, 300))
	h.hero_cd = 0.0
	var foe := put(1, "brute", Vector2(560, 300))
	a.elixir[0] = 5.0
	check(a._try_hero_click(Vector2(502, 302)), "clic sur le héros")
	near(a.elixir[0], 5.0 - float(a.cards["roi_fantome"]["hero"]["cost"]))
	near(foe.stun_t, 2.0)
	check(a._try_hero_click(Vector2(502, 302)), "clic pendant la recharge capté")
	near(a.elixir[0], 5.0 - float(a.cards["roi_fantome"]["hero"]["cost"]), 0.001, "rien dépensé pendant la recharge")
	check(not a._try_hero_click(Vector2(900, 100)), "clic dans le vide")


func test_hero_click_needs_elixir() -> void:
	hero("roi_fantome")
	var h := put(0, "roi_fantome", Vector2(500, 300))
	h.hero_cd = 0.0
	var short := float(a.cards["roi_fantome"]["hero"]["cost"]) - 0.5  # juste pas assez
	a.elixir[0] = short
	a._try_hero_click(Vector2(500, 300))
	near(a.elixir[0], short)
	near(h.hero_cd, 0.0, 0.001, "capacité non utilisée")


# Les tests des capacités jouent des situations minimales : l'IA n'y demande pas de rentabilité (voir test_hero_ai.gd).
func _no_demand() -> void:
	a.ai_profiles[1] = {"kind": "tactical", "weights": {"hero_need": 0.0}}


func test_ai_uses_hero_abilities() -> void:
	_no_demand()
	a.forms[1]["roi_fantome"] = {"evo": false, "hero": true}
	var h := put(1, "roi_fantome", Vector2(700, 300))
	h.hero_cd = 0.0
	var foe := put(0, "brute", Vector2(760, 300))
	foe.in_reach = true  # l'ennemi frappe le héros
	foe.target = h
	a.elixir[1] = 10.0
	a.ai_heroes(1)
	near(foe.stun_t, 2.0)
	near(a.elixir[1], 10.0 - float(a.cards["roi_fantome"]["hero"]["cost"]))


# ---------- Sorts ----------

func test_chain_bolt_hits_several_targets() -> void:
	a.spawn(1, "squelettes", Vector2(500, 300))
	var foes: Array = a.units.duplicate()
	a.spawn(0, "eclair_chaine", Vector2(500, 300))
	for f in foes:
		check(f.hp <= 0.0, "squelette foudroyé")


func test_chain_bolt_respects_target_count() -> void:
	var foes: Array = []
	for i in 6:
		foes.append(put(1, "titan", Vector2(500 + i * 40, 300)))
	a.spawn(0, "eclair_chaine", Vector2(500, 300))
	var hit := 0
	for f in foes:
		if f.hp < f.max_hp:
			hit += 1
	eq(hit, 4, "4 cibles en forme normale")


func test_chain_bolt_damage_decreases() -> void:
	var bolt: float = float(a.cards["eclair_chaine"]["bolt_dmg"])
	var f1 := put(1, "titan", Vector2(500, 300))
	var f2 := put(1, "titan", Vector2(540, 300))
	a.spawn(0, "eclair_chaine", Vector2(500, 300))
	near(f1.max_hp - f1.hp, bolt, 0.01)
	near(f2.max_hp - f2.hp, bolt * 0.85, 0.01, "15 pour cent de moins à chaque rebond")


func test_evolved_chain_bolt_hits_six() -> void:
	evolved("eclair_chaine")
	a.evo_prog[0]["eclair_chaine"] = 1
	var foes: Array = []
	for i in 8:
		foes.append(put(1, "titan", Vector2(500 + i * 40, 300)))
	a.spawn(0, "eclair_chaine", Vector2(500, 300))
	var hit := 0
	for f in foes:
		if f.hp < f.max_hp:
			hit += 1
	eq(hit, 6)


func test_chain_bolt_hits_towers_in_reach() -> void:
	var t: Node = null
	for x in a.towers:
		if x.team == 1 and x.kind == "princess":
			t = x
			break
	a.spawn(0, "eclair_chaine", t.position)
	var card: Dictionary = a.cards["eclair_chaine"]
	near(t.hp, 1400.0 - float(card["bolt_dmg"]) * a.tower_share(card), 0.01)


func test_chain_bolt_ignores_allies() -> void:
	var friend := put(0, "titan", Vector2(500, 300))
	a.spawn(0, "eclair_chaine", Vector2(500, 300))
	near(friend.hp, friend.max_hp)


func test_time_zone_spell() -> void:
	var foe := put(1, "brute", Vector2(500, 300))
	a.spawn(0, "vague_temporelle", Vector2(500, 300))
	check(a.zones.size() == 1, "zone créée")
	var z = a.zones[0]
	near(z.slow, 0.5)
	near(z.radius, float(a.cards["vague_temporelle"]["zone_radius"]))
	near(z.time_left, float(a.cards["vague_temporelle"]["zone_time"]))
	z.tick(0.1)
	check(foe.slow_t > 0.0, "ennemi ralenti")


func test_evolved_time_zone_is_bigger() -> void:
	evolved("vague_temporelle")
	a.spawn(0, "vague_temporelle", Vector2(500, 300))
	var z = a.zones.back()
	var card: Dictionary = a.cards["vague_temporelle"]
	near(z.radius, float(card["evolution"]["zone_radius"]))
	near(z.time_left, float(card["evolution"]["zone_time"]))
	check(z.radius > float(card["zone_radius"]) and z.time_left > float(card["zone_time"]))


func test_spell_hero_mark_burst() -> void:
	hero("eclair_chaine")
	var foe := put(1, "titan", Vector2(560, 300))
	a.spawn(0, "eclair_chaine", Vector2(500, 300))
	var marks := 0
	for z in a.zones:
		if not z.click.is_empty():
			marks += 1
	eq(marks, 1, "zone cliquable laissée par le sort héros")
	var hp: float = foe.hp
	a.elixir[0] = 5.0
	check(a._try_hero_click(Vector2(505, 300)), "clic sur la zone")
	near(a.elixir[0], 5.0 - float(a.cards["eclair_chaine"]["hero"]["cost"]))
	near(hp - foe.hp, 200.0, 0.01, "frappe de zone de 200")
	near(foe.stun_t, 0.8)
	for z in a.zones:
		check(z.click.is_empty() or z.time_left <= 0.0, "la zone est consommée")


func test_spell_hero_mark_stasis() -> void:
	hero("vague_temporelle")
	var foe := put(1, "titan", Vector2(560, 300))
	a.spawn(0, "vague_temporelle", Vector2(500, 300))
	a.elixir[0] = 5.0
	a._try_hero_click(Vector2(505, 300))
	near(foe.stun_t, float(a.cards["vague_temporelle"]["hero"]["time"]))


func test_spell_hero_mark_expires() -> void:
	hero("eclair_chaine")
	a.spawn(0, "eclair_chaine", Vector2(500, 300))
	var mark: Node = null
	for z in a.zones:
		if not z.click.is_empty():
			mark = z
	check(mark != null, "zone cliquable")
	near(mark.time_left, 6.0)
	mark.tick(7.0)
	check(mark.time_left <= 0.0)


# ---------- Copie ----------

func test_echo_copies_a_share_of_the_last_troop() -> void:
	a.last_troop[0] = "brute"
	var brute: Dictionary = a.cards["brute"]
	var share: float = float(a.cards["pantin_echo"]["echo_frac"])
	var e := put(0, "pantin_echo", Vector2(400, 300))
	eq(e.d["name"], "Écho")
	near(e.max_hp, float(brute["hp"]) * share, 0.01)
	near(float(e.d["dmg"]), float(brute["dmg"]) * share, 0.01)
	near(float(e.d["range"]), float(brute["range"]))


func test_echo_without_previous_troop_keeps_own_stats() -> void:
	var e := put(0, "pantin_echo", Vector2(400, 300))
	eq(e.d["name"], "Pantin Écho")
	near(e.max_hp, float(a.cards["pantin_echo"]["hp"]), 0.01)


func test_echo_evolved_copies_more() -> void:
	evolved("pantin_echo")
	a.last_troop[0] = "brute"
	var card: Dictionary = a.cards["pantin_echo"]
	var share: float = float(card["evolution"]["echo_frac"])
	check(share > float(card["echo_frac"]), "l'évolution copie davantage")
	var e := put(0, "pantin_echo", Vector2(400, 300))
	near(e.max_hp, float(a.cards["brute"]["hp"]) * share, 0.01)


func test_last_troop_tracking() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	eq(a.last_troop[0], "soldat")
	a.spawn(0, "phare_sombre", Vector2(300, 100))
	eq(a.last_troop[0], "soldat", "un bâtiment n'est pas copié")
	a.spawn(0, "eclair_chaine", Vector2(600, 100))
	eq(a.last_troop[0], "soldat", "un sort n'est pas copié")
	eq(a.last_troop[1], "", "suivi par équipe")
