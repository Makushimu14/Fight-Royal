extends Node
# Profil du joueur (autoload « Profile ») : collection, niveaux, pièces, coffres, deck, Elo, sauvegarde locale.
# Un seul profil local, enregistré dans user://profile.json.

const CardDB := preload("res://scripts/card_db.gd")
const League := preload("res://scripts/league.gd")
const ChestRules := preload("res://scripts/chest_rules.gd")
const LeagueSim := preload("res://scripts/league_sim.gd")
const Opponents := preload("res://scripts/opponents.gd")
const AiDecks := preload("res://scripts/ai_decks.gd")
const SafeFile := preload("res://scripts/safe_file.gd")
const SAVE_PATH := "user://profile.json"
const MAX_LEVEL := 2147483647
const DECK_SIZE := 8
const KING_CARDS_NEEDED := 10

# Cartes de départ (niveau 1, sans évolution ni héros).
const STARTER_CARDS := ["soldat", "archers", "gobelins", "gardien_mousse", "alchimiste", "braisillon", "eclair_chaine", "phare_sombre"]

# Règles des coffres (étoiles, rareté, déblocages) : communes au joueur et aux joueurs fictifs, voir chest_rules.gd.
const CHEST_STAR_WEIGHTS := ChestRules.STAR_WEIGHTS
const RARITY_WEIGHTS := ChestRules.RARITY_WEIGHTS
const UNLOCK_CHANCE := ChestRules.UNLOCK_CHANCE

const RANKED_SEASON_GAMES := 500  # parties classées par saison : l'Elo repart à 0 ensuite
const BALANCE_COUNT := 3  # cartes les plus (moins) utilisées nerfées (buffées) à chaque fin de saison
const NERF_FACTOR := 0.9
const BUFF_FACTOR := 1.1

var cards := {}  # définitions de toutes les cartes (depuis data/cards)
var coins := 0
var king_level := 1
var owned := {}  # id -> {"level": int, "copies": int, "evo": bool, "hero": bool}
var chests: Array = []  # étoiles de chaque coffre non ouvert
const DECK_COUNT := 5
var decks: Array = []  # 5 decks préparés : {"name", "cards", "forms"}
var active_deck := 0  # numéro du deck utilisé en match
var deck: Array = []  # cartes du deck actif (même tableau que decks[active_deck]["cards"])
var deck_forms := {}  # formes du deck actif : id -> {"evo": bool, "hero": bool}
var elo := 0
var ranked_games := 0
var season := 1
var usage := {}  # id -> déploiements de la saison en cours (joueur et IA confondus, parties classées)
var dmg_mult := {}  # id -> multiplicateur de dégâts cumulé par l'équilibrage de saison
var season_history: Array = []  # une entrée par saison terminée : {"season", "elo", "rank", "games", "players"}
var league_targets: Array = []  # Elo de fin de saison de chaque joueur fictif
var league_ranks: Array = []  # place de chaque joueur fictif à la saison précédente (0 = aucune)
var league_prev_targets: Array = []  # objectifs d'Elo de la saison précédente (sert à rattraper la progression des joueurs fictifs)
var league_states := {}  # numéro du joueur fictif -> collection en début de saison (absent : joueur jamais rencontré, état de départ)
var league_dirty := false  # les états de la ligue ont changé et doivent être sauvegardés
var pending_summary := {}  # résumé de la dernière fin de saison, affiché une fois dans le menu
var rng := RandomNumberGenerator.new()
var save_path := SAVE_PATH  # modifiable par les tests pour ne pas toucher au vrai profil
var load_notice := ""  # problème rencontré au chargement, affiché une fois dans le menu

# Paramètres de la prochaine partie (0 facile, 1 normal, 2 difficile)
var match_difficulty := 1

# Tri des cartes dans la collection (préférence sauvegardée).
const CARD_SORTS := ["cost", "name", "level"]
var collection_sort := "cost"
var collection_sort_desc := false
var match_mode := "training"  # "training" ou "tutorial" (sans Elo ni récompense), ou "ranked"
var opponent := {}  # adversaire de la prochaine partie classée (voir opponents.gd)


func _ready() -> void:
	rng.randomize()
	cards = CardDB.load_all()
	load_profile()


# ---------- Niveaux et coûts ----------

static func stat_mult(level: int) -> float:
	return 1.0 + 0.1 * float(level - 1)


static func upgrade_copies_needed(level: int) -> int:
	return ChestRules.copies_needed(level)


static func upgrade_coins_cost(level: int) -> int:
	return ChestRules.coins_cost(level)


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


# ---------- Elo (mode compétitif) ----------

# Victoire : +20 +4 par tour ennemie détruite +3 par tour alliée encore en vie.
# Défaite : -(30 -2 par tour ennemie détruite -2 par tour alliée en vie).
# La tour du roi détruite compte pour 3 tours ; les nombres sont bornés entre 0 et 3.
static func elo_delta(won: bool, enemy_towers_destroyed: int, own_towers_alive: int) -> int:
	var destroyed := clampi(enemy_towers_destroyed, 0, 3)
	var alive := clampi(own_towers_alive, 0, 3)
	if won:
		return 20 + 4 * destroyed + 3 * alive
	return -(30 - 2 * destroyed - 2 * alive)


# Enregistre une partie classée. winner : 0 = joueur, 1 = adversaire, -1 = égalité (Elo inchangé).
# L'Elo ne descend jamais sous 0. Une victoire donne aussi un coffre et des pièces.
func record_ranked_result(winner: int, crowns_won: int, own_towers_alive: int) -> Dictionary:
	var delta := 0
	if winner == 0:
		delta = elo_delta(true, crowns_won, own_towers_alive)
	elif winner == 1:
		delta = elo_delta(false, crowns_won, own_towers_alive)
	delta = maxi(delta, -elo)
	elo += delta
	ranked_games += 1
	var res := {"delta": delta, "elo": elo, "games": ranked_games, "reward": {}}
	if winner == 0:
		res["reward"] = award_victory()
	else:
		save_profile()
	if ranked_games >= RANKED_SEASON_GAMES:
		res["season_end"] = end_season()
	return res


# ---------- Saisons, équilibrage des cartes et classement ----------

# Compte un déploiement de carte (joueur ou IA) pour l'équilibrage de fin de saison.
func record_card_use(id: String) -> void:
	usage[id] = int(usage.get(id, 0)) + 1


# Les 3 cartes les plus utilisées perdent 10 % de dégâts, les 3 moins utilisées en gagnent 10 %.
# Les effets se cumulent d'une saison à l'autre sans bornes ; en cas d'égalité, le hasard départage.
func _balance_cards() -> Dictionary:
	var rows: Array = []
	for id in cards:
		rows.append([int(usage.get(id, 0)), rng.randf(), id])
	rows.sort_custom(func(a, b): return a[0] > b[0] or (a[0] == b[0] and a[1] < b[1]))
	var n := mini(BALANCE_COUNT, rows.size() / 2)
	var nerfed: Array = []
	var buffed: Array = []
	for i in n:
		nerfed.append(rows[i][2])
		buffed.append(rows[rows.size() - 1 - i][2])
	for id in nerfed:
		dmg_mult[id] = float(dmg_mult.get(id, 1.0)) * NERF_FACTOR
	for id in buffed:
		dmg_mult[id] = float(dmg_mult.get(id, 1.0)) * BUFF_FACTOR
	return {"nerfed": nerfed, "buffed": buffed}


# Place actuelle du joueur parmi les joueurs fictifs (qui progressent avec la saison).
# « Horloge » de la ligue : stade de la saison utilisé pour afficher l'Elo des joueurs fictifs. Elle suit les parties du joueur,
# mais avance plus vite s'il monte plus vite que la ligue (l'Elo médian des joueurs fictifs doit pouvoir rejoindre le sien).
func league_clock() -> int:
	if league_targets.is_empty():
		return ranked_games
	var sorted: Array = league_targets.duplicate()
	sorted.sort()
	var median := int(sorted[sorted.size() / 2])
	if median <= 0:
		return ranked_games
	var needed := int(round(float(League.SEASON_GAMES) * float(elo) / float(median)))
	return clampi(maxi(ranked_games, needed), 0, League.SEASON_GAMES)


func current_rank() -> int:
	var clock := league_clock()
	var values: Array = []
	for t in league_targets:
		values.append(League.current_elo(int(t), clock))
	return League.rank_of(elo, values)


# Termine la saison : place finale, équilibrage des cartes, nouvelle saison avec Elo à 0.
func end_season() -> Dictionary:
	var final_elo := elo
	var final_games := ranked_games
	var rank := League.rank_of(final_elo, league_targets)
	var balance := _balance_cards()
	season_history.append({"season": season, "elo": final_elo, "rank": rank, "games": final_games, "players": league_targets.size() + 1})
	league_ranks = League.assign_ranks(league_targets)
	league_prev_targets = league_targets.duplicate()
	league_targets = League.next_season_targets(league_targets, rng)
	var summary := {"season": season, "elo": final_elo, "rank": rank, "players": league_targets.size() + 1, "nerfed": balance["nerfed"], "buffed": balance["buffed"]}
	season += 1
	elo = 0
	ranked_games = 0
	usage = {}
	pending_summary = summary
	save_profile()
	return summary


func take_season_summary() -> Dictionary:
	var s := pending_summary
	pending_summary = {}
	save_profile()
	return s


# Adversaire du prochain match classé, tiré dans la ligue.
func pick_opponent() -> Dictionary:
	var o := Opponents.pick_from_league(elo, king_level, ranked_games, league_targets, league_ranks, season, rng)
	if o.has("league_id"):
		_attach_progression(o)
	return o


# Collection d'un joueur fictif en début de saison : rattrape les saisons qu'il a « jouées » depuis le dernier calcul.
func league_state(index: int) -> Dictionary:
	var st: Dictionary = league_states.get(index, {})
	if st.is_empty():
		st = LeagueSim.new_state(STARTER_CARDS, cards)
	if int(st["season"]) < season:
		var target := int(league_prev_targets[index]) if index < league_prev_targets.size() else int(league_targets[index])
		LeagueSim.advance_seasons(st, season, target, index, cards)
		league_states[index] = st
		league_dirty = true
	return st


# Donne à un adversaire de la ligue sa propre collection : niveaux de cartes, deck, formes et niveau de roi.
func _attach_progression(o: Dictionary) -> void:
	var index := int(o["league_id"])
	var start := league_state(index)
	# stade de la saison de l'adversaire : celui où il avait l'Elo affiché (voir Opponents.pick_from_league)
	var games := int(o.get("league_games", ranked_games))
	var now := LeagueSim.state_after(start, int(league_targets[index]), games, index, cards)
	var adapt := int(o["elo"]) >= Opponents.ADAPT_MIN_ELO
	var deck_rng := LeagueSim.make_rng(index, season + 1000 + ranked_games)
	var deck_ids := AiDecks.for_league(now, cards, dmg_mult, adapt, int(o["elo"]), deck_rng)
	o["king_level"] = int(now["king"])
	o["level"] = int(now["king"])
	o["levels"] = LeagueSim.levels_of(now)
	o["deck"] = deck_ids
	o["forms"] = LeagueSim.forms_of(now, deck_ids, cards)
	o["cards_owned"] = (now["owned"] as Dictionary).size()


# ---------- Coffres et récompenses ----------

func _weighted_index(weights: Array) -> int:
	return ChestRules.weighted_index(weights, rng)


# Un coffre 1 étoile peut devenir un coffre de 2 à 5 étoiles.
func roll_chest_stars() -> int:
	return ChestRules.roll_stars(rng)


# Récompense d'une victoire : un coffre et la moitié du coût d'amélioration d'une carte au niveau du roi.
func award_victory() -> Dictionary:
	var gained := upgrade_coins_cost(king_level) / 2
	var stars := roll_chest_stars()
	coins += gained
	chests.append(stars)
	save_profile()
	return {"coins": gained, "stars": stars}


func _pick_card() -> String:
	return ChestRules.pick_card(cards, rng)


func _unlock_candidates() -> Array:
	return ChestRules.unlock_candidates(owned, cards)


# Ouvre le premier coffre : n tirages de cartes, des pièces et, dès 3 étoiles, une chance de débloquer évolution ou héros.
func open_chest() -> Dictionary:
	if chests.is_empty():
		return {}
	var stars: int = int(chests.pop_front())
	var copies_per_draw := upgrade_copies_needed(king_level)
	var coins_gain := stars * (upgrade_coins_cost(king_level) / 2)
	coins += coins_gain
	var draws: Array = []
	var unlocks: Array = []
	for i in stars:
		var id := _pick_card()
		var is_new := not owned.has(id)
		if is_new:
			owned[id] = {"level": 1, "copies": 0, "evo": false, "hero": false}
		owned[id]["copies"] = int(owned[id]["copies"]) + copies_per_draw
		draws.append({"id": id, "copies": copies_per_draw, "new": is_new})
		var chance: float = UNLOCK_CHANCE.get(stars, 0.0)
		if chance > 0.0 and rng.randf() < chance:
			var cand := _unlock_candidates()
			if not cand.is_empty():
				var pick: Array = cand[rng.randi() % cand.size()]
				owned[pick[0]][pick[1]] = true
				unlocks.append({"id": pick[0], "form": pick[1]})
	_update_king()
	save_profile()
	return {"stars": stars, "coins": coins_gain, "draws": draws, "unlocks": unlocks}


# Outil de test provisoire : ajoute des coffres et des pièces.
func grant_dev_pack() -> void:
	coins += 2000
	for i in 5:
		chests.append(roll_chest_stars())
	save_profile()


# ---------- Deck ----------

# Recopie le deck de travail dans la liste des decks (avant de changer de deck ou de sauvegarder).
func _sync_active() -> void:
	if decks.is_empty():
		return
	decks[active_deck]["cards"] = deck
	decks[active_deck]["forms"] = deck_forms


func _empty_decks() -> void:
	decks = []
	for i in DECK_COUNT:
		decks.append({"name": "Deck %d" % (i + 1), "cards": [], "forms": {}})
	active_deck = 0
	deck = decks[0]["cards"]
	deck_forms = decks[0]["forms"]


# Choisit le deck utilisé en match (et modifié dans l'écran de collection).
func select_deck(index: int) -> void:
	if index < 0 or index >= decks.size():
		return
	_sync_active()
	active_deck = index
	deck = decks[index]["cards"]
	deck_forms = decks[index]["forms"]
	save_profile()


func deck_name(index: int) -> String:
	return String(decks[index]["name"]) if index >= 0 and index < decks.size() else ""


func deck_size_of(index: int) -> int:
	if index < 0 or index >= decks.size():
		return 0
	_sync_active()
	return (decks[index]["cards"] as Array).size()


func rename_deck(index: int, new_name: String) -> void:
	var n := new_name.strip_edges().left(14)
	if index < 0 or index >= decks.size() or n == "":
		return
	decks[index]["name"] = n
	save_profile()


# Copie le contenu d'un deck dans un autre (cartes et formes).
func copy_deck(from_index: int, to_index: int) -> void:
	if from_index == to_index or from_index < 0 or to_index < 0 or from_index >= decks.size() or to_index >= decks.size():
		return
	_sync_active()
	decks[to_index]["cards"] = (decks[from_index]["cards"] as Array).duplicate()
	decks[to_index]["forms"] = (decks[from_index]["forms"] as Dictionary).duplicate(true)
	if to_index == active_deck:
		deck = decks[to_index]["cards"]
		deck_forms = decks[to_index]["forms"]
	save_profile()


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

# Nouveau profil : 8 cartes de départ au niveau 1. Avec dev = true, tout est débloqué (tests).
# Change le tri. Le niveau se lit d'abord du plus haut au plus bas ; le coût et le nom dans l'ordre croissant.
func set_collection_sort(key: String) -> void:
	if not CARD_SORTS.has(key):
		return
	collection_sort = key
	collection_sort_desc = key == "level"
	save_profile()


func toggle_collection_sort_direction() -> void:
	collection_sort_desc = not collection_sort_desc
	save_profile()


# Nom comparable : sans majuscules ni accents (« Épouvantail » se range à la lettre E).
static func sort_name(text: String) -> String:
	var out := text.to_lower()
	for pair in [["à", "a"], ["â", "a"], ["ä", "a"], ["é", "e"], ["è", "e"], ["ê", "e"], ["ë", "e"], ["î", "i"], ["ï", "i"],
			["ô", "o"], ["ö", "o"], ["ù", "u"], ["û", "u"], ["ü", "u"], ["ç", "c"], ["œ", "oe"]]:
		out = out.replace(pair[0], pair[1])
	return out


# Les cartes données, rangées selon le tri choisi. À valeur égale : coût croissant puis nom.
func sorted_cards(ids: Array) -> Array:
	var keys := {}
	for id in ids:
		var cost := int(cards[id]["cost"])
		var label := sort_name(String(cards[id]["name"]))
		var main_key: Variant = cost
		if collection_sort == "name":
			main_key = label
		elif collection_sort == "level":
			main_key = level_of(id)
		keys[id] = [main_key, cost, label]
	var out := ids.duplicate()
	var desc := collection_sort_desc
	out.sort_custom(func(a, b):
		var ka: Array = keys[a]
		var kb: Array = keys[b]
		if ka[0] != kb[0]:
			return ka[0] > kb[0] if desc else ka[0] < kb[0]
		if ka[1] != kb[1]:
			return ka[1] < kb[1]
		return ka[2] < kb[2])
	return out


func _default_profile(dev: bool = false) -> void:
	coins = 2000 if dev else 0
	king_level = 1
	owned = {}
	chests = []
	collection_sort = "cost"
	collection_sort_desc = false
	_empty_decks()
	var ids: Array = cards.keys() if dev else STARTER_CARDS
	for id in ids:
		if cards.has(id):
			owned[id] = {"level": 1, "copies": 30 if dev else 0, "evo": dev, "hero": dev}
	for id in STARTER_CARDS:
		if owned.has(id) and deck.size() < DECK_SIZE:
			deck.append(id)
			deck_forms[id] = {"evo": true, "hero": true}
	elo = 0
	ranked_games = 0
	season = 1
	usage = {}
	dmg_mult = {}
	season_history = []
	league_targets = League.initial_targets(League.PLAYER_COUNT, rng)
	league_ranks = []
	league_ranks.resize(League.PLAYER_COUNT)
	league_ranks.fill(0)
	league_prev_targets = []
	league_states = {}
	league_dirty = true
	pending_summary = {}


func save_profile() -> void:
	_sync_active()
	var data := {
		"version": 2,
		"coins": coins,
		"king_level": king_level,
		"owned": owned,
		"chests": chests,
		"decks": decks,
		"active_deck": active_deck,
		"collection_sort": collection_sort,
		"collection_sort_desc": collection_sort_desc,
		"elo": elo,
		"ranked_games": ranked_games,
		"season": season,
		"usage": usage,
		"dmg_mult": dmg_mult,
		"season_history": season_history,
		"league_targets": league_targets,
		"league_ranks": league_ranks,
		"league_prev_targets": league_prev_targets,
		"pending_summary": pending_summary,
	}
	if not SafeFile.write(save_path, JSON.stringify(data)):
		push_error("Impossible d'écrire " + save_path)
		return
	if league_dirty:
		save_league()


# Les collections des joueurs fictifs sont dans un fichier à part (elles sont volumineuses) : <profil>_league.json.
func league_path() -> String:
	return save_path.get_basename() + "_league.json"


func save_league() -> void:
	if not SafeFile.write(league_path(), JSON.stringify({"version": 1, "states": league_states})):
		push_error("Impossible d'écrire " + league_path())
		return
	league_dirty = false


func _load_league() -> void:
	league_states = {}
	league_dirty = false
	var found := SafeFile.read(league_path(), "states")
	if found["data"] == null:
		return
	league_dirty = found["recovered"]  # la copie reprise est réécrite à sa place
	var raw: Dictionary = found["data"]["states"]
	for key in raw:
		var st: Dictionary = raw[key]
		var owned_in: Dictionary = st.get("owned", {})
		var clean := {}
		for id in owned_in:
			if cards.has(id):
				clean[id] = {"level": maxi(1, int(owned_in[id].get("level", 1))), "copies": int(owned_in[id].get("copies", 0)), "evo": bool(owned_in[id].get("evo", false)), "hero": bool(owned_in[id].get("hero", false))}
		if clean.is_empty():
			continue
		league_states[int(key)] = {"king": maxi(1, int(st.get("king", 1))), "owned": clean, "coins": int(st.get("coins", 0)), "season": maxi(1, int(st.get("season", 1)))}


func load_profile() -> void:
	load_notice = ""
	var found := SafeFile.read(save_path, "owned")
	if found["data"] == null:
		if found["broken"]:
			load_notice = "Sauvegarde illisible : nouveau profil créé.\nL'ancien fichier est conservé."
			push_warning(load_notice)
		_default_profile()
		save_profile()
		return
	var parsed: Dictionary = found["data"]
	coins = int(parsed.get("coins", 0))
	king_level = maxi(1, int(parsed.get("king_level", 1)))
	elo = maxi(0, int(parsed.get("elo", 0)))
	ranked_games = int(parsed.get("ranked_games", 0))
	season = maxi(1, int(parsed.get("season", 1)))
	usage = {}
	for id in parsed.get("usage", {}):
		if cards.has(id):
			usage[id] = int(parsed["usage"][id])
	dmg_mult = {}
	for id in parsed.get("dmg_mult", {}):
		if cards.has(id):
			dmg_mult[id] = float(parsed["dmg_mult"][id])
	season_history = []
	for h in parsed.get("season_history", []):
		season_history.append({"season": int(h.get("season", 0)), "elo": int(h.get("elo", 0)), "rank": int(h.get("rank", 0)), "games": int(h.get("games", 0)), "players": int(h.get("players", 0))})
	league_targets = []
	for t in parsed.get("league_targets", []):
		league_targets.append(clampi(int(t), 0, League.MAX_ELO))
	league_ranks = []
	for r in parsed.get("league_ranks", []):
		league_ranks.append(int(r))
	if league_targets.size() != League.PLAYER_COUNT:
		league_targets = League.initial_targets(League.PLAYER_COUNT, rng)
		league_ranks = []
	while league_ranks.size() < league_targets.size():
		league_ranks.append(0)
	league_prev_targets = []
	for t in parsed.get("league_prev_targets", []):
		league_prev_targets.append(clampi(int(t), 0, League.MAX_ELO))
	pending_summary = parsed.get("pending_summary", {})
	_load_league()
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
	chests = []
	for s in parsed.get("chests", []):
		chests.append(clampi(int(s), 1, 5))
	_load_decks(parsed)
	if found["recovered"]:
		load_notice = "Sauvegarde absente ou illisible :\nla copie de secours a été reprise."
		push_warning(load_notice)
		save_profile()


# Lit les decks d'une sauvegarde ; une ancienne sauvegarde (un seul deck) devient le deck 1.
func _load_decks(parsed: Dictionary) -> void:
	var raw: Array = parsed.get("decks", [])
	if raw.is_empty():
		raw = [{"name": "Deck 1", "cards": parsed.get("deck", []), "forms": parsed.get("deck_forms", {})}]
	decks = []
	for i in DECK_COUNT:
		var src: Dictionary = raw[i] if i < raw.size() else {}
		var cards_in: Array = []
		for id in src.get("cards", []):
			if owned.has(id) and not cards_in.has(id) and cards_in.size() < DECK_SIZE:
				cards_in.append(id)
		var forms_in := {}
		var raw_forms: Dictionary = src.get("forms", {})
		for id in raw_forms:
			if cards.has(id):
				forms_in[id] = {"evo": bool(raw_forms[id].get("evo", false)), "hero": bool(raw_forms[id].get("hero", false))}
		decks.append({"name": String(src.get("name", "Deck %d" % (i + 1))), "cards": cards_in, "forms": forms_in})
	active_deck = clampi(int(parsed.get("active_deck", 0)), 0, DECK_COUNT - 1)
	collection_sort = String(parsed.get("collection_sort", "cost"))
	if not CARD_SORTS.has(collection_sort):
		collection_sort = "cost"
	collection_sort_desc = bool(parsed.get("collection_sort_desc", false))
	deck = decks[active_deck]["cards"]
	deck_forms = decks[active_deck]["forms"]
