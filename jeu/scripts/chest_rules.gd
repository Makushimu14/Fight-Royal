extends RefCounted
# Règles communes des coffres et des améliorations, utilisées par le joueur (profile.gd) et par les joueurs fictifs (league_sim.gd).

const MAX_LEVEL := 2147483647

# Chance qu'une victoire donne un coffre de 1, 2, 3, 4 ou 5 étoiles.
const STAR_WEIGHTS := [70.0, 20.0, 7.0, 2.5, 0.5]
# Poids de tirage des cartes selon leur rareté.
const RARITY_WEIGHTS := {"commune": 60.0, "rare": 25.0, "épique": 12.0, "légendaire": 3.0}
# Chance, par tirage de carte, de débloquer une évolution ou un héros (coffres 3 étoiles et plus).
const UNLOCK_CHANCE := {3: 0.10, 4: 0.15, 5: 0.25}


# Exemplaires nécessaires pour passer une carte du niveau `level` au suivant.
static func copies_needed(level: int) -> int:
	return 2 + int(floor(pow(float(level), 1.5) / 4.0))


static func coins_cost(level: int) -> int:
	return copies_needed(level) * 50


static func weighted_index(weights: Array, rng: RandomNumberGenerator) -> int:
	var total := 0.0
	for w in weights:
		total += float(w)
	var r := rng.randf() * total
	for i in weights.size():
		r -= float(weights[i])
		if r < 0.0:
			return i
	return weights.size() - 1


# Étoiles d'un coffre gagné : 1 à 5.
static func roll_stars(rng: RandomNumberGenerator) -> int:
	return weighted_index(STAR_WEIGHTS, rng) + 1


# Carte tirée au hasard dans toute la collection du jeu, selon sa rareté.
static func pick_card(cards: Dictionary, rng: RandomNumberGenerator) -> String:
	var ids: Array = cards.keys()
	ids.sort()
	var weights: Array = []
	for id in ids:
		weights.append(RARITY_WEIGHTS.get(String(cards[id].get("rarity", "commune")), 10.0))
	return ids[weighted_index(weights, rng)]


# Évolutions et héros encore à débloquer parmi les cartes possédées : liste de [id, "evo" | "hero"].
static func unlock_candidates(owned: Dictionary, cards: Dictionary) -> Array:
	var out: Array = []
	for id in owned:
		var c: Dictionary = cards[id]
		if c.has("evolution") and not bool(owned[id]["evo"]):
			out.append([id, "evo"])
		if c.has("hero") and not bool(owned[id]["hero"]):
			out.append([id, "hero"])
	out.sort()
	return out
