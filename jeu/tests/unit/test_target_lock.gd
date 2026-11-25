extends "res://tests/test_case.gd"
# Verrouillage de cible : il ne vaut que tant que la cible est à portée de coup. Sinon la troupe reprend l'ennemi le plus proche.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


# Cas signalé : une Brute ignore un Lanceur, le plus proche d'elle, et poursuit une Sentinelle située derrière lui.
func test_brute_takes_the_closer_lanceur_when_her_target_is_out_of_reach() -> void:
	a.spawn(0, "brute", Vector2(300, 170))
	a.spawn(1, "soldat", Vector2(340, 170))
	var brute = a.units[0]
	var sentinelle = a.units[1]
	brute.target = sentinelle
	brute.cd = 0.0
	brute.tick(0.05)
	check(brute.locked, "elle a frappé la Sentinelle")
	sentinelle.position = Vector2(450, 170)  # la Sentinelle s'éloigne
	a.spawn(1, "lanceur", Vector2(370, 170))  # le Lanceur est entre les deux
	var lanceur = a.units[2]
	brute.tick(0.05)
	eq(brute.target, lanceur, "elle vise le Lanceur, le plus proche")


func test_target_still_within_reach_is_kept() -> void:
	a.spawn(0, "brute", Vector2(300, 170))
	a.spawn(1, "soldat", Vector2(340, 170))
	var brute = a.units[0]
	var first = a.units[1]
	brute.target = first
	brute.cd = 0.0
	brute.tick(0.05)
	a.spawn(1, "lanceur", Vector2(268, 170))  # un ennemi arrive encore plus près
	brute.tick(0.05)
	eq(brute.target, first, "tant qu'elle peut frapper sa cible, elle la garde")


func test_a_small_push_does_not_break_the_lock() -> void:
	a.spawn(0, "brute", Vector2(300, 170))
	a.spawn(1, "soldat", Vector2(340, 170))
	var brute = a.units[0]
	var first = a.units[1]
	brute.target = first
	brute.cd = 0.0
	brute.tick(0.05)
	first.position += Vector2(8, 0)  # bousculade
	a.spawn(1, "lanceur", Vector2(262, 170))
	brute.tick(0.05)
	eq(brute.target, first)


func test_ranged_troop_releases_a_target_that_left_its_range() -> void:
	a.spawn(0, "lanceur", Vector2(300, 170))
	a.spawn(1, "soldat", Vector2(380, 170))
	var shooter = a.units[0]
	var first = a.units[1]
	shooter.target = first
	shooter.cd = 0.0
	shooter.tick(0.05)
	check(shooter.locked)
	first.position = Vector2(600, 170)
	a.spawn(1, "brute", Vector2(360, 170))
	shooter.tick(0.05)
	eq(shooter.target, a.units[2])


func test_nearest_enemy_is_measured_edge_to_edge() -> void:
	# Un gros ennemi dont le bord est plus proche passe avant un petit dont seul le centre est plus proche.
	a.spawn(0, "brute", Vector2(300, 170))
	a.spawn(1, "titan", Vector2(390, 170))  # rayon 24 : bord à 66
	a.spawn(1, "squelettes", Vector2(216, 170))
	var titan = a.units[1]
	for k in range(a.units.size() - 1, 1, -1):
		a.units[k].position = Vector2(220, 170)  # rayon 9 : bord à 71
	eq(a.find_target(a.units[0]), titan)


func test_without_a_closer_enemy_the_chase_goes_on() -> void:
	a.spawn(0, "brute", Vector2(300, 170))
	a.spawn(1, "soldat", Vector2(340, 170))
	var brute = a.units[0]
	var first = a.units[1]
	brute.target = first
	brute.cd = 0.0
	brute.tick(0.05)
	first.position = Vector2(460, 170)
	a.spawn(1, "lanceur", Vector2(150, 170))  # plus loin que la cible poursuivie... mais de l'autre côté
	a.units[2].position = Vector2(80, 170)
	brute.tick(0.05)
	eq(brute.target, first, "rien de plus proche : elle poursuit")
