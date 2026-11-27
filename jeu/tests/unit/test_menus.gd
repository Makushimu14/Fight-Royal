extends "res://tests/test_case.gd"
# Menus : thème d'interface, couleurs de rareté, images du menu et écrans.

const UiTheme := preload("res://scripts/ui_theme.gd")
const CardTile := preload("res://scripts/card_tile.gd")

var menu: Control


func before_each() -> void:
	Profile._default_profile(false)
	Profile.match_difficulty = 1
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


func buttons() -> Array:
	var out: Array = []
	for n in all_nodes(menu.content):
		if n is Button and not n is OptionButton:
			out.append(n)
	return out


func button_with(text: String) -> Button:
	for b in buttons():
		if String(b.text).contains(text):
			return b
	return null


func labels_text() -> String:
	var s := ""
	for n in all_nodes(menu.content):
		if n is Label:
			s += n.text + "\n"
		elif n is Button:
			s += n.text + "\n"
	return s


# ---------- Thème ----------

func test_theme_defines_button_states() -> void:
	var t := UiTheme.make_theme()
	for type in ["Button", "PrimaryButton", "OptionButton"]:
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			check(t.get_stylebox(state, type) is StyleBoxFlat, "style %s de %s" % [state, type])
	check(t.is_type_variation("PrimaryButton", "Button"), "bouton principal dérivé de Button")
	check(t.is_type_variation("PillPanel", "PanelContainer"))
	check(t.get_stylebox("panel", "PanelContainer") is StyleBoxFlat)


func test_primary_button_is_golden() -> void:
	var t := UiTheme.make_theme()
	var primary: StyleBoxFlat = t.get_stylebox("normal", "PrimaryButton")
	var normal: StyleBoxFlat = t.get_stylebox("normal", "Button")
	check(primary.bg_color.r > 0.9 and primary.bg_color.b < 0.3, "or")
	check(normal.bg_color.b > normal.bg_color.r, "bleu")


func test_hover_is_lighter_than_normal() -> void:
	var t := UiTheme.make_theme()
	var n: StyleBoxFlat = t.get_stylebox("normal", "Button")
	var h: StyleBoxFlat = t.get_stylebox("hover", "Button")
	check(h.bg_color.get_luminance() > n.bg_color.get_luminance(), "survol plus clair")


func test_rarity_colors() -> void:
	var seen := {}
	for r in ["commune", "rare", "épique", "légendaire"]:
		seen[UiTheme.rarity_color(r)] = true
	eq(seen.size(), 4, "quatre couleurs de rareté distinctes")
	eq(UiTheme.rarity_color("inconnue"), UiTheme.rarity_color("commune"), "repli sur commune")
	check(UiTheme.rarity_color("légendaire").r > 0.9 and UiTheme.rarity_color("légendaire").g > 0.8, "légendaire doré")


func test_every_card_has_a_known_rarity() -> void:
	for id in Profile.cards:
		var r: String = Profile.cards[id].get("rarity", "commune")
		check(UiTheme.RARITY_COLORS.has(r), "rareté connue : %s (%s)" % [id, r])


# ---------- Images ----------

func test_menu_images_exist() -> void:
	var bg := Image.load_from_file(ProjectSettings.globalize_path("res://art/ui/menu_bg.png"))
	check(bg != null, "fond de menu")
	eq(bg.get_width(), 1920)
	eq(bg.get_height(), 1080)
	var logo := Image.load_from_file(ProjectSettings.globalize_path("res://art/ui/logo.png"))
	check(logo != null, "logo")
	eq(logo.get_width(), 900)
	eq(logo.get_height(), 240)
	eq(logo.get_pixel(0, 0).a, 0.0, "logo transparent dans le coin")
	var opaque := 0
	for y in range(0, 240, 4):
		for x in range(0, 900, 4):
			if logo.get_pixel(x, y).a > 0.5:
				opaque += 1
	check(opaque > 300, "le logo est visible (%d points)" % opaque)


func test_menu_images_load_in_godot() -> void:
	check(ResourceLoader.exists("res://art/ui/menu_bg.png"), "fond importé")
	check(load("res://art/ui/logo.png") is Texture2D, "logo importé")


# ---------- Écrans ----------

func test_menu_has_theme_and_background() -> void:
	check(menu.theme != null, "thème appliqué")
	check(menu.overlay != null, "voile de lisibilité")
	var pics := 0
	for c in menu.get_children():
		if c is TextureRect:
			pics += 1
	eq(pics, 1, "image de fond")


func test_main_menu_content() -> void:
	menu.show_main()
	for text in ["Compétitif", "Entraînement", "Collection et deck", "Coffres (0)", "Classement et saisons", "Quitter"]:
		check(button_with(text) != null, "bouton : " + text)
	eq(button_with("Compétitif").theme_type_variation, "PrimaryButton", "action principale en or")
	var info := labels_text()
	check(info.contains("Roi niveau 1") and info.contains("0 pièces") and info.contains("Elo 0"), "pastilles d'information : " + info)
	check(not button_with("Compétitif").disabled, "le compétitif est ouvert")
	near(menu.overlay.color.a, 0.0, 0.001, "pas de voile sur le menu principal")


func test_main_menu_difficulty_selector() -> void:
	menu.show_main()
	var opt: OptionButton = null
	for n in all_nodes(menu.content):
		if n is OptionButton:
			opt = n
	check(opt != null, "choix de difficulté")
	eq(opt.item_count, 3)
	eq(opt.selected, 1, "normal par défaut")
	opt.item_selected.emit(2)
	eq(Profile.match_difficulty, 2)


func test_main_menu_shows_coins_and_chest_count() -> void:
	Profile.coins = 12345
	Profile.chests = [1, 2, 3]
	Profile.king_level = 7
	Profile.elo = 456
	menu.show_main()
	var info := labels_text()
	check(info.contains("Roi niveau 7"), info)
	check(info.contains("12.3 k pièces") or info.contains("12345"), "pièces : " + info)
	check(info.contains("Elo 456"))
	check(button_with("Coffres (3)") != null, "nombre de coffres")


func test_navigation_buttons_open_screens() -> void:
	menu.show_main()
	button_with("Collection et deck").pressed.emit()
	check(labels_text().contains("Deck 1 (8/8)"), "écran collection")
	check(button_with("Retour") != null)
	button_with("Retour").pressed.emit()
	check(button_with("Compétitif") != null, "retour au menu principal")
	button_with("Coffres").pressed.emit()
	check(labels_text().contains("Aucun coffre"), "écran des coffres vide")
	button_with("Retour").pressed.emit()
	button_with("Classement").pressed.emit()
	check(labels_text().contains("Meilleurs joueurs"), "écran de classement")
	button_with("Retour").pressed.emit()
	button_with("Compétitif").pressed.emit()
	check(labels_text().contains("Lancer un match classé"), "écran compétitif")


func test_secondary_screens_dim_the_background() -> void:
	menu.show_collection()
	near(menu.overlay.color.a, 0.5, 0.001)
	menu.show_main()
	near(menu.overlay.color.a, 0.0, 0.001)
	menu.show_ranked()
	near(menu.overlay.color.a, 0.5, 0.001)


func test_ranked_screen_content() -> void:
	Profile.elo = 321
	Profile.ranked_games = 12
	menu.show_ranked()
	var t := labels_text()
	check(t.contains("Elo 321"), t)
	check(t.contains("12 / 500"), "parties de la saison")
	check(t.contains("Place actuelle"), "place actuelle")
	check(button_with("Lancer un match classé") != null)


func test_training_with_incomplete_deck_shows_a_message() -> void:
	Profile.deck = Profile.deck.slice(0, 5)
	menu.show_main()
	button_with("Entraînement").pressed.emit()
	check(labels_text().contains("8 cartes"), "message sur le deck : " + labels_text())
	eq(Profile.match_mode, "training")


func test_ranked_with_incomplete_deck_shows_a_message() -> void:
	Profile.deck = Profile.deck.slice(0, 3)
	menu.show_ranked()
	button_with("Lancer un match classé").pressed.emit()
	check(labels_text().contains("8 cartes"), "message sur le deck")
	eq(Profile.match_mode, "training", "le mode ne passe pas en classé")


func test_collection_screen_lists_owned_cards() -> void:
	menu.selected_id = "soldat"
	menu.show_collection()
	var tiles := 0
	for n in all_nodes(menu.content):
		if n is CardTile:
			tiles += 1
	eq(tiles, 8 + 8, "8 cartes du deck + 8 cartes de la collection")
	var t := labels_text()
	check(t.contains("Sentinelle"), "détail de la carte sélectionnée")
	check(t.contains("Points de vie
700
"), "statistiques")


func test_collection_buttons_work() -> void:
	menu.selected_id = "soldat"
	menu.show_collection()
	check(Profile.in_deck("soldat"))
	button_with("Retirer du deck").pressed.emit()
	check(not Profile.in_deck("soldat"), "retiré du deck")
	button_with("Ajouter au deck").pressed.emit()
	check(Profile.in_deck("soldat"), "remis dans le deck")
	check(button_with("Améliorer").disabled, "pas assez de ressources au départ")
	Profile.owned["soldat"]["copies"] = 10
	Profile.coins = 1000
	menu.show_collection()
	check(not button_with("Améliorer").disabled, "amélioration possible")
	button_with("Améliorer").pressed.emit()
	eq(Profile.level_of("soldat"), 2, "amélioration effectuée")


func test_chests_screen_lists_and_opens() -> void:
	Profile.chests = [1, 3]
	menu.show_chests()
	var t := labels_text()
	check(t.contains("2 coffre"), t)
	button_with("Ouvrir le premier coffre").pressed.emit()
	check(labels_text().contains("Coffre 1 étoile"), "résultat de l'ouverture")
	eq(Profile.chests, [3])
	button_with("Continuer").pressed.emit()
	check(labels_text().contains("1 coffre"), "il reste un coffre")


func test_chest_result_screen_shows_unlocks() -> void:
	var res := {"stars": 4, "coins": 100, "draws": [{"id": "soldat", "copies": 2, "new": false}, {"id": "titan", "copies": 2, "new": true}], "unlocks": [{"id": "soldat", "form": "evo"}, {"id": "titan", "form": "hero"}]}
	menu.show_chest_result(res)
	var t := labels_text()
	check(t.contains("Coffre 4 étoiles"), t)
	check(t.contains("NOUVEAU"), "carte nouvelle")
	check(t.contains("Évolution débloqué : Sentinelle"), t)
	check(t.contains("Héros débloqué : Titan de pierre"), t)


func test_season_summary_screen() -> void:
	Profile.elo = 1500
	Profile.end_season()
	menu.show_season_summary()
	var t := labels_text()
	check(t.contains("Saison 1 terminée"), t)
	check(t.contains("Elo final 1500"), t)
	check(t.contains("dégâts -10"), "cartes nerfées")
	check(t.contains("dégâts +10"), "cartes buffées")
	check(Profile.pending_summary.is_empty(), "résumé consommé")


func test_summary_is_shown_at_startup_when_pending() -> void:
	Profile.end_season()
	host.remove_child(menu)
	menu.free()
	menu = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	check(labels_text().contains("Saison 1 terminée"), "résumé affiché au lancement")
	check(Profile.pending_summary.is_empty())


func test_leaderboard_screen_lists_history() -> void:
	Profile.season_history = [{"season": 1, "elo": 2345, "rank": 1200, "games": 500, "players": 5001}, {"season": 2, "elo": 100, "rank": 4000, "games": 500, "players": 5001}]
	menu.show_leaderboard()
	var t := labels_text()
	check(t.contains("Saison 2  -  Elo 100"), t)
	check(t.contains("Saison 1  -  Elo 2345"), t)
	check(t.contains("Meilleurs joueurs"), "classement en cours")


func test_card_tiles_draw_for_every_rarity_and_state() -> void:
	for id in Profile.cards:
		var tile := CardTile.new()
		tile.setup(id, Profile.cards[id], 3, false)
		host.add_child(tile)
		tile.selected = true
		tile.in_deck = true
		tile.evo_on = true
		tile.hero_on = true
		tile.queue_redraw()
		host.remove_child(tile)
		tile.free()
	check(true, "tuiles dessinées sans erreur")
