extends "res://tests/test_case.gd"
# Correctifs de la revue : troupe occupée sur une tour qui se défend, dégâts des sorts de zone selon le niveau, défilement de la collection.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func _enemy_tower(team_of_attacker: int):
	for t in a.towers:
		if t.team != team_of_attacker and t.kind != "king":
			return t
	return null


# ---------- Troupe attaquée pendant qu'elle frappe une tour ----------

func test_troop_on_a_tower_answers_a_troop_that_hits_it() -> void:
	var tower = _enemy_tower(0)
	a.spawn(0, "soldat", tower.position + Vector2(-60, 0))
	var mine = a.units[0]
	mine.target = tower
	mine.locked = true
	a.spawn(1, "soldat", mine.position + Vector2(30, 0))
	var foe = a.units[1]
	foe.target = mine
	foe._attack()
	eq(mine.target, foe, "elle se défend contre la troupe qui la frappe")


func test_troop_on_a_tower_ignores_troops_that_do_not_hit_it() -> void:
	var tower = _enemy_tower(0)
	a.spawn(0, "soldat", tower.position + Vector2(-60, 0))
	var mine = a.units[0]
	mine.target = tower
	mine.locked = true
	a.spawn(1, "soldat", mine.position + Vector2(40, 0))
	mine.tick(0.1)
	eq(mine.target, tower, "un ennemi qui passe ne la détourne pas de la tour")


func test_troop_locked_on_a_troop_keeps_its_target() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	a.spawn(1, "soldat", Vector2(330, 300))
	a.spawn(1, "soldat", Vector2(300, 340))
	var mine = a.units[0]
	var first = a.units[1]
	var second = a.units[2]
	mine.target = first
	mine.locked = true
	second.target = mine
	second._attack()
	eq(mine.target, first, "elle reste sur sa cible actuelle")


func test_tower_only_cards_still_ignore_troops() -> void:
	var tower = _enemy_tower(0)
	a.spawn(0, "titan", tower.position + Vector2(-70, 0))
	var titan = a.units[0]
	titan.target = tower
	titan.locked = true
	a.spawn(1, "soldat", titan.position + Vector2(40, 0))
	var foe = a.units[1]
	foe.target = titan
	foe._attack()
	eq(titan.target, tower, "le Titan ne vise que les tours")


func test_attacker_from_the_same_team_does_not_change_target() -> void:
	var tower = _enemy_tower(0)
	a.spawn(0, "soldat", tower.position + Vector2(-60, 0))
	a.spawn(0, "soldat", tower.position + Vector2(-60, 40))
	var mine = a.units[0]
	mine.target = tower
	mine.locked = true
	mine.take_damage(10.0, a.units[1])
	eq(mine.target, tower)


func test_dead_or_freed_attacker_is_harmless() -> void:
	var tower = _enemy_tower(0)
	a.spawn(0, "soldat", tower.position + Vector2(-60, 0))
	a.spawn(1, "soldat", Vector2(100, 100))
	var mine = a.units[0]
	mine.target = tower
	mine.locked = true
	var foe = a.units[1]
	foe.hp = 0.0
	mine.take_damage(10.0, foe)
	eq(mine.target, tower, "attaquant mort ignoré")
	mine.take_damage(10.0, null)
	eq(mine.target, tower)


# ---------- Dégâts des sorts de zone selon le niveau ----------

func _zone_damage_at_level(card: String, level: int) -> float:
	for z in a.zones.duplicate():
		z.queue_free()
	a.zones.clear()
	a.levels[0][card] = level
	a.spawn(0, card, Vector2(300, 300))
	var total := 0.0
	for z in a.zones:
		total += z.dps
	return total


func test_zone_spells_scale_with_level() -> void:
	for card in ["pluie_braises", "nuage_toxique", "gel_soudain"]:
		var low := _zone_damage_at_level(card, 1)
		var high := _zone_damage_at_level(card, 10)
		check(low > 0.0, "%s fait des dégâts au niveau 1 : %s" % [card, str(low)])
		check(high > low * 1.5, "%s monte de niveau : %s -> %s" % [card, str(low), str(high)])


func test_heal_zone_scales_with_level() -> void:
	a.levels[0]["source_vie"] = 1
	a.spawn(0, "source_vie", Vector2(300, 300))
	var low: float = a.zones[a.zones.size() - 1].hps
	a.levels[0]["source_vie"] = 10
	a.spawn(0, "source_vie", Vector2(300, 300))
	var high: float = a.zones[a.zones.size() - 1].hps
	check(high > low * 1.5, "soins : %s -> %s" % [str(low), str(high)])


func test_gel_soudain_deals_damage_and_slows() -> void:
	check(float(a.cards["gel_soudain"]["zone_dps"]) > 0.0, "le Gel fait des dégâts")
	a.spawn(1, "titan", Vector2(300, 300))
	var foe = a.units[0]
	var before: float = foe.hp
	a.spawn(0, "gel_soudain", Vector2(300, 300))
	for k in 10:
		for z in a.zones:
			z.tick(0.1)
	check(foe.hp < before, "dégâts")
	check(foe.slow_t > 0.0, "et ralentissement")


func test_vague_temporelle_stays_a_pure_slow() -> void:
	a.spawn(1, "titan", Vector2(300, 300))
	var foe = a.units[0]
	var before: float = foe.hp
	a.spawn(0, "vague_temporelle", Vector2(300, 300))
	for k in 10:
		for z in a.zones:
			z.tick(0.1)
	eq(foe.hp, before, "la Vague Temporelle ne fait pas de dégâts")


# ---------- Défilement de la collection ----------

func test_collection_keeps_its_scroll_position_when_selecting_a_card() -> void:
	Profile._default_profile(true)
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.size = Vector2(1280, 720)
	menu.show_collection()
	for k in 5:
		await host.get_tree().process_frame
	var scroll: ScrollContainer = menu.content.find_child("GridScroll", true, false)
	check(scroll != null, "grille défilante trouvée")
	scroll.scroll_vertical = 300
	menu.selected_id = "soldat"
	menu.show_collection()
	for k in 5:
		await host.get_tree().process_frame
	var scroll2: ScrollContainer = menu.content.find_child("GridScroll", true, false)
	check(scroll2.scroll_vertical >= 250, "la grille reste là où elle était : %d" % scroll2.scroll_vertical)
	host.remove_child(menu)
	menu.free()


# Double-clic : l'écran est reconstruit deux fois de suite avant que la mise en page soit terminée.
func test_collection_keeps_its_scroll_position_after_two_quick_rebuilds() -> void:
	Profile._default_profile(true)
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.size = Vector2(1280, 720)
	menu.show_collection()
	for k in 5:
		await host.get_tree().process_frame
	var scroll: ScrollContainer = menu.content.find_child("GridScroll", true, false)
	scroll.scroll_vertical = 400
	menu.selected_id = "soldat"
	menu.show_collection()
	menu.selected_id = "garde"
	menu.show_collection()
	menu.selected_id = "titan"
	menu.show_collection()
	for k in 15:
		await host.get_tree().process_frame
	var scroll2: ScrollContainer = menu.content.find_child("GridScroll", true, false)
	check(scroll2.scroll_vertical >= 350, "position conservée après trois reconstructions : %d" % scroll2.scroll_vertical)
	scroll2.scroll_vertical = 150
	menu.show_collection()
	for k in 15:
		await host.get_tree().process_frame
	var scroll3: ScrollContainer = menu.content.find_child("GridScroll", true, false)
	check(absi(scroll3.scroll_vertical - 150) <= 5, "une nouvelle position est mémorisée : %d" % scroll3.scroll_vertical)
	host.remove_child(menu)
	menu.free()


func test_other_screens_start_at_the_top() -> void:
	Profile._default_profile(true)
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.show_collection()
	eq(menu._grid_scroll(), 0)
	menu.show_main()
	eq(menu._grid_scroll(), 0, "hors collection : 0")
	host.remove_child(menu)
	menu.free()
