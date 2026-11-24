extends "res://tests/test_case.gd"
# Joueurs fictifs : chacun a sa propre collection, gagne des coffres, débloque et améliore ses cartes.

const LeagueSim := preload("res://scripts/league_sim.gd")
const ChestRules := preload("res://scripts/chest_rules.gd")

var cards := {}
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	Profile._default_profile(false)
	cards = Profile.cards
	rng.seed = 555


func fresh() -> Dictionary:
	return LeagueSim.new_state(Profile.STARTER_CARDS, cards)


# ---------- Règles communes des coffres ----------

func test_chest_rules_match_the_profile() -> void:
	for lvl in [1, 2, 10, 100, 5000]:
		eq(ChestRules.copies_needed(lvl), Profile.upgrade_copies_needed(lvl), "exemplaires niveau %d" % lvl)
		eq(ChestRules.coins_cost(lvl), Profile.upgrade_coins_cost(lvl))
	eq(Profile.CHEST_STAR_WEIGHTS, ChestRules.STAR_WEIGHTS)
	eq(Profile.RARITY_WEIGHTS, ChestRules.RARITY_WEIGHTS)
	eq(Profile.UNLOCK_CHANCE, ChestRules.UNLOCK_CHANCE)


func test_chest_rules_star_and_card_rolls() -> void:
	var counts := [0, 0, 0, 0, 0]
	for i in 5000:
		var s := ChestRules.roll_stars(rng)
		check(s >= 1 and s <= 5)
		counts[s - 1] += 1
	check(counts[0] > counts[1] and counts[1] > counts[2], "répartition décroissante : %s" % str(counts))
	for i in 50:
		check(cards.has(ChestRules.pick_card(cards, rng)), "carte existante")


func test_unlock_candidates_only_for_owned_cards_with_forms() -> void:
	var owned := {"soldat": {"level": 1, "copies": 0, "evo": true, "hero": false}}
	eq(ChestRules.unlock_candidates(owned, cards), [["soldat", "hero"]])
	owned["soldat"]["hero"] = true
	eq(ChestRules.unlock_candidates(owned, cards), [])


# ---------- État de départ ----------

func test_new_state() -> void:
	var st := fresh()
	eq(st["king"], 1)
	eq(st["owned"].size(), 8)
	eq(st["coins"], 0)
	eq(st["season"], 1)
	for id in st["owned"]:
		eq(st["owned"][id]["level"], 1)
		check(not st["owned"][id]["evo"] and not st["owned"][id]["hero"], "rien de débloqué au départ : " + id)
	eq(LeagueSim.new_state(["soldat", "inconnue"], cards)["owned"].size(), 1, "carte inconnue ignorée")


func test_win_rate() -> void:
	near(LeagueSim.win_rate(0), 0.42)
	near(LeagueSim.win_rate(5000), 0.6)
	near(LeagueSim.win_rate(99999), 0.69, 0.0001, "plafonné")
	check(LeagueSim.win_rate(1000) < LeagueSim.win_rate(3000), "croissant avec l'Elo visé")


func test_wins_after() -> void:
	eq(LeagueSim.wins_after(5000, 0), 0)
	eq(LeagueSim.wins_after(5000, 500), 300)
	check(LeagueSim.wins_after(5000, 100) < LeagueSim.wins_after(5000, 400), "croissant avec les parties")


# ---------- Niveau du roi et améliorations ----------

func test_king_needs_ten_cards() -> void:
	var st := fresh()
	LeagueSim.update_king(st)
	eq(st["king"], 1, "8 cartes ne suffisent pas")
	for id in ["titan", "brute"]:
		st["owned"][id] = {"level": 1, "copies": 0, "evo": false, "hero": false}
	LeagueSim.update_king(st)
	eq(st["king"], 2, "10 cartes de niveau 1 : le roi passe au niveau 2")
	LeagueSim.update_king(st)
	eq(st["king"], 2, "puis il faut 10 cartes de niveau 2")


func test_upgrade_spends_resources_and_never_goes_negative() -> void:
	var st := fresh()
	st["owned"]["soldat"]["copies"] = 100
	st["coins"] = 1000
	LeagueSim.upgrade_all(st)
	check(st["owned"]["soldat"]["level"] > 1, "la carte est améliorée")
	check(st["owned"]["soldat"]["copies"] >= 0 and st["coins"] >= 0, "ressources jamais négatives")
	var lvl: int = st["owned"]["soldat"]["level"]
	check(st["owned"]["soldat"]["copies"] < ChestRules.copies_needed(lvl) or st["coins"] < ChestRules.coins_cost(lvl), "il ne reste pas de quoi améliorer encore")


func test_upgrade_needs_both_copies_and_coins() -> void:
	var st := fresh()
	st["owned"]["soldat"]["copies"] = 50
	st["coins"] = 10
	LeagueSim.upgrade_all(st)
	eq(st["owned"]["soldat"]["level"], 1, "pas assez de pièces")
	st["coins"] = 100000
	st["owned"]["soldat"]["copies"] = 1
	LeagueSim.upgrade_all(st)
	eq(st["owned"]["soldat"]["level"], 1, "pas assez d'exemplaires")


func test_upgrade_prefers_the_lowest_level() -> void:
	var st := fresh()
	st["owned"]["soldat"]["level"] = 5
	st["owned"]["soldat"]["copies"] = 100
	st["owned"]["archers"]["copies"] = ChestRules.copies_needed(1)
	st["coins"] = ChestRules.coins_cost(1)
	LeagueSim.upgrade_all(st)
	eq(st["owned"]["archers"]["level"], 2, "la carte la moins avancée passe en premier")
	eq(st["owned"]["soldat"]["level"], 5, "plus de pièces pour l'autre")


# ---------- Victoires et coffres ----------

func test_win_game_gives_coins_cards_and_progress() -> void:
	var st := fresh()
	for i in 40:
		LeagueSim.win_game(st, cards, rng)
	check(st["owned"].size() > 8, "de nouvelles cartes sont débloquées : %d" % st["owned"].size())
	check(st["king"] >= 1)
	var upgrades := 0
	for id in st["owned"]:
		upgrades += int(st["owned"][id]["level"]) - 1
	check(upgrades > 10, "des améliorations ont lieu : %d" % upgrades)


func test_unlocks_only_come_from_three_star_chests() -> void:
	# Sur peu de victoires, seuls les gros coffres peuvent débloquer : on vérifie que les déblocages existent mais restent rares.
	var total := 0
	for k in 20:
		var st := fresh()
		for i in 15:
			LeagueSim.win_game(st, cards, rng)
		for id in st["owned"]:
			total += (1 if st["owned"][id]["evo"] else 0) + (1 if st["owned"][id]["hero"] else 0)
	check(total > 0, "quelques déblocages en 300 victoires : %d" % total)
	check(total < 120, "ils restent rares : %d" % total)


func test_unlocked_forms_belong_to_cards_that_have_them() -> void:
	var st := fresh()
	for i in 200:
		LeagueSim.win_game(st, cards, rng)
	for id in st["owned"]:
		if st["owned"][id]["evo"]:
			check(cards[id].has("evolution"), "évolution existante : " + id)
		if st["owned"][id]["hero"]:
			check(cards[id].has("hero"), "héros existant : " + id)


# ---------- Déterminisme et progression ----------

func test_advance_is_deterministic() -> void:
	var a := fresh()
	var b := fresh()
	LeagueSim.advance(a, 60, cards, LeagueSim.make_rng(3, 1))
	LeagueSim.advance(b, 60, cards, LeagueSim.make_rng(3, 1))
	eq(a, b, "même graine, même collection")
	var c := fresh()
	LeagueSim.advance(c, 60, cards, LeagueSim.make_rng(4, 1))
	check(a != c, "un autre joueur progresse autrement")


func test_state_after_does_not_modify_the_start_and_is_monotonic() -> void:
	var start := fresh()
	var copy_before: Dictionary = start.duplicate(true)
	var early := LeagueSim.state_after(start, 3000, 100, 9, cards)
	var late := LeagueSim.state_after(start, 3000, 400, 9, cards)
	eq(start, copy_before, "l'état de départ n'est pas modifié")
	check(int(late["king"]) >= int(early["king"]), "le niveau du roi ne baisse pas")
	for id in early["owned"]:
		check(late["owned"].has(id), "une carte possédée le reste : " + id)
		check(int(late["owned"][id]["level"]) >= int(early["owned"][id]["level"]), "un niveau ne baisse pas : " + id)
		check(bool(late["owned"][id]["evo"]) or not bool(early["owned"][id]["evo"]), "un déblocage reste : " + id)


func test_no_games_means_no_progress() -> void:
	var start := fresh()
	var now := LeagueSim.state_after(start, 5000, 0, 1, cards)
	eq(now["king"], 1)
	eq(now["owned"].size(), 8)


func test_advance_seasons() -> void:
	var st := fresh()
	LeagueSim.advance_seasons(st, 1, 3000, 5, cards)
	eq(st["season"], 1, "déjà à jour")
	eq(st["king"], 1)
	LeagueSim.advance_seasons(st, 2, 3000, 5, cards)
	eq(st["season"], 2)
	var k2: int = st["king"]
	check(k2 > 1, "une saison fait progresser : %d" % k2)
	LeagueSim.advance_seasons(st, 3, 3000, 5, cards)
	eq(st["season"], 3)
	check(int(st["king"]) > k2, "la saison suivante continue la progression")


func test_stronger_players_progress_further() -> void:
	var weak := 0
	var strong := 0
	for i in 15:
		var a := fresh()
		var b := fresh()
		LeagueSim.advance_seasons(a, 2, 0, i, cards)
		LeagueSim.advance_seasons(b, 2, 6000, i, cards)
		weak += int(a["king"])
		strong += int(b["king"])
	check(strong > weak, "les bons joueurs ont un meilleur niveau de roi : %d contre %d" % [strong, weak])


func test_simulation_is_fast_enough() -> void:
	var t0 := Time.get_ticks_msec()
	var st := fresh()
	LeagueSim.advance_seasons(st, 4, 4000, 1, cards)
	var ms := Time.get_ticks_msec() - t0
	check(ms < 3000, "3 saisons simulées en moins de 3 secondes : %d ms" % ms)


# ---------- Deck et formes ----------

func test_build_deck() -> void:
	var st := fresh()
	for i in 80:
		LeagueSim.win_game(st, cards, rng)
	var deck := LeagueSim.build_deck(st, {}, false, rng)
	eq(deck.size(), 8)
	var seen := {}
	for id in deck:
		check(st["owned"].has(id), "carte possédée : " + id)
		check(not seen.has(id), "pas de doublon : " + id)
		seen[id] = true
	var min_in_deck := 999999
	for id in deck:
		min_in_deck = mini(min_in_deck, int(st["owned"][id]["level"]))
	var better_outside := 0
	for id in st["owned"]:
		if not deck.has(id) and int(st["owned"][id]["level"]) > min_in_deck + 3:
			better_outside += 1
	eq(better_outside, 0, "il ne laisse pas de bien meilleures cartes de côté")


func test_build_deck_with_few_cards() -> void:
	var st := LeagueSim.new_state(["soldat", "archers", "titan"], cards)
	eq(LeagueSim.build_deck(st, {}, false, rng).size(), 3, "toutes les cartes possédées")


func test_build_deck_adapts_to_balance() -> void:
	var st := fresh()
	for i in 60:
		LeagueSim.win_game(st, cards, rng)
	var ids: Array = st["owned"].keys()
	ids.sort()
	var victim: String = ids[0]
	var mult := {victim: 0.2}
	var with_adapt := 0
	var without := 0
	for k in 200:
		if LeagueSim.build_deck(st, mult, true, rng).has(victim):
			with_adapt += 1
		if LeagueSim.build_deck(st, mult, false, rng).has(victim):
			without += 1
	check(with_adapt < without, "une carte très nerfée est moins jouée par l'IA qui s'adapte : %d contre %d" % [with_adapt, without])


func test_forms_of_only_unlocked_forms() -> void:
	var st := fresh()
	st["owned"]["soldat"]["evo"] = true
	var forms := LeagueSim.forms_of(st, ["soldat", "archers"], cards)
	eq(forms["soldat"], {"evo": true, "hero": false})
	eq(forms["archers"], {"evo": false, "hero": false})


func test_levels_of() -> void:
	var st := fresh()
	st["owned"]["soldat"]["level"] = 7
	var lv := LeagueSim.levels_of(st)
	eq(lv["soldat"], 7)
	eq(lv.size(), 8)
