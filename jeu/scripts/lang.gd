extends Node
# Langue du jeu (autoload « Lang ») : français (langue d'origine de tous les textes) ou anglais.
#
# Les textes du code sont écrits en français et passent par tr("...") : le français est donc le texte de référence, il
# s'affiche tel quel, et l'anglais est cherché dans i18n/en.json (« texte français » → « texte anglais »). Un texte sans
# traduction reste en français : rien ne casse, mais un test refuse qu'un tr("...") du code manque dans le fichier.
# Choix sauvegardé dans user://language.json. Au premier lancement, la langue de Windows décide (français, sinon anglais).
# Les tests et les captures restent en français, sauf avec --lang=en (captures seulement).

const CODES := ["fr", "en"]
const NAMES := ["Français", "English"]  # noms des langues : écrits dans leur langue, jamais traduits
const SafeFile := preload("res://scripts/safe_file.gd")
const MESSAGES_FILE := "res://i18n/%s.json"

signal changed

var language := "fr"
var save_path := "user://language.json"
var enabled := true  # faux pendant les tests et les captures : ni sauvegarde lue, ni langue de Windows


func _ready() -> void:
	var user_args := OS.get_cmdline_user_args()
	enabled = should_follow_user(DisplayServer.get_name(), user_args)
	for code in CODES:
		install(code)
	var wanted := requested(user_args)
	if wanted != "":
		language = wanted
	elif enabled:
		language = initial_language()
	apply()


static func should_follow_user(server: String, user_args: PackedStringArray) -> bool:
	if server == "headless":
		return false
	for a in user_args:
		if a.begins_with("--shot") or a == "--autotest":
			return false
	return true


# Langue demandée sur la ligne de commande (--lang=en), ou "" : sert aux captures.
static func requested(user_args: PackedStringArray) -> String:
	for a in user_args:
		if a.begins_with("--lang=") and CODES.has(a.substr(7)):
			return a.substr(7)
	return ""


# Français si Windows est en français, anglais pour toute autre langue.
static func system_language(locale: String) -> String:
	return "fr" if locale.begins_with("fr") else "en"


# Textes traduits d'une langue : {texte français: texte traduit}. Vide pour le français, ou si le fichier manque.
static func messages(code: String) -> Dictionary:
	var path := MESSAGES_FILE % code
	if code == "fr" or not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return json.data


# Ajoute les traductions d'une langue au serveur de traduction de Godot.
func install(code: String) -> void:
	var table := messages(code)
	if table.is_empty():
		return
	var translation := Translation.new()
	translation.locale = code
	for key in table:
		translation.add_message(key, str(table[key]))
	TranslationServer.add_translation(translation)


# Langue de départ : celle sauvegardée, sinon celle de Windows.
func initial_language() -> String:
	var saved := load_settings()
	return saved if saved != "" else system_language(OS.get_locale_language())


# Marque un texte traduit plus loin, au moment de l'afficher : il reste tel quel (le journal des parties le garde en
# français), mais le test de traduction le voit.
func mark(text: String) -> String:
	return text


# Écrit un nombre décimal comme la langue le veut : virgule en français, point en anglais.
func decimal(text: String) -> String:
	return text.replace(".", ",") if language == "fr" else text


func apply() -> void:
	TranslationServer.set_locale(language)


func set_language(code: String) -> void:
	if not CODES.has(code):
		return
	language = code
	apply()
	save_settings()
	changed.emit()


func save_settings() -> void:
	SafeFile.write(save_path, JSON.stringify({"language": language}))


# Langue sauvegardée, ou "" s'il n'y en a pas de valable.
func load_settings() -> String:
	var saved: Variant = SafeFile.read(save_path, "language")["data"]
	if saved == null:
		return ""
	var code := str(saved["language"])
	return code if CODES.has(code) else ""
