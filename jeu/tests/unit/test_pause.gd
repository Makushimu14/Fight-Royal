extends "res://tests/test_case.gd"
# Menu pause : gel du match, reprise, abandon (défaite) et réglages de volume.


func before_each() -> void:
	Profile._default_profile(false)
	Profile.match_mode = "training"


func test_pause_freezes_the_match() -> void:
	var arena := new_arena()
	arena.pause_game()
	eq(arena.state, "paused")
	var before: float = arena.time_left
	var elixir_before: float = arena.elixir[0]
	for k in 30:
		arena._physics_process(0.1)
	eq(arena.time_left, before, "le chrono est figé")
	eq(arena.elixir[0], elixir_before, "l'élixir est figé")
	check(arena.pause_menu.is_open(), "le panneau est visible")
	check(not arena.pause_menu.button.visible, "le bouton Pause se cache")
	free_arena(arena)


func test_resume_restarts_the_match() -> void:
	var arena := new_arena()
	arena.pause_game()
	arena.resume_game()
	eq(arena.state, "playing")
	check(not arena.pause_menu.is_open() and arena.pause_menu.button.visible, "panneau fermé, bouton revenu")
	var before: float = arena.time_left
	arena._physics_process(0.5)
	check(arena.time_left < before, "le chrono repart")
	free_arena(arena)


func test_pause_only_while_playing() -> void:
	var arena := new_arena()
	arena.state = "over"
	arena.pause_game()
	eq(arena.state, "over")
	arena.resume_game()
	eq(arena.state, "over")
	free_arena(arena)


func test_escape_toggles_pause_and_keeps_card_cancel() -> void:
	var arena := new_arena()
	arena.set_process_input(true)
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	arena.selected = 1
	arena._input(esc)
	eq(arena.selected, -1, "Échap annule d'abord la sélection")
	eq(arena.state, "playing")
	arena._input(esc)
	eq(arena.state, "paused", "puis ouvre la pause")
	arena._input(esc)
	eq(arena.state, "playing", "et la referme")
	free_arena(arena)


func test_clicks_are_ignored_while_paused() -> void:
	var arena := new_arena()
	arena.set_process_input(true)
	arena.pause_game()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = arena.card_rect(0).get_center()
	arena._input(click)
	eq(arena.selected, -1, "aucune carte choisie derrière le panneau")
	free_arena(arena)


func test_forfeit_needs_confirmation() -> void:
	var arena := new_arena()
	arena.pause_game()
	arena.pause_menu._on_forfeit()
	eq(arena.state, "paused", "un seul appui ne suffit pas")
	check(arena.pause_menu.confirm_label.visible, "demande de confirmation")
	arena.pause_menu._on_forfeit()
	eq(arena.state, "over")
	eq(arena.result_text, "DÉFAITE")
	check(not arena.pause_menu.button.visible, "plus de bouton Pause sur l'écran de résultat")
	free_arena(arena)


func test_reopening_resets_confirmation() -> void:
	var arena := new_arena()
	arena.pause_game()
	arena.pause_menu._on_forfeit()
	arena.resume_game()
	arena.pause_game()
	check(not arena.pause_menu.confirm_label.visible, "confirmation effacée")
	eq(arena.pause_menu.forfeit_button.text, "Abandonner")
	free_arena(arena)


func test_ranked_forfeit_counts_as_a_loss() -> void:
	Profile.match_mode = "ranked"
	Profile.elo = 400
	var games := Profile.ranked_games
	var arena := new_arena()
	arena.ranked = true
	arena.pause_game()
	arena.forfeit()
	eq(arena.result_text, "DÉFAITE")
	check(Profile.elo < 400, "Elo perdu : %d" % Profile.elo)
	eq(Profile.ranked_games, games + 1, "la partie est comptée")
	free_arena(arena)


func test_training_forfeit_changes_nothing() -> void:
	Profile.elo = 400
	var arena := new_arena()
	arena.pause_game()
	arena.forfeit()
	eq(Profile.elo, 400)
	free_arena(arena)


func test_pause_sliders_change_volume() -> void:
	var saved_m := Sfx.music_volume
	var saved_s := Sfx.sfx_volume
	var arena := new_arena()
	var sliders: Array = []
	var stack: Array = [arena.pause_menu.panel_root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is HSlider:
			sliders.append(node)
		stack.append_array(node.get_children())
	sliders.reverse()
	eq(sliders.size(), 2)
	sliders[0].value = 0.3
	sliders[1].value = 0.2
	near(Sfx.music_volume, 0.3, 0.001)
	near(Sfx.sfx_volume, 0.2, 0.001)
	Sfx.set_music_volume(saved_m)
	Sfx.set_sfx_volume(saved_s)
	free_arena(arena)
