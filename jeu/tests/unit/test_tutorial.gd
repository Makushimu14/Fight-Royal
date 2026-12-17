extends "res://tests/test_case.gd"
# Tutoriel : cartes fixes, étapes lues et étapes jouées, adversaire endormi, aucune récompense.

const Tutorial := preload("res://scripts/tutorial.gd")

var a


func before_each() -> void:
	Profile._default_profile(false)
	Profile.match_mode = "tutorial"
	a = new_arena()


func after_each() -> void:
	free_arena(a)
	Profile.match_mode = "training"
	Profile.match_difficulty = 1


func _run(seconds: float) -> void:
	for i in int(seconds / 0.1):
		a._physics_process(0.1)


# Joue la carte demandée à la position donnée.
func _play(id: String, pos: Vector2) -> void:
	var slot: int = a.hands[0].find(id)
	check(slot >= 0, "carte en main : " + id)
	if slot >= 0:
		a.selected = slot
		a.try_deploy(pos)


func _go_to(id: String) -> void:
	for i in Tutorial.STEPS.size():
		if Tutorial.STEPS[i]["id"] == id:
			a.tutorial.go_to(i)


func _foes() -> Array:
	return a.units.filter(func(u): return u.team == 1 and u.hp > 0.0)


func test_the_match_uses_fixed_starter_cards_at_level_one() -> void:
	check(a.tutorial != null)
	for t in 2:
		eq(a.hands[t] + a.queues[t], Tutorial.DECK, "camp %d" % t)
		eq(a.king_levels[t], 1)
	for id in Tutorial.DECK:
		check(Profile.STARTER_CARDS.has(id), "carte de départ : " + id)
		eq(a.levels[0][id], 1)
		eq(a.forms[0][id]["hero"], id == Tutorial.HERO_CARD, id)
		check(not a.forms[1][id]["hero"] and not a.forms[1][id]["evo"])


func test_a_normal_match_has_no_tutorial() -> void:
	Profile.match_mode = "training"
	var other = new_arena()
	check(other.tutorial == null)
	free_arena(other)


func test_reading_steps_freeze_the_match_until_next() -> void:
	eq(a.tutorial.step_id(), "but")
	var before: float = a.elixir[0]
	_run(3.0)
	eq(a.elixir[0], before, "figé")
	check(a.tutorial.next_button.visible)
	a.tutorial.next_button.pressed.emit()
	eq(a.tutorial.step_id(), "elixir")


func test_next_does_not_skip_an_action_step() -> void:
	_go_to("poser")
	check(not a.tutorial.next_button.visible)
	a.tutorial.next()
	eq(a.tutorial.step_id(), "poser")


func test_the_opponent_sleeps_and_the_clock_waits_while_learning() -> void:
	_go_to("poser")
	_run(20.0)
	eq(a.time_left, a.MATCH_TIME)
	eq(_foes().size(), 0)


func test_playing_the_asked_card_moves_on_and_no_other() -> void:
	_go_to("poser")
	_play("soldat", Vector2(300, 170))
	eq(a.tutorial.step_id(), "poser")
	a.elixir[0] = 10.0
	_play(Tutorial.HERO_CARD, Vector2(300, 410))
	eq(a.tutorial.step_id(), "heros")


func test_using_the_hero_ability_moves_on() -> void:
	_go_to("poser")
	_play(Tutorial.HERO_CARD, Vector2(300, 410))
	_run(3.5)  # la capacité est prête 3 s après la pose
	eq(a.tutorial.step_id(), "heros", "il faut cliquer sur le héros")
	var hero = null
	for u in a.units:
		if u.team == 0 and u.d.has("hero_ability"):
			hero = u
	check(hero != null)
	check(a._try_hero_click(hero.position))
	_run(0.2)
	eq(a.tutorial.step_id(), "ponts")


func test_fallen_heroes_give_the_card_back() -> void:
	_go_to("poser")
	_play(Tutorial.HERO_CARD, Vector2(300, 410))
	check(not a.hands[0].has(Tutorial.HERO_CARD))
	for u in a.units:
		u.hp = 0.0
	_run(0.2)
	check(a.hands[0].has(Tutorial.HERO_CARD), "carte rendue")
	eq((a.hands[0] + a.queues[0]).size(), 8, "toujours 8 cartes, sans doublon")
	for id in Tutorial.DECK:
		eq((a.hands[0] + a.queues[0]).count(id), 1, id)


func test_defending_needs_a_card_and_a_beaten_attacker() -> void:
	_go_to("defendre")
	eq(_foes().size(), 1)
	for u in _foes():
		u.hp = 0.0
	_run(0.2)
	eq(a.tutorial.step_id(), "defendre", "rien posé : un autre attaquant arrive")
	eq(_foes().size(), 1)
	_play(a.hands[0][0], Vector2(480, 410))
	eq(a.tutorial.step_id(), "defendre", "l'attaquant est encore là")
	for u in _foes():
		u.hp = 0.0
	_run(0.2)
	eq(a.tutorial.step_id(), "sort")


func test_the_spell_step_brings_targets_and_the_spell() -> void:
	_go_to("sort")
	check(a.hands[0].has(Tutorial.SPELL_CARD))
	eq(a.tutorial.highlight_card(), Tutorial.SPELL_CARD)
	check(_foes().size() > 0)
	var pos: Vector2 = _foes()[0].position
	_play(Tutorial.SPELL_CARD, pos)
	eq(a.tutorial.step_id(), "formes")


func test_the_last_step_wakes_the_opponent() -> void:
	_go_to("libre")
	check(a.tutorial.opponent_active and not a.tutorial.frozen)
	_run(15.0)
	check(a.time_left < a.MATCH_TIME, "le chrono tourne")
	check(a.units.any(func(u): return u.team == 1) or a.elixir[1] < 10.0, "l'adversaire joue")


func test_the_tutorial_gives_and_takes_nothing() -> void:
	var coins: int = Profile.coins
	var chests: int = Profile.chests.size()
	_go_to("libre")
	a._end_game(0, "Test")
	eq(Profile.coins, coins)
	eq(Profile.chests.size(), chests)
	eq(Profile.elo, 0)
	eq(Profile.ranked_games, 0)
	check(not a.tutorial.panel.visible, "le panneau laisse voir le résultat")


func test_every_step_text_fits_and_card_steps_name_a_deck_card() -> void:
	for s in Tutorial.STEPS:
		check(String(s["text"]).length() <= 150, "texte court : " + s["id"])
		if s.has("card"):
			check(Tutorial.DECK.has(s["card"]))


func test_cards_are_called_by_the_name_written_on_them() -> void:
	for i in Tutorial.STEPS.size():
		a.tutorial.go_to(i)
		check(not a.tutorial.text_label.text.contains("{"), "nom remplacé : " + a.tutorial.text_label.text)
	_go_to("poser")
	check(a.tutorial.text_label.text.contains(String(a.cards[Tutorial.HERO_CARD]["name"])), a.tutorial.text_label.text)


func test_the_menu_offers_the_tutorial() -> void:
	var menu = load("res://scripts/menu.gd").new()
	host.add_child(menu)
	var found: Array = menu.find_children("*", "Button", true, false).filter(func(b): return b.text == "Tutoriel")
	eq(found.size(), 1)
	host.remove_child(menu)
	menu.free()
