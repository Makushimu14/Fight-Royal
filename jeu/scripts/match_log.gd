extends RefCounted
# Journal des parties du joueur : une ligne JSON par match, dans un fichier sur son PC (rien n'est envoyé).
# Le bilan est fait par outils/parties/bilan.py. Les matchs simulés, automatiques et le tutoriel ne sont pas notés.

const FORMAT := 1
const DIFFICULTIES := ["facile", "normale", "difficile"]


# Le fichier suit le profil : <profil>_parties.jsonl.
static func path_for(save_path: String) -> String:
	return save_path.get_basename() + "_parties.jsonl"


# Ce qu'on retient d'un match terminé. `elo` : Elo du joueur avant ce match.
static func record(main, reason: String, elo: int) -> Dictionary:
	var out := {
		"v": FORMAT,
		"date": Time.get_datetime_string_from_system(false, true),
		"mode": "ranked" if main.ranked else "training",
		"result": ["win", "loss"][main.winner] if main.winner >= 0 else "draw",
		"reason": reason,
		"crowns": [main.crowns(0), main.crowns(1)],
		"duration": snappedf(main.elapsed, 0.1),
		"overtime": main.overtime,
		"king": [int(main.king_levels[0]), int(main.king_levels[1])],
		"decks": [_deck(main, 0), _deck(main, 1)],
		"played": [main.sim_plays[0].duplicate(), main.sim_plays[1].duplicate()],
	}
	if main.ranked:
		out["elo"] = elo
		out["opponent_elo"] = int(main.opponent.get("elo", 0))
	else:
		out["difficulty"] = DIFFICULTIES[clampi(main.training_difficulty, 0, 2)]
	return out


# Les huit cartes d'un camp : niveau, formes et multiplicateur de dégâts de la saison.
static func _deck(main, team: int) -> Dictionary:
	var out := {}
	for id in main.hands[team] + main.queues[team]:
		var f: Dictionary = main.forms[team].get(id, {})
		var card: Dictionary = main.cards[id]
		out[id] = {
			"level": int(main.levels[team].get(id, 1)),
			"evo": bool(f.get("evo", false)) and card.has("evolution"),
			"hero": bool(f.get("hero", false)) and card.has("hero"),
			"mult": float(main.dmg_mult.get(id, 1.0)),
		}
	return out


# Ajoute un match à la fin du fichier, sans réécrire les précédents.
static func append(path: String, entry: Dictionary) -> bool:
	var f := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if f == null:
		push_warning("Impossible de noter la partie dans " + path)
		return false
	if f.get_length() > 0:
		f.seek(f.get_length() - 1)
		var last := f.get_8()
		f.seek_end()
		if last != 10:  # ligne précédente coupée : on ne colle pas la nouvelle au bout
			f.store_string("\n")
	var ok := f.store_string(JSON.stringify(entry) + "\n")
	f.close()
	return ok


# Matchs lisibles du fichier ; une ligne abîmée est sautée.
static func read(path: String) -> Array:
	var out: Array = []
	if not FileAccess.file_exists(path):
		return out
	var json := JSON.new()
	for line in FileAccess.get_file_as_string(path).split("\n", false):
		if json.parse(line) == OK and typeof(json.data) == TYPE_DICTIONARY:
			out.append(json.data)
	return out
