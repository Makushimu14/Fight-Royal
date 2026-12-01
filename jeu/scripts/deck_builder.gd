extends RefCounted
# Construit un deck fort à partir d'une collection, d'après un modèle appris sur des matchs (outils/decks).
#
# Le modèle (voir analyse.export_model) donne la force de chaque carte, ce que valent un niveau, une évolution et un
# héros, et, selon sa richesse, ce que la composition et les paires de cartes ajoutent. La valeur d'un deck est la somme
# de tout cela. Pour varier d'un match à l'autre, chaque carte reçoit un petit bonus ou malus tiré au hasard.
#
# Une collection : {id: {"level": int, "evo": bool, "hero": bool}}, comme les joueurs fictifs de la ligue.

const COST_REF := 3.5
const PAIR_STARTS := 8


# Valeur propre d'une carte de la collection : sa force, son niveau et ses formes débloquées.
static func card_value(model: Dictionary, id: String, own: Dictionary, card: Dictionary) -> float:
	var value := float(model["cards"].get(id, {}).get("force", 0.0))
	value += float(model.get("level", 0.0)) * log(Profile.stat_mult(int(own.get("level", 1))))
	if bool(own.get("evo", false)) and card.has("evolution"):
		value += float(model.get("evo", 0.0))
	if bool(own.get("hero", false)) and card.has("hero"):
		value += float(model.get("hero", 0.0))
	return value


# Ce que la composition d'un deck ajoute : son coût moyen et le nombre de cartes de chaque rôle.
static func composition_value(model: Dictionary, deck: Array, cards: Dictionary) -> float:
	if deck.is_empty():
		return 0.0
	var cost := 0.0
	var counts := {}
	for id in deck:
		cost += float(cards[id]["cost"])
		for role in model["cards"].get(id, {}).get("roles", []):
			counts[role] = int(counts.get(role, 0)) + 1
	var gap := cost / float(deck.size()) - COST_REF
	var weights: Array = model.get("cost", [0.0, 0.0])
	var value := float(weights[0]) * gap + float(weights[1]) * gap * gap
	var roles: Dictionary = model.get("roles", {})
	for role in roles:
		var table: Array = roles[role]
		value += float(table[mini(int(counts.get(role, 0)), table.size() - 1)])
	return value


static func pairs_value(model: Dictionary, deck: Array) -> float:
	var pairs: Dictionary = model.get("pairs", {})
	if pairs.is_empty():
		return 0.0
	var ordered: Array = deck.duplicate()
	ordered.sort()
	var value := 0.0
	for i in ordered.size():
		for j in range(i + 1, ordered.size()):
			value += float(pairs.get("%s+%s" % [ordered[i], ordered[j]], 0.0))
	return value


# Valeur d'un deck entier (sans le hasard de la variété).
static func deck_value(model: Dictionary, deck: Array, owned: Dictionary, cards: Dictionary) -> float:
	var value := composition_value(model, deck, cards) + pairs_value(model, deck)
	for id in deck:
		value += card_value(model, id, owned[id], cards[id])
	return value


static func _objective(model: Dictionary, deck: Array, values: Dictionary, cards: Dictionary) -> float:
	var total := composition_value(model, deck, cards) + pairs_value(model, deck)
	for id in deck:
		total += float(values[id])
	return total


# Le meilleur deck trouvé dans la collection. `variety` (écart type du hasard, dans l'unité de la force des cartes) :
# 0 donne toujours le même deck ; plus il est grand, plus les decks changent, au prix d'un peu de force.
static func build(model: Dictionary, owned: Dictionary, cards: Dictionary, rng: RandomNumberGenerator, variety: float = 0.0, size: int = 8) -> Array:
	var ids: Array = []
	for id in owned:
		if cards.has(id):
			ids.append(id)
	ids.sort()
	if ids.size() <= size:
		return ids
	var values := {}
	for id in ids:
		var luck := rng.randfn(0.0, variety) if variety > 0.0 else 0.0
		values[id] = card_value(model, id, owned[id], cards[id]) + luck
	# départ : les meilleures cartes une à une, puis des échanges tant que l'un d'eux améliore le deck entier
	var ranked: Array = ids.duplicate()
	ranked.sort_custom(func(a, b): return values[a] > values[b] or (values[a] == values[b] and a < b))
	var best := _improve(model, ranked.slice(0, size), ranked, values, cards)
	var best_total := _objective(model, best, values, cards)
	# Un échange à la fois ne réunit pas deux cartes qui ne valent qu'ensemble : on repart aussi des paires prometteuses.
	for pair in _promising_pairs(model, values):
		var start: Array = pair.duplicate()
		for id in ranked:
			if start.size() >= size:
				break
			if not start.has(id):
				start.append(id)
		var deck := _improve(model, start, ranked, values, cards)
		var total := _objective(model, deck, values, cards)
		if total > best_total:
			best = deck
			best_total = total
	return best


# Les PAIR_STARTS paires gagnantes entre cartes possédées dont l'ensemble (les deux cartes et leur lien) vaut le plus.
static func _promising_pairs(model: Dictionary, values: Dictionary) -> Array:
	var rows: Array = []
	var pairs: Dictionary = model.get("pairs", {})
	for key in pairs:
		var weight := float(pairs[key])
		if weight <= 0.0:
			continue
		var both: PackedStringArray = String(key).split("+")
		if values.has(both[0]) and values.has(both[1]):
			rows.append([weight + float(values[both[0]]) + float(values[both[1]]), key, [both[0], both[1]]])
	rows.sort_custom(func(a, b): return a[0] > b[0] or (a[0] == b[0] and a[1] < b[1]))
	var out: Array = []
	for i in mini(PAIR_STARTS, rows.size()):
		out.append(rows[i][2])
	return out


# Échange une carte du deck contre une autre, le meilleur échange d'abord, tant que le deck y gagne.
static func _improve(model: Dictionary, start: Array, ranked: Array, values: Dictionary, cards: Dictionary) -> Array:
	var deck: Array = start.duplicate()
	var score := _objective(model, deck, values, cards)
	var improved := true
	while improved:
		improved = false
		var best_score := score + 0.000001
		var best_slot := -1
		var best_card := ""
		for slot in deck.size():
			var kept: String = deck[slot]
			for id in ranked:
				if deck.has(id):
					continue
				deck[slot] = id
				var trial := _objective(model, deck, values, cards)
				if trial > best_score:
					best_score = trial
					best_slot = slot
					best_card = id
				deck[slot] = kept
		if best_slot >= 0:
			deck[best_slot] = best_card
			score = best_score
			improved = true
	return deck


# Lit un modèle écrit par outils/decks/modele.py ; {} s'il est absent ou illisible.
static func load_model(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary and parsed.has("cards"):
		return parsed
	return {}
