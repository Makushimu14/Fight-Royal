extends Node
# Comparaison de deux façons de choisir un deck (partie jeu). Pour chaque essai, les deux méthodes reçoivent la même
# collection (mêmes cartes, niveaux et formes), puis leurs decks s'affrontent deux fois, en échangeant les camps.
# Lancé en plusieurs exemplaires par outils/decks/comparer.py.
# Usage : godot --headless --path jeu res://tools/deck_bench.tscn -- --model=modele.json --out=resultats.jsonl
#         [--variety=0.1] [--scenario=ligue|complet] [--first=0] [--count=100] [--seed=1] [--ai=difficile]
#
# Scénarios : « ligue », la collection d'un joueur fictif après un nombre de victoires tiré au hasard (méthode actuelle :
# LeagueSim.build_deck) ; « complet », les 100 cartes au niveau 1 sans formes (la méthode actuelle y tire au hasard).

const Bench := preload("res://tools/bench.gd")
const CardDB := preload("res://scripts/card_db.gd")
const Builder := preload("res://scripts/deck_builder.gd")
const LeagueSim := preload("res://scripts/league_sim.gd")

const MIN_WINS := 20
const MAX_WINS := 900


static func collection(scenario: String, cards: Dictionary, starters: Array, rng: RandomNumberGenerator) -> Dictionary:
	var state := LeagueSim.new_state(starters, cards)
	if scenario == "complet":
		for id in cards:
			state["owned"][id] = {"level": 1, "copies": 0, "evo": false, "hero": false}
		return state
	LeagueSim.advance(state, rng.randi_range(MIN_WINS, MAX_WINS), cards, rng)
	return state


static func _rng(text: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(text)
	return rng


# La collection et les decks d'un essai. Ne dépend que de la graine, du numéro de l'essai et des réglages.
static func trial_setup(trial: int, seed_value: int, scenario: String, cards: Dictionary, starters: Array, model: Dictionary, variety: float) -> Dictionary:
	var key := "%s/%d/%d" % [scenario, seed_value, trial]
	var state := collection(scenario, cards, starters, _rng("collection/" + key))
	var started := Time.get_ticks_usec()
	var new_deck: Array = Builder.build(model, state["owned"], cards, _rng("nouveau/" + key), variety)
	var build_ms := (Time.get_ticks_usec() - started) / 1000.0
	# un second deck de la même collection, pour mesurer la variété d'un match à l'autre
	var again: Array = Builder.build(model, state["owned"], cards, _rng("encore/" + key), variety)
	var old_deck: Array = LeagueSim.build_deck(state, {}, false, _rng("actuel/" + key))
	return {"state": state, "new": new_deck, "again": again, "old": old_deck, "build_ms": build_ms, "seed": int(hash("match/" + key) % 1000000000)}


# Configuration du match où la nouvelle méthode joue dans le camp `new_team`.
static func match_config(setup: Dictionary, new_team: int, cards: Dictionary, ai: String) -> Dictionary:
	var decks: Array = [setup["old"], setup["old"]]
	decks[new_team] = setup["new"]
	var state: Dictionary = setup["state"]
	var levels := LeagueSim.levels_of(state)
	return {"decks": decks, "seed": int(setup["seed"]) + new_team, "level": int(state["king"]), "ai": [ai, ai],
		"card_levels": [levels, levels],
		"card_forms": [LeagueSim.forms_of(state, decks[0], cards), LeagueSim.forms_of(state, decks[1], cards)]}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Profile.save_path = "user://bench_profile.json"
	var model := Builder.load_model(Bench._option(args, "model", ""))
	var out := FileAccess.open(Bench._option(args, "out", "decks.jsonl"), FileAccess.WRITE)
	if model.is_empty() or out == null:
		push_error("Modèle illisible ou sortie impossible à écrire")
		get_tree().quit(1)
		return
	var cards: Dictionary = CardDB.load_all()
	var scenario := Bench._option(args, "scenario", "ligue")
	var variety := float(Bench._option(args, "variety", "0"))
	var seed_value := int(Bench._option(args, "seed", "1"))
	var first := int(Bench._option(args, "first", "0"))
	var count := int(Bench._option(args, "count", "10"))
	var ai := Bench._option(args, "ai", "difficile")
	for trial in range(first, first + count):
		var setup := trial_setup(trial, seed_value, scenario, cards, Profile.STARTER_CARDS, model, variety)
		for new_team in 2:
			var result := Bench.play(self, cards, match_config(setup, new_team, cards, ai), Bench.DEFAULT_STEP)
			out.store_line(JSON.stringify({"trial": trial, "new_team": new_team, "winner": result["winner"],
				"new": setup["new"], "old": setup["old"], "again": setup["again"], "build_ms": setup["build_ms"],
				"owned": (setup["state"]["owned"] as Dictionary).size()}))
		out.flush()
		await get_tree().process_frame
	out.close()
	print("COMPARAISON terminée : %d essais" % count)
	get_tree().quit()
