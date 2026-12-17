extends CanvasLayer
# Tutoriel : un match guidé par de courts messages, en bas à droite de l'écran. Les étapes « à lire » figent le match ;
# les étapes « à faire » attendent le geste demandé. L'adversaire et le chronomètre ne démarrent qu'à la dernière étape.

const UiTheme := preload("res://scripts/ui_theme.gd")

# Cartes du tutoriel, identiques pour les deux camps, dans l'ordre : main de départ puis file d'attente.
const DECK := ["archers", "soldat", "gobelins", "eclair_chaine", "gardien_mousse", "alchimiste", "braisillon", "phare_sombre"]
const HERO_CARD := "archers"  # jouée en héros, pour l'apprendre
const SPELL_CARD := "eclair_chaine"
const PANEL := Rect2(826, 564, 446, 152)

const STEPS := [
	{"id": "but", "read": true, "text": "Bienvenue ! Détruis les tours ennemies, à droite, et protège les tiennes. La tour du roi détruite donne la victoire."},
	{"id": "elixir", "read": true, "text": "La barre violette est ton élixir : elle se remplit toute seule. Chaque carte coûte le nombre écrit dans son rond violet."},
	{"id": "poser", "card": HERO_CARD, "text": "Clique sur la carte {archers}, puis sur ta moitié de l'arène (à gauche), ou fais-la glisser."},
	{"id": "heros", "text": "Tes {archers} sont des héros : quand leur anneau doré est complet, clique sur l'un d'eux (capacité, 1 élixir). S'ils tombent, repose-les."},
	{"id": "ponts", "read": true, "text": "Les troupes à pied traversent la rivière par les deux ponts et attaquent d'elles-mêmes ce qu'elles croisent."},
	{"id": "defendre", "text": "Une {soldat} ennemie arrive ! Pose une troupe près d'elle pour l'arrêter. Tes tours tirent aussi."},
	{"id": "sort", "card": SPELL_CARD, "text": "Les sorts se lancent partout, même chez l'ennemi. Lance le sort {eclair_chaine} sur la {gobelins}."},
	{"id": "formes", "read": true, "text": "Dans les coffres, tu peux débloquer des évolutions (violet), plus fortes après quelques poses, et des héros (jaune)."},
	{"id": "libre", "text": "À toi de jouer ! L'adversaire se réveille et le chronomètre démarre. Bonne chance."},
]

var main
var step := 0
var plays := 0  # cartes jouées par le joueur pendant l'étape en cours
var frozen := false  # le match est figé (message à lire)
var opponent_active := false  # l'IA joue et le chronomètre tourne
var panel: PanelContainer
var text_label: Label
var next_button: Button
var quit_button: Button
var _foes: Array = []  # ennemis envoyés par l'étape en cours


func _ready() -> void:
	layer = 40  # sous le menu pause
	panel = PanelContainer.new()
	panel.theme = UiTheme.make_theme()
	panel.position = PANEL.position
	panel.custom_minimum_size = PANEL.size
	add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	panel.add_child(vb)
	text_label = Label.new()
	text_label.add_theme_font_size_override("font_size", 15)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.custom_minimum_size = Vector2(PANEL.size.x - 30.0, 62)
	text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(text_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 8)
	vb.add_child(row)
	quit_button = _button(tr("Quitter le tutoriel"), quit, false)
	row.add_child(quit_button)
	next_button = _button(tr("Suivant"), next, true)
	row.add_child(next_button)
	_enter()


func _button(text: String, cb: Callable, primary: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(130, 34)
	b.add_theme_font_size_override("font_size", 15)
	if primary:
		b.theme_type_variation = "PrimaryButton"
	b.pressed.connect(func(): Sfx.play("click"))
	b.pressed.connect(cb)
	return b


func step_id() -> String:
	return String(STEPS[step]["id"])


# Carte à mettre en évidence dans la main ("" : aucune).
func highlight_card() -> String:
	return String(STEPS[step].get("card", ""))


# Bouton « Suivant » : ne passe que les étapes à lire.
func next() -> void:
	if bool(STEPS[step].get("read", false)):
		_advance()


func quit() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func go_to(index: int) -> void:
	step = clampi(index, 0, STEPS.size() - 1)
	_enter()


# Appelé par le match quand le joueur pose une carte.
func on_play(id: String) -> void:
	plays += 1
	match step_id():
		"poser":
			if id == HERO_CARD:
				_advance()
		"sort":
			if id == SPELL_CARD:
				_advance()


# Appelé par le match à chaque image jouée.
func update() -> void:
	match step_id():
		"heros":
			if main.stat_hero > 0:
				_advance()
			elif not _hero_alive():
				_give(HERO_CARD)
		"defendre":
			if _foes_alive() == 0:
				if plays > 0:
					_advance()
				else:
					_send_attacker()  # la tour l'a arrêté seule : on recommence
		"sort":
			if _foes_alive() == 0:
				_send_targets()
			_give(SPELL_CARD)


# Le panneau disparaît quand le match est terminé.
func hide_panel() -> void:
	if panel != null:
		panel.visible = false


func _advance() -> void:
	if step >= STEPS.size() - 1:
		return
	step += 1
	_enter()


func _enter() -> void:
	var s: Dictionary = STEPS[step]
	plays = 0
	_foes = []
	frozen = bool(s.get("read", false))
	opponent_active = step_id() == "libre"
	text_label.text = "%d/%d  %s" % [step + 1, STEPS.size(), _named(tr(String(s["text"])))]
	next_button.visible = frozen
	if main == null:
		return
	if not frozen:
		main.elixir[0] = 10.0  # pas d'attente pendant l'apprentissage
	if s.has("card"):
		_give(String(s["card"]))
	match step_id():
		"defendre":
			_send_attacker()
		"sort":
			_send_targets()
	if main.hud != null:
		main.hud.queue_redraw()


# Remplace {id} par le nom de la carte tel qu'il est écrit dessus.
func _named(text: String) -> String:
	if main == null:
		return text
	var names := {}
	for id in DECK:
		names[id] = tr(main.cards[id]["name"])
	return text.format(names)


# Met la carte dans la main du joueur si elle attend dans la file.
func _give(id: String) -> void:
	var hand: Array = main.hands[0]
	var at: int = main.queues[0].find(id)
	if hand.has(id) or at < 0:
		return
	var slot := 3 if main.selected != 3 else 2
	main.queues[0][at] = hand[slot]
	hand[slot] = id


func _hero_alive() -> bool:
	for u in main.units:
		if u.team == 0 and u.hp > 0.0 and u.d.has("hero_ability"):
			return true
	return false


func _foes_alive() -> int:
	var n := 0
	for u in _foes:
		if is_instance_valid(u) and u.hp > 0.0:
			n += 1
	return n


func _send(id: String, pos: Vector2) -> void:
	var before: int = main.units.size()
	main.spawn(1, id, pos)
	_foes = main.units.slice(before)


func _send_attacker() -> void:
	_send("soldat", Vector2(main.CX - 80.0, main.BRIDGES[1]))


func _send_targets() -> void:
	_send("gobelins", Vector2(main.CX + 170.0, main.BRIDGES[0]))
