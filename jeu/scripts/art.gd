extends RefCounted
# Accès aux illustrations produites par la chaîne Blender (outils/blender) : sprites des troupes et illustrations de cartes.
# Une carte sans illustration garde le dessin par code (draw_lib.gd).

const UNIT_PATH := "res://art/units/%s/dir_%d.png"
const CARD_PATH := "res://art/cards/%s.png"
const DIRECTIONS := 8

# Position des pieds dans une image de troupe (part de la hauteur) et taille du personnage par rapport au rayon.
const FEET_Y := 0.72
const SPRITE_PER_RADIUS := 6.0

static var _units := {}
static var _cards := {}


# Direction d'écran la plus proche : 0 droite, 1 bas-droite, 2 bas, 3 bas-gauche, 4 gauche, 5 haut-gauche, 6 haut, 7 haut-droite.
static func dir_index(face: Vector2) -> int:
	if face.length_squared() < 0.0001:
		return 0
	return posmod(int(round(face.angle() / (PI / 4.0))), DIRECTIONS)


# Les 8 images d'une troupe, ou un tableau vide si la carte n'a pas d'illustration.
static func unit_textures(id: String) -> Array:
	if id == "":
		return []
	if _units.has(id):
		return _units[id]
	var list: Array = []
	for k in DIRECTIONS:
		var path := UNIT_PATH % [id, k]
		if not ResourceLoader.exists(path):
			list = []
			break
		list.append(load(path))
	_units[id] = list
	return list


static func has_unit_art(id: String) -> bool:
	return not unit_textures(id).is_empty()


static func card_texture(id: String):
	if id == "":
		return null
	if _cards.has(id):
		return _cards[id]
	var tex = null
	var path := CARD_PATH % id
	if ResourceLoader.exists(path):
		tex = load(path)
	_cards[id] = tex
	return tex


# Rectangle où dessiner le sprite d'une troupe de rayon `radius`, par rapport à ses pieds (origine = centre de la troupe).
static func sprite_rect(radius: float) -> Rect2:
	var s := radius * SPRITE_PER_RADIUS
	return Rect2(-s / 2.0, radius * 0.6 - FEET_Y * s, s, s)


static func clear_cache() -> void:
	_units = {}
	_cards = {}
