extends "res://tests/test_case.gd"
# Affichage : plein écran (1920×1080 sur un écran de cette taille), fenêtres, touche F11, réglage sauvegardé, images nettes.

const DisplayScript := preload("res://scripts/display.gd")
const Art := preload("res://scripts/art.gd")

var _saved_path: String
var _saved_mode: String


func before_each() -> void:
	_saved_path = Display.save_path
	_saved_mode = Display.mode
	Display.save_path = "user://test_display.json"
	DirAccess.remove_absolute(Display.save_path)
	Display.mode = "fullscreen"
	Display._last_window = "window_large"


func after_each() -> void:
	Display.embedded = false
	DirAccess.remove_absolute(Display.save_path)
	Display.save_path = _saved_path
	Display.mode = _saved_mode


func test_the_game_starts_in_fullscreen() -> void:
	var fresh := DisplayScript.new()
	eq(fresh.mode, "fullscreen")
	fresh.free()


func test_tests_and_captures_never_touch_the_window() -> void:
	check(not Display.enabled, "pas de fenêtre pendant les tests")
	check(not DisplayScript.should_control_window("headless", PackedStringArray(), PackedStringArray()))
	check(not DisplayScript.should_control_window("windows", PackedStringArray(["--shot=a.png"]), PackedStringArray()))
	check(not DisplayScript.should_control_window("windows", PackedStringArray(["--autotest"]), PackedStringArray()))
	check(not DisplayScript.should_control_window("windows", PackedStringArray(), PackedStringArray(["--resolution", "800x600"])))
	check(DisplayScript.should_control_window("windows", PackedStringArray(), PackedStringArray()), "en jeu normal : oui")


func test_large_window_is_1920x1080_when_the_screen_allows_it() -> void:
	eq(DisplayScript.window_size_for("window_large", Vector2i(2560, 1400)), Vector2i(1920, 1080))


func test_large_window_shrinks_to_fit_a_1080p_screen_and_stays_16_9() -> void:
	var size := DisplayScript.window_size_for("window_large", Vector2i(1920, 1032))
	check(size.x <= 1920 and size.y <= 1032 - 40, "tient à l'écran avec sa barre de titre : %s" % str(size))
	check(size.x >= 1700, "aussi grande que possible : %s" % str(size))
	near(float(size.x) / float(size.y), 16.0 / 9.0, 0.002)


func test_small_window_is_1280x720() -> void:
	eq(DisplayScript.window_size_for("window_small", Vector2i(1920, 1032)), Vector2i(1280, 720))


func test_f11_goes_back_and_forth_to_the_last_window() -> void:
	Display.toggle_fullscreen()
	eq(Display.mode, "window_large")
	Display.toggle_fullscreen()
	eq(Display.mode, "fullscreen")
	Display.set_mode("window_small")
	Display.toggle_fullscreen()
	eq(Display.mode, "fullscreen")
	Display.toggle_fullscreen()
	eq(Display.mode, "window_small", "la petite fenêtre est retrouvée")


func test_f11_key_is_handled() -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_F11
	key.pressed = true
	Display._input(key)
	eq(Display.mode, "window_large")


func test_choice_is_saved_and_reloaded() -> void:
	Display.set_mode("window_small")
	Display.mode = "fullscreen"
	Display.load_settings()
	eq(Display.mode, "window_small")


func test_invalid_choices_are_ignored() -> void:
	Display.set_mode("n'importe quoi")
	eq(Display.mode, "fullscreen")
	var f := FileAccess.open(Display.save_path, FileAccess.WRITE)
	f.store_string("pas du json {{")
	f.close()
	Display.load_settings()
	eq(Display.mode, "fullscreen")


func test_settings_screen_offers_the_three_modes() -> void:
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.show_settings()
	var choice: OptionButton = menu.content.find_child("DisplayChoice", true, false)
	check(choice != null, "choix de l'affichage")
	eq(choice.item_count, 3)
	eq(choice.selected, 0, "plein écran affiché")
	choice.item_selected.emit(2)
	eq(Display.mode, "window_small")
	host.remove_child(menu)
	menu.free()


func test_design_scales_cleanly_to_1080p() -> void:
	eq(ProjectSettings.get_setting("display/window/stretch/mode"), "canvas_items", "textes et formes redessinés à la vraie résolution")
	near(1920.0 / float(ProjectSettings.get_setting("display/window/size/viewport_width")), 1.5, 0.001)
	near(1080.0 / float(ProjectSettings.get_setting("display/window/size/viewport_height")), 1.5, 0.001)


# Les grandes images couvrent leur taille à l'écran en 1080p (1,5 fois la base) sans être agrandies.
func test_large_images_are_sharp_at_1080p() -> void:
	var menu_bg: Texture2D = load("res://art/ui/menu_bg.png")
	check(menu_bg.get_width() >= 1920 and menu_bg.get_height() >= 1080, "fond du menu : %d x %d" % [menu_bg.get_width(), menu_bg.get_height()])
	check(Art.arena_texture().get_width() >= int(1080 * 1.5), "arène")
	var king: Texture2D = Art.tower_texture("king", 0)
	check(king.get_width() >= int(Art.tower_rect(32.0).size.x * 1.5), "tour du roi : %d px" % king.get_width())


# Lancé depuis l'éditeur, le jeu est intégré à sa fenêtre : Godot refuse de le redimensionner. Le jeu doit le dire.
func test_settings_explain_why_nothing_changes_inside_the_editor() -> void:
	Display.embedded = true
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.show_settings()
	var note: Label = menu.content.find_child("EmbeddedNote", true, false)
	check(note != null, "avertissement affiché")
	check(note.text.contains("Embed Game on Next Play") and note.autowrap_mode != TextServer.AUTOWRAP_OFF)
	Display.embedded = false
	menu.show_settings()
	check(menu.content.find_child("EmbeddedNote", true, false) == null, "pas d'avertissement hors de l'éditeur")
	host.remove_child(menu)
	menu.free()


func test_f11_inside_the_editor_shows_the_explanation_once() -> void:
	Display.embedded = true
	var key := InputEventKey.new()
	key.keycode = KEY_F11
	key.pressed = true
	Display._input(key)
	var first = Display._note
	check(first != null and is_instance_valid(first), "message affiché")
	Display._input(key)
	check(Display._note == first, "un seul message à la fois")
	first.queue_free()
	Display._note = null
	eq(Display.mode, "fullscreen", "le choix reste mémorisé pour les lancements normaux")
