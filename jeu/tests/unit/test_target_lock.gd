extends "res://tests/test_case.gd"
# Règle de ciblage voulue :
# 1. Une troupe qui n'est pas en train d'attaquer vise la troupe ennemie la plus proche, même posée après une autre.
# 2. Une troupe qui attaque déjà continue sur sa cible, même si une autre troupe est encore plus proche.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func _put(team: int, id: String, pos: Vector2) -> Node:
	a.spawn(team, id, pos)
	var u: Node = a.units[a.units.size() - 1]
	u.position = pos
	return u


# Fait attaquer `u` sur `foe` (à portée de coup).
func _start_attacking(u: Node, foe: Node) -> void:
	u.target = foe
	u.cd = 0.0
	u.tick(0.05)
	check(u.locked, "elle est en train d'attaquer")


func _enemy_tower() -> Node:
	for t in a.towers:
		if t.team == 1 and t.kind == "princess":
			return t
	return null


# ---------- 1. La troupe n'attaque pas ----------

func test_walking_troop_switches_to_a_closer_troop_deployed_later() -> void:
	var brute := _put(0, "brute", Vector2(300, 170))
	var first := _put(1, "soldat", Vector2(450, 170))
	brute.tick(0.05)
	eq(brute.target, first, "elle marche vers la première")
	var later := _put(1, "lanceur", Vector2(380, 170))
	brute.tick(0.05)
	eq(brute.target, later, "la nouvelle, plus proche, prend la place")


func test_troop_waiting_for_its_first_hit_takes_the_closest() -> void:
	var shooter := _put(0, "arbaletrier", Vector2(300, 170))
	var first := _put(1, "soldat", Vector2(480, 170))
	shooter.cd = 1.0  # pas encore frappé
	shooter.tick(0.05)
	eq(shooter.target, first)
	var later := _put(1, "lanceur", Vector2(390, 170))
	shooter.tick(0.05)
	eq(shooter.target, later)


# Cas signalé : la cible déjà frappée n'est plus à portée, un Lanceur est plus proche.
func test_brute_takes_the_closer_lanceur_when_she_no_longer_attacks() -> void:
	var brute := _put(0, "brute", Vector2(300, 170))
	var sentinelle := _put(1, "soldat", Vector2(340, 170))
	_start_attacking(brute, sentinelle)
	sentinelle.position = Vector2(450, 170)
	var lanceur := _put(1, "lanceur", Vector2(370, 170))
	brute.tick(0.05)
	eq(brute.target, lanceur)


func test_even_a_slight_step_out_of_reach_frees_the_troop() -> void:
	var brute := _put(0, "brute", Vector2(300, 170))
	var first := _put(1, "soldat", Vector2(340, 170))
	_start_attacking(brute, first)
	first.position += Vector2(8, 0)  # elle ne peut plus frapper
	var closer := _put(1, "lanceur", Vector2(262, 170))
	brute.tick(0.05)
	eq(brute.target, closer)


func test_troop_pushed_away_from_a_tower_takes_a_close_troop() -> void:
	var tower := _enemy_tower()
	var brute := _put(0, "brute", tower.position + Vector2(-(tower.radius_hit() + 20.0), 0))
	_start_attacking(brute, tower)
	brute.position = tower.position + Vector2(-160, 0)
	var foe := _put(1, "soldat", brute.position + Vector2(40, 0))
	brute.tick(0.05)
	eq(brute.target, foe)


func test_nearest_enemy_is_measured_edge_to_edge() -> void:
	var brute := _put(0, "brute", Vector2(300, 170))
	var titan := _put(1, "titan", Vector2(390, 170))  # rayon 24 : bord à 66
	_put(1, "lanceur", Vector2(216, 170))  # rayon 13 : bord à 71
	eq(a.find_target(brute), titan)


# ---------- 2. La troupe attaque déjà ----------

func test_attacking_troop_keeps_its_target_when_another_comes_closer() -> void:
	var brute := _put(0, "brute", Vector2(300, 170))
	var first := _put(1, "soldat", Vector2(340, 170))
	_start_attacking(brute, first)
	_put(1, "lanceur", Vector2(275, 170))
	for k in 5:
		brute.tick(0.05)
	eq(brute.target, first)


func test_ranged_troop_keeps_shooting_its_target() -> void:
	var shooter := _put(0, "arbaletrier", Vector2(300, 170))
	var first := _put(1, "soldat", Vector2(480, 170))
	_start_attacking(shooter, first)
	_put(1, "lanceur", Vector2(340, 170))
	for k in 5:
		shooter.tick(0.05)
	eq(shooter.target, first)


func test_troop_attacking_a_tower_stays_on_it_even_when_hit() -> void:
	var tower := _enemy_tower()
	var brute := _put(0, "brute", tower.position + Vector2(-(tower.radius_hit() + 20.0), 0))
	_start_attacking(brute, tower)
	var foe := _put(1, "soldat", brute.position + Vector2(-30, 0))
	foe.target = brute
	foe._attack()
	brute.tick(0.05)
	eq(brute.target, tower)


func test_when_its_target_dies_the_troop_takes_the_closest() -> void:
	var brute := _put(0, "brute", Vector2(300, 170))
	var first := _put(1, "soldat", Vector2(340, 170))
	_start_attacking(brute, first)
	_put(1, "titan", Vector2(440, 170))
	var close := _put(1, "lanceur", Vector2(262, 170))
	first.hp = 0.0
	brute.tick(0.05)
	eq(brute.target, close)
