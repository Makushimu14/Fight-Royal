extends "res://tests/test_case.gd"
# Match classé : adversaire fictif, Elo, récompenses ; l'entraînement ne change rien.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "ranked"
	Profile.opponent = {"name": "Test Joueur", "elo": 1234, "level": 4, "gap": [1.0, 2.0], "form_chance": 1.0}
	Profile.rng.seed = 3
	a = new_arena()


func after_each() -> void:
	free_arena(a)
	Profile.match_mode = "training"
	Profile.opponent = {}


func tower(team: int, kind: String, index: int = 0) -> Node:
	var i := 0
	for t in a.towers:
		if t.team == team and t.kind == kind:
			if i == index:
				return t
			i += 1
	return null


func finish_on_time() -> void:
	a.time_left = 0.0
	a._end_by_time()


func test_ranked_uses_the_opponent_profile() -> void:
	check(a.ranked, "match classé")
	eq(a.opponent["name"], "Test Joueur")
	eq(int(a.king_levels[1]), 4)
	eq(a.ai_gap, [1.0, 2.0])
	near(a.ai_form_chance, 1.0)


func test_opponent_cards_use_its_level_and_forms() -> void:
	for id in a.levels[1]:
		eq(int(a.levels[1][id]), 4, "niveau de la carte " + id)
	for id in a.forms[1]:
		check(a.forms[1][id]["evo"] and a.forms[1][id]["hero"], "formes actives : " + id)


func test_opponent_towers_follow_its_level() -> void:
	near(tower(1, "princess").max_hp, 1400.0 * 1.3, 0.01)
	near(tower(0, "princess").max_hp, 1400.0, 0.01)


func test_opponent_is_generated_when_missing() -> void:
	free_arena(a)
	Profile.opponent = {}
	Profile.elo = 500
	Profile.ranked_games = 250
	a = new_arena()
	check(not a.opponent.is_empty(), "adversaire généré")
	check(absi(int(a.opponent["elo"]) - 500) <= 100, "Elo proche")


func test_ranked_win_updates_elo_and_rewards() -> void:
	tower(1, "princess", 0).hp = 0.0
	a._check_towers()
	finish_on_time()
	eq(a.result_text, "VICTOIRE")
	eq(Profile.elo, 20 + 4 + 9, "1 tour détruite, 3 tours sauvées")
	eq(Profile.ranked_games, 1)
	eq(Profile.chests.size(), 1)
	eq(Profile.coins, 50)
	check(a.reward_text.contains("Elo +33"), "texte de fin : " + a.reward_text)
	check(a.reward_text.contains("coffre"), "coffre annoncé : " + a.reward_text)


func test_ranked_loss_updates_elo() -> void:
	Profile.elo = 100
	tower(0, "princess", 0).hp = 0.0
	a._check_towers()
	finish_on_time()
	eq(a.result_text, "DÉFAITE")
	eq(Profile.elo, 100 - 26, "0 tour détruite, 2 tours sauvées")
	eq(Profile.ranked_games, 1)
	eq(Profile.chests.size(), 0)
	check(a.reward_text.contains("Elo -26"), "texte de fin : " + a.reward_text)
	check(not a.reward_text.contains("coffre"), "pas de coffre")


func test_ranked_draw_keeps_elo() -> void:
	Profile.elo = 100
	a.overtime = true
	for t in a.towers:
		t.hp = 1000.0
	finish_on_time()
	eq(a.result_text, "ÉGALITÉ")
	eq(Profile.elo, 100)
	eq(Profile.ranked_games, 1)


func test_ranked_king_destroyed_is_a_big_win() -> void:
	tower(1, "king").hp = 0.0
	a._check_towers()
	eq(a.result_text, "VICTOIRE")
	eq(Profile.elo, 20 + 12 + 9, "tour du roi : 3 tours détruites")


func test_ranked_loss_clamped_at_zero() -> void:
	Profile.elo = 5
	tower(0, "king").hp = 0.0
	a._check_towers()
	eq(a.result_text, "DÉFAITE")
	eq(Profile.elo, 0)


func test_training_changes_nothing() -> void:
	free_arena(a)
	Profile.match_mode = "training"
	Profile.elo = 100
	a = new_arena()
	check(not a.ranked, "pas de match classé")
	tower(1, "king").hp = 0.0
	a._check_towers()
	eq(a.result_text, "VICTOIRE")
	eq(Profile.elo, 100)
	eq(Profile.ranked_games, 0)
	eq(Profile.chests.size(), 0)
	eq(Profile.coins, 0)
	eq(a.reward_text, "")


func test_result_is_recorded_once() -> void:
	tower(1, "princess", 0).hp = 0.0
	a._check_towers()
	finish_on_time()
	var games: int = Profile.ranked_games
	a._physics_process(1.0)
	eq(Profile.ranked_games, games, "pas de double enregistrement")
