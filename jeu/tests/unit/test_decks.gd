extends "res://tests/test_case.gd"
# Decks multiples : 5 decks préparés, deck actif, formes par deck, sauvegarde et migration.


func before_each() -> void:
	Profile._default_profile(false)
	if FileAccess.file_exists(Profile.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Profile.save_path))


func write_save(data: Dictionary) -> void:
	var f := FileAccess.open(Profile.save_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()


func test_default_decks() -> void:
	eq(Profile.decks.size(), 5)
	eq(Profile.active_deck, 0)
	for i in 5:
		eq(Profile.deck_name(i), "Deck %d" % (i + 1))
	eq(Profile.deck_size_of(0), 8)
	for i in range(1, 5):
		eq(Profile.deck_size_of(i), 0, "deck %d vide" % (i + 1))
	eq(Profile.deck.size(), 8)
	check(Profile.deck == Profile.decks[0]["cards"], "le deck de travail est le deck actif")


func test_select_deck_switches_the_working_deck() -> void:
	Profile.select_deck(1)
	eq(Profile.active_deck, 1)
	eq(Profile.deck.size(), 0)
	Profile.toggle_deck("soldat")
	eq(Profile.deck, ["soldat"])
	Profile.select_deck(0)
	eq(Profile.deck.size(), 8, "le deck 1 est intact")
	eq(Profile.deck_size_of(1), 1, "le deck 2 garde sa carte")


func test_select_invalid_deck_is_ignored() -> void:
	Profile.select_deck(7)
	Profile.select_deck(-1)
	eq(Profile.active_deck, 0)
	eq(Profile.deck.size(), 8)


func test_deck_size_reflects_unsaved_edits() -> void:
	Profile.toggle_deck("soldat")
	eq(Profile.deck_size_of(0), 7)
	Profile.deck = Profile.deck.slice(0, 3)
	eq(Profile.deck_size_of(0), 3, "même si le tableau a été remplacé")


func test_same_card_in_several_decks() -> void:
	Profile.select_deck(1)
	Profile.toggle_deck("soldat")
	check(Profile.in_deck("soldat"))
	Profile.select_deck(0)
	check(Profile.in_deck("soldat"), "la Sentinelle est dans les deux decks")


func test_each_deck_is_limited_to_eight_cards() -> void:
	Profile._default_profile(true)
	Profile.select_deck(1)
	for id in Profile.owned:
		Profile.toggle_deck(id)
	eq(Profile.deck.size(), 8, "pas plus de 8 cartes dans le deck 2")
	Profile.select_deck(0)
	eq(Profile.deck.size(), 8)


func test_forms_are_per_deck() -> void:
	Profile.owned["gardien_mousse"]["evo"] = true
	Profile.set_form("gardien_mousse", "evo", true)
	check(Profile.form_on("gardien_mousse", "evo"), "évolution activée dans le deck 1")
	Profile.select_deck(1)
	Profile.toggle_deck("gardien_mousse")
	check(not Profile.form_on("gardien_mousse", "evo"), "pas activée dans le deck 2")
	Profile.select_deck(0)
	check(Profile.form_on("gardien_mousse", "evo"), "toujours activée dans le deck 1")


func test_rename_deck() -> void:
	Profile.rename_deck(2, "  Rapide  ")
	eq(Profile.deck_name(2), "Rapide", "espaces retirés")
	Profile.rename_deck(2, "Un nom beaucoup trop long pour tenir")
	eq(Profile.deck_name(2).length(), 14, "14 caractères au maximum")
	Profile.rename_deck(2, "   ")
	check(Profile.deck_name(2) != "", "un nom vide est refusé")
	Profile.rename_deck(9, "X")
	eq(Profile.deck_name(9), "", "deck inexistant")


func test_copy_deck() -> void:
	Profile.set_form("soldat", "evo", true)
	Profile.copy_deck(0, 3)
	Profile.select_deck(3)
	eq(Profile.deck.size(), 8, "cartes copiées")
	check(bool(Profile.deck_forms["soldat"]["evo"]), "formes copiées")
	Profile.toggle_deck("soldat")
	Profile.select_deck(0)
	check(Profile.in_deck("soldat"), "la copie est indépendante de l'original")
	eq(Profile.deck_size_of(3), 7)


func test_copy_into_the_active_deck_updates_the_working_deck() -> void:
	Profile.select_deck(1)
	Profile.copy_deck(0, 1)
	eq(Profile.deck.size(), 8, "le deck actif reflète la copie")
	Profile.toggle_deck("soldat")
	eq(Profile.deck_size_of(1), 7)
	eq(Profile.deck_size_of(0), 8, "l'original n'a pas bougé")


func test_copy_deck_ignores_invalid_requests() -> void:
	Profile.copy_deck(0, 0)
	Profile.copy_deck(0, 9)
	Profile.copy_deck(-1, 1)
	eq(Profile.deck_size_of(0), 8)
	eq(Profile.deck_size_of(1), 0)


func test_save_and_load_keep_all_decks() -> void:
	Profile.rename_deck(1, "Défense")
	Profile.select_deck(1)
	Profile.toggle_deck("archers")
	Profile.toggle_deck("gobelins")
	Profile.owned["gobelins"]["hero"] = true
	Profile.set_form("gobelins", "hero", true)
	Profile.select_deck(2)
	Profile.save_profile()
	Profile.decks = []
	Profile.deck = []
	Profile.load_profile()
	eq(Profile.decks.size(), 5)
	eq(Profile.active_deck, 2, "deck actif conservé")
	eq(Profile.deck_name(1), "Défense")
	eq(Profile.deck_size_of(0), 8)
	eq(Profile.deck_size_of(1), 2)
	eq(Profile.deck_size_of(2), 0)
	Profile.select_deck(1)
	check(Profile.in_deck("archers") and Profile.in_deck("gobelins"))
	check(bool(Profile.deck_forms["gobelins"]["hero"]), "formes du deck 2 conservées")


func test_replacing_the_deck_array_is_still_saved() -> void:
	Profile.deck = ["soldat", "archers"]
	Profile.save_profile()
	Profile.load_profile()
	eq(Profile.deck, ["soldat", "archers"])


func test_old_single_deck_save_is_migrated() -> void:
	write_save({"coins": 5, "owned": {"soldat": {"level": 2, "copies": 1}, "archers": {"level": 1, "copies": 0}}, "deck": ["soldat", "archers"], "deck_forms": {"soldat": {"evo": true, "hero": false}}})
	Profile.load_profile()
	eq(Profile.decks.size(), 5)
	eq(Profile.active_deck, 0)
	eq(Profile.deck, ["soldat", "archers"], "l'ancien deck devient le deck 1")
	check(bool(Profile.deck_forms["soldat"]["evo"]), "formes migrées")
	eq(Profile.deck_name(0), "Deck 1")
	for i in range(1, 5):
		eq(Profile.deck_size_of(i), 0)


func test_loading_sanitizes_decks() -> void:
	var big: Array = ["soldat", "archers", "soldat", "titan", "carte_inconnue", "gobelins", "brute", "garde", "alchimiste", "braisillon", "eclair_chaine", "phare_sombre"]
	var owned := {}
	for id in ["soldat", "archers", "gobelins", "brute", "garde", "alchimiste", "braisillon", "eclair_chaine", "phare_sombre"]:
		owned[id] = {"level": 1, "copies": 0}
	write_save({"owned": owned, "decks": [{"name": "A", "cards": big, "forms": {"soldat": {"evo": true}, "inconnue": {"evo": true}}}], "active_deck": 99})
	Profile.load_profile()
	eq(Profile.decks.size(), 5, "complété à 5 decks")
	eq(Profile.active_deck, 4, "deck actif borné")
	Profile.select_deck(0)
	check(Profile.deck.size() <= 8, "8 cartes au maximum")
	check(not Profile.deck.has("titan") and not Profile.deck.has("carte_inconnue"), "cartes non possédées retirées")
	var seen := {}
	for id in Profile.deck:
		check(not seen.has(id), "pas de doublon : " + id)
		seen[id] = true
	check(Profile.deck_forms.has("soldat") and not Profile.deck_forms.has("inconnue"), "formes d'une carte inconnue retirées")
	eq(Profile.deck_name(3), "Deck 4", "nom par défaut")


func test_match_uses_the_active_deck() -> void:
	Profile.copy_deck(0, 2)
	Profile.select_deck(2)
	Profile.toggle_deck("soldat")
	Profile.toggle_deck("titan")
	Profile.owned["titan"] = {"level": 1, "copies": 0, "evo": false, "hero": false}
	Profile.toggle_deck("titan")
	Profile.match_mode = "training"
	var a := new_arena()
	var cards: Array = []
	cards.append_array(a.hands[0])
	cards.append_array(a.queues[0])
	cards.sort()
	var expected: Array = Profile.deck.duplicate()
	expected.sort()
	eq(cards, expected, "les 8 cartes du deck 3")
	free_arena(a)


func test_empty_active_deck_does_not_break_the_arena() -> void:
	Profile.select_deck(1)
	var a := new_arena()
	eq(a.hands[0].size(), 4, "un deck vide n'empêche pas de charger l'arène")
	free_arena(a)
