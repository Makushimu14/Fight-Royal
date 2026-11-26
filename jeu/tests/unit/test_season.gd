extends "res://tests/test_case.gd"
# Saisons : fin de saison à 500 parties, équilibrage des cartes, historique, classement, adversaires de la ligue,
# adaptation de l'IA et intégration au match.

const League := preload("res://scripts/league.gd")
const Opponents := preload("res://scripts/opponents.gd")


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	Profile.opponent = {}
	Profile.rng.seed = 2468
	if FileAccess.file_exists(Profile.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Profile.save_path))


func after_each() -> void:
	Profile.match_mode = "training"
	Profile.opponent = {}


# Usage de référence : les ids dans l'ordre reçoivent des usages décroissants.
func set_usage(order: Array) -> void:
	Profile.usage = {}
	var n := order.size()
	for i in n:
		Profile.usage[order[i]] = (n - i) * 10


func all_ids_sorted() -> Array:
	var ids: Array = Profile.cards.keys()
	ids.sort()
	return ids


# ---------- Profil de départ ----------

func test_default_season_state() -> void:
	eq(Profile.season, 1)
	check(Profile.usage.is_empty(), "aucun usage")
	check(Profile.dmg_mult.is_empty(), "aucun équilibrage")
	check(Profile.season_history.is_empty(), "pas d'historique")
	eq(Profile.league_targets.size(), 5000)
	eq(Profile.league_ranks.size(), 5000)
	check(Profile.pending_summary.is_empty(), "pas de résumé en attente")


func test_record_card_use() -> void:
	Profile.record_card_use("soldat")
	Profile.record_card_use("soldat")
	Profile.record_card_use("titan")
	eq(Profile.usage["soldat"], 2)
	eq(Profile.usage["titan"], 1)


# ---------- Équilibrage ----------

func test_balance_nerfs_top_three_and_buffs_bottom_three() -> void:
	var ids := all_ids_sorted()
	set_usage(ids)
	var res := Profile._balance_cards()
	eq(res["nerfed"], [ids[0], ids[1], ids[2]])
	var n := ids.size()
	eq(res["buffed"], [ids[n - 1], ids[n - 2], ids[n - 3]])
	for id in res["nerfed"]:
		near(float(Profile.dmg_mult[id]), 0.9, 0.0001, "nerf de 10 pour cent : " + id)
	for id in res["buffed"]:
		near(float(Profile.dmg_mult[id]), 1.1, 0.0001, "buff de 10 pour cent : " + id)
	for i in range(3, n - 3):
		check(not Profile.dmg_mult.has(ids[i]), "carte du milieu inchangée : " + ids[i])


func test_balance_counts_unused_cards_as_least_used() -> void:
	Profile.usage = {}
	for id in Profile.cards:
		Profile.usage[id] = 50
	var unused := ["titan", "garde", "brute"]
	for id in unused:
		Profile.usage.erase(id)
	var res := Profile._balance_cards()
	for id in unused:
		check(res["buffed"].has(id), "carte jamais jouée buffée : " + id)


func test_balance_is_cumulative_without_bounds() -> void:
	var ids := all_ids_sorted()
	for s in 5:
		set_usage(ids)
		Profile._balance_cards()
	near(float(Profile.dmg_mult[ids[0]]), pow(0.9, 5.0), 0.0001, "nerfs cumulés")
	near(float(Profile.dmg_mult[ids[ids.size() - 1]]), pow(1.1, 5.0), 0.0001, "buffs cumulés")
	for i in 30:
		set_usage(ids)
		Profile._balance_cards()
	check(float(Profile.dmg_mult[ids[ids.size() - 1]]) > 10.0, "pas de plafond")
	check(float(Profile.dmg_mult[ids[0]]) > 0.0, "les dégâts ne deviennent jamais négatifs")


func test_balance_card_can_swing_between_nerf_and_buff() -> void:
	var ids := all_ids_sorted()
	set_usage(ids)
	Profile._balance_cards()
	var reversed := ids.duplicate()
	reversed.reverse()
	set_usage(reversed)
	Profile._balance_cards()
	near(float(Profile.dmg_mult[ids[0]]), 0.9 * 1.1, 0.0001, "nerf puis buff")


func test_balance_ties_are_random_but_reproducible() -> void:
	Profile.usage = {}
	Profile.rng.seed = 1
	var a1 := Profile._balance_cards()
	Profile.dmg_mult = {}
	Profile.rng.seed = 1
	var a2 := Profile._balance_cards()
	eq(a1, a2, "même graine, même tirage")
	Profile.dmg_mult = {}
	var different := false
	for s in 10:
		Profile.rng.seed = 100 + s
		if Profile._balance_cards()["nerfed"] != a1["nerfed"]:
			different = true
	check(different, "l'égalité est départagée au hasard")
	var res := Profile._balance_cards()
	for id in res["nerfed"]:
		check(not res["buffed"].has(id), "une carte ne peut pas être nerfée et buffée en même temps")


# ---------- Fin de saison ----------

func test_end_season_resets_and_records() -> void:
	Profile.elo = 1234
	Profile.ranked_games = 500
	set_usage(all_ids_sorted())
	var s := Profile.end_season()
	eq(Profile.season, 2)
	eq(Profile.elo, 0, "Elo remis à 0")
	eq(Profile.ranked_games, 0)
	check(Profile.usage.is_empty(), "usages remis à zéro")
	eq(Profile.season_history.size(), 1)
	var h: Dictionary = Profile.season_history[0]
	eq(h["season"], 1)
	eq(h["elo"], 1234)
	eq(h["games"], 500)
	eq(h["players"], 5001)
	check(h["rank"] >= 1 and h["rank"] <= 5001, "place valide")
	eq(s["elo"], 1234)
	eq(s["rank"], h["rank"])
	check(not Profile.pending_summary.is_empty(), "résumé en attente")
	eq(s["nerfed"].size(), 3)
	eq(s["buffed"].size(), 3)


func test_final_rank_is_computed_against_the_league() -> void:
	Profile.league_targets = [100, 500, 900, 2000, 3000]
	Profile.league_ranks = [0, 0, 0, 0, 0]
	Profile.elo = 1000
	var s := Profile.end_season()
	eq(s["rank"], 3, "deux joueurs fictifs meilleurs")
	eq(s["players"], 6)


func test_best_and_worst_final_ranks() -> void:
	Profile.elo = 50000
	eq(Profile.end_season()["rank"], 1)
	Profile.elo = 0
	var zeros := count_equal_zero()
	eq(Profile.end_season()["rank"], 5001 - zeros, "dernier, ou ex aequo avec les joueurs à 0")


func count_equal_zero() -> int:
	var n := 0
	for t in Profile.league_targets:
		if int(t) == 0:
			n += 1
	return n


func test_end_season_assigns_last_ranks_to_league() -> void:
	Profile.league_targets = [100, 300, 200]
	Profile.league_ranks = [0, 0, 0]
	Profile.elo = 0
	Profile.end_season()
	eq(Profile.league_ranks, [3, 1, 2], "places de la saison terminée")
	eq(Profile.league_targets.size(), 3)


func test_end_season_triggered_after_500_games() -> void:
	Profile.ranked_games = 498
	var r1 := Profile.record_ranked_result(0, 1, 3)
	check(not r1.has("season_end"), "pas de fin de saison à 499 parties")
	eq(Profile.ranked_games, 499)
	var elo_before: int = Profile.elo
	var r2 := Profile.record_ranked_result(0, 1, 3)
	check(r2.has("season_end"), "fin de saison à la 500e partie")
	eq(r2["season_end"]["elo"], elo_before + int(r2["delta"]), "l'Elo final inclut la dernière partie")
	eq(Profile.elo, 0)
	eq(Profile.ranked_games, 0)
	eq(Profile.season, 2)
	eq(Profile.chests.size(), 2, "les récompenses sont conservées")


func test_loss_on_last_game_also_ends_season() -> void:
	Profile.ranked_games = 499
	Profile.elo = 300
	var r := Profile.record_ranked_result(1, 0, 1)
	check(r.has("season_end"))
	eq(Profile.season, 2)


func test_two_seasons_in_a_row() -> void:
	Profile.elo = 100
	Profile.end_season()
	Profile.elo = 200
	Profile.end_season()
	eq(Profile.season, 3)
	eq(Profile.season_history.size(), 2)
	eq(Profile.season_history[0]["season"], 1)
	eq(Profile.season_history[1]["season"], 2)
	eq(Profile.season_history[1]["elo"], 200)


func test_take_season_summary_clears_it() -> void:
	Profile.end_season()
	var s := Profile.take_season_summary()
	eq(s["season"], 1)
	check(Profile.pending_summary.is_empty(), "résumé consommé")
	check(Profile.take_season_summary().is_empty(), "rien de plus à afficher")


func test_current_rank_follows_the_season() -> void:
	Profile.league_targets = [1000, 1000, 1000, 1000]
	Profile.ranked_games = 250
	Profile.elo = 600
	eq(Profile.current_rank(), 1, "les 4 joueurs fictifs sont à 500 : le joueur est premier")
	Profile.elo = 400
	eq(Profile.current_rank(), 5, "quatre joueurs fictifs meilleurs")
	Profile.ranked_games = 0
	Profile.elo = 0
	eq(Profile.current_rank(), 1, "en début de saison, tout le monde est à 0")


# ---------- Sauvegarde ----------

func test_season_data_survives_save_and_load() -> void:
	set_usage(all_ids_sorted())
	Profile.elo = 999
	Profile.end_season()
	Profile.record_card_use("soldat")
	var targets: Array = Profile.league_targets.duplicate()
	var ranks: Array = Profile.league_ranks.duplicate()
	var mult: Dictionary = Profile.dmg_mult.duplicate()
	Profile.save_profile()
	Profile.season = 99
	Profile.usage = {}
	Profile.dmg_mult = {}
	Profile.season_history = []
	Profile.league_targets = []
	Profile.pending_summary = {}
	Profile.load_profile()
	eq(Profile.season, 2)
	eq(Profile.usage.get("soldat", 0), 1)
	eq(Profile.dmg_mult.size(), mult.size())
	for id in mult:
		near(float(Profile.dmg_mult[id]), float(mult[id]), 0.00001, "équilibrage conservé : " + id)
	eq(Profile.season_history.size(), 1)
	eq(Profile.season_history[0]["elo"], 999)
	eq(Profile.league_targets, targets)
	eq(Profile.league_ranks, ranks)
	check(not Profile.pending_summary.is_empty(), "résumé conservé")
	eq(Profile.pending_summary["elo"], 999)


func test_load_regenerates_missing_league() -> void:
	Profile.save_profile()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(Profile.save_path))
	parsed.erase("league_targets")
	parsed.erase("season")
	var f := FileAccess.open(Profile.save_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(parsed))
	f.close()
	Profile.league_targets = []
	Profile.load_profile()
	eq(Profile.league_targets.size(), 5000, "ligue recréée")
	eq(Profile.league_ranks.size(), 5000)
	eq(Profile.season, 1, "saison par défaut")


func test_load_ignores_unknown_cards_in_balance() -> void:
	Profile.save_profile()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(Profile.save_path))
	parsed["dmg_mult"] = {"carte_inconnue": 5.0, "soldat": 1.21}
	parsed["usage"] = {"carte_inconnue": 5, "soldat": 3}
	var f := FileAccess.open(Profile.save_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(parsed))
	f.close()
	Profile.load_profile()
	eq(Profile.dmg_mult.size(), 1)
	near(float(Profile.dmg_mult["soldat"]), 1.21)
	eq(Profile.usage.size(), 1)


# ---------- Adversaires issus de la ligue ----------

func test_opponent_comes_from_the_league_with_close_elo() -> void:
	Profile.league_targets = []
	for i in 200:
		Profile.league_targets.append(i * 20)
	Profile.league_ranks = []
	Profile.league_ranks.resize(200)
	Profile.league_ranks.fill(0)
	Profile.ranked_games = 500
	Profile.elo = 1500
	for k in 40:
		var o := Profile.pick_opponent()
		check(absi(int(o["elo"]) - 1500) <= 100, "Elo proche : %d" % int(o["elo"]))
		check(o.has("league_id"), "joueur de la ligue")
		eq(o["name"], League.name_for(int(o["league_id"])), "nom stable du joueur")


func test_player_above_the_league_faces_its_best_players() -> void:
	Profile.league_targets = []
	for i in 40:
		Profile.league_targets.append(100 + i * 50)
	Profile.league_ranks = []
	Profile.league_ranks.resize(40)
	Profile.league_ranks.fill(0)
	Profile.ranked_games = 500
	Profile.elo = 4000
	var best := League.top_indices(Profile.league_targets, 20)
	for k in 30:
		var o := Profile.pick_opponent()
		check(best.has(int(o["league_id"])), "adversaire parmi les 20 meilleurs")
		eq(int(o["elo"]), int(Profile.league_targets[int(o["league_id"])]), "il est au sommet de sa saison")


func test_opponent_without_league_falls_back_to_generated() -> void:
	Profile.league_targets = []
	Profile.league_ranks = []
	var o := Profile.pick_opponent()
	check(o.has("name") and not o.has("league_id"), "adversaire généré")


func test_opponent_top_rank_shown_only_for_top_thousand() -> void:
	Profile.league_targets = [1000, 1000]
	Profile.league_ranks = [5, 1500]
	Profile.ranked_games = 500
	Profile.elo = 1000
	Profile.season = 4
	var seen_top := false
	var seen_other := false
	for k in 60:
		var o := Profile.pick_opponent()
		if o["league_id"] == 0:
			seen_top = true
			eq(o["last_rank"], 5)
			eq(o["last_season"], 3)
		else:
			seen_other = true
			eq(o["last_rank"], 0, "pas de place affichée au-delà du top 1000")
	check(seen_top and seen_other, "les deux profils sont tirés")


func test_no_last_rank_in_first_season() -> void:
	Profile.league_targets = [1000]
	Profile.league_ranks = [3]
	Profile.ranked_games = 500
	Profile.elo = 1000
	Profile.season = 1
	eq(Profile.pick_opponent()["last_rank"], 0, "aucune saison précédente")


func test_rank_is_known_after_a_real_season() -> void:
	Profile.elo = 100
	Profile.end_season()
	var top_seen := 0
	Profile.ranked_games = 500
	Profile.elo = 3000
	for k in 100:
		var o := Profile.pick_opponent()
		if int(o["last_rank"]) > 0:
			top_seen += 1
			check(int(o["last_rank"]) <= 1000, "place dans le top 1000")
			eq(o["last_season"], 1)
	check(top_seen > 0, "des adversaires de haut niveau affichent leur place")


# ---------- Adaptation de l'IA ----------

func test_deck_pick_size_and_uniqueness() -> void:
	var ids := all_ids_sorted()
	var deck := Opponents.pick_deck(ids, {}, false, Profile.rng)
	eq(deck.size(), 8)
	var seen := {}
	for id in deck:
		seen[id] = true
	eq(seen.size(), 8, "8 cartes différentes")
	for id in deck:
		check(ids.has(id), "carte existante")
	eq(Opponents.pick_deck(["a", "b"], {}, false, Profile.rng).size(), 2, "pool plus petit que le deck")


func test_deck_adaptation_prefers_buffed_cards() -> void:
	var ids := all_ids_sorted()
	var mult := {"titan": 3.0}
	var with_adapt := 0
	var without := 0
	for k in 400:
		if Opponents.pick_deck(ids, mult, true, Profile.rng).has("titan"):
			with_adapt += 1
		if Opponents.pick_deck(ids, mult, false, Profile.rng).has("titan"):
			without += 1
	check(with_adapt > without + 80, "carte buffée plus souvent jouée : %d contre %d" % [with_adapt, without])


func test_deck_adaptation_avoids_nerfed_cards() -> void:
	var ids := all_ids_sorted()
	var mult := {"titan": 0.3}
	var with_adapt := 0
	var without := 0
	for k in 400:
		if Opponents.pick_deck(ids, mult, true, Profile.rng).has("titan"):
			with_adapt += 1
		if Opponents.pick_deck(ids, mult, false, Profile.rng).has("titan"):
			without += 1
	check(with_adapt < without * 0.4, "carte nerfée moins souvent jouée : %d contre %d" % [with_adapt, without])  # proportionnel : vaut pour tout nombre de cartes


func test_easy_ai_does_not_adapt() -> void:
	var ids := all_ids_sorted()
	var mult := {"titan": 5.0}
	var count := 0
	for k in 400:
		if Opponents.pick_deck(ids, mult, false, Profile.rng).has("titan"):
			count += 1
	var expected := 400.0 * 8.0 / ids.size()
	check(absf(float(count) - expected) < 60.0, "sans adaptation, tirage uniforme : %d pour %s attendus" % [count, str(expected)])


func test_adaptation_threshold() -> void:
	eq(Opponents.ADAPT_MIN_ELO, 1000)


# ---------- Intégration au match ----------

func test_balance_applies_to_both_teams_damage() -> void:
	Profile.dmg_mult = {"brute": 1.21, "eclair_chaine": 0.5}
	var a := new_arena()
	a.spawn(0, "brute", Vector2(300, 300))
	a.spawn(1, "brute", Vector2(900, 300))
	for u in a.units:
		near(float(u.d["dmg"]), 250.0 * 1.21, 0.01, "dégâts équilibrés (équipe %d)" % u.team)
	var foe: Node = a.units.back()
	var hp: float = foe.hp
	a.spawn(0, "eclair_chaine", foe.position)
	near(hp - foe.hp, float(a.cards["eclair_chaine"]["bolt_dmg"]) * 0.5, 0.01, "dégâts du sort équilibrés")
	free_arena(a)
	Profile.dmg_mult = {}


func test_balance_stacks_with_card_level() -> void:
	Profile.dmg_mult = {"soldat": 0.9}
	var a := new_arena()
	a.levels[0]["soldat"] = 11
	a.spawn(0, "soldat", Vector2(300, 300))
	near(float(a.units.back().d["dmg"]), 90.0 * 2.0 * 0.9, 0.01)
	free_arena(a)
	Profile.dmg_mult = {}


func test_ranked_match_counts_both_teams_usage() -> void:
	Profile.match_mode = "ranked"
	Profile.opponent = {"name": "Test", "elo": 0, "level": 1, "gap": [1.0, 2.0], "form_chance": 0.0, "last_rank": 0, "last_season": 0}
	var a := new_arena()
	a.elixir[0] = 10.0
	a.elixir[1] = 10.0
	var mine: String = a.hands[0][0]
	var theirs: String = a.hands[1][0]
	a.play_slot(0, 0, Vector2(300, 300))
	a.play_slot(1, 0, Vector2(900, 300))
	var total := 0
	for id in Profile.usage:
		total += int(Profile.usage[id])
	eq(total, 2, "un usage par équipe")
	check(Profile.usage.has(mine) and Profile.usage.has(theirs), "cartes jouées comptées")
	free_arena(a)


func test_training_does_not_count_usage() -> void:
	var a := new_arena()
	a.elixir[0] = 10.0
	a.play_slot(0, 0, Vector2(300, 300))
	check(Profile.usage.is_empty(), "l'entraînement ne compte pas")
	free_arena(a)


func test_ranked_match_uses_league_opponent_by_default() -> void:
	Profile.match_mode = "ranked"
	Profile.ranked_games = 500
	Profile.elo = 1500
	var a := new_arena()
	check(a.ranked, "match classé")
	check(a.opponent.has("league_id"), "adversaire de la ligue")
	free_arena(a)


func test_season_end_message_in_reward_text() -> void:
	Profile.match_mode = "ranked"
	Profile.ranked_games = 499
	Profile.opponent = {"name": "Test", "elo": 0, "level": 1, "gap": [1.0, 2.0], "form_chance": 0.0, "last_rank": 0, "last_season": 0}
	var a := new_arena()
	for t in a.towers:
		if t.team == 1 and t.kind == "king":
			t.hp = 0.0
	a._check_towers()
	eq(a.result_text, "VICTOIRE")
	check(a.reward_text.contains("Fin de saison 1"), "message de fin de saison : " + a.reward_text)
	eq(Profile.season, 2)
	free_arena(a)
