extends "res://tests/test_case.gd"
# Tri des cartes de la collection : par élixir, par nom ou par niveau, dans les deux sens.

var menu: Control


func before_each() -> void:
	Profile._default_profile(true)
	menu = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.size = Vector2(1280, 720)


func after_each() -> void:
	host.remove_child(menu)
	menu.free()


func _shown() -> Array:
	return menu._collection["grid"].get_children().map(func(t): return t.id)


func _costs() -> Array:
	return _shown().map(func(id): return int(Profile.cards[id]["cost"]))


func _names() -> Array:
	return _shown().map(func(id): return Profile.sort_name(Profile.cards[id]["name"]))


func _levels() -> Array:
	return _shown().map(func(id): return Profile.level_of(id))


func _is_ordered(values: Array, descending: bool) -> bool:
	for i in range(1, values.size()):
		if (values[i] > values[i - 1]) if descending else (values[i] < values[i - 1]):
			return false
	return true


func _choose(key: String) -> void:
	var choice: OptionButton = menu._collection["sort"]
	var i: int = Profile.CARD_SORTS.find(key)
	choice.select(i)
	choice.item_selected.emit(i)


func test_default_sort_is_by_elixir() -> void:
	menu.show_collection()
	eq(Profile.collection_sort, "cost")
	check(_is_ordered(_costs(), false), "coût croissant")
	eq(_shown().size(), Profile.owned.size(), "toutes les cartes sont là")


func test_sort_by_name_ignores_accents_and_case() -> void:
	menu.show_collection()
	_choose("name")
	check(_is_ordered(_names(), false), "ordre alphabétique")
	var shown := _shown()
	check(shown.find("epouvantail") < shown.find("frondeur"), "« Épouvantail » est rangé à la lettre E")
	check(shown.find("duelliste") < shown.find("epouvantail"))


func test_sort_by_level_shows_the_highest_first() -> void:
	var i := 0
	for id in Profile.owned:
		Profile.owned[id]["level"] = 1 + i % 7
		i += 1
	menu.show_collection()
	_choose("level")
	check(Profile.collection_sort_desc, "décroissant par défaut")
	check(_is_ordered(_levels(), true), "du plus haut niveau au plus bas")
	eq(_levels()[0], 7)


func test_direction_button_reverses_the_order() -> void:
	menu.show_collection()
	menu._collection["direction"].pressed.emit()
	check(_is_ordered(_costs(), true), "coût décroissant")
	eq(menu._collection["direction"].text, "▼ Décroissant")
	menu._collection["direction"].pressed.emit()
	check(_is_ordered(_costs(), false))
	eq(menu._collection["direction"].text, "▲ Croissant")


func test_ties_are_broken_by_cost_then_name() -> void:
	menu.show_collection()
	_choose("level")  # toutes les cartes sont au niveau 1
	check(_is_ordered(_costs(), false), "à niveau égal : coût croissant")
	var shown := _shown()
	for k in range(1, shown.size()):
		var a: Dictionary = Profile.cards[shown[k - 1]]
		var b: Dictionary = Profile.cards[shown[k]]
		if a["cost"] == b["cost"]:
			check(Profile.sort_name(a["name"]) < Profile.sort_name(b["name"]), "puis nom : %s, %s" % [a["name"], b["name"]])


func test_sorting_reorders_the_same_tiles_and_goes_back_to_the_top() -> void:
	menu.show_collection()
	for k in 5:
		await host.get_tree().process_frame
	var grid: Node = menu._collection["grid"]
	var tile = grid.get_children().filter(func(t): return t.id == "titan")[0]
	grid.get_parent().scroll_vertical = 500
	_choose("name")
	check(tile.get_parent() == grid, "la tuile est conservée")
	for k in 3:
		await host.get_tree().process_frame
	eq(grid.get_parent().scroll_vertical, 0, "la liste repart du début")


func test_selecting_a_card_keeps_the_chosen_order() -> void:
	menu.show_collection()
	_choose("name")
	var before := _shown()
	menu.selected_id = before[10]
	menu.show_collection()
	eq(_shown(), before)


func test_level_up_moves_the_card_when_sorted_by_level() -> void:
	menu.show_collection()
	_choose("level")
	Profile.owned["titan"]["level"] = 50
	menu.show_collection()
	eq(_shown()[0], "titan")


func test_sort_is_saved_with_the_profile() -> void:
	menu.show_collection()
	_choose("name")
	menu._collection["direction"].pressed.emit()
	Profile.collection_sort = "cost"
	Profile.collection_sort_desc = false
	Profile.load_profile()
	eq(Profile.collection_sort, "name")
	check(Profile.collection_sort_desc)
	menu.show_main()
	menu.show_collection()
	eq(menu._collection["sort"].selected, 1, "le choix est affiché à la réouverture")


func test_old_or_invalid_saves_fall_back_to_elixir() -> void:
	Profile.collection_sort = "bidon"
	Profile.save_profile()
	Profile.load_profile()
	eq(Profile.collection_sort, "cost")
	Profile.set_collection_sort("inconnu")
	eq(Profile.collection_sort, "cost")
