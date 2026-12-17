extends "res://tests/test_case.gd"
# Sauvegarde sûre : écriture par fichier temporaire, copie de secours, fichiers illisibles conservés.

const SafeFile := preload("res://scripts/safe_file.gd")
const PATH := "user://test_safe.json"


func before_each() -> void:
	SafeFile.remove(PATH)
	for path in [Profile.save_path, Profile.league_path()]:
		SafeFile.remove(path)
	Profile._default_profile(false)
	Profile.load_notice = ""


func after_each() -> void:
	SafeFile.remove(PATH)
	for path in [Profile.save_path, Profile.league_path()]:
		SafeFile.remove(path)
	Profile._default_profile(false)
	Profile.load_notice = ""


func _raw(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _value(path: String) -> int:
	return int(JSON.parse_string(FileAccess.get_file_as_string(path))["n"])


func test_writing_keeps_the_previous_version() -> void:
	check(SafeFile.write(PATH, "{\"n\": 1}"))
	check(not FileAccess.file_exists(PATH + SafeFile.BACKUP), "rien à garder la première fois")
	check(SafeFile.write(PATH, "{\"n\": 2}"))
	check(SafeFile.write(PATH, "{\"n\": 3}"))
	eq(_value(PATH), 3)
	eq(_value(PATH + SafeFile.BACKUP), 2)
	check(not FileAccess.file_exists(PATH + SafeFile.TMP), "pas de fichier temporaire laissé")


func test_writing_to_an_impossible_place_fails_cleanly() -> void:
	check(not SafeFile.write("user://dossier_absent/x.json", "{}"))


func test_a_good_file_wins_over_leftovers() -> void:
	_raw(PATH, "{\"n\": 5}")
	_raw(PATH + SafeFile.TMP, "{\"n\": 1}")
	_raw(PATH + SafeFile.BACKUP, "{\"n\": 2}")
	var found := SafeFile.read(PATH, "n")
	eq(int(found["data"]["n"]), 5)
	check(not found["recovered"] and not found["broken"])


func test_a_broken_file_is_set_aside_and_the_backup_is_used() -> void:
	_raw(PATH, "{ coupé")
	_raw(PATH + SafeFile.BACKUP, "{\"n\": 2}")
	var found := SafeFile.read(PATH, "n")
	eq(int(found["data"]["n"]), 2)
	check(found["recovered"] and found["broken"])
	eq(FileAccess.get_file_as_string(PATH + SafeFile.BROKEN), "{ coupé")


func test_a_complete_temporary_file_comes_before_the_backup() -> void:
	_raw(PATH + SafeFile.TMP, "{\"n\": 7}")
	_raw(PATH + SafeFile.BACKUP, "{\"n\": 2}")
	eq(int(SafeFile.read(PATH, "n")["data"]["n"]), 7)
	_raw(PATH + SafeFile.TMP, "{\"n\":")
	eq(int(SafeFile.read(PATH, "n")["data"]["n"]), 2, "temporaire coupé : la copie de secours")


func test_valid_json_without_the_expected_content_is_refused() -> void:
	for text in ["", "[1, 2]", "{}"]:
		_raw(PATH, text)
		check(SafeFile.read(PATH, "n")["data"] == null, "refusé : " + text)


func test_several_broken_files_are_all_kept() -> void:
	for text in ["a", "b"]:
		_raw(PATH, text)
		SafeFile.read(PATH, "n")
	eq(FileAccess.get_file_as_string(PATH + SafeFile.BROKEN), "a")
	eq(FileAccess.get_file_as_string(PATH + SafeFile.BROKEN + "2"), "b")


func test_removing_deletes_every_copy() -> void:
	for text in ["a", "b", "c"]:
		_raw(PATH, text)
		SafeFile.read(PATH, "n")
	_raw(PATH + SafeFile.BACKUP, "x")
	SafeFile.remove(PATH)
	for suffix in ["", SafeFile.BACKUP, SafeFile.BROKEN, SafeFile.BROKEN + "2", SafeFile.BROKEN + "3"]:
		check(not FileAccess.file_exists(PATH + suffix), "reste " + suffix)


func test_a_truncated_profile_gets_its_progress_back() -> void:
	Profile.coins = 1234
	Profile.save_profile()
	Profile.coins = 1300
	Profile.save_profile()
	_raw(Profile.save_path, "{\"coins\": 13")
	Profile.load_profile()
	eq(Profile.coins, 1234, "l'avant-dernière sauvegarde")
	check(Profile.load_notice.contains("copie de secours"), Profile.load_notice)
	eq(int(JSON.parse_string(FileAccess.get_file_as_string(Profile.save_path))["coins"]), 1234, "remise à sa place")
	Profile.load_profile()
	eq(Profile.load_notice, "", "signalé une seule fois")


func test_a_missing_profile_with_a_backup_is_recovered() -> void:
	Profile.coins = 50
	Profile.save_profile()
	Profile.save_profile()
	DirAccess.remove_absolute(Profile.save_path)
	Profile.coins = 0
	Profile.load_profile()
	eq(Profile.coins, 50)


func test_an_unrecoverable_profile_is_kept_aside() -> void:
	_raw(Profile.save_path, "illisible")
	Profile.load_profile()
	eq(Profile.coins, 0)
	check(Profile.load_notice.contains("nouveau profil"), Profile.load_notice)
	eq(FileAccess.get_file_as_string(Profile.save_path + SafeFile.BROKEN), "illisible")


func test_a_first_launch_says_nothing() -> void:
	Profile.load_profile()
	eq(Profile.load_notice, "")


func test_a_truncated_league_file_is_recovered() -> void:
	Profile.league_states = {4: {"king": 3, "owned": {"soldat": {"level": 2, "copies": 0, "evo": false, "hero": false}}, "coins": 0, "season": 1}}
	Profile.league_dirty = true
	Profile.save_profile()
	Profile.league_dirty = true
	Profile.save_profile()
	_raw(Profile.league_path(), "{\"states\": {")
	Profile.load_profile()
	check(Profile.league_states.has(4), "collection du joueur fictif retrouvée")
	check(Profile.league_dirty, "elle sera réécrite")


func test_the_menu_shows_the_notice_once() -> void:
	Profile.load_notice = "Sauvegarde reprise"
	var menu = load("res://scripts/menu.gd").new()
	host.add_child(menu)
	eq(menu.message, "Sauvegarde reprise")
	eq(Profile.load_notice, "")
	host.remove_child(menu)
	menu.free()
