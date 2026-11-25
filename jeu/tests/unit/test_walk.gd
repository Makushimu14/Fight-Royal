extends "res://tests/test_case.gd"
# Cycle de marche : images rendues par Blender (4 images x 8 directions par troupe) et choix de l'image dans le jeu.

const Art := preload("res://scripts/art.gd")
const Anim := preload("res://scripts/anim.gd")

var a: Node


func before_each() -> void:
	Art.clear_cache()
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func _illustrated_troops() -> Array:
	var ids: Array = []
	for id in Profile.cards:
		if Profile.cards[id].get("type", "troop") == "troop":
			ids.append(id)
	return ids


func test_every_troop_has_a_complete_walk_cycle() -> void:
	var ids := _illustrated_troops()
	check(ids.size() >= 22, "troupes : %d" % ids.size())
	for id in ids:
		eq(Art.walk_textures(id).size(), Art.WALK_FRAMES * Art.DIRECTIONS, "32 images de marche : " + id)


func test_unknown_troop_has_no_walk_cycle() -> void:
	eq(Art.walk_textures("inconnu"), [])
	eq(Art.walk_textures(""), [])


func test_walk_frames_differ_from_each_other() -> void:
	for id in ["soldat", "colosse_rouille", "roi_fantome", "archers"]:
		var w := Art.walk_textures(id)
		for dir in [0, 2, 4]:
			var first: PackedByteArray = w[0 * Art.DIRECTIONS + dir].get_image().get_data()
			var second: PackedByteArray = w[1 * Art.DIRECTIONS + dir].get_image().get_data()
			check(first != second, "les images 0 et 1 diffèrent : %s direction %d" % [id, dir])


func test_standing_troop_uses_the_still_image() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	var u = a.units[0]
	check(not u.is_walking())
	eq(u.sprite_texture(), Art.unit_textures("soldat")[Art.dir_index(u.face)])


func test_walking_troop_cycles_through_the_walk_frames() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	var u = a.units[0]
	u.move_amt = 1.0
	check(u.is_walking())
	var seen := {}
	var w := Art.walk_textures("soldat")
	for k in 16:
		u.walk_dist = Anim.STEP_PX * k + 1.0
		var tex: Texture2D = u.sprite_texture()
		var frame := w.find(tex) / Art.DIRECTIONS
		eq(frame, k % Art.WALK_FRAMES, "image %d du cycle" % (k % Art.WALK_FRAMES))
		seen[frame] = true
	eq(seen.size(), Art.WALK_FRAMES, "les 4 images sont utilisées")


func test_walk_distance_grows_only_when_moving() -> void:
	a.spawn(0, "soldat", Vector2(150, 360))
	var u = a.units[0]
	var before: float = u.walk_dist
	for k in 10:
		u.tick(0.1)
	check(u.walk_dist > before + 5.0, "il avance : %s" % str(u.walk_dist))
	check(u.is_walking(), "et marche")
	u.stun_t = 5.0
	u.tick(0.1)  # le dernier pas avant l'étourdissement est compté au tick suivant
	var stopped: float = u.walk_dist
	for k in 5:
		u.tick(0.1)
	near(u.walk_dist, stopped, 0.001, "étourdi : plus de pas")


func test_pose_has_no_extra_bounce_when_walk_images_exist() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	var u = a.units[0]
	u.move_amt = 1.0
	# le dessin passe moving = 0 : pas de rebond par code en plus de celui des images
	var p := Anim.pose(0.0 if u.is_walking() else u.move_amt, 0.3, 0.0, 5.0, Vector2.RIGHT)
	near(p["offset"].y, 0.0, 0.001)


func test_stride_matches_foot_speed() -> void:
	# un cycle complet (4 images) correspond à 28 px : à 36 px/s, environ 1,3 cycle par seconde
	near(Anim.STEP_PX * Art.WALK_FRAMES, 28.0, 0.001)
