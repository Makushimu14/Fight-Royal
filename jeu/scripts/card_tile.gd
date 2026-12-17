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
var copies := -1  # exemplaires possédés ; -1 = pas de barre de progression
var need := 1  # exemplaires nécessaires pour la prochaine amélioration


func setup(card_id: String, card_data: Dictionary, lvl: int, small: bool = false) -> void:
	id = card_id
	data = card_data
	level = lvl
	compact = small
	custom_minimum_size = Vector2(84, 114) if small else Vector2(110, 144)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _process(_delta: float) -> void:
	if evo_on or hero_on:
		queue_redraw()  # aura animée


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed.emit()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var font := ThemeDB.fallback_font
	draw_rect(r, Color(0.15, 0.17, 0.27))
	var t := Time.get_ticks_msec() / 1000.0
	var pulse := 0.5 + 0.5 * sin(t * 4.0)
	draw_rect(r.grow(-3.0), Color(data["color"]).darkened(0.35))
	# fond teinté : violet (évolution), jaune (héros), diagonale pour les deux
	if evo_on and hero_on:
		draw_colored_polygon(PackedVector2Array([Vector2(3, 3), Vector2(size.x - 3, 3), Vector2(3, size.y - 3)]), Color(UiTheme.FORM_EVO, 0.4))
		draw_colored_polygon(PackedVector2Array([Vector2(size.x - 3, 3), Vector2(size.x - 3, size.y - 3), Vector2(3, size.y - 3)]), Color(UiTheme.FORM_HERO, 0.38))
	elif evo_on:
		draw_rect(r.grow(-3.0), Color(UiTheme.FORM_EVO, 0.4))
	elif hero_on:
		draw_rect(r.grow(-3.0), Color(UiTheme.FORM_HERO, 0.38))
	draw_set_transform(Vector2(size.x / 2.0, size.y * 0.42))
	Lib.draw_card_art(self, data, minf(size.x, size.y) * 0.24, evo_on, hero_on, t)
	draw_set_transform(Vector2.ZERO)
	if evo_on or hero_on:
		Lib.draw_sparkles(self, Vector2(size.x / 2.0, size.y * 0.55), minf(size.x, size.y) * 0.22, evo_on, hero_on, t, level)
	var shown := tr(String(data["name"]))
	var nsize := 12 if shown.length() > 10 else 14
	if compact:
		nsize = 11
	while nsize > 8 and font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, nsize).x > size.x - 4.0:
		nsize -= 1  # un nom plus long (anglais) rétrécit au lieu d'être coupé
	draw_string_outline(font, Vector2(0, size.y - 33), shown, HORIZONTAL_ALIGNMENT_CENTER, size.x, nsize, 3, Color(0, 0, 0, 0.8))
	draw_string(font, Vector2(0, size.y - 33), shown, HORIZONTAL_ALIGNMENT_CENTER, size.x, nsize, Color(1, 1, 1))
	draw_string(font, Vector2(0, size.y - 20), tr("Niv %s") % Profile.fmt(level), HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, Color(1, 0.9, 0.5))
	_draw_copies_bar()
	draw_circle(Vector2(14, 14), 13, Color(0.8, 0.25, 0.9))
	draw_string(font, Vector2(1, 20), str(data["cost"]), HORIZONTAL_ALIGNMENT_CENTER, 26, 17, Color(1, 1, 1))
	var gem_r := 8.0 if compact else 10.0
	var icon_y := 14.0
	if evo_on:
		Lib.draw_gem(self, Vector2(size.x - 14, icon_y), gem_r, true)
		icon_y += gem_r * 2.3
	if hero_on:
		Lib.draw_star(self, Vector2(size.x - 14, icon_y), gem_r)
	if in_deck and not compact:
		draw_string(font, Vector2(4, size.y - 46), "DECK", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.6, 0.9, 1.0))
	var rc := UiTheme.rarity_color(String(data.get("rarity", "commune")))
	if evo_on or hero_on:
		var glow: Color = UiTheme.FORM_HERO if hero_on and not evo_on else UiTheme.FORM_EVO
		draw_rect(r.grow(-1.0), Color(glow, 0.5 + 0.3 * pulse), false, 5.0)
	draw_rect(r, Color(1, 0.95, 0.4) if selected else rc, false, 4.0 if selected else 3.0)
	# pastille de rareté en bas à droite
	draw_circle(Vector2(size.x - 11, size.y - 11), 5.0, rc)
	draw_arc(Vector2(size.x - 11, size.y - 11), 5.0, 0, TAU, 12, Color(0, 0, 0, 0.6), 1.5)


# Barre de progression des exemplaires vers la prochaine amélioration (verte quand l'amélioration est possible).
func _draw_copies_bar() -> void:
	if copies < 0:
		return
	var ready := copies >= need
	var bar := Rect2(6.0, size.y - 16.0, size.x - 12.0, 10.0)
	draw_rect(bar, Color(0.05, 0.06, 0.12, 0.9))
	var frac := clampf(float(copies) / float(maxi(need, 1)), 0.0, 1.0)
	var fill := Color(0.3, 0.85, 0.4) if ready else Color(0.35, 0.6, 1.0)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), fill)
	draw_rect(bar, Color(0, 0, 0, 0.8), false, 1.0)
	var txt := "%s/%s" % [Profile.fmt(copies), Profile.fmt(need)]
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(bar.position.x, bar.position.y + 8.5), txt, HORIZONTAL_ALIGNMENT_CENTER, bar.size.x, 9, 3, Color(0, 0, 0, 0.9))
	draw_string(font, Vector2(bar.position.x, bar.position.y + 8.5), txt, HORIZONTAL_ALIGNMENT_CENTER, bar.size.x, 9, Color(1, 1, 1))
