extends "res://tests/test_case.gd"
# Écran des coffres : la liste défile et les boutons restent toujours à l'écran, quel que soit le nombre de coffres.

var menu: Control


func before_each() -> void:
	Profile._default_profile(false)
	menu = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.size = Vector2(1280, 720)


func after_each() -> void:
	host.remove_child(menu)
	menu.free()


func _wait() -> void:
	for k in 5:
		await host.get_tree().process_frame


func _button(text: String) -> Button:
	var stack: Array = [menu.content]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Button and String(n.text).contains(text):
			return n
		stack.append_array(n.get_children())
	return null


func _chests(count: int) -> void:
	Profile.chests = []
	for i in count:
		Profile.chests.append(1 + i % 5)
	menu.show_chests()


func _on_screen(b: Button) -> bool:
	var r := b.get_global_rect()
	return r.position.y >= 0.0 and r.end.y <= 720.0


func test_many_chests_scroll_and_buttons_stay_on_screen() -> void:
	for count in [8, 60, 500]:
		_chests(count)
		await _wait()
		for text in ["Ouvrir le premier coffre", "Retour"]:
			var b := _button(text)
			check(b != null and _on_screen(b), "%d coffres : « %s » à l'écran (%s)" % [count, text, str(b.get_global_rect()) if b != null else "absent"])


func test_the_whole_list_can_be_reached() -> void:
	_chests(500)
	await _wait()
	var scroll: ScrollContainer = menu.content.find_child("ChestScroll", true, false)
	check(scroll != null, "liste défilante")
	eq(scroll.get_child(0).get_child_count(), 500, "tous les coffres sont dans la liste")
	check(scroll.get_v_scroll_bar().max_value > scroll.size.y + 1000.0, "la liste est bien plus haute que la zone visible")
	scroll.scroll_vertical = 100000
	await _wait()
	check(scroll.scroll_vertical > 1000, "on peut descendre jusqu'en bas : %d" % scroll.scroll_vertical)


func test_few_chests_do_not_leave_a_big_empty_area() -> void:
	_chests(3)
	await _wait()
	var scroll: ScrollContainer = menu.content.find_child("ChestScroll", true, false)
	check(scroll.size.y <= 70.0, "une seule ligne : %s" % str(scroll.size.y))
	check(not scroll.get_v_scroll_bar().visible, "pas de barre inutile")


func test_opening_chests_keeps_working() -> void:
	_chests(60)
	await _wait()
	_button("Ouvrir le premier coffre").pressed.emit()
	eq(Profile.chests.size(), 59)
	await _wait()
	check(_on_screen(_button("Continuer")), "bouton Continuer à l'écran")


# Le pire cas : coffre 5 étoiles, cartes neuves et 5 formes débloquées.
func test_biggest_chest_result_fits_on_screen() -> void:
	var draws: Array = []
	var unlocks: Array = []
	for id in ["titan", "brute", "vampire", "archers", "garde"]:
		draws.append({"id": id, "copies": 999999, "new": true})
		unlocks.append({"id": id, "form": "hero"})
	menu.show_chest_result({"stars": 5, "coins": 999999999, "draws": draws, "unlocks": unlocks})
	await _wait()
	var b := _button("Continuer")
	check(b != null and _on_screen(b), "« Continuer » à l'écran : %s" % str(b.get_global_rect()))
	var scroll: ScrollContainer = menu.content.find_child("UnlockScroll", true, false)
	eq(scroll.get_child(0).get_child_count(), 5, "les 5 formes sont listées")
