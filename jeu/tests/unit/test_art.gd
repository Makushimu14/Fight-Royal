extends "res://tests/test_case.gd"
# Illustrations : chaîne Blender (fiches de personnage, images produites) et intégration dans le jeu.
# Les images doivent avoir été importées par Godot : `godot --headless --path jeu --import` (voir tests.md).

const Art := preload("res://scripts/art.gd")
const SPECS_DIR := "res://../outils/blender/specs"

const BUILDS := ["normal", "heavy", "slim", "golem", "ghost", "beast"]
const HEADS := ["helmet", "hood", "bare", "hat", "goblin", "flame", "skull", "puppet", "horns", "crown", "mask"]
const WEAPONS := ["sword", "bow", "club", "hammer", "crossbow", "dagger", "staff", "spear", "banner", "none", "axe", "scythe", "trident", "torch", "drum", "bomb", "cannon", "sling"]
const OFFHANDS := ["shield", "none"]
const EXTRAS := ["plume", "shoulder_pads", "cape", "quiver", "flask", "moss", "scarf", "ribs", "strings", "beard", "wings", "spikes", "crystals"]
const COLOR_KEYS := ["skin", "body", "accent", "pants", "boots", "hair", "metal", "weapon_color", "shield_color", "glow", "orb", "flame", "moss", "wing"]
# Troupes illustrées (8 directions), bâtiments (une image sur le plateau) et sorts (illustration de carte seulement).
const ILLUSTRATED := ["alchimiste", "apicultrice", "arbaletrier", "arcaniste", "archer_fantome", "archere_givre", "archers", "artilleur", "assassin", "banniere", "berserker", "braisillon", "brute", "bucheron", "cavalier_loup", "chamane", "chevalier_dragon", "chevalier_maudit", "chevaucheur", "colosse_ancien", "colosse_braise", "colosse_rouille", "crapaud", "cryomancien", "danseuse", "dresseur", "duelliste", "epouvantail", "faucheur", "faucheuse", "forgeron", "frondeur", "garde", "gardien_mousse", "gardien_temps", "geant_glace", "gladiateur", "gobelins", "golem_orage", "harponneuse", "imperatrice_glaces", "lame_fantome", "lanceur", "lancier", "lutins", "mage_cendres", "maraudeur", "meute_loups", "miliciens", "moine", "necromancienne", "paladin", "pantin_echo", "piquier", "porte_brasier", "rats", "reine_abeilles", "rempart_ambulant", "roi_fantome", "samourai", "sapeurs", "scarabee", "soigneuse", "soldat", "squelettes", "tambour", "tisseuse", "titan", "titan_lave", "torcheur", "tueur_colosses", "vampire"]
const BUILDINGS := ["arbre_monde", "autel_ames", "baliste", "bobine_orage", "caserne", "nid_ronces", "phare_sombre", "puits", "totem", "tour_fleches", "tour_givre"]
const SPELLS := ["boule_roc", "cri_anciens", "eclair_chaine", "egide", "gel_soudain", "hiver_eternel", "invasion_rats", "marais_gluant", "meteore", "nuage_toxique", "pluie_braises", "source_vie", "tempete_eclairs", "tonnerre", "tornade", "vague_temporelle", "volee_fleches"]

var a: Node


func before_each() -> void:
	Art.clear_cache()
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func spec_ids() -> Array:
	var ids: Array = []
	var dir := DirAccess.open(ProjectSettings.globalize_path("res://").path_join("../outils/blender/specs"))
	if dir == null:
		return ids
	for f in dir.get_files():
		if f.ends_with(".json"):
			ids.append(f.get_basename())
	ids.sort()
	return ids


func read_spec(id: String) -> Dictionary:
	var path := ProjectSettings.globalize_path("res://").path_join("../outils/blender/specs/%s.json" % id)
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


# ---------- Directions ----------

func test_dir_index_cardinal_directions() -> void:
	eq(Art.dir_index(Vector2.RIGHT), 0)
	eq(Art.dir_index(Vector2(1, 1)), 1)
	eq(Art.dir_index(Vector2.DOWN), 2)
	eq(Art.dir_index(Vector2(-1, 1)), 3)
	eq(Art.dir_index(Vector2.LEFT), 4)
	eq(Art.dir_index(Vector2(-1, -1)), 5)
	eq(Art.dir_index(Vector2.UP), 6)
	eq(Art.dir_index(Vector2(1, -1)), 7)


func test_dir_index_rounds_to_nearest() -> void:
	eq(Art.dir_index(Vector2(1.0, 0.3)), 0, "légèrement vers le bas : droite")
	eq(Art.dir_index(Vector2(1.0, 0.5)), 1, "plus de 22,5 degrés : bas-droite")
	eq(Art.dir_index(Vector2(0.2, -1.0)), 6, "presque vers le haut")
	eq(Art.dir_index(Vector2(-1.0, -0.3)), 4)


func test_dir_index_is_always_valid() -> void:
	for i in 720:
		var v := Vector2.from_angle(deg_to_rad(float(i) / 2.0))
		var k := Art.dir_index(v)
		check(k >= 0 and k < Art.DIRECTIONS, "direction %d valide" % k)


func test_dir_index_zero_vector() -> void:
	eq(Art.dir_index(Vector2.ZERO), 0)


# ---------- Fiches de personnage ----------

func test_specs_exist_for_the_witness_cards() -> void:
	var ids := spec_ids()
	for id in ["soldat", "archers", "titan"]:
		check(ids.has(id), "fiche de personnage : " + id)


func test_illustrated_cards_are_the_expected_ones() -> void:
	eq(spec_ids(), ILLUSTRATED, "liste des personnages illustrés")
	for id in ILLUSTRATED:
		check(Art.has_unit_art(id), "troupe illustrée : " + id)


func test_specs_are_valid() -> void:
	for id in spec_ids():
		var s := read_spec(id)
		check(not s.is_empty(), "JSON lisible : " + id)
		eq(s.get("id", ""), id, "l'id de la fiche correspond au nom du fichier")
		check(Profile.cards.has(id), "la fiche correspond à une carte : " + id)
		check(BUILDS.has(s.get("build", "normal")), "silhouette connue : " + id)
		check(HEADS.has(s.get("head", "bare")) or ["golem", "ghost"].has(s.get("build")), "tête connue : " + id)
		check(WEAPONS.has(s.get("weapon", "none")), "arme connue : " + id)
		check(OFFHANDS.has(s.get("offhand", "none")), "main gauche connue : " + id)
		for e in s.get("extras", []):
			check(EXTRAS.has(e), "accessoire connu (%s) : %s" % [str(e), id])
		for k in COLOR_KEYS:
			if s.has(k):
				check(s[k] is Array and s[k].size() == 3, "couleur à 3 composantes (%s) : %s" % [k, id])
				for c in s[k]:
					check(float(c) >= 0.0 and float(c) <= 1.0, "composante entre 0 et 1 (%s) : %s" % [k, id])
		check(float(s.get("size", 1.0)) > 0.3 and float(s.get("size", 1.0)) < 3.0, "taille raisonnable : " + id)


# ---------- Images produites ----------

func test_rendered_files_exist_for_each_spec() -> void:
	for id in spec_ids():
		for k in Art.DIRECTIONS:
			check(FileAccess.file_exists(Art.UNIT_PATH % [id, k]), "image de direction %d : %s" % [k, id])
		check(FileAccess.file_exists(Art.CARD_PATH % id), "illustration de carte : " + id)


func test_rendered_images_have_expected_size_and_transparency() -> void:
	for id in spec_ids():
		var img := Image.load_from_file(ProjectSettings.globalize_path(Art.UNIT_PATH % [id, 0]))
		check(img != null, "image lisible : " + id)
		if img == null:
			continue
		eq(img.get_width(), 160, "largeur : " + id)
		eq(img.get_height(), 160)
		check(img.detect_alpha() != Image.ALPHA_NONE, "fond transparent : " + id)
		eq(img.get_pixel(0, 0).a, 0.0, "coin transparent : " + id)
		var opaque := 0
		for y in range(0, 160, 4):
			for x in range(0, 160, 4):
				if img.get_pixel(x, y).a > 0.5:
					opaque += 1
		check(opaque > 60, "le personnage est visible : %s (%d points)" % [id, opaque])
		var card := Image.load_from_file(ProjectSettings.globalize_path(Art.CARD_PATH % id))
		check(card != null and card.get_width() == 256, "illustration de carte 256 pixels : " + id)


func test_directions_are_different_images() -> void:
	for id in spec_ids():
		var right := Image.load_from_file(ProjectSettings.globalize_path(Art.UNIT_PATH % [id, 0]))
		var left := Image.load_from_file(ProjectSettings.globalize_path(Art.UNIT_PATH % [id, 4]))
		check(right.get_data() != left.get_data(), "droite et gauche sont différentes : " + id)


# ---------- Chargement dans le jeu ----------

func test_unit_textures_load_eight_directions() -> void:
	for id in spec_ids():
		var tex := Art.unit_textures(id)
		eq(tex.size(), 8, "8 images chargées : " + id)
		for t in tex:
			check(t is Texture2D, "texture valide : " + id)
		check(Art.has_unit_art(id))
		check(Art.card_texture(id) != null, "illustration de carte chargée : " + id)


func test_missing_art_falls_back() -> void:
	eq(Art.unit_textures("carte_inconnue"), [])
	check(not Art.has_unit_art("carte_inconnue"))
	eq(Art.unit_textures(""), [])
	eq(Art.card_texture("carte_inconnue"), null)
	eq(Art.card_texture(""), null)


func test_textures_are_cached() -> void:
	var first := Art.unit_textures("soldat")
	var second := Art.unit_textures("soldat")
	check(first[0] == second[0], "même texture réutilisée")
	check(Art.card_texture("soldat") == Art.card_texture("soldat"))


func test_sprite_rect_scales_with_radius_and_anchors_feet() -> void:
	var small := Art.sprite_rect(10.0)
	var big := Art.sprite_rect(20.0)
	near(big.size.x, small.size.x * 2.0, 0.001)
	near(small.size.x, 10.0 * Art.SPRITE_PER_RADIUS, 0.001)
	near(small.position.x + small.size.x / 2.0, 0.0, 0.001, "centré horizontalement")
	var feet_y := small.position.y + Art.FEET_Y * small.size.y
	near(feet_y, 10.0 * 0.6, 0.001, "les pieds sont sous le centre de la troupe")


# ---------- Intégration aux troupes et aux cartes ----------

func test_cards_know_their_id() -> void:
	for id in Profile.cards:
		eq(Profile.cards[id]["id"], id)


func test_spawned_units_get_the_art_id() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	var u: Node = a.units.back()
	eq(u.d["art_id"], "soldat")
	check(u.has_art(), "la Sentinelle est illustrée")


func test_cards_without_art_use_the_fallback() -> void:
	# Simule une carte sans image : le dessin par code prend le relais.
	Art._units["roi_fantome"] = []
	a.spawn(0, "roi_fantome", Vector2(300, 300))
	var u: Node = a.units.back()
	check(not u.has_art(), "sans image, pas de sprite")
	u.queue_redraw()


func test_buildings_never_use_unit_sprites() -> void:
	a.spawn(0, "phare_sombre", Vector2(300, 300))
	check(not a.units.back().has_art())


func test_echo_uses_the_copied_cards_art() -> void:
	a.last_troop[0] = "titan"
	a.spawn(0, "pantin_echo", Vector2(400, 300))
	var u: Node = a.units.back()
	eq(u.d["art_id"], "titan", "l'Écho a l'apparence de la troupe copiée")
	check(u.has_art())


func test_tokens_use_the_fallback() -> void:
	a.spawn(0, "colosse_rouille", Vector2(300, 300))
	var c: Node = a.units.back()
	c.hp = 0.0
	a._cleanup()
	for u in a.units:
		check(not u.has_art(), "les jetons n'ont pas d'illustration")


func test_every_unit_state_draws_without_error() -> void:
	for id in ["soldat", "archers", "titan", "brute"]:
		a.spawn(0, id, Vector2(300, 300))
		var u: Node = a.units.back()
		for v in [Vector2.RIGHT, Vector2(1, 1), Vector2.DOWN, Vector2(-1, 1), Vector2.LEFT, Vector2(-1, -1), Vector2.UP, Vector2(1, -1)]:
			u.face = v
			u.hit_t = 0.05
			u.queue_redraw()
	check(true, "dessin dans les 8 directions sans erreur")


# ---------- Fond de l'arène et tours ----------

func props_source() -> String:
	return FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../outils/blender/fr_props.py"))


func numbers_after(label: String) -> Array:
	var re := RegEx.new()
	re.compile(label + r"\s*=\s*\(?\s*([\d.]+)\s*,\s*([\d.]+)")
	var m := re.search(props_source())
	if m == null:
		return []
	return [float(m.get_string(1)), float(m.get_string(2))]


func test_arena_background_exists_with_expected_size() -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(Art.ARENA_PATH))
	check(img != null, "fond de l'arène lisible")
	eq(img.get_width(), 1620, "1080 pixels de jeu x 1,5")
	eq(img.get_height(), 780, "520 pixels de jeu x 1,5")
	eq(img.get_pixel(5, 5).a, 1.0, "fond opaque")
	check(Art.arena_texture() != null, "fond chargé par le jeu")


func test_arena_background_matches_the_game_geometry() -> void:
	# Le script Blender décrit l'arène avec les mêmes nombres que main.gd : un décalage casserait l'alignement des ponts.
	eq(numbers_after("ARENA_W, ARENA_H"), [a.ARENA.size.x, a.ARENA.size.y], "taille de l'arène")
	eq(numbers_after("RIVER_X, RIVER_HALF"), [a.CX, a.BAND], "position et largeur de la rivière")
	eq(numbers_after("BRIDGES_Y"), [a.BRIDGES[0], a.BRIDGES[1]], "hauteur des ponts")
	eq(numbers_after("ARENA_CENTER"), [a.ARENA.position.x + a.ARENA.size.x / 2.0, a.ARENA.position.y + a.ARENA.size.y / 2.0], "centre de l'arène")


func test_arena_bridges_are_wooden_in_the_image() -> void:
	# Sur l'image, le pont est brun : on vérifie qu'un pixel du pont diffère de l'herbe à côté.
	var img := Image.load_from_file(ProjectSettings.globalize_path(Art.ARENA_PATH))
	var scale := 1.5
	for by in a.BRIDGES:
		var px := int((a.CX - a.ARENA.position.x) * scale)
		var py := int((by - a.ARENA.position.y) * scale)
		var bridge := img.get_pixel(px, py)
		var grass := img.get_pixel(px - int(100 * scale), py - int(80 * scale))
		check(bridge.r > bridge.g * 0.9 and bridge.b < 0.45, "le pont est brun à y=%d : %s" % [int(by), str(bridge)])
		check(grass.g > grass.r and grass.g > grass.b, "l'herbe est verte : %s" % str(grass))


func test_tower_images_exist_for_both_teams() -> void:
	for kind in ["princess", "king"]:
		for team in ["blue", "red"]:
			var path: String = Art.TOWER_PATH % [kind, team]
			check(FileAccess.file_exists(path), "image : " + path)
			var img := Image.load_from_file(ProjectSettings.globalize_path(path))
			eq(img.get_width(), 192)
			eq(img.get_pixel(0, 0).a, 0.0, "coin transparent : " + path)
	check(FileAccess.file_exists(Art.RUINS_PATH), "ruines")


func test_tower_textures_load_per_team() -> void:
	for kind in ["princess", "king"]:
		check(Art.tower_texture(kind, 0) != null)
		check(Art.tower_texture(kind, 1) != null)
		check(Art.tower_texture(kind, 0) != Art.tower_texture(kind, 1), "tour bleue et rouge différentes : " + kind)
	check(Art.ruins_texture() != null)
	eq(Art.tower_texture("inconnue", 0), null)


func test_blue_and_red_towers_have_different_dominant_colors() -> void:
	var blue := Image.load_from_file(ProjectSettings.globalize_path(Art.TOWER_PATH % ["princess", "blue"]))
	var red := Image.load_from_file(ProjectSettings.globalize_path(Art.TOWER_PATH % ["princess", "red"]))
	var blue_score := 0.0
	var red_score := 0.0
	for y in range(0, 192, 3):
		for x in range(0, 192, 3):
			var cb := blue.get_pixel(x, y)
			var cr := red.get_pixel(x, y)
			if cb.a > 0.5:
				blue_score += cb.b - cb.r
			if cr.a > 0.5:
				red_score += cr.r - cr.b
	check(blue_score > 0.0, "la tour bleue tire vers le bleu")
	check(red_score > 0.0, "la tour rouge tire vers le rouge")


func test_tower_rect_scales_and_anchors_the_base() -> void:
	var small := Art.tower_rect(26.0)
	var big := Art.tower_rect(32.0)
	near(small.size.x, 26.0 * Art.TOWER_PER_RADIUS, 0.001)
	check(big.size.x > small.size.x, "le roi est plus grand")
	near(small.position.x + small.size.x / 2.0, 0.0, 0.001, "centrée")
	near(small.position.y + Art.TOWER_BASE_Y * small.size.y, 26.0 * 0.45, 0.001, "le socle est sous le centre de la zone de touche")


func test_towers_use_art_and_keep_their_state() -> void:
	for t in a.towers:
		t.queue_redraw()
	var t0: Node = a.towers[0]
	t0.take_damage(100.0)
	check(t0.hit_t > 0.0)
	t0.hp = 0.0
	t0.queue_redraw()
	check(true, "tour illustrée, touchée puis détruite, sans erreur")


func test_towers_fall_back_without_art() -> void:
	Art._props[Art.TOWER_PATH % ["princess", "blue"]] = null
	Art._props[Art.RUINS_PATH] = null
	var t: Node = null
	for x in a.towers:
		if x.team == 0 and x.kind == "princess":
			t = x
			break
	check(not t._draw_sprite(26.0, Color(0, 0, 1)), "pas d'image : dessin par code")
	t.hp = 0.0
	check(not t._draw_sprite(26.0, Color(0, 0, 1)), "pas d'image de ruines : dessin par code")


# ---------- Bâtiments et sorts ----------

func test_all_hundred_cards_have_an_illustration() -> void:
	eq(Profile.cards.size(), 100)
	for id in Profile.cards:
		check(Art.card_texture(id) != null, "illustration de carte : " + id)


func test_building_images_exist_and_load() -> void:
	for id in BUILDINGS:
		var path: String = Art.BUILDING_PATH % id
		check(FileAccess.file_exists(path), "image du bâtiment : " + id)
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		eq(img.get_width(), 192)
		eq(img.get_pixel(0, 0).a, 0.0, "coin transparent : " + id)
		check(Art.building_texture(id) != null, "chargée par le jeu : " + id)
	eq(Art.building_texture("carte_inconnue"), null)
	eq(Art.building_texture(""), null)


func test_spell_card_images_exist() -> void:
	for id in SPELLS:
		var img := Image.load_from_file(ProjectSettings.globalize_path(Art.CARD_PATH % id))
		check(img != null and img.get_width() == 256, "illustration du sort : " + id)
		check(Profile.cards[id]["type"] == "spell", "c'est bien un sort : " + id)
		check(not FileAccess.file_exists(Art.UNIT_PATH % [id, 0]), "un sort n'a pas de sprite de troupe : " + id)


func test_building_rect_scales_and_anchors() -> void:
	var small := Art.building_rect(10.0)
	var big := Art.building_rect(20.0)
	near(big.size.x, small.size.x * 2.0, 0.001)
	near(small.position.x + small.size.x / 2.0, 0.0, 0.001, "centré")
	near(small.position.y + Art.BUILDING_BASE_Y * small.size.y, 10.0 * 0.5, 0.001, "le socle est sous le centre")


func test_buildings_are_drawn_with_their_image() -> void:
	for id in BUILDINGS:
		a.spawn(0, id, Vector2(400, 300))
		var b: Node = a.units.back()
		check(b.has_building_art(), "bâtiment illustré : " + id)
		check(not b.has_art(), "pas de sprite de troupe : " + id)
		b.queue_redraw()
	var c: Node = a.units.back()
	c.d["art_id"] = "inconnu"
	check(not c.has_building_art(), "sans image : dessin par code")


func test_troops_never_use_building_images() -> void:
	a.spawn(0, "soldat", Vector2(300, 300))
	check(not a.units.back().has_building_art())
