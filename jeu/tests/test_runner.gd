extends Node
# Lanceur de tests unitaires.
# Commande : Godot --headless --path jeu res://tests/test_runner.tscn
# Cherche tests/unit/test_*.gd, lance chaque méthode test_* et quitte avec le code 1 en cas d'échec.
# Le profil de test est écrit dans user://test_profile.json : le vrai profil n'est jamais modifié.

const SafeFile := preload("res://scripts/safe_file.gd")
const TEST_DIR := "res://tests/unit"
const TEST_SAVE := "user://test_profile.json"


func _ready() -> void:
	await get_tree().process_frame
	Profile.save_path = TEST_SAVE
	var filter := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			filter = a.substr(7)
	var files := DirAccess.get_files_at(TEST_DIR)
	files.sort()
	var tests := 0
	var assertions := 0
	var failed: Array = []
	for f in files:
		if not f.begins_with("test_") or not f.ends_with(".gd"):
			continue
		if filter != "" and not f.contains(filter):
			continue
		var script = load(TEST_DIR + "/" + f)
		if script == null or not script.can_instantiate():
			failed.append([f, "chargement du fichier", ["le script ne se charge pas (erreur de syntaxe ?)"]])
			continue
		var names: Array = []
		for m in script.get_script_method_list():
			if String(m["name"]).begins_with("test_"):
				names.append(String(m["name"]))
		names.sort()
		var t = script.new()
		t.host = self
		for n in names:
			tests += 1
			t.failures = []
			if t.has_method("before_each"):
				await t.before_each()
			await t.call(n)
			if t.has_method("after_each"):
				await t.after_each()
			if not t.failures.is_empty():
				failed.append([f, n, t.failures.duplicate()])
		assertions += t.assertions
	for item in failed:
		print("ECHEC ", item[0], " :: ", item[1])
		for msg in item[2]:
			print("    - ", msg)
	print("TESTS : %d tests, %d vérifications, %d échec(s)" % [tests, assertions, failed.size()])
	for path in [TEST_SAVE, TEST_SAVE.get_basename() + "_league.json"]:
		SafeFile.remove(path)
	SafeFile.remove(TEST_SAVE.get_basename() + "_parties.jsonl")
	get_tree().quit(1 if not failed.is_empty() else 0)
