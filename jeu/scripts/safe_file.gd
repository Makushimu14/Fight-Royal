extends RefCounted
# Sauvegardes sûres : un fichier JSON n'est jamais réécrit sur place, et la version précédente est gardée.
# Écriture : nouveau contenu dans <fichier>.tmp, l'ancien devient <fichier>.bak, puis .tmp prend sa place.
# Lecture : le fichier ; à défaut le .tmp (écriture complète mais pas encore mise en place), puis le .bak.
# Un fichier illisible n'est jamais effacé : il est mis de côté sous <fichier>.illisible.

const TMP := ".tmp"
const BACKUP := ".bak"
const BROKEN := ".illisible"


static func write(path: String, text: String) -> bool:
	if not _store(path + TMP, text):
		return false
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(path, path + BACKUP)  # remplace la copie précédente
	if DirAccess.rename_absolute(path + TMP, path) == OK:
		return true
	# renommage refusé (fichier tenu par un autre programme) : on écrit directement
	if not _store(path, text):
		return false
	DirAccess.remove_absolute(path + TMP)
	return true


# Rend {"data": Dictionary ou null, "recovered": la donnée vient d'une copie, "broken": le fichier était illisible}.
# `key` : clé que doit contenir un fichier valable.
static func read(path: String, key: String) -> Dictionary:
	var out := {"data": null, "recovered": false, "broken": false}
	if FileAccess.file_exists(path):
		out["data"] = _parse(path, key)
		if out["data"] != null:
			return out
		out["broken"] = true
		_set_aside(path)
	for suffix in [TMP, BACKUP]:
		if FileAccess.file_exists(path + suffix):
			out["data"] = _parse(path + suffix, key)
			if out["data"] != null:
				out["recovered"] = true
				return out
	return out


# Efface un fichier et ses copies (les tests repartent ainsi de rien).
static func remove(path: String) -> void:
	for suffix in ["", TMP, BACKUP, BROKEN]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)
	var n := 2
	while FileAccess.file_exists("%s%s%d" % [path, BROKEN, n]):
		DirAccess.remove_absolute("%s%s%d" % [path, BROKEN, n])
		n += 1


static func _store(path: String, text: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	var ok := f.store_string(text)
	f.flush()
	f.close()
	return ok


static func _parse(path: String, key: String) -> Variant:
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	if typeof(json.data) != TYPE_DICTIONARY or not (json.data as Dictionary).has(key):
		return null
	return json.data


# Garde le fichier illisible, sans écraser ceux mis de côté auparavant.
static func _set_aside(path: String) -> void:
	var target := path + BROKEN
	var n := 2
	while FileAccess.file_exists(target):
		target = "%s%s%d" % [path, BROKEN, n]
		n += 1
	DirAccess.rename_absolute(path, target)
