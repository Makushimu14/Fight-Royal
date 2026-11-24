extends RefCounted
# Accès aux illustrations produites par la chaîne Blender (outils/blender) : sprites des troupes et illustrations de cartes.
# Une carte sans illustration garde le dessin par code (draw_lib.gd).

const UNIT_PATH := "res://art/units/%s/dir_%d.png"
const WALK_PATH := "res://art/units/%s/walk_%d_%d.png"
const WALK_FRAMES := 4  # images par cycle de marche (voir outils/blender/fr_char.py)
const CARD_PATH := "res://art/cards/%s.png"
const ARENA_PATH := "res://art/arena/background.png"
const TOWER_PATH := "res://art/towers/%s_%s.png"
const RUINS_PATH := "res://art/towers/ruins.png"
const BUILDING_PATH := "res://art/buildings/%s.png"
const BUILDING_PER_RADIUS := 6.0
const BUILDING_BASE_Y := 0.8
const DIRECTIONS := 8
# Taille de l'image d'une tour par rapport au rayon de sa zone de touche, et position de son socle dans l'image.
const TOWER_PER_RADIUS := 4.8
const TOWER_BASE_Y := 0.78

# Position des pieds dans une image de troupe (part de la hauteur) et taille du personnage par rapport au rayon.
const FEET_Y := 0.72
const SPRITE_PER_RADIUS := 6.0

static var _units := {}
static var _walks := {}
static var _cards := {}
static var _props := {}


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


# Images de marche d'une troupe : WALK_FRAMES x 8 directions, rangées à l'indice image * 8 + direction.
# Tableau vide si la troupe n'a pas de cycle de marche (elle garde alors l'image fixe et le rebond par code).
static func walk_textures(id: String) -> Array:
	if id == "":
		return []
	if _walks.has(id):
		return _walks[id]
	var list: Array = []
	for f in WALK_FRAMES:
		for k in DIRECTIONS:
			var path := WALK_PATH % [id, k, f]
			if not ResourceLoader.exists(path):
				list = []
				break
			list.append(load(path))
		if list.size() != (f + 1) * DIRECTIONS:
			list = []
			break
	_walks[id] = list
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


# Fond de l'arène (1080 x 520 dans le jeu), ou null s'il n'existe pas.
static func arena_texture():
	return _prop(ARENA_PATH)


# Image d'une tour : kind = "princess" ou "king", team = 0 (bleu) ou 1 (rouge).
static func tower_texture(kind: String, team: int):
	return _prop(TOWER_PATH % [kind, "blue" if team == 0 else "red"])


# Image d'un bâtiment posé sur le plateau (Phare Sombre, Nid de ronces), ou null.
static func building_texture(id: String):
	if id == "":
		return null
	return _prop(BUILDING_PATH % id)


# Rectangle de l'image d'un bâtiment de rayon `radius`, par rapport à son centre.
static func building_rect(radius: float) -> Rect2:
	var s := radius * BUILDING_PER_RADIUS
	return Rect2(-s / 2.0, radius * 0.5 - BUILDING_BASE_Y * s, s, s)


static func ruins_texture():
	return _prop(RUINS_PATH)


# Rectangle de l'image d'une tour de rayon `radius`, par rapport au centre de la tour.
static func tower_rect(radius: float) -> Rect2:
	var s := radius * TOWER_PER_RADIUS
	return Rect2(-s / 2.0, radius * 0.45 - TOWER_BASE_Y * s, s, s)


static func _prop(path: String):
	if _props.has(path):
		return _props[path]
	var tex = null
	if ResourceLoader.exists(path):
		tex = load(path)
	_props[path] = tex
	return tex


static func clear_cache() -> void:
	_units = {}
	_walks = {}
	_cards = {}
	_props = {}
