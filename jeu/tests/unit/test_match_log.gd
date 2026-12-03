extends "res://tests/test_case.gd"
# Journal des parties : ce qui est noté après un match, ce qui ne l'est pas, et la solidité du fichier.

const MatchLog := preload("res://scripts/match_log.gd")


func before_each() -> void:
	Profile._default_profile(false)
	Profile.match_mode = "training"
	Profile.match_difficulty = 2
	_clear()


func after_each() -> void:
	_clear()
	Profile.match_mode = "training"
	Profile.match_difficulty = 1
	Profile.opponent = {}
	Profile._default_profile(false)


func _path() -> String:
	return MatchLog.path_for(Profile.save_path)


func _clear() -> void:
	if FileAccess.file_exists(_path()):
		DirAccess.remove_absolute(_path())


func _finish(winner: int, reason: String) -> Array:
	var a = new_arena()
	var id: String = a.hands[0][0]
	a.elixir[0] = 10.0
	a.play_slot(0, 0, Vector2(300, 170))
	a.elapsed = 42.0
	a._end_game(winner, reason)
	free_arena(a)
	return [id, MatchLog.read(_path())]


func test_the_log_sits_next_to_the_profile() -> void:
	eq(MatchLog.path_for("user://profile.json"), "user://profile_parties.jsonl")
	check(_path() != Profile.save_path)


func test_a_training_match_is_written_down() -> void:
	var out := _finish(0, "Tour du roi détruite")
	var id: String = out[0]
	var log: Array = out[1]
	eq(log.size(), 1)
	var m: Dictionary = log[0]
	eq(m["mode"], "training")
	eq(m["difficulty"], "difficile")
	eq(m["result"], "win")
	eq(m["reason"], "Tour du roi détruite")
	near(m["duration"], 42.0)
	eq(m["decks"][0].size(), 8)
	eq(m["decks"][1].size(), 8)
	check(m["decks"][0].has(id) and int(m["decks"][0][id]["level"]) == 1)
	eq(int(m["played"][0][id]), 1)
	check(not m.has("elo"))


func test_losses_and_draws_are_told_apart() -> void:
	_finish(1, "Abandon")
	var log: Array = _finish(-1, "Égalité parfaite")[1]
	eq(log.map(func(m): return m["result"]), ["loss", "draw"])


func test_a_ranked_match_keeps_the_elo_from_before() -> void:
	Profile.match_mode = "ranked"
	Profile.elo = 700
	var log: Array = _finish(0, "Temps écoulé")[1]
	eq(log[0]["mode"], "ranked")
	eq(int(log[0]["elo"]), 700)
	check(Profile.elo > 700, "le résultat est bien compté ensuite")
	check(log[0].has("opponent_elo"))


func test_the_tutorial_is_not_written_down() -> void:
	Profile.match_mode = "tutorial"
	var log: Array = _finish(0, "Test")[1]
	eq(log.size(), 0)


func test_a_cut_line_does_not_spoil_the_next_ones() -> void:
	var f := FileAccess.open(_path(), FileAccess.WRITE)
	f.store_string("{\"result\": \"win\"}\n{\"coup")
	f.close()
	check(MatchLog.append(_path(), {"result": "loss"}))
	eq(MatchLog.read(_path()).map(func(m): return m["result"]), ["win", "loss"])


func test_a_missing_log_reads_as_empty() -> void:
	eq(MatchLog.read("user://absent.jsonl"), [])
