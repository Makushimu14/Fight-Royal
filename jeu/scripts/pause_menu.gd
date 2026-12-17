extends CanvasLayer
# Menu pause d'un match : bouton « Pause » en haut à gauche, puis Reprendre / volumes / Abandonner.
# Le jeu est figé tant que main.state vaut "paused" (voir main.pause_game).

const UiTheme := preload("res://scripts/ui_theme.gd")

var main
var button: Button
var panel_root: Control
var confirm_label: Label
var forfeit_button: Button
var _confirming := false


func _ready() -> void:
	layer = 50
	button = Button.new()
	button.text = tr("Pause")
	button.theme = UiTheme.make_theme()
	button.position = Vector2(14, 6)
	button.custom_minimum_size = Vector2(80, 36)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(func():
		Sfx.play("click")
		main.pause_game())
	add_child(button)
	panel_root = Control.new()
	panel_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_root.theme = UiTheme.make_theme()
	panel_root.visible = false
	add_child(panel_root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_root.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)
	var title := Label.new()
	title.text = tr("Pause")
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", UiTheme.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title)
	var resume := _button(tr("Reprendre"), func(): main.resume_game(), true)
	resume.name = "Reprendre"
	vb.add_child(resume)
	vb.add_child(UiTheme.volume_row(tr("Musique"), Sfx.music_volume, func(v: float): Sfx.set_music_volume(v), false))
	vb.add_child(UiTheme.volume_row(tr("Effets sonores"), Sfx.sfx_volume, func(v: float): Sfx.set_sfx_volume(v), true))
	confirm_label = Label.new()
	confirm_label.add_theme_font_size_override("font_size", 18)
	confirm_label.add_theme_color_override("font_color", Color(1.0, 0.6, 0.55))
	confirm_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	confirm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	confirm_label.custom_minimum_size = Vector2(420, 0)
	confirm_label.visible = false
	vb.add_child(confirm_label)
	forfeit_button = _button(tr("Abandonner"), _on_forfeit, false)
	forfeit_button.name = "Abandonner"
	vb.add_child(forfeit_button)


func _button(text: String, cb: Callable, primary: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(420, 48)
	b.add_theme_font_size_override("font_size", 22 if primary else 20)
	if primary:
		b.theme_type_variation = "PrimaryButton"
	b.pressed.connect(func(): Sfx.play("click"))
	b.pressed.connect(cb)
	return b


# Abandonner demande une confirmation (deuxième appui), car c'est définitif.
func _on_forfeit() -> void:
	if not _confirming:
		_confirming = true
		confirm_label.text = tr("L'abandon compte comme une défaite%s. Appuie encore pour confirmer.") % (tr(" (Elo perdu)") if main.ranked else "")
		confirm_label.visible = true
		forfeit_button.text = tr("Confirmer l'abandon")
		return
	main.forfeit()


func open() -> void:
	_confirming = false
	confirm_label.visible = false
	forfeit_button.text = tr("Abandonner")
	panel_root.visible = true
	button.visible = false


func close() -> void:
	panel_root.visible = false
	button.visible = true
	_confirming = false


func is_open() -> bool:
	return panel_root != null and panel_root.visible
