extends Node
# Profil du joueur (autoload « Profile ») : collection, niveaux, pièces, deck, Elo, sauvegarde locale.
# Un seul profil local, enregistré dans user://profile.json.

const CardDB := preload("res://scripts/card_db.gd")
const SAVE_PATH := "user://profile.json"
const MAX_LEVEL := 2147483647
const DECK_SIZE := 8
const KING_CARDS_NEEDED := 10

# Valeurs de départ provisoires : tout est débloqué pour pouvoir tout tester.
# À retirer quand les coffres donneront les cartes, évolutions et héros.
const DEV_START_COINS := 2000
const DEV_START_COPIES := 30
const DEFAULT_DECK := ["soldat", "archers", "gobelins", "gardien_mousse", "alchimiste", "braisillon", "eclair_chaine", "phare_sombre"]

var cards := {}  # définitions de toutes les cartes (depuis data/cards)
var coins := 0
var king_level := 1
var owned := {}  # id -> {"level": int, "copies": int, "evo": bool, "hero": bool}
var deck: Array = []
var deck_forms := {}  # id -> {"evo": bool, "hero": bool}
var elo := 0
var ranked_games := 0

# Paramètres de la prochaine partie (0 facile, 1 normal, 2 difficile)
var match_difficulty := 1
var match_mode := "training"


func _ready() -> void:
	cards = CardDB.load_all()
	load_profile()


# ---------- Niveaux et coûts ----------

static func stat_mult(level: int) -> float:
	return 1.0 + 0.1 * float(level - 1)


static func upgrade_copies_needed(level: int) -> int:
	return 2 + int(floor(pow(float(level), 1.5) / 4.0))


static func upgrade_coins_cost(level: int) -> int:
	return upgrade_copies_needed(level) * 50


func level_of(id: String) -> int:
	return int(owned[id]["level"]) if owned.has(id) else 1


func can_upgrade(id: String) -> bool:
	if not owned.has(id):
		return false
	var lvl := level_of(id)
	if lvl >= MAX_LEVEL:
		return false
	return int(owned[id]["copies"]) >= upgrade_copies_needed(lvl) and coins >= upgrade_coins_cost(lvl)


func upgrade(id: String) -> bool:
	if not can_upgrade(id):
		return false
	var lvl := level_of(id)
	owned[id]["copies"] = int(owned[id]["copies"]) - upgrade_copies_needed(lvl)
	coins -= upgrade_coins_cost(lvl)
	owned[id]["level"] = lvl + 1
	_update_king()
	save_profile()
	return true


# La tour du roi monte dès que 10 cartes ont un niveau au moins égal au sien.
func _update_king() -> void:
	while king_level < MAX_LEVEL:
		var n := 0
		for id in owned:
			if int(owned[id]["level"]) >= king_level:
				n += 1
		if n < KING_CARDS_NEEDED:
			break
		king_level += 1


# ---------- Deck ----------

func in_deck(id: String) -> bool:
	return deck.has(id)


func toggle_deck(id: String) -> void:
	if not owned.has(id):
		return
	if deck.has(id):
		deck.erase(id)
	elif deck.size() < DECK_SIZE:
		deck.append(id)
	save_profile()


func set_form(id: String, form: String, value: bool) -> void:
	if not deck_forms.has(id):
		deck_forms[id] = {"evo": false, "hero": false}
	deck_forms[id][form] = value
	save_profile()


func form_on(id: String, form: String) -> bool:
	if not owned.has(id) or not bool(owned[id].get(form, false)):
		return false
	var key := "evolution" if form == "evo" else "hero"
	if not cards.get(id, {}).has(key):
		return false
	return bool(deck_forms.get(id, {}).get(form, false))


# ---------- Affichage ----------

static func fmt(n: int) -> String:
	var a := absi(n)
	if a >= 1000000000:
		return "%.1f Md" % (float(n) / 1000000000.0)
	if a >= 1000000:
		return "%.1f M" % (float(n) / 1000000.0)
	if a >= 10000:
		return "%.1f k" % (float(n) / 1000.0)
	return str(n)


# ---------- Sauvegarde ----------

func _default_profile() -> void:
	coins = DEV_START_COINS
	king_level = 1
	owned = {}
	for id in cards:
		owned[id] = {"level": 1, "copies": DEV_START_COPIES, "evo": true, "hero": true}
	deck = []
	for id in DEFAULT_DECK:
		if owned.has(id):
			deck.append(id)
	for id in cards:
		if deck.size() >= DECK_SIZE:
			break
		if not deck.has(id):
			deck.append(id)
	deck_forms = {}
	for id in deck:
		deck_forms[id] = {"evo": true, "hero": true}
	elo = 0
	ranked_games = 0


func save_profile() -> void:
	var data := {
		"version": 1,
		"coins": coins,
		"king_level": king_level,
		"owned": owned,
		"deck": deck,
		"deck_forms": deck_forms,
		"elo": elo,
		"ranked_games": ranked_games,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_error("Impossible d'écrire " + SAVE_PATH)
		return
	f.store_string(JSON.stringify(data))


func load_profile() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		_default_profile()
		save_profile()
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Profil illisible, un nouveau profil est créé.")
		_default_profile()
		save_profile()
		return
	coins = int(parsed.get("coins", 0))
	king_level = maxi(1, int(parsed.get("king_level", 1)))
	elo = maxi(0, int(parsed.get("elo", 0)))
	ranked_games = int(parsed.get("ranked_games", 0))
	owned = {}
	var raw: Dictionary = parsed.get("owned", {})
	for id in raw:
		if cards.has(id):
			owned[id] = {
				"level": maxi(1, int(raw[id].get("level", 1))),
				"copies": int(raw[id].get("copies", 0)),
				"evo": bool(raw[id].get("evo", false)),
				"hero": bool(raw[id].get("hero", false)),
			}
	deck = []
	for id in parsed.get("deck", []):
		if owned.has(id) and not deck.has(id) and deck.size() < DECK_SIZE:
			deck.append(id)
	deck_forms = parsed.get("deck_forms", {})
