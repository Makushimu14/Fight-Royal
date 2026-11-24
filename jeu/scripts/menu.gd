extends Control
# Menu principal et écran « Collection et deck ».

const CardTile := preload("res://scripts/card_tile.gd")
const DIFFS := ["Facile", "Normal", "Difficile"]
const HERO_NAMES := {
	"roots": "Racines", "blizzard": "Blizzard", "acid": "Fiole d'acide", "quake": "Séisme",
	"terror": "Terreur", "inferno": "Embrasement", "impulse": "Impulsion", "clone": "Réplique",
	"burst": "Frappe de zone", "stasis": "Stase",
}

var selected_id := ""
var content: Control
var message := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.11, 0.17)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	content = Control.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(content)
	show_main()
	# Aides de test : --collection, --select=id, --shot=chemin
	var args := OS.get_cmdline_user_args()
	var shot := ""
	for a in args:
		if a.begins_with("--select="):
			selected_id = a.substr(9)
		if a.begins_with("--shot="):
			shot = a.substr(7)
	if "--selftest" in args:
		_selftest()
		get_tree().quit()
		return
	if "--collection" in args:
		show_collection()
	if "--chests" in args:
		Profile.grant_dev_pack()
		show_chests()
	if "--chestres" in args:
		Profile.chests = [5]
		show_chest_result(Profile.open_chest())
	if shot != "":
		for i in 8:
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(shot)
		get_tree().quit()


# Test automatique du profil : améliorations, niveau du roi, deck, sauvegarde (utilise le vrai fichier).
func _selftest() -> void:
	var errors: Array = []
	Profile._default_profile(true)
	_selftest_profile(errors)
	Profile._default_profile(false)
	_selftest_chests(errors)
	print("SELFTEST ", "OK" if errors.is_empty() else "ECHEC (%d)" % errors.size())


func _selftest_profile(errors: Array) -> void:
	var fail := func(msg: String): errors.append("profil : " + msg)
	# Formules
	if Profile.upgrade_copies_needed(1) != 2 or Profile.upgrade_coins_cost(1) != 100:
		fail.call("coût niveau 1")
	if Profile.upgrade_copies_needed(100) != 252:
		fail.call("coût niveau 100")
	if absf(Profile.stat_mult(11) - 2.0) > 0.0001:
		fail.call("multiplicateur de stats")
	if Profile.fmt(1500000) != "1.5 M" or Profile.fmt(2147483647) != "2.1 Md":
		fail.call("format des grands nombres")
	# Améliorations jusqu'à épuisement
	var id := "soldat"
	var coins_before := Profile.coins
	var copies_before: int = Profile.owned[id]["copies"]
	var n := 0
	while Profile.upgrade(id):
		n += 1
	if n < 3 or Profile.level_of(id) != 1 + n:
		fail.call("améliorations en chaîne")
	if Profile.owned[id]["copies"] >= copies_before or Profile.coins >= coins_before:
		fail.call("ressources non dépensées")
	if Profile.can_upgrade(id):
		fail.call("amélioration encore possible")
	# Deck : 8 cartes maximum
	var extra := ""
	for k in Profile.owned:
		if not Profile.in_deck(k):
			extra = k
			break
	Profile.toggle_deck(extra)
	if Profile.deck.size() != Profile.DECK_SIZE:
		fail.call("limite de 8 cartes du deck")
	# Niveau du roi : 10 cartes au niveau 2 minimum
	var king_before := Profile.king_level
	for k in Profile.owned:
		Profile.owned[k]["level"] = 2
	Profile._update_king()
	if Profile.king_level <= king_before:
		fail.call("montée de niveau du roi")
	# Sauvegarde et rechargement
	var lvl := Profile.level_of(id)
	var coins := Profile.coins
	Profile.save_profile()
	Profile.owned = {}
	Profile.coins = -1
	Profile.load_profile()
	if Profile.level_of(id) != lvl or Profile.coins != coins:
		fail.call("sauvegarde / chargement")
	print("SELFTEST profil : %d améliorations, niveau du roi %d, pièces %d" % [n, Profile.king_level, Profile.coins])


func _selftest_chests(errors: Array) -> void:
	var fail := func(msg: String): errors.append("coffres : " + msg)
	# Profil de départ
	if Profile.owned.size() != 8 or Profile.deck.size() != 8 or Profile.coins != 0 or not Profile.chests.is_empty():
		fail.call("profil de départ")
	for id in Profile.owned:
		if Profile.owned[id]["evo"] or Profile.owned[id]["hero"]:
			fail.call("évolution/héros débloqués au départ")
			break
	# Répartition des étoiles (70 / 20 / 7 / 2,5 / 0,5 %)
	var counts := [0, 0, 0, 0, 0]
	var total := 20000
	for i in total:
		counts[Profile.roll_chest_stars() - 1] += 1
	var share1 := float(counts[0]) / total
	var share5 := float(counts[4]) / total
	if share1 < 0.66 or share1 > 0.74 or share5 < 0.002 or share5 > 0.012 or counts[1] < counts[2] or counts[2] < counts[3]:
		fail.call("répartition des étoiles %s" % str(counts))
	# Victoire : pièces et coffre
	var rw := Profile.award_victory()
	if rw["coins"] != 50 or Profile.coins != 50 or Profile.chests.size() != 1:
		fail.call("récompense de victoire")
	# Ouverture d'un coffre 1 étoile
	Profile.chests = [1]
	var coins_before := Profile.coins
	var res := Profile.open_chest()
	if res["stars"] != 1 or res["draws"].size() != 1 or int(res["draws"][0]["copies"]) != Profile.upgrade_copies_needed(Profile.king_level):
		fail.call("contenu du coffre 1 étoile")
	if Profile.coins != coins_before + int(res["coins"]) or not Profile.chests.is_empty():
		fail.call("pièces ou file de coffres après ouverture")
	if not Profile.open_chest().is_empty():
		fail.call("ouverture sans coffre")
	# Coffres 5 étoiles : cartes nouvelles et déblocages
	var unlocked := 0
	var new_cards := 0
	for i in 200:
		Profile.chests = [5]
		var r5 := Profile.open_chest()
		if r5["draws"].size() != 5:
			fail.call("5 tirages pour un coffre 5 étoiles")
			break
		unlocked += r5["unlocks"].size()
		for d in r5["draws"]:
			if d["new"]:
				new_cards += 1
	if unlocked < 10 or new_cards < 5:
		fail.call("déblocages (%d) ou nouvelles cartes (%d)" % [unlocked, new_cards])
	var has_form := false
	for id in Profile.owned:
		if Profile.owned[id]["evo"] or Profile.owned[id]["hero"]:
			has_form = true
	if not has_form or Profile.owned.size() <= 8:
		fail.call("collection non enrichie")
	# Coffres 1 et 2 étoiles : jamais de déblocage
	var bad := 0
	for i in 100:
		Profile.chests = [1 + (i % 2)]
		bad += Profile.open_chest()["unlocks"].size()
	if bad != 0:
		fail.call("déblocage dans un coffre 1 ou 2 étoiles")
	# Sauvegarde des coffres
	Profile.chests = [3, 1, 5]
	Profile.save_profile()
	Profile.chests = []
	Profile.load_profile()
	if Profile.chests != [3, 1, 5]:
		fail.call("sauvegarde des coffres")
	print("SELFTEST coffres : étoiles %s, %d déblocages, %d nouvelles cartes, %d cartes possédées" % [str(counts), unlocked, new_cards, Profile.owned.size()])


func _clear() -> void:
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


func _button(text: String, cb: Callable, width: float = 360.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 48)
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(cb)
	return b


# ---------- Menu principal ----------

func show_main() -> void:
	_clear()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_child(center)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	center.add_child(vb)
	vb.add_child(_label("FIGHT ROYAL", 64, Color(1, 0.9, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label("Niveau du roi %s   |   Pièces %s   |   Elo %d" % [Profile.fmt(Profile.king_level), Profile.fmt(Profile.coins), Profile.elo], 20, Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	row.add_child(_label("Difficulté :", 20))
	var opt := OptionButton.new()
	for d in DIFFS:
		opt.add_item(d)
	opt.select(Profile.match_difficulty)
	opt.add_theme_font_size_override("font_size", 20)
	opt.item_selected.connect(func(i: int): Profile.match_difficulty = i)
	row.add_child(opt)
	vb.add_child(row)
	vb.add_child(_button("Jouer (entraînement)", _start_training))
	vb.add_child(_button("Collection et deck", show_collection))
	vb.add_child(_button("Coffres (%d)" % Profile.chests.size(), show_chests))
	var ranked := _button("Compétitif (bientôt)", func(): pass)
	ranked.disabled = true
	vb.add_child(ranked)
	vb.add_child(_button("Quitter", func(): get_tree().quit()))
	var dev := _button("Outils de test : +5 coffres, +2000 pièces", func():
		Profile.grant_dev_pack()
		show_main())
	dev.modulate = Color(1, 1, 1, 0.55)
	vb.add_child(dev)
	if message != "":
		vb.add_child(_label(message, 18, Color(1, 0.5, 0.4), HORIZONTAL_ALIGNMENT_CENTER))


func _start_training() -> void:
	if Profile.deck.size() < Profile.DECK_SIZE:
		message = "Ton deck doit contenir %d cartes (collection et deck)." % Profile.DECK_SIZE
		show_main()
		return
	message = ""
	Profile.match_mode = "training"
	get_tree().change_scene_to_file("res://scenes/main.tscn")


# ---------- Coffres ----------

const STAR_COLORS := [Color(0.75, 0.75, 0.8), Color(0.45, 0.85, 0.5), Color(0.4, 0.65, 1.0), Color(0.75, 0.45, 1.0), Color(1.0, 0.82, 0.25)]


func show_chests() -> void:
	_clear()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_child(center)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	center.add_child(vb)
	vb.add_child(_label("Coffres", 44, Color(1, 0.9, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
	if Profile.chests.is_empty():
		vb.add_child(_label("Aucun coffre. Gagne un match pour en obtenir un !", 20, Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	else:
		vb.add_child(_label("%d coffre(s) en attente" % Profile.chests.size(), 20, Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
		var row := HFlowContainer.new()
		row.alignment = FlowContainer.ALIGNMENT_CENTER
		row.custom_minimum_size = Vector2(560, 0)
		for s in Profile.chests:
			var box := PanelContainer.new()
			box.add_child(_label("%d ★" % int(s), 26, STAR_COLORS[int(s) - 1]))
			row.add_child(box)
		vb.add_child(row)
		vb.add_child(_button("Ouvrir le premier coffre", func(): show_chest_result(Profile.open_chest())))
	vb.add_child(_button("Retour", show_main))


func show_chest_result(res: Dictionary) -> void:
	_clear()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_child(center)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	center.add_child(vb)
	var stars := int(res["stars"])
	vb.add_child(_label("Coffre %d étoile%s !" % [stars, "s" if stars > 1 else ""], 44, STAR_COLORS[stars - 1], HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_label("+ %s pièces" % Profile.fmt(int(res["coins"])), 26, Color(1, 0.9, 0.5), HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	for d in res["draws"]:
		var col := VBoxContainer.new()
		var t := CardTile.new()
		t.setup(d["id"], Profile.cards[d["id"]], Profile.level_of(d["id"]), false)
		col.add_child(t)
		var txt := "NOUVEAU !" if d["new"] else "+%s exemplaires" % Profile.fmt(int(d["copies"]))
		col.add_child(_label(txt, 15, Color(0.5, 1, 0.6) if d["new"] else Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
		if d["new"]:
			col.add_child(_label("+%s exemplaires" % Profile.fmt(int(d["copies"])), 13, Color(0.7, 0.75, 0.9), HORIZONTAL_ALIGNMENT_CENTER))
		row.add_child(col)
	vb.add_child(row)
	for u in res["unlocks"]:
		var form_name := "Évolution" if u["form"] == "evo" else "Héros"
		vb.add_child(_label("%s débloqué : %s" % [form_name, Profile.cards[u["id"]]["name"]], 24, Color(0.4, 1.0, 0.6) if u["form"] == "evo" else Color(1.0, 0.85, 0.3), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(_button("Continuer", show_chests))


# ---------- Collection et deck ----------

func show_collection() -> void:
	_clear()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	content.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	var head := HBoxContainer.new()
	head.add_child(_label("Collection et deck", 30, Color(1, 0.9, 0.4)))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	head.add_child(_label("Niveau du roi %s   |   Pièces %s      " % [Profile.fmt(Profile.king_level), Profile.fmt(Profile.coins)], 20, Color(0.85, 0.9, 1.0)))
	head.add_child(_button("Retour", show_main, 120.0))
	root.add_child(head)

	root.add_child(_label("Deck (%d/%d)" % [Profile.deck.size(), Profile.DECK_SIZE], 18, Color(0.7, 0.85, 1.0)))
	var deck_row := HBoxContainer.new()
	deck_row.add_theme_constant_override("separation", 8)
	for i in Profile.DECK_SIZE:
		if i < Profile.deck.size():
			deck_row.add_child(_tile(Profile.deck[i], true))
		else:
			var empty := ColorRect.new()
			empty.color = Color(0.15, 0.17, 0.27, 0.6)
			empty.custom_minimum_size = Vector2(84, 104)
			deck_row.add_child(empty)
	root.add_child(deck_row)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	root.add_child(body)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(grid)
	var ids: Array = Profile.cards.keys()
	ids.sort_custom(func(a, b): return int(Profile.cards[a]["cost"]) < int(Profile.cards[b]["cost"]))
	for id in ids:
		if Profile.owned.has(id):
			grid.add_child(_tile(id, false))

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(380, 0)
	body.add_child(panel)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 8)
	panel.add_child(dv)
	_fill_detail(dv)


func _tile(id: String, compact: bool) -> Control:
	var t := CardTile.new()
	t.setup(id, Profile.cards[id], Profile.level_of(id), compact)
	t.selected = id == selected_id
	t.in_deck = Profile.in_deck(id)
	t.evo_on = Profile.form_on(id, "evo")
	t.hero_on = Profile.form_on(id, "hero")
	t.pressed.connect(func():
		selected_id = id
		show_collection())
	return t


func _stat_line(data: Dictionary, level: int) -> String:
	var parts: Array = []
	var m := Profile.stat_mult(level)
	if data.has("hp"):
		parts.append("PV %s" % Profile.fmt(int(float(data["hp"]) * m)))
	if data.has("dmg") and float(data["dmg"]) > 0.0:
		parts.append("Dégâts %s" % Profile.fmt(int(float(data["dmg"]) * m)))
	if data.has("bolt_dmg"):
		parts.append("Dégâts %s" % Profile.fmt(int(float(data["bolt_dmg"]) * m)))
	return "   ".join(parts)


func _fill_detail(dv: VBoxContainer) -> void:
	if selected_id == "" or not Profile.owned.has(selected_id):
		dv.add_child(_label("Sélectionne une carte pour voir ses détails, l'améliorer ou l'ajouter au deck.", 18, Color(0.8, 0.8, 0.9)))
		return
	var id := selected_id
	var data: Dictionary = Profile.cards[id]
	var lvl := Profile.level_of(id)
	dv.add_child(_label(data["name"], 28, Color(1, 1, 1)))
	var type_names := {"troop": "Troupe", "building": "Bâtiment", "spell": "Sort"}
	dv.add_child(_label("%s  -  %s  -  coût %d" % [String(data.get("rarity", "")).capitalize(), type_names.get(data.get("type", "troop"), "Troupe"), int(data["cost"])], 16, Color(0.7, 0.8, 1.0)))
	dv.add_child(_label("Niveau %s" % Profile.fmt(lvl), 22, Color(1, 0.9, 0.5)))
	dv.add_child(_label(_stat_line(data, lvl), 17))
	if lvl < Profile.MAX_LEVEL:
		dv.add_child(_label("Au niveau %s : %s" % [Profile.fmt(lvl + 1), _stat_line(data, lvl + 1)], 15, Color(0.6, 0.9, 0.6)))
	var need := Profile.upgrade_copies_needed(lvl)
	var cost := Profile.upgrade_coins_cost(lvl)
	dv.add_child(_label("Exemplaires : %s / %s" % [Profile.fmt(int(Profile.owned[id]["copies"])), Profile.fmt(need)], 18))
	var up := _button("Améliorer (%s pièces)" % Profile.fmt(cost), func():
		Profile.upgrade(id)
		show_collection(), 340.0)
	up.disabled = not Profile.can_upgrade(id)
	dv.add_child(up)
	var dk := _button("Retirer du deck" if Profile.in_deck(id) else "Ajouter au deck", func():
		Profile.toggle_deck(id)
		show_collection(), 340.0)
	dk.disabled = not Profile.in_deck(id) and Profile.deck.size() >= Profile.DECK_SIZE
	dv.add_child(dk)
	if data.has("evolution"):
		var ev := CheckButton.new()
		ev.text = "Évolution (après %d cycle)" % int(data["evolution"].get("cycles", 1))
		ev.disabled = not bool(Profile.owned[id].get("evo", false))
		ev.button_pressed = Profile.form_on(id, "evo")
		ev.add_theme_font_size_override("font_size", 17)
		ev.toggled.connect(func(v: bool):
			Profile.set_form(id, "evo", v)
			show_collection())
		dv.add_child(ev)
	if data.has("hero"):
		var h: Dictionary = data["hero"]
		var hb := CheckButton.new()
		hb.text = "Héros : %s" % HERO_NAMES.get(h["ability"], h["ability"])
		hb.disabled = not bool(Profile.owned[id].get("hero", false))
		hb.button_pressed = Profile.form_on(id, "hero")
		hb.add_theme_font_size_override("font_size", 17)
		hb.toggled.connect(func(v: bool):
			Profile.set_form(id, "hero", v)
			show_collection())
		dv.add_child(hb)
		var cdn := float(h.get("cooldown", 0))
		dv.add_child(_label("Capacité : %d élixir%s" % [int(h["cost"]), ", recharge %d s" % int(cdn) if cdn > 0.0 else ", clic sur la zone"], 14, Color(0.8, 0.85, 1.0)))
