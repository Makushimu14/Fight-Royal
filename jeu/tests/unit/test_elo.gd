extends "res://tests/test_case.gd"
# Elo : formule validée, enregistrement des parties classées, bornes et calibrage de la progression.


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.rng.seed = 99
	if FileAccess.file_exists(Profile.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Profile.save_path))


# ---------- Formule ----------

func test_win_examples() -> void:
	eq(Profile.elo_delta(true, 3, 3), 41, "victoire 3-0, toutes les tours en vie")
	eq(Profile.elo_delta(true, 2, 2), 34, "victoire 2-1")
	eq(Profile.elo_delta(true, 1, 1), 27, "victoire 1-0, tour du roi seule en vie")
	eq(Profile.elo_delta(true, 0, 0), 20, "victoire minimale")


func test_loss_examples() -> void:
	eq(Profile.elo_delta(false, 0, 0), -30, "défaite 0-3")
	eq(Profile.elo_delta(false, 1, 1), -26, "défaite 1-2")
	eq(Profile.elo_delta(false, 2, 2), -22)


func test_more_towers_means_better_result() -> void:
	for destroyed in 3:
		check(Profile.elo_delta(true, destroyed + 1, 2) > Profile.elo_delta(true, destroyed, 2), "victoire : plus de tours détruites")
		check(Profile.elo_delta(false, destroyed + 1, 1) > Profile.elo_delta(false, destroyed, 1), "défaite : plus de tours détruites")
	for alive in 3:
		check(Profile.elo_delta(true, 1, alive + 1) > Profile.elo_delta(true, 1, alive), "victoire : plus de tours sauvées")
		check(Profile.elo_delta(false, 1, alive + 1) > Profile.elo_delta(false, 1, alive), "défaite : plus de tours sauvées")


func test_wins_gain_and_losses_lose() -> void:
	for d in 4:
		for al in 4:
			check(Profile.elo_delta(true, d, al) >= 20, "une victoire rapporte au moins 20")
			check(Profile.elo_delta(false, d, al) < 0, "une défaite fait perdre de l'Elo")


func test_inputs_are_clamped() -> void:
	eq(Profile.elo_delta(true, 9, 9), 41)
	eq(Profile.elo_delta(true, -3, -3), 20)
	eq(Profile.elo_delta(false, 9, 9), Profile.elo_delta(false, 3, 3))


func test_results_are_not_all_round_numbers() -> void:
	var seen := {}
	for d in 4:
		for al in 4:
			seen[Profile.elo_delta(true, d, al)] = true
	check(seen.size() >= 8, "gains variés selon les tours : %d valeurs" % seen.size())


# ---------- Enregistrement d'une partie classée ----------

func test_record_win() -> void:
	var res := Profile.record_ranked_result(0, 2, 3)
	eq(res["delta"], 20 + 8 + 9)
	eq(Profile.elo, 37)
	eq(Profile.ranked_games, 1)
	eq(Profile.chests.size(), 1, "coffre de victoire")
	eq(Profile.coins, 50, "pièces de victoire")
	check(not res["reward"].is_empty(), "récompense renvoyée")


func test_record_loss() -> void:
	Profile.elo = 100
	var res := Profile.record_ranked_result(1, 1, 2)
	eq(res["delta"], -(30 - 2 - 4))
	eq(Profile.elo, 76)
	eq(Profile.ranked_games, 1)
	eq(Profile.chests.size(), 0, "pas de coffre en cas de défaite")
	eq(Profile.coins, 0)
	check(res["reward"].is_empty(), "aucune récompense")


func test_record_draw() -> void:
	Profile.elo = 100
	var res := Profile.record_ranked_result(-1, 1, 2)
	eq(res["delta"], 0)
	eq(Profile.elo, 100)
	eq(Profile.ranked_games, 1, "une égalité compte comme une partie")
	eq(Profile.chests.size(), 0)


func test_elo_never_below_zero() -> void:
	Profile.elo = 10
	var res := Profile.record_ranked_result(1, 0, 0)
	eq(Profile.elo, 0)
	eq(res["delta"], -10, "la perte réelle est limitée à l'Elo restant")
	for i in 20:
		Profile.record_ranked_result(1, 0, 0)
	eq(Profile.elo, 0, "reste à 0")


func test_record_is_saved() -> void:
	Profile.record_ranked_result(0, 3, 3)
	Profile.elo = -1
	Profile.ranked_games = -1
	Profile.load_profile()
	eq(Profile.elo, 41)
	eq(Profile.ranked_games, 1)


func test_games_accumulate() -> void:
	for i in 5:
		Profile.record_ranked_result(0, 1, 3)
	eq(Profile.ranked_games, 5)
	eq(Profile.chests.size(), 5)


func test_season_length() -> void:
	eq(Profile.RANKED_SEASON_GAMES, 500)


# ---------- Calibrage ----------

# À 60 pour cent de victoires, un joueur doit gagner environ 10 Elo par partie : environ 500 parties pour 5 000 Elo.
func test_progression_calibration() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	var total := 0
	var games := 20000
	for i in games:
		if rng.randf() < 0.6:
			var destroyed: int = [1, 1, 2, 2, 3][rng.randi() % 5]
			var alive: int = [1, 1, 2, 2, 3][rng.randi() % 5] if destroyed < 3 else 3
			total += Profile.elo_delta(true, destroyed, alive)
		else:
			var destroyed2: int = [0, 0, 1, 1, 2][rng.randi() % 5]
			var alive2: int = [0, 0, 1, 1, 2][rng.randi() % 5]
			total += Profile.elo_delta(false, destroyed2, alive2)
	var per_game := float(total) / games
	check(per_game > 8.0 and per_game < 12.0, "gain moyen par partie : %s" % str(per_game))
	var games_to_5000 := 5000.0 / per_game
	check(games_to_5000 > 400.0 and games_to_5000 < 650.0, "parties pour 5000 Elo : %s" % str(games_to_5000))


func test_losing_player_does_not_climb() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 300:
		if rng.randf() < 0.3:
			Profile.record_ranked_result(0, 1, 2)
		else:
			Profile.record_ranked_result(1, 0, 1)
	check(Profile.elo < 500, "à 30 pour cent de victoires l'Elo reste bas : %d" % Profile.elo)
