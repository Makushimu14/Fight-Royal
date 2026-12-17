extends Control
# Menu principal et écran « Collection et deck ».

const CardStats := preload("res://scripts/card_stats.gd")
const CardTile := preload("res://scripts/card_tile.gd")
const Opponents := preload("res://scripts/opponents.gd")
const UiTheme := preload("res://scripts/ui_theme.gd")
const League := preload("res://scripts/league.gd")
const DIFFS := ["Facile", "Normal", "Difficile"]
const HERO_NAMES := {
	"roots": "Racines", "blizzard": "Blizzard", "acid": "Fiole d'acide", "quake": "Séisme",
	"terror": "Terreur", "inferno": "Embrasement", "impulse": "Impulsion", "clone": "Réplique",
	"burst": "Frappe de zone", "stasis": "Stase", "heal_burst": "Soin de zone",
}

var selected_id := ""
var stats_form := "normal"  # onglet des statistiques ; gardé d'une carte à l'autre pour comparer
var _screen := ""
var _collection := {}  # éléments permanents de l'écran de collection (voir _build_collection)
var content: Control
var overlay: ColorRect
var message := ""


func _ready() -> void:
	Sfx.play_music("menu")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.make_theme()
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.11, 0.17)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var bg_tex = load("res://art/ui/menu_bg.png") if ResourceLoader.exists("res://art/ui/menu_bg.png") else null
	if bg_tex != null:
		var pic := TextureRect.new()
		pic.texture = bg_tex
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(pic)
	overlay = ColorRect.new()
	overlay.color = Color(0.03, 0.05, 0.12, 0.5)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	content = Control.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(content)
	# Profil temporaire pour les captures d'écran (--tmpprofile) : le vrai profil n'est pas touché.
	if "--tmpprofile" in OS.get_cmdline_user_args():
		Profile.save_path = "user://tmp_profile.json"
		Profile._default_profile("--devprofile" in OS.get_cmdline_user_args())
		Profile.elo = 2345
		Profile.ranked_games = 500
		Profile.end_season()
		Profile.ranked_games = 250
		Profile.elo = 900
	if Profile.load_notice != "":
		message = Profile.load_notice
		Profile.load_notice = ""
	show_main()
	if not Profile.pending_summary.is_empty():
		show_season_summary()
	# Aides de test : --collection, --select=id, --tab=normal|evo|hero, --shot=chemin
	var args := OS.get_cmdline_user_args()
	var shot := ""
	for a in args:
		if a.begins_with("--select="):
			selected_id = a.substr(9)
		if a.begins_with("--tab="):
			stats_form = a.substr(6)
		if a.begins_with("--shot="):
			shot = a.substr(7)
	if "--main" in args:
		show_main()
	if "--collection" in args:
		show_collection()
	if "--ranked" in args:
		show_ranked()
	if "--leaderboard" in args:
		show_leaderboard()
	if "--settings" in args:
		show_settings()
	if "--chests" in args:
		for i in 5:
			Profile.chests.append(Profile.roll_chest_stars())
		show_chests()
	if "--chestres" in args:
		Profile.chests = [5]
		show_chest_result(Profile.open_chest())
	if shot != "":
		for i in 8:
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(shot)
		get_tree().quit()


# `screen` : nom de l'écran affiché. Le fondu d'entrée n'a lieu que quand on change d'écran, pas quand l'écran se met à jour
# lui-même (sélection d'une carte, changement d'onglet de deck...) : sinon l'écran clignote à chaque clic.
func _clear(dim: float = 0.5, screen: String = "") -> void:
	overlay.color.a = dim
	if screen == "" or screen != _screen:
		content.modulate.a = 0.0
		create_tween().tween_property(content, "modulate:a", 1.0, 0.18)
	_screen = screen
	for c in content.get_children():
		content.remove_child(c)
		c.queue_free()


func _label(text: String, size: int, col: Color = Color(1, 1, 1), align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


# Étiquette qui passe à la ligne et ne dépasse jamais `width` : indispensable dans le panneau de détail,
# sinon un long texte élargit le panneau et écrase la grille de cartes.
func _wrapped(text: String, size: int, col: Color = Color(1, 1, 1), width: float = 340.0) -> Label:
	var l := _label(text, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	return l


func _button(text: String, cb: Callable, width: float = 360.0, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 48)
	b.add_theme_font_size_override("font_size", 22 if primary else 20)
	if primary:
		b.theme_type_variation = "PrimaryButton"
	b.pressed.connect(func(): Sfx.play("click"))
	b.pressed.connect(cb)
	return b


# Écran centré : panneau sombre au milieu de l'écran ; renvoie la colonne où ajouter les éléments.
func _center_panel(separation: int = 14) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", separation)
	panel.add_child(vb)
	return vb


# Petite pastille d'information (niveau du roi, pièces, Elo).
func _pill(text: String, col: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.theme_type_variation = "PillPanel"
	p.add_child(_label(text, 20, col))
	return p


# ---------- Menu principal ----------

func show_main() -> void:
	_clear(0.0)
	# Pastilles d'information en haut à gauche
	var bar := HBoxContainer.new()
	bar.position = Vector2(24, 20)
	bar.add_theme_constant_override("separation", 10)
	bar.add_child(_pill(tr("Roi niveau %s") % Profile.fmt(Profile.king_level), Color(1.0, 0.9, 0.5)))
	bar.add_child(_pill(tr("%s pièces") % Profile.fmt(Profile.coins), Color(1.0, 0.82, 0.25)))
	bar.add_child(_pill("Elo %d" % Profile.elo, Color(0.6, 0.85, 1.0)))
	content.add_child(bar)
	# Logo
	if ResourceLoader.exists("res://art/ui/logo.png"):
		var logo := TextureRect.new()
		logo.texture = load("res://art/ui/logo.png")
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.position = Vector2(340, 40)
		logo.size = Vector2(600, 160)
		content.add_child(logo)
	else:
		var title := _label("FIGHT ROYAL", 64, UiTheme.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		title.position = Vector2(340, 60)
		title.size = Vector2(600, 100)
		content.add_child(title)
	# Boutons
	var row_center := HBoxContainer.new()
	row_center.alignment = BoxContainer.ALIGNMENT_CENTER
	row_center.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	row_center.offset_top = 215.0
	content.add_child(row_center)
	var panel := PanelContainer.new()
	row_center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 9)
	panel.add_child(vb)
	vb.add_child(_button(tr("Compétitif"), show_ranked, 360.0, true))
	var train := HBoxContainer.new()
	train.add_theme_constant_override("separation", 8)
	train.add_child(_button(tr("Entraînement"), _start_training, 224.0))
	var opt := OptionButton.new()
	for d in DIFFS:
		opt.add_item(tr(d))
	opt.select(Profile.match_difficulty)
	opt.custom_minimum_size = Vector2(128, 48)
	opt.add_theme_font_size_override("font_size", 18)
	opt.item_selected.connect(func(i: int): Profile.match_difficulty = i)
	train.add_child(opt)
	vb.add_child(train)
	vb.add_child(_button(tr("Collection et deck"), show_collection))
	vb.add_child(_button(tr("Coffres (%d)") % Profile.chests.size(), show_chests))
	vb.add_child(_button(tr("Classement et saisons"), show_leaderboard))
	var last := HBoxContainer.new()  # sur une ligne : l'écran ne peut pas recevoir un bouton de plus en hauteur
	last.add_theme_constant_override("separation", 8)
	for b in [_button(tr("Tutoriel"), _start_tutorial, 176.0), _button(tr("Réglages"), show_settings, 176.0)]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		last.add_child(b)
	vb.add_child(last)
	vb.add_child(_button(tr("Quitter"), func(): get_tree().quit()))
	if message != "":
		vb.add_child(_label(message, 18, Color(1, 0.5, 0.4), HORIZONTAL_ALIGNMENT_CENTER))


func _start_training() -> void:
	if Profile.deck.size() < Profile.DECK_SIZE:
		message = tr("Ton deck actif (%s) doit contenir %d cartes (collection et deck).") % [Profile.deck_name(Profile.active_deck), Profile.DECK_SIZE]
		show_main()
		return
	message = ""
	Profile.match_mode = "training"
	get_tree().change_scene_to_file("res://scenes/main.tscn")


# Match guidé : ses propres cartes, aucun deck à préparer, rien à gagner ni à perdre.
func _start_tutorial() -> void:
	message = ""
	Profile.match_mode = "tutorial"
	get_tree().change_scene_to_file("res://scenes/main.tscn")


# ---------- Compétitif ----------

func show_ranked() -> void:
	_clear()
	var vb := _center_panel(16)
	vb.add_child(_label(tr("Compétitif"), 44, Color(1, 0.9, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label("Elo %d" % Profile.elo, 56, Color(0.6, 0.85, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label(tr("Saison %d  -  parties : %d / %d") % [Profile.season, Profile.ranked_games, Profile.RANKED_SEASON_GAMES], 20, Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label(tr("Place actuelle : %d sur %d") % [Profile.current_rank(), Profile.league_targets.size() + 1], 18, Color(1, 0.85, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label(tr("Tu affrontes un joueur d'Elo proche du tien.\nVictoire : coffre + pièces + Elo selon les tours détruites et sauvées."), 16, Color(0.7, 0.75, 0.9), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_button(tr("Lancer un match classé"), _start_ranked))
	vb.add_child(_button(tr("Retour"), show_main))
	if message != "":
		vb.add_child(_label(message, 18, Color(1, 0.5, 0.4), HORIZONTAL_ALIGNMENT_CENTER))


func _start_ranked() -> void:
	if Profile.deck.size() < Profile.DECK_SIZE:
		message = tr("Ton deck actif (%s) doit contenir %d cartes (collection et deck).") % [Profile.deck_name(Profile.active_deck), Profile.DECK_SIZE]
		show_ranked()
		return
	message = ""
	Profile.match_mode = "ranked"
	Profile.opponent = Profile.pick_opponent()
	get_tree().change_scene_to_file("res://scenes/main.tscn")


# ---------- Classement et saisons ----------

# ---------- Réglages (volumes) ----------

func show_settings() -> void:
	_clear()
	var vb := _center_panel(16)
	vb.add_child(_label(tr("Réglages"), 40, UiTheme.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_volume_row(tr("Musique"), Sfx.music_volume, func(v: float): Sfx.set_music_volume(v), false))
	vb.add_child(_volume_row(tr("Effets sonores"), Sfx.sfx_volume, func(v: float): Sfx.set_sfx_volume(v), true))
	var screen_row := HBoxContainer.new()
	screen_row.add_theme_constant_override("separation", 14)
	var screen_label := _label(tr("Affichage"), 22)
	screen_label.custom_minimum_size = Vector2(190, 0)
	screen_row.add_child(screen_label)
	var screen_choice := OptionButton.new()
	screen_choice.name = "DisplayChoice"
	for text in Display.LABELS:
		screen_choice.add_item(tr(text))
	screen_choice.select(Display.MODES.find(Display.mode))
	screen_choice.custom_minimum_size = Vector2(354, 40)
	screen_choice.add_theme_font_size_override("font_size", 17)
	screen_choice.item_selected.connect(func(i: int): Display.set_mode(Display.MODES[i]))
	screen_row.add_child(screen_choice)
	vb.add_child(screen_row)
	vb.add_child(_label(tr("Touche F11 : plein écran ou fenêtre"), 15, Color(0.7, 0.8, 0.95), HORIZONTAL_ALIGNMENT_CENTER))
	var language_row := HBoxContainer.new()
	language_row.add_theme_constant_override("separation", 14)
	var language_label := _label(tr("Langue"), 22)
	language_label.custom_minimum_size = Vector2(190, 0)
	language_row.add_child(language_label)
	var language_choice := OptionButton.new()
	language_choice.name = "LanguageChoice"
	for language_name in Lang.NAMES:
		language_choice.add_item(language_name)
	language_choice.select(Lang.CODES.find(Lang.language))
	language_choice.custom_minimum_size = Vector2(354, 40)
	language_choice.add_theme_font_size_override("font_size", 17)
	language_choice.item_selected.connect(func(i: int):
		Lang.set_language(Lang.CODES[i])
		show_settings())  # l'écran est redessiné dans la nouvelle langue
	language_row.add_child(language_choice)
	vb.add_child(language_row)
	if Display.embedded:
		var warning := _wrapped(tr(Display.EMBEDDED_NOTE), 17, Color(1.0, 0.7, 0.45), 560.0)
		warning.name = "EmbeddedNote"
		vb.add_child(warning)
	vb.add_child(_button(tr("Retour"), func():
		Sfx.save_settings()
		show_main()))


func _volume_row(title: String, value: float, on_change: Callable, test_sound: bool) -> HBoxContainer:
	return UiTheme.volume_row(title, value, on_change, test_sound)


func show_leaderboard() -> void:
	_clear()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	content.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	var frame := PanelContainer.new()
	margin.add_child(frame)
	frame.add_child(root)
	var head := HBoxContainer.new()
	head.add_child(_label(tr("Classement et saisons"), 32, Color(1, 0.9, 0.4)))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	head.add_child(_button(tr("Retour"), show_main, 120.0))
	root.add_child(head)
	root.add_child(_label(tr("Saison %d  -  Elo %d  -  place actuelle : %d sur %d  (parties : %d / %d)") % [Profile.season, Profile.elo, Profile.current_rank(), Profile.league_targets.size() + 1, Profile.ranked_games, Profile.RANKED_SEASON_GAMES], 18, Color(0.85, 0.9, 1.0)))
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 40)
	root.add_child(body)

	# Meilleurs joueurs de la saison en cours
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_child(_label(tr("Meilleurs joueurs (saison en cours)"), 20, Color(0.7, 0.85, 1.0)))
	var values: Array = []
	var clock := Profile.league_clock()
	for t in Profile.league_targets:
		values.append(League.current_elo(int(t), clock))
	var top: Array = League.top_indices(values, 15)
	for pos in top.size():
		var i: int = top[pos]
		left.add_child(_label("%2d.  %s  -  %d" % [pos + 1, League.name_for(i), int(values[i])], 16))
	body.add_child(left)

	# Historique des saisons
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_child(_label(tr("Historique de tes saisons"), 20, Color(0.7, 0.85, 1.0)))
	if Profile.season_history.is_empty():
		right.add_child(_label(tr("Aucune saison terminée pour l'instant.\nUne saison dure %d parties classées.") % Profile.RANKED_SEASON_GAMES, 16, Color(0.8, 0.8, 0.9)))
	else:
		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var list := VBoxContainer.new()
		scroll.add_child(list)
		for k in range(Profile.season_history.size() - 1, -1, -1):
			var h: Dictionary = Profile.season_history[k]
			list.add_child(_label(tr("Saison %d  -  Elo %d  -  place %d sur %d") % [h["season"], h["elo"], h["rank"], h["players"]], 16))
		right.add_child(scroll)
	right.add_child(_label(tr("Les joueurs classés dans le top %d d'une saison voient leur place affichée en début de partie.") % League.TOP_RANK, 14, Color(0.7, 0.75, 0.9)))
	body.add_child(right)


func show_season_summary() -> void:
	var s := Profile.take_season_summary()
	_clear()
	var vb := _center_panel(14)
	vb.add_child(_label(tr("Saison %d terminée !") % int(s["season"]), 48, Color(1, 0.9, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label(tr("Elo final %d  -  place %d sur %d") % [int(s["elo"]), int(s["rank"]), int(s["players"])], 26, Color(0.6, 0.85, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	var names_n: Array = []
	for id in s["nerfed"]:
		names_n.append(tr(Profile.cards[id]["name"]))
	var names_b: Array = []
	for id in s["buffed"]:
		names_b.append(tr(Profile.cards[id]["name"]))
	vb.add_child(_label(tr("Équilibrage de la nouvelle saison"), 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label(tr("Les plus jouées (dégâts -10 %%) : %s") % ", ".join(names_n), 18, Color(1, 0.55, 0.5), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label(tr("Les moins jouées (dégâts +10 %%) : %s") % ", ".join(names_b), 18, Color(0.5, 1, 0.6), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label(tr("Ton Elo repart à 0 pour la saison %d.") % (int(s["season"]) + 1), 18, Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_button(tr("Continuer"), show_main))


# ---------- Coffres ----------

const STAR_COLORS := [Color(0.75, 0.75, 0.8), Color(0.45, 0.85, 0.5), Color(0.4, 0.65, 1.0), Color(0.75, 0.45, 1.0), Color(1.0, 0.82, 0.25)]


const CHESTS_PER_ROW := 7
const CHEST_ROW_HEIGHT := 62
const CHEST_LIST_HEIGHT := 340  # au-delà, la liste des coffres défile ; les boutons restent à l'écran
const UNLOCK_LINE_HEIGHT := 40
const UNLOCK_LIST_HEIGHT := 140


# Place `inner` dans une zone à défilement vertical de la taille donnée.
func _scrollable(inner: Control, node_name: String, size: Vector2) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.name = node_name
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = size
	scroll.add_child(inner)
	return scroll


func show_chests() -> void:
	_clear()
	var vb := _center_panel(16)
	vb.add_child(_label(tr("Coffres"), 44, Color(1, 0.9, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
	if Profile.chests.is_empty():
		vb.add_child(_label(tr("Aucun coffre. Gagne un match pour en obtenir un !"), 20, Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	else:
		vb.add_child(_label(tr("%d coffre(s) en attente") % Profile.chests.size(), 20, Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
		var row := HFlowContainer.new()
		row.alignment = FlowContainer.ALIGNMENT_CENTER
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for s in Profile.chests:
			var box := PanelContainer.new()
			box.mouse_filter = Control.MOUSE_FILTER_PASS  # la molette fait défiler la liste, même sur un coffre
			box.add_child(_label("%d ★" % int(s), 26, STAR_COLORS[int(s) - 1]))
			row.add_child(box)
		var rows := ceili(Profile.chests.size() / float(CHESTS_PER_ROW))
		vb.add_child(_scrollable(row, "ChestScroll", Vector2(600, mini(rows * CHEST_ROW_HEIGHT, CHEST_LIST_HEIGHT))))
		vb.add_child(_button(tr("Ouvrir le premier coffre"), func(): show_chest_result(Profile.open_chest())))
	vb.add_child(_button(tr("Retour"), show_main))


func show_chest_result(res: Dictionary) -> void:
	_clear()
	Sfx.play("chest")
	var vb := _center_panel(14)
	var stars := int(res["stars"])
	vb.add_child(_label((tr("Coffre %d étoiles !") if stars > 1 else tr("Coffre %d étoile !")) % stars, 44, STAR_COLORS[stars - 1], HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label(tr("+ %s pièces") % Profile.fmt(int(res["coins"])), 26, Color(1, 0.9, 0.5), HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	for d in res["draws"]:
		var col := VBoxContainer.new()
		var t := CardTile.new()
		t.setup(d["id"], Profile.cards[d["id"]], Profile.level_of(d["id"]), false)
		col.add_child(t)
		var txt := tr("NOUVEAU !") if d["new"] else tr("+%s exemplaires") % Profile.fmt(int(d["copies"]))
		col.add_child(_label(txt, 15, Color(0.5, 1, 0.6) if d["new"] else Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
		if d["new"]:
			col.add_child(_label(tr("+%s exemplaires") % Profile.fmt(int(d["copies"])), 13, Color(0.7, 0.75, 0.9), HORIZONTAL_ALIGNMENT_CENTER))
		row.add_child(col)
	vb.add_child(row)
	var unlock_list := VBoxContainer.new()
	unlock_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for u in res["unlocks"]:
		var form_name := tr("Évolution") if u["form"] == "evo" else tr("Héros")
		unlock_list.add_child(_label(tr("%s débloqué : %s") % [form_name, tr(Profile.cards[u["id"]]["name"])], 24, Color(0.4, 1.0, 0.6) if u["form"] == "evo" else Color(1.0, 0.85, 0.3), HORIZONTAL_ALIGNMENT_CENTER))
	if res["unlocks"].is_empty():
		unlock_list.free()
	else:
		vb.add_child(_scrollable(unlock_list, "UnlockScroll", Vector2(600, mini(res["unlocks"].size() * UNLOCK_LINE_HEIGHT, UNLOCK_LIST_HEIGHT))))
	vb.add_child(_button(tr("Continuer"), show_chests))


# ---------- Collection et deck ----------

# L'écran n'est construit qu'à l'arrivée. Ensuite (sélection d'une carte, onglet, amélioration...) on le met à jour sur place :
# la grille et sa barre de défilement ne sont jamais détruites, donc la liste ne bouge pas et ne clignote pas.
func show_collection() -> void:
	if _screen != "collection" or _collection.is_empty() or not is_instance_valid(_collection["grid"]):
		_build_collection()
	_refresh_collection()


func _build_collection() -> void:
	_clear(0.5, "collection")
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	content.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	var frame := PanelContainer.new()
	margin.add_child(frame)
	frame.add_child(root)

	var head := HBoxContainer.new()
	head.add_child(_label(tr("Collection et deck"), 30, Color(1, 0.9, 0.4)))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	var info := _label("", 20, Color(0.85, 0.9, 1.0))
	head.add_child(info)
	head.add_child(_button(tr("Retour"), show_main, 120.0))
	root.add_child(head)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	root.add_child(tabs)
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 8)
	root.add_child(tools)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	root.add_child(body)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", root.get_theme_constant("separation"))
	body.add_child(left)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	var deck_title := _label("", 18, Color(0.7, 0.85, 1.0))
	deck_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(deck_title)
	title_row.add_child(_label(tr("Trier par :"), 16, Color(0.7, 0.85, 1.0)))
	var sort_choice := OptionButton.new()
	sort_choice.name = "SortChoice"
	for text in SORT_LABELS:
		sort_choice.add_item(tr(text))
	sort_choice.custom_minimum_size = Vector2(150, 34)
	sort_choice.add_theme_font_size_override("font_size", 16)
	sort_choice.item_selected.connect(func(i: int):
		Profile.set_collection_sort(Profile.CARD_SORTS[i])
		_apply_sort())
	title_row.add_child(sort_choice)
	var direction := _button("", func():
		Profile.toggle_collection_sort_direction()
		_apply_sort(), 160.0)
	direction.name = "SortDirection"
	direction.custom_minimum_size.y = 34
	direction.add_theme_font_size_override("font_size", 16)
	title_row.add_child(direction)
	left.add_child(title_row)
	var deck_row := HBoxContainer.new()
	deck_row.add_theme_constant_override("separation", 8)
	left.add_child(deck_row)

	var scroll := ScrollContainer.new()
	scroll.name = "GridScroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(grid)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(380, 0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	# Le détail défile si l'écran est trop petit (onglets de decks et nom du deck prennent de la place).
	var dscroll := ScrollContainer.new()
	dscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dscroll.custom_minimum_size = Vector2(400, 0)
	dscroll.size_flags_horizontal = Control.SIZE_SHRINK_END
	body.add_child(dscroll)
	dscroll.add_child(panel)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 5)
	panel.add_child(dv)
	_collection = {"sort": sort_choice, "direction": direction, "info": info, "tabs": tabs, "tools": tools, "deck_title": deck_title, "deck_row": deck_row,
		"grid": grid, "detail_scroll": dscroll, "detail": dv, "detail_id": ""}


# Retire tout de suite les enfants (ils disparaissent de l'écran) ; ils sont libérés ensuite.
func _empty(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


const SORT_LABELS := ["Élixir", "Nom", "Niveau"]  # même ordre que Profile.CARD_SORTS


# Nouveau tri choisi : on réordonne la liste et on la montre depuis le début.
func _apply_sort() -> void:
	show_collection()
	_collection["grid"].get_parent().scroll_vertical = 0


func _refresh_collection() -> void:
	_collection["info"].text = tr("Niveau du roi %s   |   Pièces %s      ") % [Profile.fmt(Profile.king_level), Profile.fmt(Profile.coins)]

	# Onglets des decks préparés ; le deck choisi est celui utilisé en match
	var tabs: HBoxContainer = _collection["tabs"]
	_empty(tabs)
	for i in Profile.DECK_COUNT:
		var tab := _button("%s  (%d/%d)" % [Profile.deck_name(i), Profile.deck_size_of(i), Profile.DECK_SIZE], func():
			Profile.select_deck(i)
			show_collection(), 190.0, i == Profile.active_deck)
		tab.custom_minimum_size = Vector2(190, 40)
		tab.add_theme_font_size_override("font_size", 16)
		tabs.add_child(tab)

	# Nom du deck actif et copie vers un autre deck
	var tools: HBoxContainer = _collection["tools"]
	_empty(tools)
	tools.add_child(_label(tr("Nom du deck :"), 16, Color(0.7, 0.85, 1.0)))
	var name_edit := LineEdit.new()
	name_edit.text = Profile.deck_name(Profile.active_deck)
	name_edit.max_length = 14
	name_edit.custom_minimum_size = Vector2(190, 36)
	name_edit.name = "NameEdit"
	name_edit.text_submitted.connect(func(t: String):
		Profile.rename_deck(Profile.active_deck, t)
		show_collection())
	tools.add_child(name_edit)
	tools.add_child(_button(tr("Renommer"), func():
		Profile.rename_deck(Profile.active_deck, name_edit.text)
		show_collection(), 120.0))
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(24, 0)
	tools.add_child(spacer)
	tools.add_child(_label(tr("Copier ce deck vers :"), 16, Color(0.7, 0.85, 1.0)))
	var target := OptionButton.new()
	target.name = "CopyTarget"
	var targets: Array = []
	for i in Profile.DECK_COUNT:
		if i != Profile.active_deck:
			target.add_item(Profile.deck_name(i))
			targets.append(i)
	target.custom_minimum_size = Vector2(150, 36)
	tools.add_child(target)
	tools.add_child(_button(tr("Copier"), func():
		Profile.copy_deck(Profile.active_deck, targets[target.selected])
		show_collection(), 100.0))
	for b in tools.get_children():
		if b is Button and not b is OptionButton:
			b.custom_minimum_size.y = 36
			b.add_theme_font_size_override("font_size", 16)

	_collection["deck_title"].text = tr("%s (%d/%d)  -  deck utilisé en match") % [Profile.deck_name(Profile.active_deck), Profile.deck.size(), Profile.DECK_SIZE]
	var deck_row: HBoxContainer = _collection["deck_row"]
	_empty(deck_row)
	for i in Profile.DECK_SIZE:
		if i < Profile.deck.size():
			deck_row.add_child(_tile(Profile.deck[i], true))
		else:
			var empty := ColorRect.new()
			empty.color = Color(0.15, 0.17, 0.27, 0.6)
			empty.custom_minimum_size = Vector2(84, 114)
			deck_row.add_child(empty)

	_collection["sort"].select(Profile.CARD_SORTS.find(Profile.collection_sort))
	_collection["direction"].text = tr("▼ Décroissant") if Profile.collection_sort_desc else tr("▲ Croissant")
	_refresh_grid()

	var dv: VBoxContainer = _collection["detail"]
	_empty(dv)
	_fill_detail(dv)
	# le détail d'une autre carte commence en haut ; celui de la même carte reste où il était
	if _collection["detail_id"] != selected_id:
		_collection["detail_id"] = selected_id
		_collection["detail_scroll"].scroll_vertical = 0


# Mise à jour de la grille : les tuiles existantes sont seulement redessinées. Elles ne sont recréées que si la liste change.
func _refresh_grid() -> void:
	var grid: GridContainer = _collection["grid"]
	var ids: Array = Profile.sorted_cards(Profile.cards.keys().filter(func(id): return Profile.owned.has(id)))
	var tiles := {}
	for t in grid.get_children():
		tiles[t.id] = t
	# mêmes cartes : on garde les tuiles et on ne fait que les remettre dans l'ordre
	if tiles.size() == ids.size() and ids.all(func(id): return tiles.has(id)):
		for i in ids.size():
			grid.move_child(tiles[ids[i]], i)
			_apply_tile_state(tiles[ids[i]], ids[i])
		return
	_empty(grid)
	for id in ids:
		grid.add_child(_tile(id, false))


func _tile(id: String, compact: bool) -> Control:
	var t := CardTile.new()
	t.setup(id, Profile.cards[id], Profile.level_of(id), compact)
	_apply_tile_state(t, id)
	t.pressed.connect(func():
		selected_id = id
		show_collection())
	return t


func _apply_tile_state(t, id: String) -> void:
	t.level = Profile.level_of(id)
	t.selected = id == selected_id
	t.in_deck = Profile.in_deck(id)
	t.evo_on = Profile.form_on(id, "evo")
	t.hero_on = Profile.form_on(id, "hero")
	if Profile.owned.has(id):
		t.copies = int(Profile.owned[id]["copies"])
		t.need = Profile.upgrade_copies_needed(Profile.level_of(id))
	t.queue_redraw()


const STAT_TABS := [["normal", "Normale"], ["evo", "Évolution"], ["hero", "Héros"]]
const EVO_COLOR := Color(0.86, 0.66, 1.0)


# Les formes que la fiche possède, parmi les trois onglets.
func _forms_of(data: Dictionary) -> Array:
	return ["normal"] + (["evo"] if data.has("evolution") else []) + (["hero"] if data.has("hero") else [])


# Trois onglets, puis les statistiques de la forme choisie. On peut les consulter même sans l'avoir débloquée.
func _stats_tabs(data: Dictionary, level: int, id: String) -> VBoxContainer:
	var form: String = stats_form if stats_form in _forms_of(data) else "normal"
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	var tabs := HBoxContainer.new()
	tabs.name = "StatTabs"
	tabs.add_theme_constant_override("separation", 4)
	for tab in STAT_TABS:
		var key: String = tab[0]
		var b := _button(tr(tab[1]), func():
			stats_form = key
			show_collection(), 112.0, key == form)
		b.name = "Tab_" + key
		b.custom_minimum_size.y = 32
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 16)
		b.disabled = not key in _forms_of(data)
		tabs.add_child(b)
	box.add_child(tabs)
	var note := ""
	if form == "evo":
		var cycles := int(data["evolution"].get("cycles", 1))
		note = tr("1 pose sur %d  -  violet : ce qui change") % (cycles + 1)
	elif form == "hero":
		var h: Dictionary = data["hero"]
		note = "%s  -  %s" % [tr(String(h.get("name", HERO_NAMES.get(h["ability"], h["ability"])))),
			tr("clic sur la zone") if h.has("mark_time") else tr("clic sur la troupe")]
	if form != "normal" and not bool(Profile.owned[id].get(form, false)):
		note += tr("  (à débloquer)")
	if note != "":
		var line := _wrapped(note, 14, EVO_COLOR if form == "evo" else Color(1, 0.85, 0.4))
		line.name = "FormNote"
		box.add_child(line)
	box.add_child(_stats_table(data, level, id, form))
	return box


# Boutons moins hauts dans le détail d'une carte : les statistiques doivent se voir sans faire défiler.
func _compact(b: Button) -> void:
	b.custom_minimum_size.y = 36
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 15)


# Tableau des statistiques : le niveau actuel, et au niveau suivant les seules valeurs qui montent.
func _stats_table(data: Dictionary, level: int, id: String, form: String = "normal") -> VBoxContainer:
	var balance := float(Profile.dmg_mult.get(id, 1.0))
	var now: Array = CardStats.rows(data, Profile.stat_mult(level), balance, form)
	var upgradable := level < Profile.MAX_LEVEL
	var next: Array = CardStats.rows(data, Profile.stat_mult(level + 1), balance, form) if upgradable else []
	# onglet évolution : ce qui diffère de la forme normale est en violet
	var normal := {}
	if form == "evo":
		for row in CardStats.rows(data, Profile.stat_mult(level), balance):
			if row.has("label"):
				normal[row["label"]] = row["value"]
	var box := VBoxContainer.new()
	box.name = "Stats"
	box.add_theme_constant_override("separation", 4)
	var grid: GridContainer = null
	for i in now.size():
		var row: Dictionary = now[i]
		if row.has("title"):
			box.add_child(_wrapped(row["title"], 15, Color(1, 0.85, 0.5)))
			grid = null
			continue
		if grid == null:
			grid = GridContainer.new()
			grid.columns = 3
			grid.add_theme_constant_override("h_separation", 8)
			grid.add_theme_constant_override("v_separation", 2)
			box.add_child(grid)
			if box.get_child_count() == 1:
				grid.add_child(_cell("", 0, Color.WHITE))
				grid.add_child(_cell(tr("Actuel"), 80, Color(0.7, 0.8, 1.0)))
				grid.add_child(_cell(tr("Suivant") if upgradable else "", 62, Color(0.6, 0.9, 0.6)))
		var label := _wrapped(row["label"], 15, Color(0.78, 0.82, 0.95))
		label.custom_minimum_size = Vector2(160, 0)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(label)
		var changed: bool = form == "evo" and normal.get(row["label"], "") != row["value"]
		if changed:
			label.add_theme_color_override("font_color", EVO_COLOR)
		grid.add_child(_cell(row["value"], 80, EVO_COLOR if changed else Color.WHITE))
		var raised: String = next[i]["value"] if upgradable and next[i]["value"] != row["value"] else ""
		grid.add_child(_cell(raised, 62, Color(0.6, 0.9, 0.6)))
	return box


func _cell(text: String, width: float, color: Color) -> Label:
	var l := _wrapped(text, 15, color)
	l.custom_minimum_size = Vector2(width, 0)
	l.size_flags_horizontal = Control.SIZE_FILL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l


func _fill_detail(dv: VBoxContainer) -> void:
	if selected_id == "" or not Profile.owned.has(selected_id):
		dv.add_child(_wrapped(tr("Sélectionne une carte pour voir ses détails, l'améliorer ou l'ajouter au deck."), 18, Color(0.8, 0.8, 0.9)))
		return
	var id := selected_id
	var data: Dictionary = Profile.cards[id]
	var lvl := Profile.level_of(id)
	dv.add_child(_label(tr(data["name"]), 24, Color(1, 1, 1)))
	var type_names := {"troop": tr("Troupe"), "building": tr("Bâtiment"), "spell": tr("Sort")}
	var rarity_names := {"commune": tr("Commune"), "rare": tr("Rare"), "épique": tr("Épique"), "légendaire": tr("Légendaire")}
	var rarity := String(data.get("rarity", ""))
	dv.add_child(_label(tr("%s  -  %s  -  coût %d") % [rarity_names.get(rarity, rarity.capitalize()), type_names.get(data.get("type", "troop"), tr("Troupe")), int(data["cost"])], 16, Color(0.7, 0.8, 1.0)))
	var bal := float(Profile.dmg_mult.get(id, 1.0))
	if absf(bal - 1.0) > 0.0001:
		dv.add_child(_wrapped(tr("Équilibrage de saison : dégâts x%.2f") % bal, 14, Color(1, 0.85, 0.4) if bal > 1.0 else Color(1, 0.55, 0.5)))
	var need := Profile.upgrade_copies_needed(lvl)
	var cost := Profile.upgrade_coins_cost(lvl)
	dv.add_child(_label(tr("Niveau %s   -   exemplaires %s / %s") % [Profile.fmt(lvl), Profile.fmt(int(Profile.owned[id]["copies"])), Profile.fmt(need)], 17, Color(1, 0.9, 0.5)))
	var up := _button(tr("Améliorer (%s pièces)") % Profile.fmt(cost), func():
		Profile.upgrade(id)
		Sfx.play("upgrade")
		show_collection(), 168.0)
	up.disabled = not Profile.can_upgrade(id)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	dv.add_child(actions)
	_compact(up)
	actions.add_child(up)
	var dk := _button(tr("Retirer du deck") if Profile.in_deck(id) else tr("Ajouter au deck"), func():
		Profile.toggle_deck(id)
		show_collection(), 168.0)
	dk.disabled = not Profile.in_deck(id) and Profile.deck.size() >= Profile.DECK_SIZE
	_compact(dk)
	actions.add_child(dk)
	# activation des formes en match, sur une seule ligne au-dessus des onglets
	var switches := HBoxContainer.new()
	switches.name = "FormSwitches"
	for pair in [["evo", "evolution", tr("Jouer l'évolution")], ["hero", "hero", tr("Jouer le héros")]]:
		if not data.has(pair[1]):
			continue
		var key: String = pair[0]
		var toggle := CheckButton.new()
		toggle.text = pair[2]
		toggle.disabled = not bool(Profile.owned[id].get(key, false))
		toggle.button_pressed = Profile.form_on(id, key)
		toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		toggle.add_theme_font_size_override("font_size", 15)
		toggle.toggled.connect(func(v: bool):
			Profile.set_form(id, key, v)
			show_collection())
		switches.add_child(toggle)
	dv.add_child(switches)
	dv.add_child(_stats_tabs(data, lvl, id))