extends "res://tests/test_case.gd"
# Animations d'attaque (préparation, frappe, retour) et jambes des golems, rendues par Blender.

const Art := preload("res://scripts/art.gd")
const Anim := preload("res://scripts/anim.gd")
const GOLEMS := ["titan", "colosse_rouille", "geant_glace", "colosse_braise"]

var a: Node


func before_each() -> void:
	Art.clear_cache()
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func _troops() -> Array:
	return Profile.cards.keys().filter(func(id): return Profile.cards[id].get("type", "troop") == "troop")


func _bytes(tex: Texture2D) -> PackedByteArray:
	return tex.get_image().get_data()


func test_every_troop_has_a_complete_attack_animation() -> void:
	for id in _troops():
		eq(Art.attack_textures(id).size(), Art.ATTACK_FRAMES * Art.DIRECTIONS, "24 images d'attaque : " + id)


func test_attack_frames_differ_from_each_other() -> void:
	for id in _troops():
		var t := Art.attack_textures(id)
		for dir in [0, 2]:
			check(_bytes(t[0 * 8 + dir]) != _bytes(t[1 * 8 + dir]), "préparation et frappe différentes : %s direction %d" % [id, dir])


func test_attack_images_are_larger_at_the_same_scale() -> void:
	var normal: Texture2D = Art.unit_textures("garde")[0]
	var attack: Texture2D = Art.attack_textures("garde")[0]
	near(float(attack.get_width()) / float(normal.get_width()), Art.ATTACK_SCALE, 0.01, "images plus larges du même facteur")
	var r := Art.sprite_rect(17.0)
	var big := Art.attack_rect(17.0)
	near(big.size.x, r.size.x * Art.ATTACK_SCALE, 0.01)
	near(big.get_center().distance_to(r.get_center()), 0.0, 0.01, "même centre : le personnage ne saute pas")


func test_game_and_blender_use_the_same_attack_settings() -> void:
	var py := FileAccess.get_file_as_string("res://../outils/blender/fr_char.py")
	check(py.contains("ATTACK_FRAME_SCALE = %s" % str(Art.ATTACK_SCALE)), "même agrandissement")
	check(py.contains("ATTACK_FRAMES = %d" % Art.ATTACK_FRAMES), "même nombre d'images")


func test_golem_legs_move_when_walking() -> void:
	for id in GOLEMS:
		var w := Art.walk_textures(id)
		eq(w.size(), 32, "marche : " + id)
		# images 1 et 3 : jambe gauche devant puis jambe droite devant
		check(_bytes(w[1 * 8 + 2]) != _bytes(w[3 * 8 + 2]), "les jambes se croisent : " + id)
		# le bas de l'image (les jambes) change, pas seulement le haut
		var one: Image = w[1 * 8 + 2].get_image()
		var three: Image = w[3 * 8 + 2].get_image()
		var changed := 0
		for y in range(int(one.get_height() * 0.62), one.get_height()):
			for x in one.get_width():
				if one.get_pixel(x, y) != three.get_pixel(x, y):
					changed += 1
		check(changed > 60, "pixels des jambes qui changent : %s %d" % [id, changed])


func test_frames_follow_the_attack_sequence() -> void:
	a.spawn(0, "garde", Vector2(300, 170))
	a.spawn(1, "titan", Vector2(335, 170))
	var u = a.units[0]
	u.cd = 1.0
	u.tick(0.05)
	check(u.in_reach, "cible à portée")
	eq(u.attack_frame(), -1, "loin du prochain coup : posture normale")
	u.cd = Anim.WINDUP_TIME
	u.tick(0.05)
	eq(u.attack_frame(), 0, "préparation juste avant le coup")
	eq(u.sprite_texture(), Art.attack_textures("garde")[0 * 8 + Art.dir_index(u.face)])
	u.cd = 0.0
	u.tick(0.05)
	eq(u.attack_frame(), 1, "frappe au moment des dégâts")
	eq(u.sprite_texture(), Art.attack_textures("garde")[1 * 8 + Art.dir_index(u.face)])
	u.tick(Anim.ATTACK_TIME * 0.6)
	eq(u.attack_frame(), 2, "puis retour")
	u.tick(Anim.ATTACK_TIME)
	eq(u.attack_frame(), -1, "fin de l'animation")


func test_no_windup_while_walking_toward_the_target() -> void:
	a.spawn(0, "garde", Vector2(200, 170))
	a.spawn(1, "titan", Vector2(340, 170))
	var u = a.units[0]
	u.cd = 0.0
	u.tick(0.05)
	check(not u.in_reach)
	eq(u.attack_frame(), -1)


func test_stunned_troop_does_not_wind_up() -> void:
	a.spawn(0, "garde", Vector2(300, 170))
	a.spawn(1, "titan", Vector2(335, 170))
	var u = a.units[0]
	u.cd = 0.1
	u.tick(0.01)
	eq(u.attack_frame(), 0)
	u.stun_t = 2.0
	u.tick(0.05)
	eq(u.attack_frame(), -1)


func test_attack_pose_has_priority_over_walking() -> void:
	a.spawn(0, "garde", Vector2(300, 170))
	var u = a.units[0]
	u.move_amt = 1.0
	u.atk_anim = 1.0
	check(u.is_attack_pose())
	eq(u.sprite_texture(), Art.attack_textures("garde")[1 * 8 + Art.dir_index(u.face)])
