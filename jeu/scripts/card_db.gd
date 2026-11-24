extends RefCounted
# Charge les cartes depuis res://data/cards/*.json (un fichier par carte, nom de fichier = id).
# targets : "all" = unités puis tours, "towers" = tours uniquement.
# range : portée en pixels (bord à bord pour la mêlée). speed : pixels/seconde.

const CARDS_DIR := "res://data/cards"
const REQUIRED_ALL := ["name", "cost", "color"]
const REQUIRED_UNIT := ["hp", "dmg", "range", "speed", "atk_speed", "count", "radius", "targets"]
const REQUIRED_SPELL := ["spell_kind", "area"]


# Transforme récursivement chaque champ « color » (tableau de 3 nombres) en Color : cartes, jetons, invocations.
static func _convert_colors(v) -> void:
	if v is Dictionary:
		for k in v.keys():
			if k == "color" and v[k] is Array:
				var c: Array = v[k]
				v[k] = Color(c[0], c[1], c[2])
			else:
				_convert_colors(v[k])
	elif v is Array:
		for item in v:
			_convert_colors(item)


static func load_all() -> Dictionary:
	var cards := {}
	var dir := DirAccess.open(CARDS_DIR)
	if dir == null:
		push_error("Dossier de cartes introuvable : " + CARDS_DIR)
		return cards
	var files := dir.get_files()
	files.sort()
	for f in files:
		if not f.ends_with(".json"):
			continue
		var text := FileAccess.get_file_as_string(CARDS_DIR + "/" + f)
		var parsed = JSON.parse_string(text)
		if typeof(parsed) != TYPE_DICTIONARY:
			push_error("Carte invalide (JSON) : " + f)
			continue
		var ok := true
		var required: Array = REQUIRED_ALL.duplicate()
		if parsed.get("type", "troop") == "spell":
			required.append_array(REQUIRED_SPELL)
		else:
			required.append_array(REQUIRED_UNIT)
		for key in required:
			if not parsed.has(key):
				push_error("Carte %s : champ manquant '%s'" % [f, key])
				ok = false
		if not ok:
			continue
		_convert_colors(parsed)
		for key in ["cost", "count"]:
			if parsed.has(key):
				parsed[key] = int(parsed[key])
		parsed["id"] = f.get_basename()
		cards[f.get_basename()] = parsed
	return cards
