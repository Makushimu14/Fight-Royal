extends "res://tests/test_case.gd"
# Adversaires classés : chacun a sa propre collection (niveaux, deck, formes), conservée d'une saison à l'autre.

const LeagueSim := preload("res://scripts/league_sim.gd")


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	Profile.opponent = {}
	Profile.rng.seed = 424242
	for path in [Profile.save_path, Profile.league_path()]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func after_each() -> void:
	Profile.match_mode = "training"
	Profile.opponent = {}


# Ligue réduite : 40 joueurs qui visent tous le même Elo.
func small_league(target: int) -> void:
	Profile.league_targets = []
	for i in 40:
		Profile.league_targets.append(target)
	Profile.league_ranks = []
	Profile.league_ranks.resize(40)
	Profile.league_ranks.fill(0)
	Profile.league_prev_targets = []
	Profile.league_states = {}
	Profile.league_dirty = false


func test_opponent_has_its_own_collection() -> void:
	small_league(3000)
	Profile.ranked_games = 300
	Profile.elo = 1800
	var o := Profile.pick_opponent()
	for k in ["king_level", "level", "levels", "deck", "forms", "cards_owned"]:
		check(o.has(k), "champ " + k)
	eq(o["level"], o["king_level"], "tours au niveau du roi de l'adversaire")
	eq(o["deck"].size(), 8)
	var seen := {}
	for id in o["deck"]:
		check(o["levels"].has(id), "niveau connu pour la carte du deck : " + id)
		check(o["forms"].has(id), "formes connues pour la carte du deck : " + id)
		check(not seen.has(id), "pas de doublon")
		seen[id] = true
	check(o["cards_owned"] >= 8)


func test_opponent_levels_do_not_depend_on_the_player_level() -> void:
	small_league(5000)
	Profile.ranked_games = 500
	Profile.elo = 5000
	Profile.king_level = 1
	var o := Profile.pick_opponent()
	check(int(o["king_level"]) > 5, "un adversaire de haut niveau a un niveau de roi élevé : %d" % int(o["king_level"]))
	var high := 0
	for id in o["deck"]:
		if int(o["levels"][id]) > 5:
			high += 1
	check(high >= 6, "ses cartes sont de haut niveau alors que celles du joueur sont au niveau 1")


func test_opponent_at_the_start_of_the_season_starts_like_a_new_player() -> void:
	small_league(3000)
	Profile.ranked_games = 0
	Profile.elo = 0
	var o := Profile.pick_opponent()
	eq(o["king_level"], 1)
	eq(o["cards_owned"], 8)
	for id in o["levels"]:
		eq(o["levels"][id], 1)
	for id in o["deck"]:
		check(not o["forms"][id]["evo"] and not o["forms"][id]["hero"], "aucune forme au départ")


func test_opponents_progress_during_the_season() -> void:
	small_league(4000)
	Profile.season = 1
	var early: Dictionary = {"league_id": 3, "elo": 800}
	Profile.ranked_games = 100
	Profile._attach_progression(early)
	var late: Dictionary = {"league_id": 3, "elo": 800}
	Profile.ranked_games = 450
	Profile._attach_progression(late)
	check(int(late["king_level"]) >= int(early["king_level"]), "le niveau du roi ne baisse pas")
	check(int(late["king_level"]) > int(early["king_level"]), "il progresse entre le début et la fin de saison : %d puis %d" % [int(early["king_level"]), int(late["king_level"])])
	for id in early["levels"]:
		check(int(late["levels"][id]) >= int(early["levels"][id]), "le niveau d'une carte ne baisse pas : " + id)


func test_same_opponent_same_collection() -> void:
	small_league(3000)
	Profile.ranked_games = 250
	var a: Dictionary = {"league_id": 7, "elo": 1500}
	var b: Dictionary = {"league_id": 7, "elo": 1500}
	Profile._attach_progression(a)
	Profile._attach_progression(b)
	eq(a["levels"], b["levels"], "même joueur, même collection")
	eq(a["king_level"], b["king_level"])


func test_different_opponents_have_different_collections() -> void:
	small_league(3000)
	Profile.ranked_games = 400
	var kings := {}
	var collections := {}
	for i in 12:
		var o: Dictionary = {"league_id": i, "elo": 1500}
		Profile._attach_progression(o)
		kings[o["king_level"]] = true
		collections[str(o["levels"])] = true
	check(collections.size() >= 8, "des collections variées : %d" % collections.size())


# ---------- Rattrapage entre saisons ----------

func test_league_states_are_created_lazily() -> void:
	small_league(3000)
	check(Profile.league_states.is_empty(), "aucune collection calculée au départ")
	Profile.ranked_games = 100
	Profile.elo = 500
	var o := Profile.pick_opponent()
	check(Profile.league_states.has(int(o["league_id"])) == false, "en saison 1 l'état de départ n'a pas besoin d'être enregistré")
	eq(Profile.league_state(int(o["league_id"]))["season"], 1)


func test_stale_state_catches_up_missed_seasons() -> void:
	small_league(3000)
	Profile.season = 3
	Profile.league_prev_targets = Profile.league_targets.duplicate()
	var st := Profile.league_state(5)
	eq(st["season"], 3, "état mis à jour pour la saison en cours")
	check(int(st["king"]) > 1, "deux saisons de progression ont été simulées : %d" % int(st["king"]))
	check(Profile.league_dirty, "à sauvegarder")
	eq(Profile.league_states[5]["season"], 3, "l'état rattrapé est mémorisé")
	var again := Profile.league_state(5)
	eq(again["king"], st["king"], "pas de nouveau calcul")


func test_end_season_keeps_previous_targets() -> void:
	Profile.elo = 900
	var before: Array = Profile.league_targets.duplicate()
	Profile.end_season()
	eq(Profile.league_prev_targets, before, "les objectifs de la saison terminée sont conservés")
	eq(Profile.league_prev_targets.size(), 5000)


func test_collections_carry_over_between_seasons() -> void:
	small_league(4000)
	Profile.ranked_games = 500
	Profile.season = 1
	var o1: Dictionary = {"league_id": 2, "elo": 3000}
	Profile._attach_progression(o1)
	Profile.season = 2
	Profile.league_prev_targets = Profile.league_targets.duplicate()
	Profile.ranked_games = 0
	var o2: Dictionary = {"league_id": 2, "elo": 0}
	Profile._attach_progression(o2)
	eq(int(o2["king_level"]), int(o1["king_level"]), "en début de saison 2, il garde la collection de la fin de saison 1")
	eq(o2["levels"], o1["levels"])


# ---------- Sauvegarde de la ligue ----------

func test_league_file_path() -> void:
	check(Profile.league_path().ends_with("_league.json"), Profile.league_path())
	check(Profile.league_path() != Profile.save_path, "fichier séparé du profil")


func test_league_states_are_saved_and_loaded() -> void:
	small_league(3000)
	Profile.season = 3
	Profile.league_prev_targets = Profile.league_targets.duplicate()
	var st := Profile.league_state(4)
	var king: int = st["king"]
	var levels := LeagueSim.levels_of(st)
	Profile.save_profile()
	check(FileAccess.file_exists(Profile.league_path()), "fichier de ligue écrit")
	check(not Profile.league_dirty, "plus rien à sauvegarder")
	Profile.league_states = {}
	Profile.load_profile()
	check(Profile.league_states.has(4), "état restauré")
	eq(Profile.league_states[4]["king"], king)
	eq(LeagueSim.levels_of(Profile.league_states[4]), levels)
	eq(Profile.league_states[4]["season"], 3)


func test_profile_file_stays_small() -> void:
	small_league(3000)
	Profile.season = 2
	Profile.league_prev_targets = Profile.league_targets.duplicate()
	for i in 20:
		Profile.league_state(i)
	Profile.save_profile()
	var size := FileAccess.get_file_as_string(Profile.save_path).length()
	check(size < 200000, "le profil ne contient pas les collections des joueurs fictifs : %d caractères" % size)


func test_missing_or_corrupted_league_file_is_ignored() -> void:
	Profile.save_profile()
	if FileAccess.file_exists(Profile.league_path()):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Profile.league_path()))
	Profile.load_profile()
	check(Profile.league_states.is_empty(), "fichier absent")
	var f := FileAccess.open(Profile.league_path(), FileAccess.WRITE)
	f.store_string("{ pas du json")
	f.close()
	Profile.load_profile()
	check(Profile.league_states.is_empty(), "fichier corrompu")


func test_loading_league_ignores_unknown_cards_and_bad_entries() -> void:
	Profile.save_profile()
	var data := {"version": 1, "states": {"3": {"king": 0, "owned": {"soldat": {"level": 0, "copies": 2}, "carte_inconnue": {"level": 9}}, "coins": 5, "season": 0}, "4": {"owned": {"carte_inconnue": {"level": 2}}}}}
	var f := FileAccess.open(Profile.league_path(), FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	Profile.load_profile()
	check(Profile.league_states.has(3), "entrée valide conservée")
	check(not Profile.league_states.has(4), "entrée sans carte connue ignorée")
	eq(Profile.league_states[3]["owned"].size(), 1, "carte inconnue retirée")
	eq(Profile.league_states[3]["king"], 1, "niveau du roi minimal 1")
	eq(Profile.league_states[3]["owned"]["soldat"]["level"], 1, "niveau minimal 1")
	eq(Profile.league_states[3]["season"], 1)


func test_new_profile_resets_the_league() -> void:
	small_league(3000)
	Profile.season = 3
	Profile.league_state(1)
	Profile._default_profile(false)
	check(Profile.league_states.is_empty(), "collections des joueurs fictifs remises à zéro")
	check(Profile.league_dirty, "le fichier de ligue sera réécrit")


# ---------- En match ----------

func test_ranked_match_uses_the_opponents_own_collection() -> void:
	var deck := ["titan", "brute", "garde", "arbaletrier", "alchimiste", "roi_fantome", "squelettes", "gobelins"]
	var levels := {}
	for id in deck:
		levels[id] = 12
	levels["titan"] = 20
	var forms := {}
	for id in deck:
		forms[id] = {"evo": id == "titan", "hero": id == "brute"}
	Profile.match_mode = "ranked"
	Profile.king_level = 1
	Profile.opponent = {"name": "Test", "elo": 3000, "level": 14, "king_level": 14, "gap": [1.0, 2.0], "form_chance": 0.5, "last_rank": 0, "last_season": 0, "deck": deck, "levels": levels, "forms": forms}
	var a := new_arena()
	eq(int(a.king_levels[1]), 14, "niveau de roi de l'adversaire")
	var seen: Array = []
	seen.append_array(a.hands[1])
	seen.append_array(a.queues[1])
	seen.sort()
	var expected := deck.duplicate()
	expected.sort()
	eq(seen, expected, "le deck de l'adversaire")
	eq(int(a.levels[1]["titan"]), 20, "niveau de carte propre")
	eq(int(a.levels[1]["brute"]), 12)
	check(a.forms[1]["titan"]["evo"] and not a.forms[1]["titan"]["hero"], "formes débloquées")
	check(a.forms[1]["brute"]["hero"] and not a.forms[1]["brute"]["evo"])
	eq(int(a.levels[0].get("soldat", 1)), 1, "le joueur reste au niveau 1")
	for t in a.towers:
		if t.team == 1:
			near(t.max_hp, (2400.0 if t.kind == "king" else 1400.0) * Profile.stat_mult(14), 0.01, "tours au niveau 14")
		else:
			near(t.max_hp, 2400.0 if t.kind == "king" else 1400.0, 0.01)
	free_arena(a)


func test_ranked_unit_stats_follow_the_opponents_levels() -> void:
	Profile.match_mode = "ranked"
	var deck := ["brute", "garde", "titan", "gobelins", "squelettes", "archers", "soldat", "alchimiste"]
	var levels := {}
	var forms := {}
	for id in deck:
		levels[id] = 11
		forms[id] = {"evo": false, "hero": false}
	Profile.opponent = {"name": "Test", "elo": 3000, "level": 11, "king_level": 11, "gap": [1.0, 2.0], "form_chance": 0.5, "last_rank": 0, "last_season": 0, "deck": deck, "levels": levels, "forms": forms}
	var a := new_arena()
	a.spawn(1, "brute", Vector2(900, 300))
	var u: Node = a.units.back()
	near(u.max_hp, 900.0 * 2.0, 0.01, "PV x2 au niveau 11")
	near(float(u.d["dmg"]), 250.0 * 2.0, 0.01)
	eq(int(u.d["level"]), 11)
	free_arena(a)


func test_opponent_without_collection_falls_back_to_a_random_deck() -> void:
	Profile.match_mode = "ranked"
	Profile.opponent = {"name": "Test", "elo": 500, "level": 3, "gap": [1.0, 2.0], "form_chance": 0.5, "last_rank": 0, "last_season": 0}
	var a := new_arena()
	eq(a.hands[1].size(), 4)
	eq(a.queues[1].size(), 4)
	for id in a.levels[1]:
		eq(int(a.levels[1][id]), 3, "ancien comportement : niveau commun")
	free_arena(a)


func test_a_real_league_opponent_plays_a_full_match() -> void:
	small_league(3000)
	Profile.ranked_games = 300
	Profile.elo = 1800
	Profile.match_mode = "ranked"
	Profile.opponent = Profile.pick_opponent()
	var a := new_arena()
	for step in 6000:
		a.ai_tick(0, 0.05)
		a.ai_heroes(0)
		a._physics_process(0.05)
		if a.state == "over":
			break
	eq(a.state, "over", "le match contre un joueur de la ligue se termine")
	free_arena(a)
