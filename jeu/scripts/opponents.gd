extends RefCounted
# Adversaires du mode compétitif : des joueurs fictifs dont l'Elo est proche de celui du joueur.
# L'Elo de l'adversaire fixe sa réactivité, le niveau de ses cartes et la fréquence de ses évolutions et héros.

const League := preload("res://scripts/league.gd")

const MATCH_RANGE := 100  # écart d'Elo maximal entre le joueur et son adversaire
const MAX_ELO_FOR_STRENGTH := 5000.0
const ADAPT_MIN_ELO := 1000  # en dessous, l'IA (niveau « facile ») ne s'adapte pas aux cartes buffées


# Force de l'adversaire entre 0 (Elo 0) et 1 (Elo 5000 et plus).
static func strength(elo: int) -> float:
	return clampf(float(elo) / MAX_ELO_FOR_STRENGTH, 0.0, 1.0)


static func random_name(rng: RandomNumberGenerator) -> String:
	return League.name_for(rng.randi() % League.PLAYER_COUNT)


# Construit un adversaire à partir de son nom et de son Elo.
static func build(player_elo: int, king_level: int, opp_name: String, opp_elo: int) -> Dictionary:
	var s := strength(opp_elo)
	return {
		"name": opp_name,
		"elo": opp_elo,
		"level": maxi(1, king_level + int(round(float(opp_elo - player_elo) / 100.0))),
		"gap": [lerpf(4.0, 1.3, s), lerpf(8.0, 3.0, s)],  # délai entre deux actions de l'IA, en secondes
		"form_chance": lerpf(0.2, 0.9, s),  # chance qu'une carte du deck soit en évolution ou en héros
		"last_rank": 0,  # place à la dernière saison (0 = inconnue)
		"last_season": 0,
	}


# Adversaire généré au hasard, à ±MATCH_RANGE de l'Elo du joueur (sans passer par la ligue).
static func make_opponent(player_elo: int, king_level: int, rng: RandomNumberGenerator) -> Dictionary:
	var elo := maxi(0, player_elo + rng.randi_range(-MATCH_RANGE, MATCH_RANGE))
	return build(player_elo, king_level, random_name(rng), elo)


# Adversaire tiré dans la ligue : un joueur dont l'Elo actuel est proche de celui du joueur.
static func pick_from_league(player_elo: int, king_level: int, games: int, targets: Array, ranks: Array, season: int, rng: RandomNumberGenerator) -> Dictionary:
	var candidates: Array = []
	var window := MATCH_RANGE
	while candidates.is_empty() and window <= League.MAX_ELO + MATCH_RANGE:
		for i in targets.size():
			if absi(League.current_elo(int(targets[i]), games) - player_elo) <= window:
				candidates.append(i)
		window += MATCH_RANGE
	if candidates.is_empty():
		return make_opponent(player_elo, king_level, rng)
	var i: int = candidates[rng.randi() % candidates.size()]
	var o := build(player_elo, king_level, League.name_for(i), League.current_elo(int(targets[i]), games))
	o["league_id"] = i
	var rank: int = int(ranks[i]) if i < ranks.size() else 0
	if rank >= 1 and rank <= League.TOP_RANK and season > 1:
		o["last_rank"] = rank
		o["last_season"] = season - 1
	return o


# Choisit le deck de l'IA : `size` cartes tirées sans remise.
# Si l'IA s'adapte, les cartes dont les dégâts ont été augmentés sont tirées plus souvent (poids = multiplicateur au carré).
static func pick_deck(ids: Array, dmg_mult: Dictionary, adapt: bool, rng: RandomNumberGenerator, size: int = 8) -> Array:
	var pool: Array = ids.duplicate()
	pool.sort()
	var weights: Array = []
	for id in pool:
		weights.append(pow(float(dmg_mult.get(id, 1.0)), 2.0) if adapt else 1.0)
	var deck: Array = []
	while deck.size() < size and not pool.is_empty():
		var total := 0.0
		for w in weights:
			total += float(w)
		var r := rng.randf() * total
		var pick := pool.size() - 1
		for i in pool.size():
			r -= float(weights[i])
			if r < 0.0:
				pick = i
				break
		deck.append(pool[pick])
		pool.remove_at(pick)
		weights.remove_at(pick)
	return deck
