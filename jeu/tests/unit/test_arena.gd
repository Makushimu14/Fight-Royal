extends "res://tests/test_case.gd"
# Règles du match : déplacement par les ponts, couronnes, fin de partie, élixir, main, déploiement, niveaux, difficulté, IA.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_difficulty = 1
	Profile.match_mode = "training"
	Profile.rng.seed = 7
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func tower(team: int, kind: String, index: int = 0) -> Node:
	var i := 0
	for t in a.towers:
		if t.team == team and t.kind == kind:
			if i == index:
				return t
			i += 1
	return null


func put(team: int, id: String, pos: Vector2) -> Node:
	a.spawn(team, id, pos)
	return a.units.back()


# ---------- Déplacement ----------

func test_waypoint_same_side_goes_straight() -> void:
	eq(a.waypoint(Vector2(400, 300), Vector2(200, 300)), Vector2(200, 300))


func test_waypoint_crossing_uses_nearest_bridge() -> void:
	var wp: Vector2 = a.waypoint(Vector2(400, 300), Vector2(900, 300))
	near(wp.y, 410.0, 0.01, "pont du bas, plus proche")
	near(wp.x, 640.0 - 22.0, 0.01, "entrée du pont")
	var wp2: Vector2 = a.waypoint(Vector2(900, 100), Vector2(400, 300))
	near(wp2.y, 170.0, 0.01, "pont du haut, plus proche")
	near(wp2.x, 640.0 + 22.0, 0.01)


func test_waypoint_on_bridge_exits_towards_target() -> void:
	var wp: Vector2 = a.waypoint(Vector2(640, 410), Vector2(900, 300))
	near(wp.x, 695.0, 0.01)
	near(wp.y, 410.0, 0.01)


func test_unit_crosses_river_only_on_bridges() -> void:
	var u := put(0, "soldat", Vector2(400, 300))
	var crossed := false
	for i in 900:
		u.tick(0.1)
		if absf(u.position.x - a.CX) <= a.BAND:
			var on_bridge := absf(u.position.y - 170.0) < 20.0 or absf(u.position.y - 410.0) < 20.0
			check(on_bridge, "dans la rivière hors d'un pont : %s" % str(u.position))
		if u.position.x > 720.0:
			crossed = true
			break
	check(crossed, "la troupe traverse la rivière")


# ---------- Couronnes et fin de partie ----------

func test_crowns() -> void:
	eq(a.crowns(0), 0)
	tower(1, "princess", 0).hp = 0.0
	eq(a.crowns(0), 1)
	tower(1, "princess", 1).hp = 0.0
	eq(a.crowns(0), 2)
	tower(1, "king").hp = 0.0
	eq(a.crowns(0), 3, "la tour du roi vaut 3 couronnes, plafonné à 3")
	eq(a.crowns(1), 0)


func test_win_on_time_with_more_crowns() -> void:
	tower(1, "princess", 0).hp = 0.0
	a._check_towers()
	a.time_left = 0.0
	a._end_by_time()
	eq(a.state, "over")
	eq(a.result_text, "VICTOIRE")
	eq(Profile.chests.size(), 0, "l'entraînement ne donne pas de coffre")
	eq(Profile.elo, 0, "l'entraînement ne change pas l'Elo")


func test_loss_on_time() -> void:
	tower(0, "princess", 0).hp = 0.0
	a._check_towers()
	a.time_left = 0.0
	a._end_by_time()
	eq(a.state, "over")
	eq(a.result_text, "DÉFAITE")
	eq(Profile.chests.size(), 0, "pas de récompense en cas de défaite")


func test_tie_goes_to_overtime() -> void:
	a.time_left = 0.0
	a._end_by_time()
	eq(a.state, "playing")
	check(a.overtime, "prolongation")
	near(a.time_left, a.OT_TIME)


func test_overtime_tiebreak_on_tower_hp() -> void:
	a.overtime = true
	tower(1, "princess", 0).hp = 100.0
	a.time_left = 0.0
	a._end_by_time()
	eq(a.result_text, "VICTOIRE")


func _finish_overtime() -> void:
	a.overtime = true
	a.time_left = 0.0
	a._end_by_time()


# Le total des PV ne compte pas : seule la tour la plus faible de chaque camp est comparée.
func test_the_weakest_tower_loses_even_with_more_total_hp() -> void:
	tower(0, "princess", 0).hp = 300.0  # camp bleu : une tour très abîmée, le reste intact
	tower(1, "princess", 0).hp = 400.0  # camp rouge : tout abîmé, mais rien sous 400
	tower(1, "princess", 1).hp = 400.0
	tower(1, "king").hp = 500.0
	_finish_overtime()
	eq(a.result_text, "DÉFAITE")


func test_the_king_tower_counts_in_the_tiebreak() -> void:
	tower(0, "princess", 0).hp = 600.0
	tower(1, "king").hp = 500.0
	_finish_overtime()
	eq(a.result_text, "VICTOIRE")


func test_a_single_point_of_damage_decides_without_any_tower_down() -> void:
	tower(0, "princess", 1).hp -= 1.0
	_finish_overtime()
	eq(a.result_text, "DÉFAITE")
	eq(a.crowns(0) + a.crowns(1), 0)


func test_destroyed_towers_are_not_the_weakest_when_crowns_are_even() -> void:
	tower(0, "princess", 0).hp = 0.0
	tower(1, "princess", 0).hp = 0.0
	tower(0, "princess", 1).hp = 900.0
	tower(1, "princess", 1).hp = 200.0
	_finish_overtime()
	eq(a.result_text, "VICTOIRE")


func test_equal_weakest_towers_are_a_draw() -> void:
	tower(0, "princess", 0).hp = 700.0
	tower(1, "princess", 1).hp = 700.0
	tower(1, "king").hp = 900.0
	_finish_overtime()
	eq(a.result_text, "ÉGALITÉ")


func test_overtime_perfect_tie() -> void:
	a.overtime = true
	a.time_left = 0.0
	a._end_by_time()
	eq(a.result_text, "ÉGALITÉ")


func test_overtime_first_tower_wins() -> void:
	a.overtime = true
	tower(1, "princess", 1).hp = 0.0
	a._check_towers()
	eq(a.state, "over")
	eq(a.result_text, "VICTOIRE")


func test_king_destroyed_ends_game() -> void:
	tower(1, "king").hp = 0.0
	a._check_towers()
	eq(a.state, "over")
	eq(a.result_text, "VICTOIRE")


func test_own_king_destroyed_is_defeat() -> void:
	tower(0, "king").hp = 0.0
	a._check_towers()
	eq(a.result_text, "DÉFAITE")


func test_king_wakes_up() -> void:
	check(not tower(0, "king").active, "le roi dort au départ")
	tower(0, "princess", 0).hp = 0.0
	a._check_towers()
	check(tower(0, "king").active, "le roi se réveille quand une princesse tombe")
	check(not tower(1, "king").active, "le roi ennemi dort toujours")
	tower(1, "king").take_damage(1.0)
	check(tower(1, "king").active, "le roi se réveille s'il est touché")


func test_no_more_actions_after_game_over() -> void:
	a._end_game(0, "test")
	var before: float = a.time_left
	a._physics_process(5.0)
	near(a.time_left, before, 0.0001, "le temps ne passe plus")


# ---------- Élixir ----------

func test_elixir_starts_at_five_and_regenerates() -> void:
	near(a.elixir[0], 5.0)
	a._physics_process(1.0)
	near(a.elixir[0], 5.0 + 1.0 / 2.8, 0.01)


func test_elixir_doubles_in_last_minute_and_triples_in_overtime() -> void:
	a.time_left = 50.0
	a._physics_process(1.0)
	near(a.elixir[0], 5.0 + 2.0 / 2.8, 0.01)
	a.elixir[0] = 5.0
	a.overtime = true
	a.time_left = 30.0
	a._physics_process(1.0)
	near(a.elixir[0], 5.0 + 3.0 / 2.8, 0.01)


func test_elixir_is_capped() -> void:
	a.elixir[0] = 9.9
	a._physics_process(5.0)
	near(a.elixir[0], 10.0)


# ---------- Main et déploiement ----------

func test_play_slot_cycles_the_hand() -> void:
	a.hands[0][0] = "soldat"
	var next_card: String = a.queues[0][0]
	a.elixir[0] = 10.0
	a.play_slot(0, 0, Vector2(300, 300))
	eq(a.hands[0][0], next_card, "la carte suivante entre en main")
	eq(a.queues[0].back(), "soldat", "la carte jouée passe en fin de file")
	eq(a.queues[0].size(), 4)
	near(a.elixir[0], 7.0, 0.001, "coût de 3")
	eq(a.units.size(), 1)


func test_deploy_rules_for_troops() -> void:
	a.hands[0][0] = "soldat"
	a.elixir[0] = 10.0
	a.selected = 0
	a.try_deploy(Vector2(900, 300))
	eq(a.units.size(), 0, "pas de troupe dans la moitié ennemie")
	a.try_deploy(Vector2(50, 50))
	eq(a.units.size(), 0, "pas hors de l'arène")
	a.try_deploy(Vector2(300, 300))
	eq(a.units.size(), 1)
	eq(a.selected, -1, "sélection levée après déploiement")


func test_deploy_requires_elixir() -> void:
	a.hands[0][0] = "soldat"
	a.elixir[0] = 2.0
	a.selected = 0
	a.try_deploy(Vector2(300, 300))
	eq(a.units.size(), 0)
	eq(a.selected, 0, "la carte reste sélectionnée")
	near(a.elixir[0], 2.0)


func test_spells_can_be_cast_anywhere() -> void:
	a.hands[0][0] = "eclair_chaine"
	a.elixir[0] = 10.0
	a.selected = 0
	a.try_deploy(Vector2(900, 300))
	near(a.elixir[0], 7.0, 0.001, "sort lancé dans la moitié ennemie")
	eq(a.selected, -1)


func test_squad_cards_spawn_several_units() -> void:
	a.spawn(0, "gobelins", Vector2(300, 300))
	eq(a.units.size(), 3)
	a.spawn(0, "archers", Vector2(300, 400))
	eq(a.units.size(), 5)


# ---------- Évolutions ----------

func test_evolution_cycle() -> void:
	a.forms[0]["gardien_mousse"] = {"evo": true, "hero": false}
	a.evo_prog[0]["gardien_mousse"] = 0
	var u1 := put(0, "gardien_mousse", Vector2(300, 100))
	check(not u1.d.get("evolved", false), "premier déploiement normal")
	check(a.evo_ready(0, "gardien_mousse"), "évolution prête après un cycle")
	var u2 := put(0, "gardien_mousse", Vector2(300, 200))
	check(u2.d.get("evolved", false), "deuxième déploiement évolué")
	eq(float(u2.d["regen"]), float(a.cards["gardien_mousse"]["evolution"]["regen"]), "l'évolution modifie la régénération")
	check(not a.evo_ready(0, "gardien_mousse"), "le compteur repart à zéro")
	var u3 := put(0, "gardien_mousse", Vector2(300, 300))
	check(not u3.d.get("evolved", false), "retour à la forme normale")


func test_evolution_needs_the_form_enabled() -> void:
	a.forms[0]["gardien_mousse"] = {"evo": false, "hero": false}
	a.evo_prog[0]["gardien_mousse"] = 5
	var u := put(0, "gardien_mousse", Vector2(300, 100))
	check(not u.d.get("evolved", false), "forme désactivée")
	check(not a.evo_ready(0, "gardien_mousse"))


func test_hero_form_adds_ability() -> void:
	a.forms[0]["gardien_mousse"] = {"evo": false, "hero": true}
	var u := put(0, "gardien_mousse", Vector2(300, 100))
	check(u.d.has("hero_ability"), "capacité de héros")
	var v := put(0, "soldat", Vector2(300, 200))
	check(not v.d.has("hero_ability"), "pas de héros pour une carte sans forme")


# ---------- Niveaux et difficulté ----------

func test_card_level_scales_stats() -> void:
	a.levels[0]["soldat"] = 11
	var u := put(0, "soldat", Vector2(300, 100))
	near(u.max_hp, 1400.0, 0.01, "PV x2 au niveau 11")
	near(float(u.d["dmg"]), 180.0, 0.01, "dégâts x2 au niveau 11")
	var v := put(0, "archers", Vector2(300, 200))
	near(v.max_hp, float(a.cards["archers"]["hp"]), 0.01, "niveau 1 : stats de base")


func test_spell_damage_scales_with_level() -> void:
	a.levels[0]["eclair_chaine"] = 11
	var foe := put(1, "titan", Vector2(500, 300))
	var hp: float = foe.hp
	a.spawn(0, "eclair_chaine", Vector2(500, 300))
	near(hp - foe.hp, float(a.cards["eclair_chaine"]["bolt_dmg"]) * 2.0, 0.01, "dégâts x2 au niveau 11")


func test_tower_stats_follow_king_level() -> void:
	Profile.king_level = 11
	var b := new_arena()
	for t in b.towers:
		if t.kind == "princess":
			near(t.max_hp, 2800.0, 0.01)
			near(t.dmg, 110.0, 0.01)
		else:
			near(t.max_hp, 4800.0, 0.01)
	free_arena(b)


func test_difficulty_changes_ai() -> void:
	Profile.king_level = 5
	Profile.match_difficulty = 0
	var easy := new_arena()
	eq(int(easy.king_levels[1]), 3, "facile : deux niveaux de moins")
	eq(easy.ai_gap, [4.0, 8.0])
	free_arena(easy)
	Profile.match_difficulty = 1
	var normal := new_arena()
	eq(int(normal.king_levels[1]), 5)
	eq(normal.ai_gap, [2.0, 5.0])
	free_arena(normal)
	Profile.match_difficulty = 2
	var hard := new_arena()
	eq(int(hard.king_levels[1]), 7, "difficile : deux niveaux de plus")
	eq(hard.ai_gap, [1.3, 3.0])
	free_arena(hard)


func test_difficulty_never_below_level_one() -> void:
	Profile.king_level = 1
	Profile.match_difficulty = 0
	var b := new_arena()
	eq(int(b.king_levels[1]), 1)
	free_arena(b)


func test_player_deck_comes_from_profile() -> void:
	var cards: Array = []
	cards.append_array(a.hands[0])
	cards.append_array(a.queues[0])
	cards.sort()
	var deck: Array = Profile.deck.duplicate()
	deck.sort()
	eq(cards, deck)


# ---------- IA ----------

func test_ai_plays_cards_when_it_has_elixir() -> void:
	a.elixir[1] = 10.0
	a.ai_t[1] = 0.0
	var spent := false
	for i in 40:
		a.ai_t[1] = 0.0
		a.ai_tick(1, 0.1)
		if a.elixir[1] < 10.0:
			spent = true
			break
	check(spent, "l'IA dépense de l'élixir")


func test_ai_waits_without_elixir() -> void:
	a.elixir[1] = 0.0
	a.ai_t[1] = 0.0
	a.ai_tick(1, 0.1)
	eq(a.units.size(), 0)
	check(a.ai_t[1] > 0.0, "nouvelle tentative programmée")


func test_ai_deploys_on_its_own_side() -> void:
	for i in 30:
		a.elixir[1] = 10.0
		a.ai_t[1] = 0.0
		a.ai_tick(1, 0.1)
	for u in a.units:
		if not u.is_building and u.team == 1:
			check(u.position.x > a.CX + a.BAND, "troupe ennemie dans sa moitié : %s" % str(u.position))


# ---------- Match complet ----------

func test_full_simulated_match_ends() -> void:
	for step in 8000:
		a.ai_tick(0, 0.05)
		a.ai_heroes(0)
		a._physics_process(0.05)
		if a.state == "over":
			break
	eq(a.state, "over", "le match se termine")
	check(a.result_text in ["VICTOIRE", "DÉFAITE", "ÉGALITÉ"], "résultat valide : " + a.result_text)
	check(a.elapsed >= 30.0, "le match dure au moins 30 secondes")
