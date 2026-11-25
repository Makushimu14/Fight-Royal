extends Node
# Affichage du jeu (autoload « Display ») : plein écran (par défaut, à la résolution de l'écran, par exemple 1920×1080),
# grande fenêtre ou petite fenêtre. Touche F11 : basculer entre plein écran et fenêtre.
# Le jeu est dessiné sur une base de 1280×720 mise à l'échelle (étirement « canvas_items ») : textes et formes restent nets.
# Choix sauvegardé dans user://display.json.

const MODES := ["fullscreen", "window_large", "window_small"]
const LABELS := ["Plein écran", "Grande fenêtre (jusqu'à 1920×1080)", "Petite fenêtre (1280×720)"]
const SIZES := {"window_large": Vector2i(1920, 1080), "window_small": Vector2i(1280, 720)}
const TITLE_BAR := 40  # place gardée pour la barre de titre de la fenêtre

var mode := "fullscreen"
var save_path := "user://display.json"
var enabled := true  # faux sans fenêtre (tests) ou pendant les captures : on ne touche pas à la fenêtre
var _last_window := "window_large"


func _ready() -> void:
	enabled = should_control_window(DisplayServer.get_name(), OS.get_cmdline_user_args(), OS.get_cmdline_args())
	load_settings()
	apply()


static func should_control_window(server: String, user_args: PackedStringArray, engine_args: PackedStringArray) -> bool:
	if server == "headless":
		return false
	for a in user_args:
		if a.begins_with("--shot") or a == "--autotest":
			return false
	return not engine_args.has("--resolution")


# Taille d'une fenêtre : celle voulue si elle tient dans la zone libre de l'écran, sinon la plus grande en 16:9 qui y tient.
static func window_size_for(kind: String, usable: Vector2i) -> Vector2i:
	var wanted: Vector2i = SIZES.get(kind, SIZES["window_small"])
	var room := Vector2(usable.x, usable.y - TITLE_BAR)
	var factor := minf(1.0, minf(room.x / wanted.x, room.y / wanted.y))
	var width := int(floor(wanted.x * factor / 16.0)) * 16
	return Vector2i(width, width * 9 / 16)


func apply() -> void:
	if not enabled:
		return
	if mode == "fullscreen":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var usable := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var size := window_size_for(mode, usable.size)
	DisplayServer.window_set_size(size)
	DisplayServer.window_set_position(usable.position + (usable.size - size) / 2 + Vector2i(0, TITLE_BAR / 2))


func set_mode(new_mode: String) -> void:
	if not MODES.has(new_mode):
		return
	if new_mode != "fullscreen":
		_last_window = new_mode
	mode = new_mode
	apply()
	save_settings()


# F11 : du plein écran à la dernière fenêtre utilisée, et inversement.
func toggle_fullscreen() -> void:
	set_mode(_last_window if mode == "fullscreen" else "fullscreen")


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		toggle_fullscreen()
		get_viewport().set_input_as_handled()


func save_settings() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"mode": mode, "last_window": _last_window}))


func load_settings() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var json := JSON.new()
	var parsed: Variant = json.data if json.parse(FileAccess.get_file_as_string(save_path)) == OK else null
	if not parsed is Dictionary:
		return
	var saved := String(parsed.get("mode", mode))
	if MODES.has(saved):
		mode = saved
	var window := String(parsed.get("last_window", _last_window))
	if SIZES.has(window):
		_last_window = window
