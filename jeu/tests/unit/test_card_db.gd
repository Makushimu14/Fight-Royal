extends "res://tests/test_case.gd"
# Données des cartes : chaque fichier de data/cards doit être complet et cohérent.

const CardDB := preload("res://scripts/card_db.gd")
const Menu := preload("res://scripts/menu.gd")

const RARITIES := ["commune", "rare", "épique", "légendaire"]
const TYPES := ["troop", "building", "spell"]
const ICONS := ["", "sword", "bow", "crossbow", "club", "hammer", "shield", "dagger", "staff"]
const TROOP_HEROES := ["roots", "blizzard", "acid", "quake", "terror", "inferno", "impulse", "clone", "buff_allies", "summon", "snipe", "volley"]
const SPELL_HEROES := ["burst", "stasis", "fire_burst", "heal_burst"]
const SPELL_KINDS := ["chain_bolt", "time_zone", "fire_zone", "heal_zone", "blast", "meteor", "rage_zone", "pull_zone", "summon_zone", "shield_zone"]
const BUFF_STATUSES := ["shield", "guard", "haste", "rage"]
# Champs qu'une évolution peut ajouter en plus de ceux de la carte de base.
const EVOLUTION_NEW_FIELDS := ["puddle", "slow_splash", "regen_share", "aura_slow", "shield_regen", "death_zone", "revives", "revive_hp"]

var cards := {}


func before_each() -> void:
	cards = CardDB.load_all()


func test_cards_are_loaded() -> void:
	check(cards.size() >= 18, "au moins 18 cartes chargées (%d)" % cards.size())
	for id in ["soldat", "gardien_mousse", "colosse_rouille", "roi_fantome", "phare_sombre", "eclair_chaine", "vague_temporelle", "pantin_echo", "braisillon"]:
		check(cards.has(id), "carte présente : " + id)


func test_base_fields() -> void:
	for id in cards:
		var c: Dictionary = cards[id]
		check(String(c["name"]) != "", "nom : " + id)
		check(int(c["cost"]) >= 1 and int(c["cost"]) <= 10, "coût entre 1 et 10 : " + id)
		check(c["color"] is Color, "couleur : " + id)
		check(TYPES.has(c.get("type", "troop")), "type valide : " + id)
		check(RARITIES.has(c.get("rarity", "commune")), "rareté valide : " + id)
		check(ICONS.has(c.get("icon", "")), "icône connue : " + id)


func test_unit_fields() -> void:
	for id in cards:
		var c: Dictionary = cards[id]
		if c.get("type", "troop") == "spell":
			continue
		check(float(c["hp"]) > 0.0, "PV positifs : " + id)
		check(float(c["radius"]) > 0.0, "rayon positif : " + id)
		check(float(c["dmg"]) >= 0.0, "dégâts positifs ou nuls : " + id)
		check(float(c["atk_speed"]) > 0.0, "vitesse d'attaque : " + id)
		check(int(c["count"]) >= 1, "au moins une unité : " + id)
		check(["all", "towers"].has(c["targets"]), "cibles valides : " + id)
		if c.get("type", "troop") == "troop":
			check(float(c["speed"]) > 0.0, "une troupe se déplace : " + id)
			check(float(c["dmg"]) > 0.0, "une troupe fait des dégâts : " + id)
		else:
			check(float(c["speed"]) == 0.0, "un bâtiment ne bouge pas : " + id)
			check(float(c.get("lifetime", 0.0)) > 0.0, "un bâtiment a une durée de vie : " + id)


func test_spell_fields() -> void:
	for id in cards:
		var c: Dictionary = cards[id]
		if c.get("type", "troop") != "spell":
			continue
		check(float(c["area"]) > 0.0, "zone du sort : " + id)
		match c["spell_kind"]:
			"chain_bolt":
				check(int(c["bolt_targets"]) >= 1 and float(c["bolt_dmg"]) > 0.0 and float(c["bolt_reach"]) > 0.0, "paramètres de l'éclair : " + id)
			"time_zone":
				check(float(c["zone_radius"]) > 0.0 and float(c["zone_time"]) > 0.0 and float(c["zone_slow"]) < 1.0, "paramètres de la zone : " + id)
			"fire_zone":
				check(float(c["zone_radius"]) > 0.0 and float(c["zone_time"]) > 0.0 and float(c["zone_dps"]) > 0.0, "paramètres de la zone de feu : " + id)
			"pull_zone":
				check(float(c["zone_radius"]) > 0.0 and float(c["zone_time"]) > 0.0 and float(c["zone_pull"]) > 0.0, "paramètres de la tornade : " + id)
			"summon_zone":
				check(int(c["summon_count"]) >= 1 and c["summon_token"].has("hp"), "paramètres de l'invocation : " + id)
			"shield_zone":
				check(float(c["zone_radius"]) > 0.0 and float(c["zone_shield"]) > 0.0, "paramètres de l'égide : " + id)
			"meteor":
				check(float(c["meteor_radius"]) > 0.0 and float(c["meteor_dmg"]) > 0.0 and float(c["meteor_delay"]) > 0.0, "paramètres du météore : " + id)
			"rage_zone":
				check(float(c["zone_radius"]) > 0.0 and float(c["zone_time"]) > 0.0 and float(c["zone_rage"]) > 1.0 and float(c["zone_haste"]) > 1.0, "paramètres du cri : " + id)
			"blast":
				check(float(c["blast_radius"]) > 0.0 and float(c["blast_dmg"]) > 0.0 and float(c["blast_stun"]) >= 0.0, "paramètres du souffle : " + id)
			"heal_zone":
				check(float(c["zone_radius"]) > 0.0 and float(c["zone_time"]) > 0.0 and float(c["zone_hps"]) > 0.0, "paramètres de la zone de soin : " + id)
			_:
				check(false, "type de sort inconnu : " + id)
		check(SPELL_KINDS.has(c["spell_kind"]), "type de sort connu : " + id)


func test_every_card_has_evolution_and_hero() -> void:
	# Règle de conception : chaque carte a une évolution et un héros.
	for id in cards:
		check(cards[id].has("evolution"), "évolution : " + id)
		check(cards[id].has("hero"), "héros : " + id)


func test_evolutions_are_valid() -> void:
	for id in cards:
		var c: Dictionary = cards[id]
		if not c.has("evolution"):
			continue
		var evo: Dictionary = c["evolution"]
		check(int(evo.get("cycles", 0)) >= 1, "cycles de l'évolution : " + id)
		check(evo.size() >= 2, "l'évolution change quelque chose : " + id)
		for k in evo:
			if k != "cycles":
				check(c.has(k) or EVOLUTION_NEW_FIELDS.has(k), "champ d'évolution connu (%s) : %s" % [k, id])


func test_heroes_are_valid() -> void:
	for id in cards:
		var c: Dictionary = cards[id]
		if not c.has("hero"):
			continue
		var h: Dictionary = c["hero"]
		var spell: bool = c.get("type", "troop") == "spell"
		check((SPELL_HEROES if spell else TROOP_HEROES).has(h["ability"]), "capacité connue (%s) : %s" % [h["ability"], id])
		check(Menu.HERO_NAMES.has(h["ability"]) or String(h.get("name", "")) != "", "nom d'affichage de la capacité : " + id)
		match h["ability"]:
			"buff_allies":
				check(h.has("statuses") and not h["statuses"].is_empty(), "statuts à appliquer : " + id)
				for st in h["statuses"]:
					check(BUFF_STATUSES.has(st[0]) and float(st[2]) > 0.0, "statut valide %s : %s" % [str(st), id])
			"summon":
				check(int(h["count"]) >= 1 and h.has("token"), "invocation : " + id)
				for k in ["name", "hp", "dmg", "range", "speed", "atk_speed", "count", "radius", "targets", "color"]:
					check(h["token"].has(k), "champ %s du jeton invoqué : %s" % [k, id])
			"snipe", "volley":
				check(float(h["dmg"]) > 0.0, "dégâts de la capacité : " + id)
		check(int(h["cost"]) >= 1, "coût de la capacité : " + id)
		check(float(h["radius"]) > 0.0, "rayon de la capacité : " + id)
		if spell:
			check(float(h["mark_time"]) > 0.0, "durée de la zone cliquable : " + id)
		else:
			check(float(h["cooldown"]) > 0.0, "recharge de la capacité : " + id)


func test_death_tokens_are_valid() -> void:
	for id in cards:
		var c: Dictionary = cards[id]
		if not c.has("death_token"):
			continue
		var t: Dictionary = c["death_token"]
		check(t["color"] is Color, "couleur du jeton : " + id)
		for k in ["name", "hp", "dmg", "range", "speed", "atk_speed", "count", "radius", "targets"]:
			check(t.has(k), "champ %s du jeton : %s" % [k, id])
		check(int(c.get("death_count", 0)) >= 1, "nombre de jetons : " + id)


func test_balance_sanity() -> void:
	# Garde-fous contre les fautes de frappe : aucune valeur absurde.
	for id in cards:
		var c: Dictionary = cards[id]
		if c.get("type", "troop") == "spell":
			continue
		check(float(c["hp"]) < 10000.0, "PV raisonnables : " + id)
		check(float(c["dmg"]) < 1000.0, "dégâts raisonnables : " + id)
		check(float(c["speed"]) < 200.0, "vitesse raisonnable : " + id)
