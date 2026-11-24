extends "res://tests/test_case.gd"
# Profil : formules, améliorations, niveau du roi, deck, formes, sauvegarde et chargement.


func before_each() -> void:
	Profile._default_profile(false)
	Profile.rng.seed = 12345
	if FileAccess.file_exists(Profile.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Profile.save_path))


# ---------- Formules ----------

func test_stat_mult() -> void:
	near(Profile.stat_mult(1), 1.0)
	near(Profile.stat_mult(2), 1.1)
	near(Profile.stat_mult(11), 2.0)
	check(Profile.stat_mult(Profile.MAX_LEVEL) > 1.0e8, "le multiplicateur reste fini au niveau maximum")


func test_upgrade_costs() -> void:
	eq(Profile.upgrade_copies_needed(1), 2)
	eq(Profile.upgrade_copies_needed(4), 4)
	eq(Profile.upgrade_copies_needed(10), 9)
	eq(Profile.upgrade_copies_needed(100), 252)
	eq(Profile.upgrade_coins_cost(1), 100)
	eq(Profile.upgrade_coins_cost(100), 252 * 50)
	check(Profile.upgrade_copies_needed(Profile.MAX_LEVEL) > 0, "coût défini au niveau maximum")


func test_fmt() -> void:
	eq(Profile.fmt(0), "0")
	eq(Profile.fmt(999), "999")
	eq(Profile.fmt(10000), "10.0 k")
	eq(Profile.fmt(1500000), "1.5 M")
	eq(Profile.fmt(2147483647), "2.1 Md")


# ---------- Profil de départ ----------

func test_default_profile_starter() -> void:
	eq(Profile.owned.size(), 8)
	eq(Profile.deck.size(), 8)
	eq(Profile.coins, 0)
	eq(Profile.king_level, 1)
	check(Profile.chests.is_empty(), "aucun coffre au départ")
	for id in Profile.owned:
		eq(Profile.level_of(id), 1, id)
		check(not Profile.owned[id]["evo"] and not Profile.owned[id]["hero"], "forme verrouillée : " + id)
		check(Profile.deck.has(id), "carte de départ dans le deck : " + id)


func test_default_profile_dev() -> void:
	Profile._default_profile(true)
	eq(Profile.owned.size(), Profile.cards.size())
	eq(Profile.coins, 2000)
	for id in Profile.owned:
		eq(Profile.owned[id]["copies"], 30, id)
		check(Profile.owned[id]["evo"] and Profile.owned[id]["hero"], "tout débloqué : " + id)


# ---------- Améliorations ----------

func test_upgrade_spends_resources() -> void:
	Profile._default_profile(true)
	check(Profile.upgrade("soldat"), "amélioration possible")
	eq(Profile.level_of("soldat"), 2)
	eq(Profile.owned["soldat"]["copies"], 28)
	eq(Profile.coins, 1900)


func test_upgrade_until_empty() -> void:
	Profile._default_profile(true)
	var n := 0
	while Profile.upgrade("soldat"):
		n += 1
		check(n < 100, "boucle bornée")
	check(n >= 3, "plusieurs améliorations enchaînées")
	check(not Profile.can_upgrade("soldat"), "plus d'amélioration possible")
	eq(Profile.level_of("soldat"), 1 + n)


func test_upgrade_requires_resources() -> void:
	var id: String = Profile.deck[0]
	check(not Profile.can_upgrade(id), "ni exemplaires ni pièces")
	Profile.owned[id]["copies"] = 2
	Profile.coins = 99
	check(not Profile.can_upgrade(id), "pièces insuffisantes")
	Profile.coins = 100
	check(Profile.can_upgrade(id), "ressources suffisantes")
	Profile.owned[id]["copies"] = 1
	check(not Profile.can_upgrade(id), "exemplaires insuffisants")


func test_upgrade_unowned_card_refused() -> void:
	Profile.coins = 100000
	check(not Profile.can_upgrade("titan"), "carte non possédée")
	check(not Profile.upgrade("titan"), "amélioration refusée")
	eq(Profile.level_of("titan"), 1)


func test_upgrade_at_max_level_refused() -> void:
	var id: String = Profile.deck[0]
	Profile.owned[id]["level"] = Profile.MAX_LEVEL
	Profile.owned[id]["copies"] = 1000000000
	Profile.coins = 2000000000
	check(not Profile.can_upgrade(id), "niveau maximum atteint")


# ---------- Niveau du roi ----------

func test_king_needs_ten_cards() -> void:
	Profile._update_king()
	eq(Profile.king_level, 1, "8 cartes ne suffisent pas")


func test_king_levels_up_with_ten_cards() -> void:
	Profile._default_profile(true)
	Profile._update_king()
	eq(Profile.king_level, 2, "18 cartes de niveau 1 : le roi passe au niveau 2")
	var n := 0
	for id in Profile.owned:
		if n < 9:
			Profile.owned[id]["level"] = 2
			n += 1
	Profile._update_king()
	eq(Profile.king_level, 2, "9 cartes de niveau 2 ne suffisent pas")
	for id in Profile.owned:
		if Profile.owned[id]["level"] < 2:
			Profile.owned[id]["level"] = 2
			break
	Profile._update_king()
	eq(Profile.king_level, 3, "10 cartes de niveau 2")


# ---------- Deck et formes ----------

func test_deck_limit() -> void:
	Profile._default_profile(true)
	eq(Profile.deck.size(), 8)
	Profile.toggle_deck("titan")
	eq(Profile.deck.size(), 8, "pas plus de 8 cartes")
	check(not Profile.in_deck("titan"), "titan refusé")
	Profile.toggle_deck("soldat")
	eq(Profile.deck.size(), 7, "retrait")
	Profile.toggle_deck("titan")
	check(Profile.in_deck("titan"), "titan accepté")


func test_deck_rejects_unowned() -> void:
	Profile.toggle_deck("titan")
	check(not Profile.in_deck("titan"), "carte non possédée")


func test_form_requires_unlock_and_card_support() -> void:
	var id := "gardien_mousse"
	Profile.set_form(id, "evo", true)
	check(not Profile.form_on(id, "evo"), "évolution verrouillée")
	Profile.owned[id]["evo"] = true
	check(Profile.form_on(id, "evo"), "évolution débloquée et activée")
	Profile.set_form(id, "evo", false)
	check(not Profile.form_on(id, "evo"), "évolution désactivée")
	# Une carte sans évolution (fiche fictive) ne peut pas être évoluée, même débloquée.
	Profile.cards["carte_test"] = {"name": "Test", "cost": 1}
	Profile.owned["carte_test"] = {"level": 1, "copies": 0, "evo": true, "hero": false}
	Profile.set_form("carte_test", "evo", true)
	check(not Profile.form_on("carte_test", "evo"), "carte sans évolution")
	Profile.cards.erase("carte_test")
	Profile.owned.erase("carte_test")


# ---------- Sauvegarde ----------

func test_save_load_roundtrip() -> void:
	Profile.coins = 1234
	Profile.king_level = 5
	Profile.elo = 777
	Profile.ranked_games = 42
	Profile.chests = [3, 1, 5]
	Profile.owned["soldat"]["level"] = 9
	Profile.owned["soldat"]["copies"] = 17
	Profile.owned["soldat"]["evo"] = true
	Profile.set_form("soldat", "hero", true)
	Profile.save_profile()
	Profile.coins = -1
	Profile.owned = {}
	Profile.chests = []
	Profile.deck = []
	Profile.load_profile()
	eq(Profile.coins, 1234)
	eq(Profile.king_level, 5)
	eq(Profile.elo, 777)
	eq(Profile.ranked_games, 42)
	eq(Profile.chests, [3, 1, 5])
	eq(Profile.level_of("soldat"), 9)
	eq(Profile.owned["soldat"]["copies"], 17)
	check(Profile.owned["soldat"]["evo"], "évolution conservée")
	eq(Profile.deck.size(), 8)
	check(bool(Profile.deck_forms["soldat"]["hero"]), "forme du deck conservée")


func test_large_levels_survive_save() -> void:
	Profile.owned["soldat"]["level"] = Profile.MAX_LEVEL
	Profile.save_profile()
	Profile.owned = {}
	Profile.load_profile()
	eq(Profile.level_of("soldat"), Profile.MAX_LEVEL)


func test_load_missing_file_creates_default() -> void:
	Profile.coins = 999
	Profile.load_profile()
	eq(Profile.coins, 0)
	eq(Profile.owned.size(), 8)
	check(FileAccess.file_exists(Profile.save_path), "fichier créé")


func test_load_corrupted_file_creates_default() -> void:
	var f := FileAccess.open(Profile.save_path, FileAccess.WRITE)
	f.store_string("{ pas du json")
	f.close()
	Profile.coins = 999
	Profile.load_profile()
	eq(Profile.coins, 0)
	eq(Profile.owned.size(), 8)
	check(JSON.parse_string(FileAccess.get_file_as_string(Profile.save_path)) is Dictionary, "fichier réécrit valide")


func test_load_ignores_unknown_cards_and_clamps_chests() -> void:
	var data := {
		"coins": 10, "king_level": 0, "elo": -50, "chests": [0, 9, 3],
		"owned": {"soldat": {"level": 0, "copies": 5}, "carte_inconnue": {"level": 4}},
		"deck": ["soldat", "carte_inconnue", "soldat"],
		"deck_forms": {},
	}
	var f := FileAccess.open(Profile.save_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	Profile.load_profile()
	eq(Profile.owned.size(), 1)
	eq(Profile.level_of("soldat"), 1, "niveau minimal 1")
	eq(Profile.king_level, 1, "niveau du roi minimal 1")
	eq(Profile.elo, 0, "Elo jamais négatif")
	eq(Profile.chests, [1, 5, 3])
	eq(Profile.deck, ["soldat"])


# ---------- Coffres ----------

func test_chest_star_distribution() -> void:
	var counts := [0, 0, 0, 0, 0]
	var total := 20000
	for i in total:
		counts[Profile.roll_chest_stars() - 1] += 1
	var s1 := float(counts[0]) / total
	var s5 := float(counts[4]) / total
	check(s1 > 0.66 and s1 < 0.74, "1 étoile autour de 70 pour cent : " + str(s1))
	check(s5 > 0.002 and s5 < 0.012, "5 étoiles autour de 0,5 pour cent : " + str(s5))
	check(counts[1] > counts[2] and counts[2] > counts[3] and counts[3] > counts[4], "répartition décroissante : %s" % str(counts))


func test_award_victory() -> void:
	var rw := Profile.award_victory()
	eq(rw["coins"], 50)
	eq(Profile.coins, 50)
	eq(Profile.chests.size(), 1)
	check(rw["stars"] >= 1 and rw["stars"] <= 5, "étoiles valides")
	eq(Profile.chests[0], rw["stars"])


func test_award_victory_scales_with_king_level() -> void:
	Profile.king_level = 11
	var rw := Profile.award_victory()
	eq(rw["coins"], Profile.upgrade_coins_cost(11) / 2)


func test_open_chest_one_star() -> void:
	Profile.chests = [1]
	var coins_before := Profile.coins
	var res := Profile.open_chest()
	eq(res["stars"], 1)
	eq(res["draws"].size(), 1)
	eq(int(res["draws"][0]["copies"]), Profile.upgrade_copies_needed(1))
	eq(Profile.coins, coins_before + int(res["coins"]))
	eq(int(res["coins"]), 50)
	check(Profile.chests.is_empty(), "coffre consommé")
	check(res["unlocks"].is_empty(), "aucun déblocage à 1 étoile")


func test_open_chest_empty_returns_nothing() -> void:
	check(Profile.open_chest().is_empty(), "rien à ouvrir")


func test_open_chest_fifo() -> void:
	Profile.chests = [2, 5]
	eq(Profile.open_chest()["stars"], 2)
	eq(Profile.chests, [5])


func test_open_chest_copies_follow_king_level() -> void:
	Profile.king_level = 11
	Profile.chests = [1]
	var res := Profile.open_chest()
	eq(int(res["draws"][0]["copies"]), Profile.upgrade_copies_needed(11))


func test_new_card_unlocked_at_level_one() -> void:
	var found := false
	for i in 100:
		Profile.chests = [1]
		var res := Profile.open_chest()
		var d: Dictionary = res["draws"][0]
		if d["new"]:
			found = true
			eq(Profile.level_of(d["id"]), 1)
			eq(int(Profile.owned[d["id"]]["copies"]), int(d["copies"]))
			break
	check(found, "une nouvelle carte tombe en 100 coffres")


func test_unlocks_only_from_three_stars() -> void:
	var low := 0
	for i in 200:
		Profile.chests = [1 + (i % 2)]
		low += Profile.open_chest()["unlocks"].size()
	eq(low, 0, "pas de déblocage à 1 ou 2 étoiles")
	var high := 0
	for i in 100:
		Profile.chests = [5]
		high += Profile.open_chest()["unlocks"].size()
	check(high > 0, "des déblocages à 5 étoiles")


func test_unlocks_target_valid_forms() -> void:
	for i in 300:
		Profile.chests = [5]
		for u in Profile.open_chest()["unlocks"]:
			var key := "evolution" if u["form"] == "evo" else "hero"
			check(Profile.cards[u["id"]].has(key), "la carte a la forme débloquée : %s" % u["id"])
			check(Profile.owned.has(u["id"]), "carte possédée : %s" % u["id"])


func test_chest_rarity_weights() -> void:
	var common := 0
	var legendary := 0
	for i in 5000:
		var id: String = Profile._pick_card()
		var r: String = Profile.cards[id].get("rarity", "commune")
		if r == "commune":
			common += 1
		elif r == "légendaire":
			legendary += 1
	check(common > legendary * 3, "communes bien plus fréquentes que légendaires (%d / %d)" % [common, legendary])
	check(legendary > 0, "des légendaires tombent")


func test_grant_dev_pack() -> void:
	Profile.grant_dev_pack()
	eq(Profile.coins, 2000)
	eq(Profile.chests.size(), 5)
