extends "res://tests/test_case.gd"
# Réveil de la tour du roi : tout dégât l'active, même si aucune tour de princesse n'est tombée, et elle se défend.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func _king(team: int) -> Node:
	for t in a.towers:
		if t.team == team and t.kind == "king":
			return t
	return null


func _run(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		a._physics_process(0.05)
		a.ai_t = [999.0, 999.0]
		left -= 0.05


func test_every_card_that_hurts_the_king_wakes_it() -> void:
	for id in ["eclair_chaine", "pluie_braises", "nuage_toxique", "gel_soudain", "tonnerre"]:
		var king := _king(1)
		king.active = false
		king.hp = king.max_hp
		for z in a.zones.duplicate():
			z.queue_free()
		a.zones.clear()
		a.spawn(0, id, king.position)
		for z in a.zones:
			z.tick(0.1)
		check(king.hp < king.max_hp, "%s blesse la tour du roi" % id)
		check(king.active, "%s réveille la tour du roi" % id)


func test_a_troop_hitting_the_king_wakes_it() -> void:
	var king := _king(1)
	a.spawn(0, "brute", king.position + Vector2(-55, 0))
	var u = a.units[0]
	u.target = king
	u.cd = 0.0
	u.tick(0.05)
	check(king.hp < king.max_hp and king.active)


func test_awake_king_shoots_while_both_princess_towers_stand() -> void:
	var king := _king(1)
	king.take_damage(1.0)
	a.spawn(0, "titan", king.position + Vector2(-150, 0))
	var u = a.units[0]
	u.stun_t = 100.0
	var before: float = u.hp
	king.tick(0.05)
	check(u.hp < before, "la tour du roi tire sur la troupe à portée")


# Une tour du roi réveillée doit pouvoir répondre à tout ce qui peut la toucher, même de loin.
func test_awake_king_reaches_every_troop_able_to_hit_it() -> void:
	var king := _king(1)
	for id in a.cards:
		var c: Dictionary = a.cards[id]
		if c.get("type", "troop") != "troop":
			continue
		var reach: float = float(c["range"]) + float(c["radius"]) + king.radius_hit()
		var edge_distance: float = reach - float(c["radius"])
		check(edge_distance <= king.rng, "%s peut frapper le roi sans qu'il puisse répondre : %d > %d" % [id, int(edge_distance), int(king.rng)])
