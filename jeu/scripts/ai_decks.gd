extends RefCounted
# Choix du deck de l'IA. Facile : tirage au hasard, comme avant. Les autres niveaux utilisent le constructeur de decks
# (deck_builder.gd) avec le modèle appris sur des matchs (data/deck_model.json, voir outils/decks et IA.md) :
#   - normale : un deck cohérent mais pas toujours le meilleur (beaucoup de hasard dans le choix) ;
#   - difficile : un des meilleurs decks de la collection, avec un peu de variété ;
#   - compétitif : plus l'Elo de l'adversaire monte, mieux son deck est composé ; au plus haut niveau, le modèle compte
#     aussi les paires de cartes qui se renforcent. En dessous de COMPETITIVE_MIN_ELO, on garde la méthode simple de la ligue.
# Sans modèle (fichier absent), tout retombe sur les anciennes méthodes.

const Builder := preload("res://scripts/deck_builder.gd")
const LeagueSim := preload("res://scripts/league_sim.gd")
const Opponents := preload("res://scripts/opponents.gd")

const MODEL_PATH := "res://data/deck_model.json"
const VARIETY := {"normale": 0.3, "difficile": 0.1}
const COMPETITIVE_MIN_ELO := 500
const COMPETITIVE_VARIETY := [0.5, 0.1]  # de l'Elo minimal à l'Elo de la force maximale
const PAIRS_MIN_STRENGTH := 0.5  # les paires ne comptent qu'à partir de cette force d'adversaire
const ADAPT_BONUS := 2.0  # bonus d'une carte renforcée par l'équilibrage : ADAPT_BONUS * ln(multiplicateur de dégâts)

static var _model: Dictionary = {}
static var _loaded := false


# Le modèle du jeu ({} s'il est absent). Lu une fois.
static func model() -> Dictionary:
	if not _loaded:
		_model = Builder.load_model(MODEL_PATH)
		_loaded = true
	return _model


# Même modèle sans les paires, pour les adversaires moins forts.
static func model_without_pairs() -> Dictionary:
	var m := model()
	if m.is_empty():
		return m
	if not m.has("_light"):
		var light := m.duplicate()
		light["pairs"] = {}
		light.erase("_table")
		light.erase("_positive")
		m["_light"] = light
	return m["_light"]


# Bonus donné aux cartes dont les dégâts ont été augmentés (négatif pour celles qui ont été réduites).
static func adapt_bonus(dmg_mult: Dictionary) -> Dictionary:
	var out := {}
	for id in dmg_mult:
		out[id] = ADAPT_BONUS * log(maxf(float(dmg_mult[id]), 0.01))
	return out


# Deck d'un adversaire de la ligue d'après sa collection (`state`, voir LeagueSim) et son Elo.
static func for_league(state: Dictionary, cards: Dictionary, dmg_mult: Dictionary, adapt: bool, elo: int, rng: RandomNumberGenerator) -> Array:
	if model().is_empty() or elo < COMPETITIVE_MIN_ELO or (state["owned"] as Dictionary).size() <= 8:
		return LeagueSim.build_deck(state, dmg_mult, adapt, rng)
	var s := Opponents.strength(elo)
	var span := 1.0 - Opponents.strength(COMPETITIVE_MIN_ELO)
	var t := clampf((s - Opponents.strength(COMPETITIVE_MIN_ELO)) / span, 0.0, 1.0)
	var variety := lerpf(COMPETITIVE_VARIETY[0], COMPETITIVE_VARIETY[1], t)
	var m := model() if s >= PAIRS_MIN_STRENGTH else model_without_pairs()
	return Builder.build(m, state["owned"], cards, rng, variety, 8, adapt_bonus(dmg_mult) if adapt else {})


# Deck de l'IA en entraînement : {"deck": Array, "forms": {id: {"evo", "hero"}}}, ou {} pour le niveau facile (tirage au
# hasard par l'appelant). Chaque carte est au niveau du roi de l'IA ; ses formes sont tirées avec `form_chance` pour
# toute la collection, de sorte que le constructeur compte celles qui existent.
static func for_training(level_name: String, cards: Dictionary, king_level: int, form_chance: float, dmg_mult: Dictionary, adapt: bool, rng: RandomNumberGenerator) -> Dictionary:
	if level_name == "facile" or model().is_empty():
		return {}
	var owned := {}
	var forms := {}
	var ids: Array = cards.keys()
	ids.sort()
	for id in ids:
		var f := {"evo": rng.randf() < form_chance and cards[id].has("evolution"), "hero": rng.randf() < form_chance and cards[id].has("hero")}
		forms[id] = f
		owned[id] = {"level": king_level, "evo": f["evo"], "hero": f["hero"]}
	var deck: Array = Builder.build(model(), owned, cards, rng, float(VARIETY.get(level_name, 0.1)), 8, adapt_bonus(dmg_mult) if adapt else {})
	var kept := {}
	for id in deck:
		kept[id] = forms[id]
	return {"deck": deck, "forms": kept}
