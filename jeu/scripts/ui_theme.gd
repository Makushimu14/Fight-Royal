extends RefCounted
# Thème d'interface de Fight Royal : boutons, panneaux, couleurs et couleurs de rareté des cartes.

const NAVY := Color(0.06, 0.09, 0.18)
const BLUE := Color(0.16, 0.32, 0.62)
const BLUE_LIGHT := Color(0.55, 0.75, 1.0)
const GOLD := Color(1.0, 0.82, 0.25)
const GOLD_DARK := Color(0.55, 0.38, 0.05)
const TEXT := Color(1, 1, 1)
const TEXT_DIM := Color(0.78, 0.84, 0.95)

# Formes spéciales : violet pour l'évolution, jaune doré pour le héros.
const FORM_EVO := Color(0.72, 0.38, 1.0)
const FORM_HERO := Color(1.0, 0.82, 0.2)

const RARITY_COLORS := {
	"commune": Color(0.72, 0.78, 0.9),
	"rare": Color(1.0, 0.62, 0.2),
	"épique": Color(0.75, 0.42, 1.0),
	"légendaire": Color(1.0, 0.86, 0.22),
}


static func rarity_color(rarity: String) -> Color:
	return RARITY_COLORS.get(rarity, RARITY_COLORS["commune"])


static func box(bg: Color, border: Color, radius: int = 10, border_w: int = 2, shadow: bool = true, margin: float = 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin * 0.6
	s.content_margin_bottom = margin * 0.6
	if shadow:
		s.shadow_color = Color(0, 0, 0, 0.35)
		s.shadow_size = 5
		s.shadow_offset = Vector2(0, 3)
	return s


static func _button_styles(t: Theme, type: String, bg: Color, border: Color, font: Color) -> void:
	t.set_stylebox("normal", type, box(bg, border, 12, 3, true, 16.0))
	t.set_stylebox("hover", type, box(bg.lightened(0.18), border.lightened(0.2), 12, 3, true, 16.0))
	t.set_stylebox("pressed", type, box(bg.darkened(0.2), border, 12, 3, false, 16.0))
	t.set_stylebox("disabled", type, box(Color(0.25, 0.28, 0.36, 0.85), Color(0.4, 0.44, 0.55), 12, 3, false, 16.0))
	t.set_stylebox("focus", type, box(Color(0, 0, 0, 0), GOLD, 12, 2, false, 16.0))
	t.set_color("font_color", type, font)
	t.set_color("font_hover_color", type, font)
	t.set_color("font_pressed_color", type, font)
	t.set_color("font_disabled_color", type, Color(0.6, 0.64, 0.74))
	t.set_color("font_focus_color", type, font)


static func make_theme() -> Theme:
	var t := Theme.new()
	t.set_default_font_size(18)
	# Boutons : bleu par défaut, or pour l'action principale
	_button_styles(t, "Button", BLUE, BLUE_LIGHT, TEXT)
	t.set_type_variation("PrimaryButton", "Button")
	_button_styles(t, "PrimaryButton", Color(0.97, 0.74, 0.16), GOLD_DARK, Color(0.2, 0.12, 0.02))
	_button_styles(t, "OptionButton", BLUE, BLUE_LIGHT, TEXT)
	t.set_color("font_color", "CheckButton", TEXT)
	t.set_color("font_hover_color", "CheckButton", GOLD)
	t.set_color("font_pressed_color", "CheckButton", TEXT)
	t.set_color("font_disabled_color", "CheckButton", Color(0.55, 0.6, 0.7))
	# Panneaux
	t.set_stylebox("panel", "PanelContainer", box(Color(NAVY.r, NAVY.g, NAVY.b, 0.9), Color(0.85, 0.7, 0.25, 0.95), 16, 2, true, 16.0))
	t.set_type_variation("PillPanel", "PanelContainer")
	t.set_stylebox("panel", "PillPanel", box(Color(0.04, 0.07, 0.15, 0.85), BLUE_LIGHT, 18, 2, true, 12.0))
	t.set_type_variation("TilePanel", "PanelContainer")
	t.set_stylebox("panel", "TilePanel", box(Color(0.1, 0.14, 0.26, 0.9), Color(0.4, 0.5, 0.75), 10, 2, false, 6.0))
	t.set_stylebox("panel", "PopupPanel", box(NAVY, GOLD, 10, 2, true, 8.0))
	t.set_stylebox("panel", "PopupMenu", box(NAVY, GOLD, 8, 2, true, 6.0))
	# Textes lisibles sur les fonds illustrés
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_outline_color", "Label", Color(0.02, 0.04, 0.1, 0.85))
	t.set_constant("outline_size", "Label", 3)
	# Barres de défilement
	t.set_stylebox("scroll", "VScrollBar", box(Color(0, 0, 0, 0.3), Color(0, 0, 0, 0), 6, 0, false, 2.0))
	t.set_stylebox("grabber", "VScrollBar", box(BLUE_LIGHT, BLUE_LIGHT, 6, 0, false, 4.0))
	t.set_stylebox("grabber_highlight", "VScrollBar", box(GOLD, GOLD, 6, 0, false, 4.0))
	t.set_stylebox("grabber_pressed", "VScrollBar", box(GOLD, GOLD, 6, 0, false, 4.0))
	return t


# Ligne « titre — curseur — pourcentage » réglant un volume (menu Réglages et menu pause).
static func volume_row(title: String, value: float, on_change: Callable, test_sound: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var name := Label.new()
	name.text = title
	name.add_theme_font_size_override("font_size", 22)
	name.custom_minimum_size = Vector2(190, 0)
	row.add_child(name)
	var slider := HSlider.new()
	slider.name = "Curseur"
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(280, 32)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(slider)
	var pct := Label.new()
	pct.text = "%d %%" % int(round(value * 100.0))
	pct.add_theme_font_size_override("font_size", 20)
	pct.custom_minimum_size = Vector2(60, 0)
	row.add_child(pct)
	slider.value_changed.connect(func(v: float):
		pct.text = "%d %%" % int(round(v * 100.0))
		on_change.call(v))
	if test_sound:
		slider.drag_ended.connect(func(_changed: bool): Sfx.play("deploy"))
	return row
