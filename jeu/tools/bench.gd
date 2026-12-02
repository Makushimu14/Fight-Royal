extends Node
# Banc d'essai d'équilibrage (partie jeu) : joue des matchs IA contre IA sans affichage et écrit un résultat par ligne.
# Lancé en plusieurs exemplaires par outils/equilibrage/banc.py (voir EQUILIBRAGE.md).
# Usage : godot --headless --path jeu res://tools/bench.tscn -- --first=0 --blocks=10 --seed=1 --out=resultats.jsonl
#         [--step=0.0667] [--adjust=reglages.json] [--forms[=evo|hero]] [--level=1] [--ai=difficile] [--duel=difficile,facile]
#         [--profiles=profils.json]  (profils nommés, utilisables dans --ai et --duel)
#         [--mix]  (niveau et formes tirés au hasard pour chaque carte, pour mesurer ce qu'ils valent : outils/decks)
#
# Tirage équitable : à chaque « bloc », les cartes sont mélangées puis distribuées en decks de 8 qui s'affrontent deux à deux.
# Chaque affiche est jouée deux fois en échangeant les camps, pour annuler un éventuel avantage d'un côté.

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")
const CardDB := preload("res://scripts/card_db.gd")

const DECK := 8
const DEFAULT_STEP := 1.0 / 15.0
# Tirage « --mix » : niveaux 1 à MIX_TOP_LEVEL, les tours au niveau du milieu ; évolution et héros chacun une fois sur MIX_FORM_ODDS.
const MIX_TOP_LEVEL := 6
const MIX_KING_LEVEL := 3
const MIX_FORM_ODDS := 0.4


# Les matchs d'un bloc. Ne dépend que de la liste des cartes, de la graine et du numéro du bloc.
static func block_matches(ids: Array, seed_value: int, block: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d/%d" % [seed_value, block])
	var pool: Array = ids.duplicate()
	pool.sort()
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	var pairs := pool.size() / (DECK * 2)
	var out: Array = []
	for p in pairs:
		var a: Array = pool.slice(p * DECK * 2, p * DECK * 2 + DECK)
		var b: Array = pool.slice(p * DECK * 2 + DECK, p * DECK * 2 + DECK * 2)
		var match_seed := int(rng.randi() % 1000000000)
		out.append({"decks": [a, b], "seed": match_seed, "swapped": false})
		out.append({"decks": [b, a], "seed": match_seed + 1, "swapped": true})
	return out


# Niveau et formes de chaque carte pour un bloc : {id: {"level", "evo", "hero"}}. Une carte les garde quand les camps
# s'échangent (elle ne paraît qu'une fois par bloc).
static func card_mix(ids: Array, seed_value: int, block: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("mix/%d/%d" % [seed_value, block])
	var sorted_ids: Array = ids.duplicate()
	sorted_ids.sort()
	var out := {}
	for id in sorted_ids:
		var level := rng.randi_range(1, MIX_TOP_LEVEL)
		var evo := rng.randf() < MIX_FORM_ODDS
		var hero := rng.randf() < MIX_FORM_ODDS
		out[id] = {"level": level, "evo": evo, "hero": hero}
	return out


# Ajoute à la configuration d'un match les niveaux et les formes tirés pour les cartes de chaque deck.
static func apply_mix(config: Dictionary, mix: Dictionary) -> void:
	var card_levels: Array = [{}, {}]
	var card_forms: Array = [{}, {}]
	for t in 2:
		for id in config["decks"][t]:
			card_levels[t][id] = mix[id]["level"]
			card_forms[t][id] = {"evo": mix[id]["evo"], "hero": mix[id]["hero"]}
	config["card_levels"] = card_levels
	config["card_forms"] = card_forms
	config["level"] = MIX_KING_LEVEL


# Rend une carte plus forte (facteur > 1) ou plus faible, pour essayer une correction avant de modifier les fiches.
# Points de vie, dégâts, soins, boucliers et créatures invoquées sont multipliés ; pour un sort sans valeur de ce genre
# (ralentissement, exaltation), c'est sa durée qui change.
static func adjust_card(card: Dictionary, factor: float) -> void:
	var changed := false
	for key in ["hp", "dmg", "bolt_dmg", "zone_dps", "zone_hps", "blast_dmg", "meteor_dmg", "zone_shield", "shield"]:
		if card.has(key) and float(card[key]) > 0.0:
			card[key] = float(card[key]) * factor
			changed = true
	var before := str(card)
	MainScript.scale_effects(card, factor, 1.0)
	if str(card) != before:
		changed = true
	if not changed and card.has("zone_time"):
		card["zone_time"] = float(card["zone_time"]) * factor


# Un réglage est un facteur, ou une fiche de carte complète qui remplace l'originale (outils/equilibrage/reglage.py).
static func apply_adjustment(cards: Dictionary, id: String, value: Variant) -> void:
	if not value is Dictionary:
		adjust_card(cards[id], float(value))
		return
	var card: Dictionary = (value as Dictionary).duplicate(true)
	CardDB._convert_colors(card)
	for key in ["cost", "count"]:
		if card.has(key):
			card[key] = int(card[key])
	card["id"] = id
	cards[id] = card


static func play(parent: Node, cards: Dictionary, config: Dictionary, step: float) -> Dictionary:
	var arena = MainScene.instantiate()
	arena.sim_config = config
	arena.cards = cards
	parent.add_child(arena)
	var result: Dictionary = arena.run_sim(step)
	parent.remove_child(arena)
	arena.free()
	return result


# Formes jouées : "false" (normales), "evo", "hero", ou "true" avec --forms seul (évolutions et héros).
static func forms_of(args: PackedStringArray) -> String:
	if args.has("--forms"):
		return "true"
	return _option(args, "forms", "false")


static func _option(args: PackedStringArray, name: String, fallback: String) -> String:
	for a in args:
		if a.begins_with("--%s=" % name):
			return a.substr(name.length() + 3)
	return fallback


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	# le banc ne doit jamais écrire dans la sauvegarde du joueur
	Profile.save_path = "user://bench_profile.json"
	var first := int(_option(args, "first", "0"))
	var blocks := int(_option(args, "blocks", "1"))
	var seed_value := int(_option(args, "seed", "1"))
	var step := float(_option(args, "step", str(DEFAULT_STEP)))
	var level := int(_option(args, "level", "1"))
	var forms_mode := forms_of(args)
	var out_path := _option(args, "out", "bench.jsonl")
	var cards: Dictionary = CardDB.load_all()
	var adjust_path := _option(args, "adjust", "")
	if adjust_path != "":
		var adjust: Variant = JSON.parse_string(FileAccess.get_file_as_string(adjust_path))
		if not adjust is Dictionary:
			push_error("Fichier de réglages illisible : " + adjust_path)
			get_tree().quit(1)
			return
		for id in adjust:
			if cards.has(id):
				apply_adjustment(cards, id, adjust[id])
	var out := FileAccess.open(out_path, FileAccess.WRITE)
	if out == null:
		push_error("Impossible d'écrire " + out_path)
		get_tree().quit(1)
		return
	var ai := _option(args, "ai", "difficile")
	var duel := _option(args, "duel", "")
	var profiles := {}
	var profiles_path := _option(args, "profiles", "")
	if profiles_path != "":
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(profiles_path))
		if not parsed is Dictionary:
			push_error("Fichier de profils illisible : " + profiles_path)
			get_tree().quit(1)
			return
		profiles = parsed
	var mixed := args.has("--mix")
	var played := 0
	for b in range(first, first + blocks):
		var mix := card_mix(cards.keys(), seed_value, b) if mixed else {}
		for m in block_matches(cards.keys(), seed_value, b):
			var line_ups: Array = [[ai, ai]]
			if duel != "":
				# chaque affiche est jouée avec les deux IA dans un camp puis dans l'autre
				var rivals := duel.split(",")
				line_ups = [[rivals[0], rivals[1]], [rivals[1], rivals[0]]]
			for i in line_ups.size():
				var config := {"decks": m["decks"], "seed": m["seed"], "level": level, "forms": forms_mode, "ai": line_ups[i].map(func(n): return profiles.get(n, n))}
				if mixed:
					apply_mix(config, mix)
				var result := play(self, cards, config, step)
				if mixed:
					result["levels"] = config["card_levels"]
					result["forms"] = config["card_forms"]
				result["decks"] = m["decks"]
				result["block"] = b
				if duel != "":
					result["first_ai_team"] = i  # camp joué par la première IA du duel
				out.store_line(JSON.stringify(result))
				played += 1
		out.flush()
		# une image de répit : les nœuds libérés sont réellement détruits
		await get_tree().process_frame
	out.close()
	print("BANC terminé : %d matchs" % played)
	get_tree().quit()
