extends "res://tests/test_case.gd"
# Matchmaking par Elo : un joueur qui monte très vite trouve toujours des adversaires de son Elo.

const League := preload("res://scripts/league.gd")


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	Profile.rng.seed = 90210


# Le cas signalé : un joueur à 500 Elo après quelques parties ne doit pas affronter un bot à moins de 200 Elo.
func test_fast_climber_meets_opponents_of_his_elo() -> void:
	Profile.elo = 500
	Profile.ranked_games = 15
	for k in 60:
		var o := Profile.pick_opponent()
		var e := int(o["elo"])
		check(e >= 400 and e <= 600, "Elo de l'adversaire proche de 500 : %d" % e)


func test_opponent_elo_stays_within_range_for_every_player_level() -> void:
	for pair in [[0, 0], [150, 5], [800, 25], [1500, 60], [3000, 150], [4500, 250]]:
		Profile.elo = pair[0]
		Profile.ranked_games = pair[1]
		for k in 25:
			var e := int(Profile.pick_opponent()["elo"])
			check(e >= maxi(0, pair[0] - 100) and e <= pair[0] + 100, "joueur à %d Elo : adversaire à %d" % [pair[0], e])


func test_new_player_faces_beginners() -> void:
	Profile.elo = 0
	Profile.ranked_games = 0
	for k in 30:
		var o := Profile.pick_opponent()
		check(int(o["elo"]) <= 100, "premier adversaire à moins de 100 Elo : %d" % int(o["elo"]))
		check(int(o["king_level"]) <= 3, "il a une collection de débutant : roi niveau %d" % int(o["king_level"]))


func test_slow_player_also_faces_close_opponents() -> void:
	Profile.elo = 200
	Profile.ranked_games = 300
	for k in 30:
		var e := int(Profile.pick_opponent()["elo"])
		check(e >= 100 and e <= 300, "adversaire proche d'un joueur lent : %d" % e)


func test_opponent_never_exceeds_its_season_target() -> void:
	Profile.elo = 2500
	Profile.ranked_games = 100
	for k in 40:
		var o := Profile.pick_opponent()
		check(int(o["elo"]) <= int(Profile.league_targets[int(o["league_id"])]), "Elo <= objectif de sa saison")


func test_opponent_season_stage() -> void:
	Profile.elo = 1500
	Profile.ranked_games = 40
	for k in 40:
		var o := Profile.pick_opponent()
		var g := int(o["league_games"])
		check(g >= 40, "au moins au stade de la saison du joueur : %d" % g)
		check(g <= 500)
		var t := int(Profile.league_targets[int(o["league_id"])])
		var expected := int(round(500.0 * float(o["elo"]) / float(t)))
		check(g >= expected - 1, "il a joué assez de parties pour atteindre son Elo : %d pour %d" % [g, expected])


func test_opponent_progress_follows_his_elo() -> void:
	var low := 0
	var high := 0
	for k in 25:
		Profile.elo = 300
		Profile.ranked_games = 10
		low += int(Profile.pick_opponent()["king_level"])
		Profile.elo = 3500
		Profile.ranked_games = 10
		high += int(Profile.pick_opponent()["king_level"])
	check(high > low, "un adversaire d'Elo élevé a plus progressé : %d contre %d" % [high, low])


func test_strong_opponents_are_better_developed_than_a_new_player() -> void:
	Profile.king_level = 1
	Profile.elo = 3000
	Profile.ranked_games = 80
	var strong := 0
	for k in 20:
		strong += int(Profile.pick_opponent()["king_level"])
	check(float(strong) / 20.0 > 3.0, "niveau de roi moyen des adversaires à 3000 Elo : %s" % str(float(strong) / 20.0))


func test_player_above_the_whole_league() -> void:
	Profile.elo = 90000
	Profile.ranked_games = 500
	var best_target := 0
	for t in Profile.league_targets:
		best_target = maxi(best_target, int(t))
	for k in 20:
		var o := Profile.pick_opponent()
		check(int(o["elo"]) <= best_target, "adversaire au plus à l'objectif maximal de la ligue")
		check(int(o["elo"]) > 2000, "ce sont les meilleurs joueurs : %d" % int(o["elo"]))


func test_empty_league_falls_back() -> void:
	Profile.league_targets = []
	Profile.league_ranks = []
	var o := Profile.pick_opponent()
	check(o.has("name") and not o.has("league_id"))


func test_pick_is_reproducible_with_the_same_seed() -> void:
	Profile.elo = 700
	Profile.ranked_games = 20
	Profile.rng.seed = 5
	var a := Profile.pick_opponent()
	Profile.rng.seed = 5
	var b := Profile.pick_opponent()
	eq(a["league_id"], b["league_id"])
	eq(a["elo"], b["elo"])
	eq(a["levels"], b["levels"])


# ---------- Horloge de la ligue et classement ----------

func test_league_clock_bounds() -> void:
	Profile.elo = 0
	Profile.ranked_games = 30
	eq(Profile.league_clock(), 30, "à 0 Elo, l'horloge suit les parties")
	Profile.elo = 100000
	eq(Profile.league_clock(), 500, "plafonnée à une saison")
	Profile.elo = 1500
	Profile.ranked_games = 450
	check(Profile.league_clock() >= 450, "jamais en retard sur les parties du joueur")


func test_league_clock_grows_with_the_players_elo() -> void:
	Profile.ranked_games = 10
	var last := 0
	for e in [0, 200, 600, 1200, 2000, 3500]:
		Profile.elo = e
		var c := Profile.league_clock()
		check(c >= last, "horloge croissante : %d à %d Elo" % [c, e])
		last = c
	check(last > 100, "un joueur à 3500 Elo avance l'horloge de la ligue : %d" % last)


func test_fast_climber_is_not_immediately_first() -> void:
	Profile.elo = 500
	Profile.ranked_games = 15
	var rank := Profile.current_rank()
	check(rank > 300 and rank <= 5001, "à 500 Elo, le joueur n'est pas déjà premier : place %d" % rank)


func test_rank_improves_with_elo() -> void:
	Profile.ranked_games = 50
	var last := 99999
	for e in [0, 300, 1000, 2500, 5000]:
		Profile.elo = e
		var r := Profile.current_rank()
		check(r <= last, "la place s'améliore avec l'Elo : %d à %d Elo" % [r, e])
		last = r
	eq(Profile.current_rank() >= 1, true)


func test_leaderboard_screen_uses_the_clock() -> void:
	Profile.elo = 600
	Profile.ranked_games = 12
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.show_leaderboard()
	var best := 0
	for n in menu.content.get_children():
		pass
	var text := ""
	var stack: Array = [menu.content]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Label:
			text += node.text + "\n"
		stack.append_array(node.get_children())
	var re := RegEx.new()
	re.compile(r"1\.\s+.*-\s+(\d+)")
	var m := re.search(text)
	check(m != null, "premier du classement affiché : " + text.left(200))
	best = int(m.get_string(1))
	check(best > 600, "les meilleurs joueurs de la ligue ont plus que le joueur à 600 Elo : %d" % best)
	host.remove_child(menu)
	menu.free()


# Le scénario du joueur qui gagne tous ses matchs : chaque adversaire reste à son Elo, et leur développement suit.
func test_win_streak_keeps_matchmaking_close() -> void:
	var kings: Array = []
	for g in 160:
		var o := Profile.pick_opponent()
		var e := int(o["elo"])
		check(absi(e - Profile.elo) <= 100, "partie %d : joueur %d Elo, adversaire %d Elo" % [g, Profile.elo, e])
		kings.append([Profile.king_level, int(o["king_level"])])
		Profile.record_ranked_result(0, 2, 3)
		Profile.open_chest()
	check(Profile.elo > 3000, "le joueur a beaucoup monté : %d" % Profile.elo)
	var late_opponents := 0
	for k in range(120, 160):
		late_opponents += int(kings[k][1])
	check(float(late_opponents) / 40.0 > 3.0, "en fin de série, les adversaires sont développés (roi niveau moyen %s)" % str(float(late_opponents) / 40.0))
