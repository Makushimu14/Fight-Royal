extends "res://tests/test_case.gd"
# Animations procédurales : pose des sprites, état d'animation des troupes, effets visuels.

const Anim := preload("res://scripts/anim.gd")


func test_rest_pose_is_almost_neutral() -> void:
	var p := Anim.pose(0.0, 0.0, 0.0, 5.0, Vector2.RIGHT)
	near(p["scale"].x, 1.0, 0.03)
	near(p["scale"].y, 1.0, 0.03)
	near(p["offset"].length(), 0.0, 0.001)


func test_walking_bobs_up() -> void:
	var highest := 0.0
	for k in 40:
		var p := Anim.pose(1.0, k * 0.02, 0.0, 5.0, Vector2.RIGHT)
		highest = minf(highest, p["offset"].y)
		check(p["offset"].y <= 0.001, "le rebond ne va jamais sous les pieds")
	check(highest < -2.0, "le personnage décolle en marchant : %s" % str(highest))


func test_attack_lunges_toward_the_target() -> void:
	var p := Anim.pose(0.0, 0.0, 1.0, 5.0, Vector2.LEFT)
	check(p["offset"].x < -4.0, "élan vers la gauche")
	check(p["scale"].x > 1.05 and p["scale"].y < 0.95, "écrasement au coup")
	var back := Anim.pose(0.0, 0.0, 0.0, 5.0, Vector2.LEFT)
	near(back["offset"].x, 0.0, 0.001, "retour à la position de repos")


func test_spawn_grows_from_the_ground() -> void:
	var start := Anim.pose(0.0, 0.0, 0.0, 0.0, Vector2.RIGHT)
	check(start["scale"].x < 0.1, "minuscule à l'apparition")
	var mid := Anim.pose(0.0, 0.0, 0.0, Anim.SPAWN_TIME * 0.5, Vector2.RIGHT)
	check(mid["scale"].x > start["scale"].x and mid["scale"].x < 1.3)
	var done := Anim.pose(0.0, 0.0, 0.0, Anim.SPAWN_TIME + 0.1, Vector2.RIGHT)
	near(done["scale"].x, 1.0, 0.03)


func test_ease_out_back_overshoots_then_settles() -> void:
	near(Anim.ease_out_back(0.0), 0.0, 0.001)
	near(Anim.ease_out_back(1.0), 1.0, 0.001)
	var peak := 0.0
	for k in 101:
		peak = maxf(peak, Anim.ease_out_back(k / 100.0))
	check(peak > 1.02 and peak < 1.2, "léger rebond : %s" % str(peak))


func test_pose_scale_is_always_positive() -> void:
	for age in [0.0, 0.05, 0.2, 1.0]:
		for atk in [0.0, 0.5, 1.0]:
			var p := Anim.pose(1.0, 0.7, atk, age, Vector2.UP)
			check(p["scale"].x > 0.0 and p["scale"].y > 0.0, "échelle positive")


func test_unit_age_and_attack_animation_progress() -> void:
	var arena := new_arena()
	arena.spawn(0, "garde", Vector2(300, 360))
	var u = arena.units[0]
	eq(u.age, 0.0)
	u.tick(0.1)
	near(u.age, 0.1, 0.001, "l'âge avance")
	free_arena(arena)


func test_walking_unit_has_movement_amount() -> void:
	var arena := new_arena()
	arena.spawn(0, "garde", Vector2(200, 360))
	var u = arena.units[0]
	for k in 20:
		u.tick(0.05)
	check(u.move_amt > 0.5, "la troupe en marche s'anime : %s" % str(u.move_amt))
	free_arena(arena)


func test_burst_and_ghost_effects_expire() -> void:
	var arena := new_arena()
	arena.fx.burst(Vector2(100, 100), Color.WHITE, 8, 40.0, 0.3)
	eq(arena.fx.items.size(), 8, "8 particules")
	arena.fx.ghost(Vector2.ZERO, Art_tex(), Rect2(-10, -20, 20, 20), Vector2(0, 5))
	eq(arena.fx.items.size(), 9)
	arena.fx._process(1.0)
	eq(arena.fx.items.size(), 0, "tout disparaît")
	free_arena(arena)


func Art_tex() -> Texture2D:
	return load("res://art/ui/icon.png")


func test_death_leaves_a_ghost_and_debris() -> void:
	var arena := new_arena()
	arena.spawn(0, "garde", Vector2(300, 360))
	var u = arena.units[0]
	u.hp = 0.0
	arena.fx.items.clear()
	arena._cleanup()
	var ghosts := 0
	var dots := 0
	for it in arena.fx.items:
		if it["k"] == "ghost":
			ghosts += 1
		if it["k"] == "dot":
			dots += 1
	eq(ghosts, 1, "une silhouette qui s'efface")
	check(dots >= 4, "des débris : %d" % dots)
	free_arena(arena)


func test_tower_fall_makes_a_big_burst() -> void:
	var arena := new_arena()
	var t = arena.towers[0]
	for tw in arena.towers:
		if tw.kind != "king" and tw.team == 1:
			t = tw
			break
	t.hp = 0.0
	arena.fx.items.clear()
	arena._check_towers()
	var dots := 0
	for it in arena.fx.items:
		if it["k"] == "dot":
			dots += 1
	check(dots >= 30, "gerbe de débris à la chute d'une tour : %d" % dots)
	free_arena(arena)


func test_menu_screens_fade_in() -> void:
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.show_settings()
	eq(menu.content.modulate.a, 0.0, "l'écran démarre transparent")
	host.remove_child(menu)
	menu.free()


# Sélectionner une carte rafraîchit la collection : l'écran ne doit pas clignoter (pas de nouveau fondu).
func test_collection_refresh_does_not_fade_again() -> void:
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.show_collection()
	eq(menu.content.modulate.a, 0.0, "fondu à l'arrivée sur l'écran")
	menu.content.modulate.a = 1.0
	menu.selected_id = "soldat"
	menu.show_collection()
	eq(menu.content.modulate.a, 1.0, "pas de nouveau fondu quand on sélectionne une carte")
	menu.show_settings()
	eq(menu.content.modulate.a, 0.0, "fondu quand on change d'écran")
	host.remove_child(menu)
	menu.free()
