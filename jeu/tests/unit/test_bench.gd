extends "res://tests/test_case.gd"
# Banc d'équilibrage : tirage équitable, matchs simulés reproductibles, sans effets ni écriture de sauvegarde.

const Bench := preload("res://tools/bench.gd")
const CardDB := preload("res://scripts/card_db.gd")
const MainScene := preload("res://scenes/main.tscn")


func before_each() -> void:
	Profile._default_profile(false)


func _decks() -> Array:
	return [["titan", "brute", "garde", "soldat", "archers", "gobelins", "meteore", "totem"],
		["paladin", "moine", "lancier", "tisseuse", "berserker", "banniere", "tornade", "tour_fleches"]]


func _play(seed_value: int, decks: Array, cards: Dictionary = {}) -> Dictionary:
	var all := CardDB.load_all() if cards.is_empty() else cards
	return Bench.play(host, all, {"decks": decks, "seed": seed_value, "level": 1}, Bench.DEFAULT_STEP)


func test_each_block_uses_every_card_at_most_once() -> void:
	var ids: Array = Profile.cards.keys()
	var matches := Bench.block_matches(ids, 7, 0)
	eq(matches.size(), 2 * (ids.size() / 16), "chaque affiche jouée deux fois")
	var seen := {}
	for i in range(0, matches.size(), 2):
		for deck in matches[i]["decks"]:
			eq(deck.size(), 8)
			for c in deck:
				check(not seen.has(c), "carte en double dans un bloc : " + c)
				seen[c] = true
	eq(seen.size(), (ids.size() / 16) * 16)


func test_each_pairing_is_replayed_with_sides_swapped() -> void:
	var matches := Bench.block_matches(Profile.cards.keys(), 7, 3)
	for i in range(0, matches.size(), 2):
		eq(matches[i]["decks"][0], matches[i + 1]["decks"][1])
		eq(matches[i]["decks"][1], matches[i + 1]["decks"][0])
		check(not matches[i]["swapped"] and matches[i + 1]["swapped"])


func test_cards_appear_about_equally_often() -> void:
	var ids: Array = Profile.cards.keys()
	var count := {}
	for block in 200:
		for m in Bench.block_matches(ids, 7, block):
			for deck in m["decks"]:
				for c in deck:
					count[c] = int(count.get(c, 0)) + 1
	var low := 1000000
	var high := 0
	for c in ids:
		low = mini(low, int(count.get(c, 0)))
		high = maxi(high, int(count.get(c, 0)))
	check(low > 340 and high <= 400, "apparitions entre %d et %d (384 attendues en moyenne)" % [low, high])


func test_blocks_depend_only_on_seed_and_number() -> void:
	var ids: Array = Profile.cards.keys()
	var reversed := ids.duplicate()
	reversed.reverse()
	eq(Bench.block_matches(ids, 7, 2), Bench.block_matches(reversed, 7, 2), "l'ordre de la liste ne compte pas")
	check(Bench.block_matches(ids, 7, 2) != Bench.block_matches(ids, 8, 2))
	check(Bench.block_matches(ids, 7, 2) != Bench.block_matches(ids, 7, 3))


func test_a_simulated_match_runs_to_the_end() -> void:
	var r := _play(11, _decks())
	check(r["winner"] in [-1, 0, 1], "vainqueur : " + str(r["winner"]))
	check(r["duration"] > 30.0 and r["duration"] <= 300.5, "durée : %s" % str(r["duration"]))
	for t in 2:
		check(r["tower_hp"][t] >= 0.0 and r["tower_hp"][t] <= 1.0)
		check(r["crowns"][t] >= 0 and r["crowns"][t] <= 3)


func test_same_seed_gives_the_same_match() -> void:
	var first := _play(42, _decks())
	var second := _play(42, _decks())
	eq(first, second)
	var results := {}
	for s in [1, 2, 3, 4, 5]:
		results[str(_play(s, _decks()))] = true
	check(results.size() > 1, "des graines différentes donnent des matchs différents")


func test_both_sides_deploy_cards_and_nothing_visual_is_created() -> void:
	var arena = MainScene.instantiate()
	arena.sim_config = {"decks": _decks(), "seed": 5, "level": 1}
	host.add_child(arena)
	var teams := {}
	for k in 900:
		arena._physics_process(Bench.DEFAULT_STEP)
		for u in arena.units:
			teams[u.team] = true
		if arena.state != "playing":
			break
	check(teams.has(0) and teams.has(1), "les deux camps jouent")
	eq(arena.fx.items.size(), 0, "aucun effet visuel")
	eq(arena.spell_animations.size(), 0)
	check(arena.hud == null and arena.pause_menu == null, "pas d'interface")
	host.remove_child(arena)
	arena.free()


func test_simulation_never_touches_the_profile() -> void:
	var before := str([Profile.coins, Profile.elo, Profile.ranked_games, Profile.usage, Profile.owned])
	_play(9, _decks())
	eq(str([Profile.coins, Profile.elo, Profile.ranked_games, Profile.usage, Profile.owned]), before)


func test_season_balance_is_ignored_in_the_bench() -> void:
	Profile.dmg_mult = {"titan": 3.0}
	var arena = MainScene.instantiate()
	arena.sim_config = {"decks": _decks(), "seed": 5, "level": 1}
	host.add_child(arena)
	eq(arena.dmg_mult, {}, "on mesure les fiches de base")
	host.remove_child(arena)
	arena.free()


func test_adjusting_a_card_changes_its_power_only() -> void:
	var cards := CardDB.load_all()
	var titan: Dictionary = cards["titan"].duplicate(true)
	Bench.adjust_card(titan, 1.5)
	near(float(titan["hp"]), float(cards["titan"]["hp"]) * 1.5, 0.01)
	near(float(titan["dmg"]), float(cards["titan"]["dmg"]) * 1.5, 0.01)
	eq(titan["speed"], cards["titan"]["speed"])
	eq(titan["cost"], cards["titan"]["cost"])


func test_adjusting_effects_tokens_and_utility_spells() -> void:
	var cards := CardDB.load_all()
	var barracks: Dictionary = cards["caserne"].duplicate(true)
	Bench.adjust_card(barracks, 2.0)
	near(float(barracks["spawn_token"]["hp"]), float(cards["caserne"]["spawn_token"]["hp"]) * 2.0, 0.01)
	var wave: Dictionary = cards["vague_temporelle"].duplicate(true)
	wave.erase("zone_dps")  # un sort de pur ralentissement
	Bench.adjust_card(wave, 1.5)
	near(float(wave["zone_time"]), float(cards["vague_temporelle"]["zone_time"]) * 1.5, 0.01, "un sort sans dégâts dure plus longtemps")


# Le banc doit voir la différence quand une carte devient écrasante.
func test_a_hugely_boosted_deck_wins() -> void:
	var cards := CardDB.load_all()
	for id in _decks()[0]:
		Bench.adjust_card(cards[id], 3.0)
	var wins := 0
	for s in 6:
		var swapped := s % 2 == 1
		var decks := [_decks()[1], _decks()[0]] if swapped else _decks()
		var r := _play(100 + s, decks, cards)
		if r["winner"] == (1 if swapped else 0):
			wins += 1
	check(wins >= 5, "le deck renforcé gagne : %d sur 6" % wins)


# reglage.py envoie des fiches complètes : le banc doit les lire comme celles du dossier des cartes.
func test_a_full_card_replaces_the_original() -> void:
	var cards := CardDB.load_all()
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards/paladin.json"))
	raw["hp"] = 999
	Bench.apply_adjustment(cards, "paladin", raw)
	eq(int(cards["paladin"]["hp"]), 999)
	eq(cards["paladin"]["id"], "paladin")
	eq(typeof(cards["paladin"]["color"]), TYPE_COLOR)
	eq(typeof(cards["paladin"]["cost"]), TYPE_INT)
	eq(typeof(raw["color"]), TYPE_ARRAY, "le réglage reçu n'est pas modifié")


func test_a_number_still_scales_the_card() -> void:
	var cards := CardDB.load_all()
	var hp := float(cards["titan"]["hp"])
	Bench.apply_adjustment(cards, "titan", 0.5)
	near(float(cards["titan"]["hp"]), hp * 0.5, 0.01)


# La zone dessinée sous la souris (« area ») doit être la zone réellement exaltée.
func test_rage_spell_preview_matches_its_zone() -> void:
	var cry: Dictionary = CardDB.load_all()["cri_anciens"]
	near(float(cry["area"]), float(cry["zone_radius"]))
	near(float(cry["evolution"]["area"]), float(cry["evolution"]["zone_radius"]))


# ---------- Formes jouées au banc : chaque forme est équilibrée à part ----------

func _forms_played(mode) -> Array:
	var cards := CardDB.load_all()
	var m: Dictionary = Bench.block_matches(cards.keys(), 5, 0)[0]
	var arena = load("res://scenes/main.tscn").instantiate()
	arena.sim_config = {"decks": m["decks"], "seed": 5, "forms": mode}
	arena.cards = cards
	host.add_child(arena)
	var out: Array = []
	for team in 2:
		for id in arena.forms[team]:
			var form := "%s/%s" % [arena.forms[team][id]["evo"], arena.forms[team][id]["hero"]]
			if not out.has(form):
				out.append(form)
	free_arena(arena)
	return out


func test_each_forms_mode_gives_only_its_own_form_to_both_sides() -> void:
	eq(_forms_played(false), ["false/false"], "formes normales")
	eq(_forms_played("false"), ["false/false"])
	eq(_forms_played("evo"), ["true/false"], "évolutions seules")
	eq(_forms_played("hero"), ["false/true"], "héros seuls")
	eq(_forms_played("true"), ["true/true"])


func test_the_bench_reads_the_forms_option() -> void:
	eq(Bench.forms_of(PackedStringArray([])), "false")
	eq(Bench.forms_of(PackedStringArray(["--forms=evo"])), "evo")
	eq(Bench.forms_of(PackedStringArray(["--forms=hero"])), "hero")
	eq(Bench.forms_of(PackedStringArray(["--forms"])), "true")


# ---------- Niveaux et formes carte par carte (mesure de leur valeur, outils/decks) ----------

func test_levels_and_forms_can_be_set_card_by_card() -> void:
	var decks := _decks()
	var arena = MainScene.instantiate()
	arena.sim_config = {"decks": decks, "seed": 5, "level": 2, "card_levels": [{"titan": 6}, {}],
		"card_forms": [{"titan": {"evo": true, "hero": false}}, {}]}
	host.add_child(arena)
	eq(int(arena.levels[0]["titan"]), 6)
	eq(int(arena.levels[0]["brute"]), 2, "les autres gardent le niveau du match")
	eq(int(arena.levels[1]["paladin"]), 2)
	eq(arena.forms[0]["titan"], {"evo": true, "hero": false})
	eq(arena.forms[0]["brute"], {"evo": false, "hero": false})
	free_arena(arena)


func test_the_mix_draws_every_level_and_form() -> void:
	var ids: Array = Profile.cards.keys()
	var levels := {}
	var evos := 0
	var heroes := 0
	var mix := Bench.card_mix(ids, 7, 0)
	for id in ids:
		levels[mix[id]["level"]] = true
		evos += int(mix[id]["evo"])
		heroes += int(mix[id]["hero"])
	eq(levels.size(), Bench.MIX_TOP_LEVEL)
	check(evos > 20 and evos < 60, "évolutions : %d" % evos)
	check(heroes > 20 and heroes < 60, "héros : %d" % heroes)
	var reversed := ids.duplicate()
	reversed.reverse()
	eq(Bench.card_mix(reversed, 7, 0), mix, "l'ordre de la liste ne compte pas")
	check(Bench.card_mix(ids, 7, 1) != mix)


func test_a_mixed_card_keeps_its_level_when_sides_swap() -> void:
	var ids: Array = Profile.cards.keys()
	var matches := Bench.block_matches(ids, 7, 0)
	var mix := Bench.card_mix(ids, 7, 0)
	var first := {"decks": matches[0]["decks"]}
	var second := {"decks": matches[1]["decks"]}
	Bench.apply_mix(first, mix)
	Bench.apply_mix(second, mix)
	eq(first["card_levels"][0], second["card_levels"][1])
	eq(first["card_forms"][1], second["card_forms"][0])
	eq(first["level"], Bench.MIX_KING_LEVEL)
