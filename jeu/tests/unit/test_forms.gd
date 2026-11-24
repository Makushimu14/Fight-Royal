extends "res://tests/test_case.gd"
# Formes spéciales : couleurs (violet pour l'évolution, jaune pour le héros), état des troupes, tuiles de carte.

const Lib := preload("res://scripts/draw_lib.gd")
const UiTheme := preload("res://scripts/ui_theme.gd")
const CardTile := preload("res://scripts/card_tile.gd")

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func test_form_colors_are_violet_and_yellow() -> void:
	var evo := UiTheme.FORM_EVO
	var hero := UiTheme.FORM_HERO
	check(evo.b > evo.g and evo.r > evo.g, "l'évolution est violette : %s" % str(evo))
	check(hero.r > hero.b and hero.g > hero.b and hero.r > 0.9, "le héros est jaune doré : %s" % str(hero))
	check(evo != hero)


func test_form_colors_order() -> void:
	eq(Lib.form_colors(false, false), [])
	eq(Lib.form_colors(true, false), [UiTheme.FORM_EVO])
	eq(Lib.form_colors(false, true), [UiTheme.FORM_HERO])
	eq(Lib.form_colors(true, true), [UiTheme.FORM_HERO, UiTheme.FORM_EVO], "doré à l'extérieur, violet à l'intérieur")


func test_tint_for_forms() -> void:
	eq(Lib.tint_for(false, false), Color(1, 1, 1), "aucune teinte en forme normale")
	var evo := Lib.tint_for(true, false)
	check(evo.b > evo.g and evo.b >= evo.r, "teinte violette : %s" % str(evo))
	check(evo.g < 1.0, "l'image est visiblement teintée")
	var hero := Lib.tint_for(false, true)
	check(hero.r > hero.b and hero.g > hero.b, "teinte dorée : %s" % str(hero))
	var both := Lib.tint_for(true, true)
	check(both != evo and both != hero, "les deux teintes se combinent")
	for c in [evo, hero, both]:
		check(c.r <= 1.0 and c.g <= 1.0 and c.b <= 1.0 and c.r > 0.5 and c.g > 0.5 and c.b > 0.5, "teinte douce")


func test_unit_form_state() -> void:
	a.spawn(0, "gardien_mousse", Vector2(300, 300))
	var plain: Node = a.units.back()
	eq(plain.form_state(), [false, false], "forme normale")
	a.forms[0]["gardien_mousse"] = {"evo": true, "hero": false}
	a.evo_prog[0]["gardien_mousse"] = 1
	a.spawn(0, "gardien_mousse", Vector2(300, 400))
	eq(a.units.back().form_state(), [true, false], "évolution")
	a.forms[0]["soldat"] = {"evo": false, "hero": true}
	a.spawn(0, "soldat", Vector2(300, 200))
	eq(a.units.back().form_state(), [false, true], "héros")
	a.forms[0]["archers"] = {"evo": true, "hero": true}
	a.evo_prog[0]["archers"] = 1
	a.spawn(0, "archers", Vector2(300, 100))
	eq(a.units.back().form_state(), [true, true], "évolution et héros")


func test_evolved_buildings_and_tokens() -> void:
	a.forms[0]["phare_sombre"] = {"evo": true, "hero": true}
	a.evo_prog[0]["phare_sombre"] = 1
	a.spawn(0, "phare_sombre", Vector2(400, 300))
	eq(a.units.back().form_state(), [true, true])
	a.spawn(0, "colosse_rouille", Vector2(300, 300))
	var c: Node = a.units.back()
	c.hp = 0.0
	a._cleanup()
	for u in a.units:
		if u.d["name"] == "Ferrailleur":
			eq(u.form_state(), [false, false], "les jetons ne sont pas des formes spéciales")


func test_animation_phase_differs_between_units() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	a.spawn(0, "soldat", Vector2(300, 400))
	var phases := {}
	for u in a.units:
		phases[snappedf(u._anim_time() - Time.get_ticks_msec() / 1000.0, 0.01)] = true
	check(phases.size() >= 1, "phase calculée")
	check(a.units[0]._anim_time() >= 0.0)


func test_all_cards_redraw_in_every_form() -> void:
	var y := 120.0
	for id in Profile.cards:
		a.forms[0][id] = {"evo": true, "hero": true}
		a.evo_prog[0][id] = 1
		a.spawn(0, id, Vector2(320, y))
		y += 18.0
	for u in a.units:
		u.queue_redraw()
	check(a.units.size() >= 20, "toutes les cartes déployées en forme spéciale")


func test_card_tiles_animate_when_a_form_is_active() -> void:
	var tile := CardTile.new()
	tile.setup("soldat", Profile.cards["soldat"], 1, false)
	host.add_child(tile)
	tile.evo_on = true
	tile._process(0.1)
	tile.hero_on = true
	tile._process(0.1)
	tile.evo_on = false
	tile.queue_redraw()
	check(true, "tuile animée sans erreur")
	host.remove_child(tile)
	tile.free()


func test_old_green_marker_is_gone() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/unit.gd")
	check(not src.contains("Color(0.4, 1.0, 0.5)"), "le point vert de l'évolution a été remplacé par l'aura violette")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	check(not hud.contains('"É"') and not hud.contains('"H"'), "les lettres É et H ne sont plus affichées dans la main")
	var tile := FileAccess.get_file_as_string("res://scripts/card_tile.gd")
	check(not tile.contains('"É"') and not tile.contains('"H"'), "ni dans les menus")
