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
const POOL_SIZE := 40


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
	return _composition_of(model, cost, deck.size(), counts)


static func _composition_of(model: Dictionary, cost: float, size: int, counts: Dictionary) -> float:
	var gap := cost / float(size) - COST_REF
	var weights: Array = model.get("cost", [0.0, 0.0])
	var value := float(weights[0]) * gap + float(weights[1]) * gap * gap
	var roles: Dictionary = model.get("roles", {})
	for role in roles:
		var table: Array = roles[role]
		value += float(table[mini(int(counts.get(role, 0)), table.size() - 1)])
	return value


# Les paires du modèle sous forme de table à double entrée {a: {b: poids}}, dans les deux sens : beaucoup plus rapide à
# interroger que les clés « a+b ». Calculée une fois et gardée dans le modèle.
static func pair_table(model: Dictionary) -> Dictionary:
	if model.has("_table"):
		return model["_table"]
	var table := {}
	var pairs: Dictionary = model.get("pairs", {})
	for key in pairs:
		var both: PackedStringArray = String(key).split("+")
		if both.size() != 2:
			continue
		if not table.has(both[0]):
			table[both[0]] = {}
		if not table.has(both[1]):
			table[both[1]] = {}
		table[both[0]][both[1]] = float(pairs[key])
		table[both[1]][both[0]] = float(pairs[key])
	model["_table"] = table
	return table


static func pairs_value(model: Dictionary, deck: Array) -> float:
	var table := pair_table(model)
	if table.is_empty():
		return 0.0
	var value := 0.0
	for i in deck.size():
		var row: Dictionary = table.get(deck[i], {})
		for j in range(i + 1, deck.size()):
			value += float(row.get(deck[j], 0.0))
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
# `bonus` : valeur ajoutée à certaines cartes (par exemple celles que l'équilibrage a renforcées).
static func build(model: Dictionary, owned: Dictionary, cards: Dictionary, rng: RandomNumberGenerator, variety: float = 0.0, size: int = 8, bonus: Dictionary = {}) -> Array:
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
		values[id] = card_value(model, id, owned[id], cards[id]) + luck + float(bonus.get(id, 0.0))
	# départ : les meilleures cartes une à une, puis des échanges tant que l'un d'eux améliore le deck entier
	var ranked: Array = ids.duplicate()
	ranked.sort_custom(func(a, b): return values[a] > values[b] or (values[a] == values[b] and a < b))
	var pool: Array = ranked.slice(0, POOL_SIZE)  # les cartes très faibles n'entrent jamais dans un bon deck
	var best := _improve(model, ranked.slice(0, size), pool, values, cards)
	var best_total := _objective(model, best, values, cards)
	# Un échange à la fois ne réunit pas deux cartes qui ne valent qu'ensemble : on repart aussi des paires prometteuses.
	for pair in _promising_pairs(model, values):
		var start: Array = pair.duplicate()
		for id in ranked:
			if start.size() >= size:
				break
			if not start.has(id):
				start.append(id)
		var deck := _improve(model, start, pool, values, cards)
		var total := _objective(model, deck, values, cards)
		if total > best_total:
			best = deck
			best_total = total
	return best


# Les PAIR_STARTS paires gagnantes entre cartes possédées dont l'ensemble (les deux cartes et leur lien) vaut le plus.
static func _promising_pairs(model: Dictionary, values: Dictionary) -> Array:
	if not model.has("_positive"):  # les paires qui aident, calculées une fois
		var positive: Array = []
		var pairs: Dictionary = model.get("pairs", {})
		for key in pairs:
			if float(pairs[key]) > 0.0:
				var both: PackedStringArray = String(key).split("+")
				positive.append([float(pairs[key]), key, both[0], both[1]])
		model["_positive"] = positive
	var rows: Array = []
	for p in model["_positive"]:
		if values.has(p[2]) and values.has(p[3]):
			rows.append([float(p[0]) + float(values[p[2]]) + float(values[p[3]]), p[1], [p[2], p[3]]])
	rows.sort_custom(func(a, b): return a[0] > b[0] or (a[0] == b[0] and a[1] < b[1]))
	var out: Array = []
	for i in mini(PAIR_STARTS, rows.size()):
		out.append(rows[i][2])
	return out


# Échange une carte du deck contre une autre, le meilleur échange d'abord, tant que le deck y gagne.
# Chaque essai ne recalcule que ce que l'échange change (valeur des cartes, paires de la carte, coût et rôles).
static func _improve(model: Dictionary, start: Array, pool: Array, values: Dictionary, cards: Dictionary) -> Array:
	var deck: Array = start.duplicate()
	var table := pair_table(model)
	var roles_of := {}
	var cost_of := {}
	for id in pool + deck:
		roles_of[id] = model["cards"].get(id, {}).get("roles", [])
		cost_of[id] = float(cards[id]["cost"])
	var cost := 0.0
	var counts := {}
	for id in deck:
		cost += cost_of[id]
		for role in roles_of[id]:
			counts[role] = int(counts.get(role, 0)) + 1
	var composition := _composition_of(model, cost, deck.size(), counts)
	var improved := true
	while improved:
		improved = false
		var best_gain := 0.000001
		var best_slot := -1
		var best_card := ""
		for slot in deck.size():
			var kept: String = deck[slot]
			var kept_row: Dictionary = table.get(kept, {})
			for role in roles_of[kept]:
				counts[role] = int(counts[role]) - 1
			for id in pool:
				if deck.has(id):
					continue
				var row: Dictionary = table.get(id, {})
				var gain: float = float(values[id]) - float(values[kept])
				for j in deck.size():
					if j != slot:
						var other: String = deck[j]
						gain += float(row.get(other, 0.0)) - float(kept_row.get(other, 0.0))
				for role in roles_of[id]:
					counts[role] = int(counts.get(role, 0)) + 1
				gain += _composition_of(model, cost - cost_of[kept] + cost_of[id], deck.size(), counts) - composition
				for role in roles_of[id]:
					counts[role] = int(counts[role]) - 1
				if gain > best_gain:
					best_gain = gain
					best_slot = slot
					best_card = id
			for role in roles_of[kept]:
				counts[role] = int(counts[role]) + 1
		if best_slot >= 0:
			var out: String = deck[best_slot]
			for role in roles_of[out]:
				counts[role] = int(counts[role]) - 1
			for role in roles_of[best_card]:
				counts[role] = int(counts.get(role, 0)) + 1
			cost += cost_of[best_card] - cost_of[out]
			deck[best_slot] = best_card
			composition = _composition_of(model, cost, deck.size(), counts)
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
