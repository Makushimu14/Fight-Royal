extends "res://tests/test_case.gd"
# Écran de collection : onglets des decks et panneau de détail (première visite trop large).

var menu: Control


func before_each() -> void:
	Profile._default_profile(false)
	Profile.match_mode = "training"
	menu = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)


func after_each() -> void:
	if menu != null and is_instance_valid(menu):
		host.remove_child(menu)
		menu.free()


func all_nodes(root: Node) -> Array:
	var out: Array = [root]
	for c in root.get_children():
		out.append_array(all_nodes(c))
	return out


func button_with(text: String) -> Button:
	for n in all_nodes(menu.content):
		if n is Button and not n is OptionButton and String(n.text).contains(text):
			return n
	return null


func labels_text() -> String:
	var s := ""
	for n in all_nodes(menu.content):
		if n is Label or n is Button:
			s += n.text + "\n"
	return s


func test_collection_shows_five_deck_tabs() -> void:
	menu.show_collection()
	for i in 5:
		check(button_with("Deck %d" % (i + 1)) != null, "onglet du deck %d" % (i + 1))
	check(button_with("Deck 1  (8/8)") != null, "taille du deck 1")
	check(button_with("Deck 2  (0/8)") != null, "deck 2 vide")
	eq(button_with("Deck 1").theme_type_variation, "PrimaryButton", "le deck actif est en or")
	check(String(button_with("Deck 2").theme_type_variation) != "PrimaryButton", "les autres sont bleus")


func test_clicking_a_deck_tab_switches_the_deck() -> void:
	menu.show_collection()
	button_with("Deck 3").pressed.emit()
	eq(Profile.active_deck, 2)
	check(labels_text().contains("Deck 3 (0/8)"), "titre du deck actif")
	eq(button_with("Deck 3").theme_type_variation, "PrimaryButton")
	menu.selected_id = "soldat"
	menu.show_collection()
	button_with("Ajouter au deck").pressed.emit()
	check(Profile.in_deck("soldat"), "la carte va dans le deck 3")
	button_with("Deck 1").pressed.emit()
	check(Profile.in_deck("soldat"), "le deck 1 contient aussi la Sentinelle")
	eq(Profile.deck_size_of(2), 1)
	eq(Profile.deck_size_of(0), 8)


func test_incomplete_active_deck_message_names_the_deck() -> void:
	Profile.select_deck(1)
	menu.show_main()
	button_with("Entraînement").pressed.emit()
	var t := labels_text()
	check(t.contains("Deck 2") and t.contains("8 cartes"), "message : " + t)


func test_first_visit_detail_text_wraps_and_stays_narrow() -> void:
	menu.selected_id = ""
	menu.show_collection()
	var found: Label = null
	for n in all_nodes(menu.content):
		if n is Label and String(n.text).begins_with("Sélectionne une carte"):
			found = n
	check(found != null, "message de première visite")
	check(found.autowrap_mode != TextServer.AUTOWRAP_OFF, "retour à la ligne actif")
	check(found.custom_minimum_size.x <= 380.0 and found.custom_minimum_size.x > 100.0, "largeur bornée : %s" % str(found.custom_minimum_size.x))


func test_detail_panel_does_not_grow_with_its_text() -> void:
	menu.selected_id = ""
	menu.show_collection()
	var panel: PanelContainer = null
	for n in all_nodes(menu.content):
		if n is PanelContainer and n.custom_minimum_size.x == 380.0:
			panel = n
	check(panel != null, "panneau de détail de 380 pixels")
	eq(panel.size_flags_horizontal, Control.SIZE_SHRINK_END, "il ne s'étire pas")
	for lbl in all_nodes(panel):
		if lbl is Label:
			check(lbl.autowrap_mode != TextServer.AUTOWRAP_OFF or lbl.text.length() < 40, "étiquette longue sans retour à la ligne : " + lbl.text)


func test_selected_card_detail_labels_wrap() -> void:
	menu.selected_id = "soldat"
	menu.show_collection()
	var wrapped := 0
	for n in all_nodes(menu.content):
		if n is Label and n.autowrap_mode != TextServer.AUTOWRAP_OFF:
			wrapped += 1
			check(n.custom_minimum_size.x <= 380.0, "largeur bornée : " + n.text)
	check(wrapped >= 3, "plusieurs étiquettes à retour à la ligne : %d" % wrapped)


func line_edit() -> LineEdit:
	for n in all_nodes(menu.content):
		if n is LineEdit:
			return n
	return null


func copy_target() -> OptionButton:
	for n in all_nodes(menu.content):
		if n is OptionButton:
			return n
	return null


func test_rename_the_active_deck_from_the_collection() -> void:
	menu.show_collection()
	var e := line_edit()
	check(e != null, "champ de nom")
	eq(e.text, "Deck 1")
	eq(e.max_length, 14)
	e.text = "Attaque"
	button_with("Renommer").pressed.emit()
	eq(Profile.deck_name(0), "Attaque")
	check(button_with("Attaque  (8/8)") != null, "l'onglet porte le nouveau nom")
	e = line_edit()
	e.text = "Défense"
	e.text_submitted.emit("Défense")
	eq(Profile.deck_name(0), "Défense", "validation par la touche Entrée")


func test_copy_the_active_deck_to_another() -> void:
	menu.show_collection()
	var t := copy_target()
	eq(t.item_count, 4, "les 4 autres decks")
	t.select(1)
	button_with("Copier").pressed.emit()
	eq(Profile.deck_size_of(2), 8, "copié dans le deck 3")
	eq(Profile.deck_size_of(1), 0)
	check(button_with("Deck 3  (8/8)") != null)


func test_copy_targets_exclude_the_active_deck() -> void:
	Profile.select_deck(2)
	menu.show_collection()
	var t := copy_target()
	for i in t.item_count:
		check(t.get_item_text(i) != "Deck 3", "le deck actif n'est pas une destination")
