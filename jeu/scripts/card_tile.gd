extends Control
# Tuile de carte cliquable pour les écrans de menu.

signal pressed

const Lib := preload("res://scripts/draw_lib.gd")
const UiTheme := preload("res://scripts/ui_theme.gd")

var id := ""
var data := {}
var level := 1
var selected := false
var in_deck := false
var evo_on := false
var hero_on := false
var compact := false


func setup(card_id: String, card_data: Dictionary, lvl: int, small: bool = false) -> void:
	id = card_id
	data = card_data
	level = lvl
	compact = small
	custom_minimum_size = Vector2(84, 104) if small else Vector2(110, 134)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed.emit()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var font := ThemeDB.fallback_font
	draw_rect(r, Color(0.15, 0.17, 0.27))
	draw_rect(r.grow(-3.0), Color(data["color"]).darkened(0.35))
	draw_set_transform(Vector2(size.x / 2.0, size.y * 0.42))
	Lib.draw_card_art(self, data, minf(size.x, size.y) * 0.24)
	draw_set_transform(Vector2.ZERO)
	var nsize := 12 if String(data["name"]).length() > 10 else 14
	if compact:
		nsize = 11
	draw_string_outline(font, Vector2(0, size.y - 20), data["name"], HORIZONTAL_ALIGNMENT_CENTER, size.x, nsize, 3, Color(0, 0, 0, 0.8))
	draw_string(font, Vector2(0, size.y - 20), data["name"], HORIZONTAL_ALIGNMENT_CENTER, size.x, nsize, Color(1, 1, 1))
	draw_string(font, Vector2(0, size.y - 6), "Niv " + Profile.fmt(level), HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, Color(1, 0.9, 0.5))
	draw_circle(Vector2(14, 14), 13, Color(0.8, 0.25, 0.9))
	draw_string(font, Vector2(1, 20), str(data["cost"]), HORIZONTAL_ALIGNMENT_CENTER, 26, 17, Color(1, 1, 1))
	if evo_on:
		draw_rect(Rect2(size.x - 24, 4, 20, 17), Color(0.3, 0.85, 0.4))
		draw_string(font, Vector2(size.x - 24, 18), "É", HORIZONTAL_ALIGNMENT_CENTER, 20, 14, Color(0, 0, 0))
	if hero_on:
		draw_rect(Rect2(size.x - 24, 24, 20, 17), Color(1.0, 0.8, 0.2))
		draw_string(font, Vector2(size.x - 24, 38), "H", HORIZONTAL_ALIGNMENT_CENTER, 20, 14, Color(0, 0, 0))
	if in_deck and not compact:
		draw_string(font, Vector2(4, size.y - 36), "DECK", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.6, 0.9, 1.0))
	var rc := UiTheme.rarity_color(String(data.get("rarity", "commune")))
	draw_rect(r, Color(1, 0.95, 0.4) if selected else rc, false, 4.0 if selected else 3.0)
	# pastille de rareté en bas à droite
	draw_circle(Vector2(size.x - 11, size.y - 11), 5.0, rc)
	draw_arc(Vector2(size.x - 11, size.y - 11), 5.0, 0, TAU, 12, Color(0, 0, 0, 0.6), 1.5)
