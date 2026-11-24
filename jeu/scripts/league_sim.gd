extends RefCounted
# Progression des joueurs fictifs de la ligue : chacun a sa propre collection. Il gagne des parties, ouvre ses coffres,
# débloque des cartes, des évolutions et des héros, améliore ses cartes et fait monter son niveau de roi, avec les mêmes
# règles que le vrai joueur (chest_rules.gd).
#
# Un « état » de joueur fictif : {"king": int, "owned": {id: {"level", "copies", "evo", "hero"}}, "coins": int, "season": int}.
# `season` est la saison dont l'état est le point de départ ; la progression d'une saison est recalculée à la demande,
# de façon déterministe (même graine = même résultat), à partir de cet état de départ.

const ChestRules := preload("res://scripts/chest_rules.gd")

const KING_CARDS_NEEDED := 10
const SEASON_GAMES := 500


static func new_state(starters: Array, cards: Dictionary) -> Dictionary:
	var owned := {}
	for id in starters:
		if cards.has(id):
			owned[id] = {"level": 1, "copies": 0, "evo": false, "hero": false}
	return {"king": 1, "owned": owned, "coins": 0, "season": 1}


# Taux de victoire d'un joueur fictif selon l'Elo qu'il vise : 42 % pour un joueur qui reste à 0, 60 % pour 5 000 Elo.
static func win_rate(target: int) -> float:
	return 0.42 + 0.18 * clampf(float(target) / 5000.0, 0.0, 1.5)


static func wins_after(target: int, games: int) -> int:
	return int(round(win_rate(target) * float(games)))


# Le niveau du roi monte dès que 10 cartes ont un niveau au moins égal au sien.
static func update_king(state: Dictionary) -> void:
	while int(state["king"]) < ChestRules.MAX_LEVEL:
		var n := 0
		for id in state["owned"]:
			if int(state["owned"][id]["level"]) >= int(state["king"]):
				n += 1
		if n < KING_CARDS_NEEDED:
			break
		state["king"] = int(state["king"]) + 1


# Améliore les cartes tant qu'il y a assez d'exemplaires et de pièces, en commençant par les moins avancées.
static func upgrade_all(state: Dictionary) -> void:
	var guard := 0
	while guard < 300:
		guard += 1
		var best := ""
		var best_level := ChestRules.MAX_LEVEL
		for id in state["owned"]:
			var o: Dictionary = state["owned"][id]
			var lvl := int(o["level"])
			if lvl < best_level and lvl < ChestRules.MAX_LEVEL and int(o["copies"]) >= ChestRules.copies_needed(lvl) and int(state["coins"]) >= ChestRules.coins_cost(lvl):
				best = id
				best_level = lvl
		if best == "":
			break
		var ob: Dictionary = state["owned"][best]
		ob["copies"] = int(ob["copies"]) - ChestRules.copies_needed(best_level)
		state["coins"] = int(state["coins"]) - ChestRules.coins_cost(best_level)
		ob["level"] = best_level + 1
		update_king(state)


# Une victoire : pièces, un coffre ouvert (cartes, pièces, déblocages), puis améliorations.
static func win_game(state: Dictionary, cards: Dictionary, rng: RandomNumberGenerator) -> void:
	var king := int(state["king"])
	var half := ChestRules.coins_cost(king) / 2
	state["coins"] = int(state["coins"]) + half
	var stars := ChestRules.roll_stars(rng)
	state["coins"] = int(state["coins"]) + stars * half
	var copies := ChestRules.copies_needed(king)
	var chance: float = ChestRules.UNLOCK_CHANCE.get(stars, 0.0)
	for i in stars:
		var id := ChestRules.pick_card(cards, rng)
		if not state["owned"].has(id):
			state["owned"][id] = {"level": 1, "copies": 0, "evo": false, "hero": false}
		state["owned"][id]["copies"] = int(state["owned"][id]["copies"]) + copies
		if chance > 0.0 and rng.randf() < chance:
			var cand := ChestRules.unlock_candidates(state["owned"], cards)
			if not cand.is_empty():
				var pick: Array = cand[rng.randi() % cand.size()]
				state["owned"][pick[0]][pick[1]] = true
	update_king(state)
	upgrade_all(state)


static func advance(state: Dictionary, wins: int, cards: Dictionary, rng: RandomNumberGenerator) -> void:
	for w in wins:
		win_game(state, cards, rng)


static func make_rng(player_index: int, season: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = player_index * 100003 + season * 7919 + 12345
	return rng


# Fait avancer un état de départ de saison de `from_season` à `to_season` (saisons complètes de 500 parties).
static func advance_seasons(state: Dictionary, to_season: int, target: int, player_index: int, cards: Dictionary) -> void:
	while int(state["season"]) < to_season:
		var s := int(state["season"])
		advance(state, wins_after(target, SEASON_GAMES), cards, make_rng(player_index, s))
		state["season"] = s + 1


# État du joueur après `games` parties de la saison (copie : l'état de départ n'est pas modifié).
static func state_after(start: Dictionary, target: int, games: int, player_index: int, cards: Dictionary) -> Dictionary:
	var s: Dictionary = start.duplicate(true)
	advance(s, wins_after(target, games), cards, make_rng(player_index, int(start["season"])))
	return s


# Deck de 8 cartes choisi parmi la collection du joueur : cartes les plus avancées, avec un goût pour les formes
# débloquées ; si l'IA s'adapte, elle préfère les cartes dont les dégâts ont été augmentés.
static func build_deck(state: Dictionary, dmg_mult: Dictionary, adapt: bool, rng: RandomNumberGenerator, size: int = 8) -> Array:
	var rows: Array = []
	for id in state["owned"]:
		var o: Dictionary = state["owned"][id]
		var score := float(int(o["level"])) + (1.5 if bool(o["evo"]) else 0.0) + (1.5 if bool(o["hero"]) else 0.0) + rng.randf() * 2.0
		if adapt:
			score *= pow(float(dmg_mult.get(id, 1.0)), 2.0)
		rows.append([score, id])
	rows.sort_custom(func(a, b): return a[0] > b[0] or (a[0] == b[0] and a[1] < b[1]))
	var deck: Array = []
	for r in rows:
		if deck.size() >= size:
			break
		deck.append(r[1])
	return deck


# Formes disponibles pour les cartes du deck : seules les évolutions et héros débloqués sont actifs.
static func forms_of(state: Dictionary, deck: Array, cards: Dictionary) -> Dictionary:
	var out := {}
	for id in deck:
		var o: Dictionary = state["owned"][id]
		out[id] = {"evo": bool(o["evo"]) and cards[id].has("evolution"), "hero": bool(o["hero"]) and cards[id].has("hero")}
	return out


static func levels_of(state: Dictionary) -> Dictionary:
	var out := {}
	for id in state["owned"]:
		out[id] = int(state["owned"][id]["level"])
	return out
