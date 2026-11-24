extends "res://tests/test_case.gd"
# Barre de progression des exemplaires sur chaque carte du menu des decks.

const CardTile := preload("res://scripts/card_tile.gd")


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1


func _all_tiles(root: Node) -> Array:
	var out: Array = []
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is CardTile:
			out.append(n)
		stack.append_array(n.get_children())
	return out


func test_every_tile_of_the_collection_has_a_progress_bar() -> void:
	Profile.grant_dev_pack()
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.show_collection()
	var tiles := _all_tiles(menu.content)
	check(tiles.size() >= Profile.owned.size(), "grille et deck : %d tuiles" % tiles.size())
	for t in tiles:
		check(t.copies >= 0, "barre d'exemplaires : " + t.id)
		eq(t.copies, int(Profile.owned[t.id]["copies"]), "exemplaires : " + t.id)
		eq(t.need, Profile.upgrade_copies_needed(Profile.level_of(t.id)), "exemplaires requis : " + t.id)
	host.remove_child(menu)
	menu.free()


func test_tile_without_copies_has_no_bar() -> void:
	var t := CardTile.new()
	t.setup("soldat", Profile.cards["soldat"], 1)
	eq(t.copies, -1)
	host.add_child(t)
	t.size = Vector2(110, 144)
	t._draw_copies_bar()  # ne doit rien faire ni échouer
	host.remove_child(t)
	t.free()


func test_tiles_are_tall_enough_for_the_bar() -> void:
	var big := CardTile.new()
	big.setup("soldat", Profile.cards["soldat"], 1)
	var small := CardTile.new()
	small.setup("soldat", Profile.cards["soldat"], 1, true)
	check(big.custom_minimum_size.y >= 140.0 and small.custom_minimum_size.y >= 110.0)
	big.free()
	small.free()
