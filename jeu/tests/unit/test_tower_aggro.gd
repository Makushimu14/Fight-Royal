extends "res://tests/test_case.gd"
# Les tours gardent leur cible ; seules une paralysie ou un éclair la leur font oublier.

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


# La première tour de princesse du camp rouge.
func _tower() -> Node:
	for t in a.towers:
		if t.team == 1 and t.kind == "princess":
			return t
	return null


# Une troupe bleue très solide, à `gap` pixels à gauche de la tour.
func _troop(gap: float, id: String = "titan") -> Node:
	var before: int = a.units.size()
	a.spawn(0, id, _tower().position - Vector2(gap, 0))
	var u: Node = a.units[before]
	u.position = _tower().position - Vector2(gap, 0)
	u.max_hp = 100000.0
	u.hp = u.max_hp
	return u


# Un tir de la tour, tout de suite.
func _shoot(tower: Node) -> void:
	tower.cd = 0.0
	tower.tick(0.01)


func _card(id: String) -> Dictionary:
	var data: Dictionary = a.cards[id].duplicate(true)
	data.erase("hero_ability")
	data["id"] = id
	return data


# Une cible verrouillée au loin, puis une autre troupe qui arrive plus près.
func _locked_far_target() -> Array:
	var tower := _tower()
	var far := _troop(300.0)
	_shoot(tower)
	var near_one := _troop(150.0)
	return [tower, far, near_one]


func test_a_tower_does_not_switch_to_a_closer_troop() -> void:
	var s := _locked_far_target()
	var tower: Node = s[0]
	var near_hp: float = s[2].hp
	for i in 5:
		_shoot(tower)
	eq(tower.target, s[1])
	eq(s[2].hp, near_hp, "la plus proche n'est pas touchée")
	check(s[1].hp < s[1].max_hp - tower.dmg * 5.0)


func test_it_takes_the_nearest_when_its_target_dies() -> void:
	var s := _locked_far_target()
	var closer := _troop(220.0)
	s[1].hp = 0.0
	_shoot(s[0])
	eq(s[0].target, s[2], "la plus proche des survivantes")
	check(s[0].target != closer)


func test_it_survives_a_target_removed_from_the_arena() -> void:
	var s := _locked_far_target()
	s[1].hp = 0.0
	a._cleanup()
	await host.get_tree().process_frame
	_shoot(s[0])
	eq(s[0].target, s[2])


func test_it_lets_go_of_a_target_out_of_range() -> void:
	var s := _locked_far_target()
	s[1].position = s[0].position - Vector2(s[0].rng + 200.0, 0)
	s[0].cd = 0.5
	s[0].tick(0.01)  # même entre deux tirs
	eq(s[0].target, null)
	_shoot(s[0])
	eq(s[0].target, s[2])


func test_it_lets_go_of_a_target_that_hides() -> void:
	var s := _locked_far_target()
	s[1].stealthed = true
	_shoot(s[0])
	eq(s[0].target, s[2])


func test_a_stun_spell_stops_the_tower_and_resets_its_target() -> void:
	var s := _locked_far_target()
	var tower: Node = s[0]
	a.cast_spell(0, _card("tonnerre"), tower.position)
	check(tower.stun_t > 0.5, "tour paralysée")
	eq(tower.target, null)
	var hp: float = s[2].hp
	_shoot(tower)
	eq(s[2].hp, hp, "elle ne tire pas pendant la paralysie")
	tower.tick(2.0)
	_shoot(tower)
	eq(tower.target, s[2], "puis elle prend la plus proche")


func test_a_lightning_chain_resets_the_target_without_stopping_the_tower() -> void:
	var s := _locked_far_target()
	var tower: Node = s[0]
	a.cast_spell(0, _card("eclair_chaine"), tower.position)
	eq(tower.target, null)
	near(tower.stun_t, 0.0)
	_shoot(tower)
	eq(tower.target, s[2])


func test_a_troop_that_stuns_with_its_hits_stuns_the_tower() -> void:
	var tower := _tower()
	tower.apply_status("stun", 1.0)
	near(tower.stun_t, 1.0)
	tower.tick(0.6)
	near(tower.stun_t, 0.4, 0.001)


func test_slowing_or_rooting_does_not_affect_a_tower() -> void:
	var s := _locked_far_target()
	var tower: Node = s[0]
	tower.apply_status("slow", 5.0, 0.2)
	tower.apply_status("root", 5.0)
	a.status_area(0, tower.position, 60.0, "slow", 3.0, 0.5)
	near(tower.stun_t, 0.0)
	eq(tower.target, s[1])


func test_a_stun_only_reaches_enemy_towers_in_the_area() -> void:
	var tower := _tower()
	a.status_area(1, tower.position, 80.0, "stun", 1.0, 1.0)  # lancée par son propre camp
	near(tower.stun_t, 0.0)
	a.status_area(0, tower.position + Vector2(-200, 0), 80.0, "stun", 1.0, 1.0)  # trop loin
	near(tower.stun_t, 0.0)
	a.status_area(0, tower.position + Vector2(-90, 0), 80.0, "stun", 1.0, 1.0)
	near(tower.stun_t, 1.0)
