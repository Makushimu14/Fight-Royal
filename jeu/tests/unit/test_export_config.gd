extends "res://tests/test_case.gd"
# Configuration de l'export Windows : icône, préréglage, fichiers de données inclus, tests exclus.


func _preset() -> ConfigFile:
	var cfg := ConfigFile.new()
	eq(cfg.load("res://export_presets.cfg"), OK, "export_presets.cfg lisible")
	return cfg


func test_project_icon_is_configured() -> void:
	var icon: String = ProjectSettings.get_setting("application/config/icon", "")
	check(icon != "" and FileAccess.file_exists(icon), "icône du projet présente : " + icon)
	var ico: String = ProjectSettings.get_setting("application/config/windows_native_icon", "")
	check(ico.ends_with(".ico") and FileAccess.file_exists(ico), "icône Windows présente : " + ico)


func test_ico_container_is_valid() -> void:
	var f := FileAccess.open("res://art/ui/icon.ico", FileAccess.READ)
	check(f != null, "icon.ico ouvrable")
	if f == null:
		return
	eq(f.get_16(), 0, "réservé")
	eq(f.get_16(), 1, "type icône")
	eq(f.get_16(), 1, "une image")
	f.seek(14)
	var size := f.get_32()
	var offset := f.get_32()
	eq(offset, 22)
	eq(size, f.get_length() - 22, "taille des données PNG cohérente")


func test_windows_preset_exists() -> void:
	var cfg := _preset()
	eq(cfg.get_value("preset.0", "platform"), "Windows Desktop")
	eq(cfg.get_value("preset.0", "name"), "Windows Desktop")
	check(str(cfg.get_value("preset.0", "export_path")).ends_with(".exe"), "sortie en .exe")
	eq(cfg.get_value("preset.0.options", "binary_format/embed_pck"), true, "un seul fichier à partager")


func test_preset_includes_cards_and_excludes_tests() -> void:
	var cfg := _preset()
	check(str(cfg.get_value("preset.0", "include_filter")).contains("data/cards"), "les fiches de cartes JSON sont incluses")
	check(str(cfg.get_value("preset.0", "exclude_filter")).contains("tests/"), "les tests ne sont pas embarqués")
	check(str(cfg.get_value("preset.0", "exclude_filter")).contains("tools/"), "le banc d'essai non plus")


func test_product_name_matches_project() -> void:
	var cfg := _preset()
	eq(cfg.get_value("preset.0.options", "application/product_name"), ProjectSettings.get_setting("application/config/name"))


func test_version_numbers_are_consistent() -> void:
	var cfg := _preset()
	var version := str(cfg.get_value("preset.0.options", "application/file_version"))
	eq(cfg.get_value("preset.0.options", "application/product_version"), version, "mêmes numéros de fichier et de produit")
	var re := RegEx.new()
	re.compile("^\\d+\\.\\d+\\.\\d+\\.\\d+$")
	check(re.search(version) != null, "format de version : " + version)


func test_export_script_reads_the_version_from_the_preset() -> void:
	var script := FileAccess.get_file_as_string("res://../outils/exporter_windows.ps1")
	check(script.contains("application/file_version"), "le script lit le préréglage")
	var re := RegEx.new()
	re.compile("--set-(file|product)-version \"?\\d")
	check(re.search(script) == null, "aucun numéro de version écrit en dur dans le script")


func test_a_notice_is_shipped_next_to_the_game() -> void:
	var notice := FileAccess.get_file_as_string("res://../outils/LISEZMOI.txt")
	for expected in ["@VERSION@", "Exécuter quand même", "Exceptions", "app_userdata\\Fight Royal", ".bak", "profile_parties.jsonl"]:
		check(notice.contains(expected), "la notice mentionne : " + expected)
	var script := FileAccess.get_file_as_string("res://../outils/exporter_windows.ps1")
	check(script.contains("LISEZMOI.txt") and script.contains("@VERSION@"), "le script la joint avec le numéro de version")


func test_card_files_are_found_where_the_export_expects_them() -> void:
	var dir := DirAccess.open("res://data/cards")
	check(dir != null, "dossier des cartes")
	var n := 0
	for f in dir.get_files():
		if f.ends_with(".json"):
			n += 1
	check(n >= 20, "au moins 20 fiches : %d" % n)
