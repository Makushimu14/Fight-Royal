extends "res://tests/test_case.gd"
# Langue : français d'origine, anglais cherché dans i18n/en.json, choix sauvegardé, et aucun texte oublié dans le code.

const LangScript := preload("res://scripts/lang.gd")
const SafeFile := preload("res://scripts/safe_file.gd")
const MenuScript := preload("res://scripts/menu.gd")
const CardStats := preload("res://scripts/card_stats.gd")
const TutorialScript := preload("res://scripts/tutorial.gd")
const SCRIPTS_DIR := "res://scripts"
const CARDS_DIR := "res://data/cards"

var _saved_path: String
var _saved_language: String


func before_each() -> void:
	_saved_path = Lang.save_path
	_saved_language = Lang.language
	Lang.save_path = "user://test_language.json"
	SafeFile.remove(Lang.save_path)
	Lang.language = "fr"
	Lang.apply()


func after_each() -> void:
	SafeFile.remove(Lang.save_path)
	Lang.save_path = _saved_path
	Lang.language = _saved_language
	Lang.apply()


# ---------- Choix de la langue ----------

func test_language_names_match_codes() -> void:
	eq(Lang.NAMES.size(), Lang.CODES.size())
	check(Lang.CODES.has("fr") and Lang.CODES.has("en"), "français et anglais")


func test_the_system_language_decides_the_first_launch() -> void:
	eq(LangScript.system_language("fr"), "fr")
	eq(LangScript.system_language("fr_FR"), "fr")
	eq(LangScript.system_language("fr_CA"), "fr")
	eq(LangScript.system_language("en_US"), "en")
	eq(LangScript.system_language("de"), "en", "toute autre langue : anglais")
	eq(LangScript.system_language(""), "en")


func test_language_can_be_asked_on_the_command_line() -> void:
	eq(LangScript.requested(PackedStringArray(["--lang=en"])), "en")
	eq(LangScript.requested(PackedStringArray(["--shot=a.png", "--lang=fr"])), "fr")
	eq(LangScript.requested(PackedStringArray(["--lang=xx"])), "", "langue inconnue")
	eq(LangScript.requested(PackedStringArray()), "")


func test_tests_and_captures_do_not_read_the_user_settings() -> void:
	check(not Lang.enabled, "pas de réglage lu pendant les tests")
	eq(Lang.language, "fr", "les tests sont en français")
	check(not LangScript.should_follow_user("headless", PackedStringArray()))
	check(not LangScript.should_follow_user("windows", PackedStringArray(["--shot=a.png"])))
	check(not LangScript.should_follow_user("windows", PackedStringArray(["--autotest"])))
	check(LangScript.should_follow_user("windows", PackedStringArray()), "en jeu normal : oui")


func test_the_choice_is_saved_and_read_back() -> void:
	eq(Lang.load_settings(), "", "rien de sauvegardé")
	Lang.set_language("en")
	eq(Lang.load_settings(), "en")
	Lang.set_language("fr")
	eq(Lang.load_settings(), "fr")


func test_an_unknown_language_is_refused() -> void:
	Lang.set_language("xx")
	eq(Lang.language, "fr")
	eq(Lang.load_settings(), "", "rien n'est sauvegardé")


func test_a_broken_settings_file_gives_no_language() -> void:
	var f := FileAccess.open(Lang.save_path, FileAccess.WRITE)
	f.store_string("{ pas du json")
	f.close()
	eq(Lang.load_settings(), "")
	SafeFile.write(Lang.save_path, JSON.stringify({"language": "klingon"}))
	eq(Lang.load_settings(), "", "langue inconnue dans le fichier")


func test_changing_language_tells_the_screens() -> void:
	var calls := [0]
	var count := func(): calls[0] += 1
	Lang.changed.connect(count)
	Lang.set_language("en")
	Lang.changed.disconnect(count)
	eq(calls[0], 1)


# ---------- Traduction ----------

func test_french_is_shown_as_written() -> void:
	eq(TranslationServer.translate("Réglages"), "Réglages")
	eq(TranslationServer.translate("Retour"), "Retour")


func test_english_is_shown_after_the_switch() -> void:
	Lang.set_language("en")
	eq(TranslationServer.translate("Réglages"), "Settings")
	eq(TranslationServer.translate("Retour"), "Back")
	Lang.set_language("fr")
	eq(TranslationServer.translate("Retour"), "Retour", "retour au français")


func test_decimal_numbers_follow_the_language() -> void:
	eq(Lang.decimal("3.5"), "3,5")
	Lang.set_language("en")
	eq(Lang.decimal("3.5"), "3.5")


func test_card_statistics_are_shown_in_english() -> void:
	var card: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards/tour_fleches.json"))
	Lang.set_language("en")
	var labels: Array = []
	for row in CardStats.rows(card, 1.0):
		labels.append(row.get("label", row.get("title", "")))
	check(labels.has("Hit points"), "points de vie en anglais")
	check(not labels.has("Points de vie"), "plus de français")
	eq(TranslationServer.translate("Tour à Flèches"), "Arrow Tower")
	eq(TranslationServer.translate("Œil du cyclone"), "Eye of the Cyclone")


func test_a_text_without_translation_stays_french() -> void:
	Lang.set_language("en")
	eq(TranslationServer.translate("Un texte que personne n'a traduit"), "Un texte que personne n'a traduit")


func test_the_settings_screen_follows_the_language() -> void:
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.show_settings()
	var choice := _find(menu, "LanguageChoice") as OptionButton
	check(choice != null, "choix de la langue")
	eq(choice.selected, Lang.CODES.find("fr"))
	choice.select(Lang.CODES.find("en"))
	choice.item_selected.emit(Lang.CODES.find("en"))
	eq(Lang.language, "en")
	var again := _find(menu, "LanguageChoice") as OptionButton
	eq(again.selected, Lang.CODES.find("en"), "l'écran est redessiné avec l'anglais choisi")
	check(_all_texts(menu).has("Settings"), "titre en anglais")
	host.remove_child(menu)
	menu.free()


# ---------- Fichier de traduction ----------

func test_no_text_of_the_code_is_missing_from_the_english_file() -> void:
	var table := Lang.messages("en")
	check(table.size() > 0, "le fichier anglais est lu")
	var missing: Array = []
	for key in _texts_in_code() + _constant_texts():
		if not table.has(key):
			missing.append(key)
	eq(missing, [], "textes du code sans traduction anglaise")


func test_every_english_text_is_used_by_the_code() -> void:
	var source := _all_source()
	var unused: Array = []
	for key in Lang.messages("en"):
		var escaped := String(key).replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n")
		if not source.contains("\"" + escaped + "\""):
			unused.append(key)
	eq(unused, [], "traductions dont le texte n'est plus dans le code")


func test_translations_keep_their_placeholders() -> void:
	var table := Lang.messages("en")
	var regex := RegEx.create_from_string("%[-+ 0#]*\\d*(?:\\.\\d+)?[sdfx]")
	for key in table:
		check(String(table[key]).strip_edges() != "", "traduction vide : " + key)
		eq(regex.search_all(String(table[key])).size(), regex.search_all(String(key)).size(), "marques de format : " + key)


func test_the_english_file_is_in_the_export() -> void:
	var cfg := ConfigFile.new()
	eq(cfg.load("res://export_presets.cfg"), OK)
	check(str(cfg.get_value("preset.0", "include_filter")).contains("i18n/*.json"), "traductions embarquées")


# ---------- Outils ----------

# Textes écrits entre guillemets dans les appels tr("..."), TranslationServer.translate("...") et Lang.mark("...") du code.
func _texts_in_code() -> Array:
	var regex := RegEx.create_from_string("(?:\\btr|\\b_t|\\btranslate|\\bLang\\.mark)\\(\"((?:[^\"\\\\\\n]|\\\\.)*)\"")
	var out: Array = []
	for text in _sources():
		for line in text.split("\n"):
			if line.strip_edges().begins_with("#"):
				continue  # un tr("...") cité dans un commentaire n'est pas un texte du jeu
			for m in regex.search_all(line):
				var key: String = m.get_string(1).c_unescape()
				if not out.has(key):
					out.append(key)
	return out


# Textes gardés dans des constantes (tableaux ou chaînes) : le code les traduit au moment de les afficher.
func _constant_texts() -> Array:
	var out: Array = Array(Display.LABELS)
	out.append(Display.EMBEDDED_NOTE)
	out.append_array(MenuScript.DIFFS)
	out.append_array(MenuScript.SORT_LABELS)
	for tab in MenuScript.STAT_TABS:
		out.append(tab[1])
	out.append_array(MenuScript.HERO_NAMES.values())
	out.append_array(_card_texts())
	for step in TutorialScript.STEPS:
		out.append(step["text"])
	return out


# Noms écrits dans les fiches des cartes : cartes, capacités de héros, créatures invoquées.
func _card_texts() -> Array:
	var out: Array = []
	for file in DirAccess.get_files_at(CARDS_DIR):
		if file.ends_with(".json"):
			_collect_names(JSON.parse_string(FileAccess.get_file_as_string(CARDS_DIR + "/" + file)), out)
	return out


func _collect_names(node: Variant, out: Array) -> void:
	if node is Dictionary:
		for key in node:
			if key == "name" and node[key] is String and not out.has(node[key]):
				out.append(node[key])
			_collect_names(node[key], out)
	elif node is Array:
		for item in node:
			_collect_names(item, out)


func _sources() -> Array:
	var out: Array = []
	for file in DirAccess.get_files_at(SCRIPTS_DIR):
		if file.ends_with(".gd"):
			out.append(FileAccess.get_file_as_string(SCRIPTS_DIR + "/" + file))
	return out


func _all_source() -> String:
	var parts := PackedStringArray(_sources())
	for file in DirAccess.get_files_at(CARDS_DIR):
		if file.ends_with(".json"):
			parts.append(FileAccess.get_file_as_string(CARDS_DIR + "/" + file))
	return "\n".join(parts)


func _find(root: Node, node_name: String) -> Node:
	return root.find_child(node_name, true, false)


func _all_texts(root: Node) -> Array:
	var out: Array = []
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Label:
			out.append(n.text)
		stack.append_array(n.get_children())
	return out
