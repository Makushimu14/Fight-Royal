extends Node2D
# Arène : règles du match, élixir, decks, IA adverse de test, entrées souris.
# Joueur (équipe 0) à gauche, ennemi (équipe 1) à droite.

const CardDB := preload("res://scripts/card_db.gd")
const UnitScript := preload("res://scripts/unit.gd")
const TowerScript := preload("res://scripts/tower.gd")
const HudScript := preload("res://scripts/hud.gd")
const PauseScript := preload("res://scripts/pause_menu.gd")
const SpellFxScript := preload("res://scripts/spell_fx.gd")
const AiBrain := preload("res://scripts/ai_brain.gd")
const HeroBrain := preload("res://scripts/hero_brain.gd")
const ZoneScript := preload("res://scripts/zone.gd")
const FxScript := preload("res://scripts/fx.gd")
const Opponents := preload("res://scripts/opponents.gd")
const AiDecks := preload("res://scripts/ai_decks.gd")
const TutorialScript := preload("res://scripts/tutorial.gd")
const MatchLog := preload("res://scripts/match_log.gd")
const Lib := preload("res://scripts/draw_lib.gd")
const Art := preload("res://scripts/art.gd")

const ARENA := Rect2(100, 40, 1080, 520)
const CX := 640.0
const BAND := 30.0
const BRIDGES := [170.0, 410.0]
const AGGRO := 170.0
const MATCH_TIME := 180.0
const OT_TIME := 60.0
const ELIXIR_BASE := 2.8
# Comme dans Clash Royale, les sorts (et leurs capacités de héros) abîment beaucoup moins les tours que les troupes.
const SPELL_TOWER_DAMAGE := 0.35
# Un sort trop efficace contre les tours a sa propre part, plus basse, dans sa fiche (champ « tower_share »).

var cards := {}
var dmg_mult := {}  # multiplicateur de dégâts par carte (équilibrage de saison), 1.0 par défaut
var forms := [{}, {}]  # par équipe : id -> {"evo": bool, "hero": bool}
var evo_prog := [{}, {}]  # par équipe : id -> déploiements normaux depuis la dernière évolution
var zones: Array = []
var last_troop := ["", ""]
var stat_hero := 0
var stat_evo := 0
var stat_revive := 0
var stat_token := 0
var units: Array = []
var towers: Array = []
var elixir := [5.0, 5.0]
var hands := [[], []]
var queues := [[], []]
var selected := -1
var dragging := false
var time_left := MATCH_TIME
var overtime := false
var state := "playing"
var result_text := ""
var result_sub := ""
var reward_text := ""
var ai_t := [2.0, 3.0]
var ai_gap := [2.0, 5.0]  # délai entre deux actions de l'IA au hasard
var ai_profiles: Array = [AiBrain.PRESETS["facile"], AiBrain.PRESETS["facile"]]  # façon de jouer de chaque camp
var ai_form_chance := 0.6  # chance qu'une carte de l'IA soit en évolution ou en héros
var ranked := false
var opponent := {}
var levels := [{}, {}]  # par équipe : id -> niveau de la carte
var _cards_at_level := {}  # cartes mises à leur niveau (voir card_for)
var king_levels := [1, 1]
var hud
var pause_menu
var tutorial  # match guidé (voir tutorial.gd), null en dehors du tutoriel
var spell_animations: Array = []
# Mode simulation (banc d'équilibrage) : à renseigner AVANT d'ajouter la scène à l'arbre.
# {"decks": [[8 ids], [8 ids]], "level": 1, "forms": false, "seed": n, "gap": [min, max]}
# Les deux camps sont joués par la même IA, sans affichage, sons ni effets ; on avance le match avec run_sim().
var sim_config: Dictionary = {}
var sim := false
var sim_plays: Array = [{}, {}]  # nombre de fois où chaque camp a joué chaque carte (simulation et journal)
var training_difficulty := 1  # difficulté du match en cours (0 à 2)
var winner := -2  # -2 : match en cours ; 0 ou 1 : camp vainqueur ; -1 : égalité
var ai_push: Array = [{}, {}]  # IA : vague d'attaque en cours {"lane", "until"}
var ai_waiting: Array = [{}, {}]  # IA : instant du match depuis lequel chaque carte attend dans la main
var fx
var autotest := false
var shot_path := ""
var shot_done := false
var shot_time := 50.0
var elapsed := 0.0


func _ready() -> void:
	if not sim_config.is_empty():
		_ready_sim()
		return
	randomize()
	var args := OS.get_cmdline_user_args()
	autotest = "--autotest" in args
	for a in args:
		if a.begins_with("--shot="):
			shot_path = a.substr(7)
		if a.begins_with("--shotat="):
			shot_time = float(a.substr(9))
	if autotest:
		Engine.time_scale = 8.0
	cards = CardDB.load_all()
	Sfx.play_music("battle")
	var guided: bool = (Profile.match_mode == "tutorial" or "--tutorial" in args) and not autotest  # --tutorial : aide de test
	var diff: int = 1 if autotest else (0 if guided else Profile.match_difficulty)
	training_difficulty = diff
	king_levels[0] = 1 if autotest or guided else Profile.king_level
	king_levels[1] = 1 if guided else maxi(1, int(king_levels[0]) + [-2, 0, 2][diff])
	var gaps := [[4.0, 8.0], [2.0, 5.0], [1.3, 3.0]]
	ai_gap = gaps[diff]
	var level_name: String = ["facile", "normale", "difficile"][diff]
	ai_profiles = [AiBrain.PRESETS[level_name], AiBrain.PRESETS[level_name]]
	ranked = Profile.match_mode == "ranked" and not autotest
	if ranked:
		# Mode compétitif : l'adversaire est un joueur fictif d'Elo proche, sa force dépend de son Elo.
		if Profile.opponent.is_empty():
			Profile.opponent = Profile.pick_opponent()
		opponent = Profile.opponent
		king_levels[1] = int(opponent["level"])
		ai_gap = opponent["gap"]
		ai_profiles[1] = AiBrain.for_strength(Opponents.strength(int(opponent["elo"])))
		ai_form_chance = float(opponent["form_chance"])
	dmg_mult = {} if guided else Profile.dmg_mult
	_build_towers()
	for t in 2:
		var deck: Array
		if guided:
			# Tutoriel : les mêmes cartes de départ des deux côtés, au niveau 1, dans un ordre fixe.
			deck = TutorialScript.DECK.duplicate()
			for id in deck:
				forms[t][id] = {"evo": false, "hero": t == 0 and id == TutorialScript.HERO_CARD}
				levels[t][id] = 1
				evo_prog[t][id] = 0
		elif t == 1 and ranked and opponent.has("deck") and opponent.has("levels"):
			# Adversaire de la ligue : son deck, les niveaux de ses cartes et ses formes viennent de sa propre collection.
			deck = (opponent["deck"] as Array).duplicate()
			deck.shuffle()
			for id in deck:
				var f: Dictionary = opponent["forms"].get(id, {})
				forms[1][id] = {"evo": bool(f.get("evo", false)), "hero": bool(f.get("hero", false))}
				levels[1][id] = int(opponent["levels"].get(id, 1))
				evo_prog[1][id] = 0
		elif t == 0 and not autotest and Profile.deck.size() == Profile.DECK_SIZE:
			deck = Profile.deck.duplicate()
			deck.shuffle()
			for id in deck:
				forms[0][id] = {"evo": Profile.form_on(id, "evo"), "hero": Profile.form_on(id, "hero")}
				levels[0][id] = Profile.level_of(id)
				evo_prog[0][id] = 0
		else:
			var built := {}  # deck et formes choisis par le constructeur, si l'IA en utilise un
			var ids: Array = cards.keys()
			if t == 1:
				# L'IA normale et difficile joue plus souvent les cartes dont les dégâts ont été augmentés.
				var adapt: bool = (int(opponent["elo"]) >= Opponents.ADAPT_MIN_ELO) if ranked else diff >= 1
				# Facile : tirage au hasard. Sinon, le constructeur de decks (voir ai_decks.gd).
				var kind := level_name
				if ranked:
					kind = "difficile" if int(opponent["elo"]) >= AiDecks.COMPETITIVE_MIN_ELO else "facile"
				built = AiDecks.for_training(kind, cards, king_levels[1], ai_form_chance, dmg_mult, adapt, Profile.rng)
				if built.is_empty():
					deck = Opponents.pick_deck(ids, dmg_mult, adapt, Profile.rng)
				else:
					deck = built["deck"]
			else:
				ids.shuffle()
				# Sans profil (tests automatiques), les cartes à évolution/héros sont dans le deck du joueur.
				ids.sort_custom(func(a, b): return cards[a].has("hero") and not cards[b].has("hero"))
				deck = ids.slice(0, 8)
			deck.shuffle()
			for id in deck:
				if built.is_empty():
					forms[t][id] = {"evo": randf() < ai_form_chance, "hero": randf() < ai_form_chance}
				else:
					forms[t][id] = built["forms"][id]
				levels[t][id] = king_levels[t]
				evo_prog[t][id] = 0
		hands[t] = deck.slice(0, 4)
		queues[t] = deck.slice(4, 8)
	fx = FxScript.new()
	fx.z_index = 50
	add_child(fx)
	# Aide de test : --spawn=id1,id2 pose ces cartes pour les deux camps (captures d'écran)
	for a in args:
		if a.begins_with("--spawn="):
			var y := 130.0
			for sid in a.substr(8).split(","):
				if cards.has(sid):
					# camp bleu : évolution + héros ; camp rouge : héros seul
					forms[0][sid] = {"evo": true, "hero": true}
					evo_prog[0][sid] = 1
					forms[1][sid] = {"evo": false, "hero": true}
					spawn(0, sid, Vector2(330.0, y))
					spawn(1, sid, Vector2(950.0, y))
					y += 90.0
	hud = HudScript.new()
	hud.main = self
	hud.z_index = 100
	add_child(hud)
	if guided:
		tutorial = TutorialScript.new()
		tutorial.main = self
		add_child(tutorial)
		for a in args:  # aide de test : --tutostep=n ouvre cette étape (captures d'écran)
			if a.begins_with("--tutostep="):
				tutorial.go_to.call_deferred(int(a.substr(11)))
	if not autotest:
		pause_menu = PauseScript.new()
		pause_menu.main = self
		add_child(pause_menu)
		if "--paused" in args:  # aide de test : capture d'écran du menu pause
			pause_game.call_deferred()


func _ready_sim() -> void:
	sim = true
	seed(int(sim_config.get("seed", 1)))
	set_physics_process(false)
	set_process(false)
	set_process_input(false)
	if cards.is_empty():
		cards = CardDB.load_all()
	var level := int(sim_config.get("level", 1))
	king_levels[0] = level
	king_levels[1] = level
	ai_gap = sim_config.get("gap", [2.0, 5.0])
	var names: Array = sim_config.get("ai", ["facile", "facile"])
	ai_profiles = [AiBrain.profile_of(names[0]), AiBrain.profile_of(names[1])]
	ranked = false
	dmg_mult = {}
	_build_towers()
	# Réglages carte par carte, un dictionnaire par camp : « card_levels » {id: niveau} et « card_forms » {id: {evo, hero}}.
	var card_levels: Array = sim_config.get("card_levels", [{}, {}])
	var card_forms: Array = sim_config.get("card_forms", [{}, {}])
	for t in 2:
		var deck: Array = (sim_config["decks"][t] as Array).duplicate()
		deck.shuffle()
		for id in deck:
			# « forms » : false (formes normales), "evo", "hero", ou true (les deux à la fois)
			var mode := str(sim_config.get("forms", false))
			var own: Dictionary = card_forms[t].get(id, {"evo": mode in ["true", "evo"], "hero": mode in ["true", "hero"]})
			forms[t][id] = {"evo": bool(own.get("evo", false)), "hero": bool(own.get("hero", false))}
			levels[t][id] = int(card_levels[t].get(id, level))
			evo_prog[t][id] = 0
		hands[t] = deck.slice(0, 4)
		queues[t] = deck.slice(4, 8)
	fx = FxScript.new()
	fx.muted = true
	add_child(fx)


# Joue le match jusqu'au bout et renvoie son résultat.
func run_sim(step: float = 1.0 / 15.0) -> Dictionary:
	var guard := 0
	while state == "playing" and guard < 20000:
		_physics_process(step)
		guard += 1
	var tower_hp := [0.0, 0.0]
	for t in 2:
		var left := 0.0
		var full := 0.0
		for tw in towers:
			if tw.team == t:
				left += maxf(0.0, tw.hp)
				full += tw.max_hp
		tower_hp[t] = snappedf(left / maxf(full, 1.0), 0.001)
	return {"winner": winner, "crowns": [crowns(0), crowns(1)], "tower_hp": tower_hp, "duration": snappedf(elapsed, 0.1), "plays": sim_plays.duplicate(true)}


func _build_towers() -> void:
	var defs := [["king", 150.0, 290.0], ["princess", 260.0, 170.0], ["princess", 260.0, 410.0]]
	for t in 2:
		for def in defs:
			var tw = TowerScript.new()
			var x: float = def[1] if t == 0 else 1280.0 - def[1]
			tw.position = Vector2(x, def[2])
			tw.setup(t, def[0], self, int(king_levels[t]))
			add_child(tw)
			towers.append(tw)


# ---------- Géométrie ----------

func card_rect(i: int) -> Rect2:
	return Rect2(330 + i * 118, 572, 108, 118)


func waypoint(p: Vector2, dest: Vector2) -> Vector2:
	var side := signf(p.x - CX)
	var dside := signf(dest.x - CX)
	if absf(dest.x - CX) <= BAND:
		dside = 0.0
	if absf(p.x - CX) <= BAND:
		side = 0.0
	var by: float = BRIDGES[0] if absf(p.y - BRIDGES[0]) <= absf(p.y - BRIDGES[1]) else BRIDGES[1]
	if side == 0.0:
		if dside == 0.0:
			return dest
		return Vector2(CX + dside * (BAND + 25.0), by)
	if dside != 0.0 and dside != side:
		return Vector2(CX + side * (BAND - 8.0), by)
	return dest


# ---------- Cibles ----------

func nearest_enemy_unit(team: int, pos: Vector2, rng: float):
	var best = null
	var bd := INF
	for u in units:
		if u.team == team or u.hp <= 0.0 or u.stealthed:
			continue
		var dd: float = pos.distance_to(u.position) - u.radius_hit()
		if dd <= rng and dd < bd:
			bd = dd
			best = u
	return best


func find_target(u):
	var best = null
	var bd := INF
	for o in units:
		if o.team != u.team and o.hp > 0.0 and o.d.has("taunt"):
			var dt: float = u.position.distance_to(o.position)
			if dt <= float(o.d["taunt"]) and dt < bd:
				bd = dt
				best = o
	if best != null:
		return best
	bd = INF
	if u.d["targets"] == "all":
		# Une troupe à longue portée voit au moins aussi loin qu'elle tire (sinon elle ignore des ennemis qu'elle pourrait frapper).
		var aggro := maxf(AGGRO, float(u.d["range"]) + float(u.d["radius"]))
		for o in units:
			if o.team == u.team or o.hp <= 0.0 or o.stealthed:
				continue
			# distance jusqu'au bord de l'ennemi : c'est le plus proche à l'écran
			var dd: float = u.position.distance_to(o.position) - o.radius_hit()
			if dd <= aggro and dd < bd:
				bd = dd
				best = o
		if best != null:
			return best
	bd = INF
	for t in towers:
		if t.team == u.team or t.hp <= 0.0:
			continue
		var dd: float = u.position.distance_to(t.position)
		if dd < bd:
			bd = dd
			best = t
	return best


# ---------- Cartes ----------

func spawn(team: int, id: String, pos: Vector2) -> void:
	var data: Dictionary = cards[id].duplicate(true)
	var lvl_mult := Profile.stat_mult(int(levels[team].get(id, 1)))
	var balance := float(dmg_mult.get(id, 1.0))
	var f: Dictionary = forms[team].get(id, {})
	if f.get("evo", false) and data.has("evolution"):
		if evo_ready(team, id):
			evo_prog[team][id] = 0
			apply_evolution(data)
			stat_evo += 1
			Sfx.play("evo")
		else:
			evo_prog[team][id] = int(evo_prog[team].get(id, 0)) + 1
	# la mise au niveau vient après l'évolution : les valeurs qu'elle remplace montent elles aussi
	scale_base(data, lvl_mult, balance)
	_scale_extras(data, lvl_mult, balance)
	if f.get("hero", false) and data.has("hero"):
		data["hero_ability"] = data["hero"]
	var kind: String = data.get("type", "troop")
	if kind == "spell":
		cast_spell(team, data, pos)
		return
	if data.has("echo_frac"):
		data = _echo_data(team, data, lvl_mult, balance)
	elif kind == "troop":
		last_troop[team] = id
	data["level"] = int(levels[team].get(id, 1))  # affiché à côté de la barre de vie
	if not data.has("art_id"):
		data["art_id"] = id  # illustration à utiliser (celle de la carte copiée pour le Pantin Écho)
	Sfx.play("deploy")
	var n: int = data["count"]
	for i in n:
		var u = UnitScript.new()
		var off := Vector2.ZERO
		if n > 1:
			var a := TAU * float(i) / float(n)
			off = Vector2(cos(a), sin(a)) * 16.0
		u.position = pos + off
		u.setup(team, data, self)
		add_child(u)
		units.append(u)
		fx.burst(u.position, Color(0.8, 0.72, 0.6), 4, 26.0, 0.35)
	if data.has("deploy_blast"):
		_deploy_blast(team, pos, data["deploy_blast"])


# Remplace les valeurs de la fiche par celles de l'évolution.
static func apply_evolution(data: Dictionary) -> void:
	var evo: Dictionary = data["evolution"]
	for k in evo:
		if k != "cycles":
			data[k] = evo[k].duplicate(true) if evo[k] is Dictionary else evo[k]
	data["evolved"] = true


# Valeurs d'une carte à un niveau donné, telles qu'elles sont jouées (le menu des decks les affiche avec le même calcul).
static func scale_card(card: Dictionary, lvl_mult: float, balance: float) -> Dictionary:
	var data: Dictionary = card.duplicate(true)
	scale_base(data, lvl_mult, balance)
	_scale_extras(data, lvl_mult, balance)
	return data


# Valeurs principales : elles montent avec le niveau ; les dégâts et soins suivent aussi l'équilibrage de la saison.
static func scale_base(data: Dictionary, lvl_mult: float, balance: float) -> void:
	if data.has("hp"):
		data["hp"] = float(data["hp"]) * lvl_mult
	for k in ["dmg", "bolt_dmg", "zone_dps", "zone_hps", "blast_dmg", "meteor_dmg"]:
		if data.has(k):
			data[k] = float(data[k]) * lvl_mult * balance


# Après une éventuelle évolution (elle remplace des valeurs) : effets annexes, créatures invoquées, boucliers et régénération.
# Comme les points de vie, les protections suivent le niveau mais pas l'équilibrage de la saison.
static func _scale_extras(data: Dictionary, lvl_mult: float, balance: float) -> void:
	scale_effects(data, lvl_mult, balance)
	for k in ["shield", "regen", "zone_shield"]:
		if data.has(k):
			data[k] = float(data[k]) * lvl_mult
	if data.has("hero"):
		data["hero"] = _scaled_hero(data["hero"], lvl_mult, balance)


# La capacité de héros suit le niveau de sa carte : dégâts (et équilibrage de la saison), soins, boucliers donnés et
# troupes appelées. Les durées, rayons, bonus en proportion et coûts ne changent pas.
static func _scaled_hero(hero: Dictionary, lvl_mult: float, balance: float) -> Dictionary:
	var out: Dictionary = hero.duplicate(true)
	for k in ["dmg", "dps"]:
		if out.has(k):
			out[k] = float(out[k]) * lvl_mult * balance
	if out.has("heal"):
		out["heal"] = float(out["heal"]) * lvl_mult
	for status in out.get("statuses", []):
		if String(status[0]) == "shield":  # la troisième valeur est le bouclier donné ; pour les autres, une proportion
			status[2] = float(status[2]) * lvl_mult
	if out.has("token"):
		var token: Dictionary = out["token"]
		token["hp"] = float(token["hp"]) * lvl_mult
		token["dmg"] = float(token["dmg"]) * lvl_mult * balance
		scale_effects(token, lvl_mult, balance)
	return out


# Les dégâts et soins annexes d'une carte (explosions, traînées, auras, épines, créatures invoquées) montent avec son niveau,
# comme ses points de vie et ses dégâts. Les dégâts suivent aussi l'équilibrage de la saison.
static func scale_effects(data: Dictionary, lvl_mult: float, balance: float) -> void:
	for pair in [["death_blast", "dmg"], ["deploy_blast", "dmg"], ["aura_dps", "dps"], ["trail", "dps"], ["puddle", "dps"], ["thorns", "dmg"], ["heal_aura", "hps"]]:
		if data.has(pair[0]):
			var effect: Dictionary = data[pair[0]].duplicate()
			effect[pair[1]] = float(effect[pair[1]]) * lvl_mult * (1.0 if pair[1] == "hps" else balance)
			data[pair[0]] = effect
	for key in ["death_token", "spawn_token", "summon_token"]:
		if data.has(key):
			var token: Dictionary = data[key].duplicate(true)
			token["hp"] = float(token["hp"]) * lvl_mult
			token["dmg"] = float(token["dmg"]) * lvl_mult * balance
			scale_effects(token, lvl_mult, balance)
			data[key] = token


func _deploy_blast(team: int, pos: Vector2, blast: Dictionary) -> void:
	var r := float(blast["radius"])
	damage_area(team, pos, r, float(blast["dmg"]))
	if float(blast.get("stun", 0.0)) > 0.0:
		status_area(team, pos, r, "stun", float(blast["stun"]), 1.0)
	fx.ring(pos, r, Color(1.0, 0.8, 0.4), 0.4)
	fx.burst(pos, Color(0.75, 0.65, 0.5), 14, 90.0, 0.5)


func spawn_token(team: int, token: Dictionary, pos: Vector2, lvl: int = 0) -> void:
	var u = UnitScript.new()
	u.position = pos
	var data: Dictionary = token.duplicate(true)
	if lvl > 0:
		data["level"] = lvl  # niveau affiché : celui de la carte qui a produit le jeton
	u.setup(team, data, self)
	add_child(u)
	units.append(u)


func evo_ready(team: int, id: String) -> bool:
	var f: Dictionary = forms[team].get(id, {})
	if not f.get("evo", false) or not cards[id].has("evolution"):
		return false
	var need := int(cards[id]["evolution"].get("cycles", 1))
	return int(evo_prog[team].get(id, 0)) >= need


# `tower_factor` : part des dégâts que subissent les tours (SPELL_TOWER_DAMAGE pour les sorts).
func damage_area(team: int, pos: Vector2, radius: float, dmg: float, tower_factor: float = 1.0) -> void:
	for u in units:
		if u.team != team and u.hp > 0.0 and pos.distance_to(u.position) - u.radius_hit() <= radius:
			u.take_damage(dmg)
	for t in towers:
		if t.team != team and t.hp > 0.0 and pos.distance_to(t.position) - t.radius_hit() <= radius:
			t.take_damage(dmg * tower_factor)


func status_area(team: int, pos: Vector2, radius: float, kind: String, dur: float, val: float) -> void:
	for u in units:
		if u.team != team and u.hp > 0.0 and pos.distance_to(u.position) - u.radius_hit() <= radius:
			u.apply_status(kind, dur, val)
	if kind == "stun":  # une paralysie atteint aussi les tours
		for t in towers:
			if t.team != team and t.hp > 0.0 and pos.distance_to(t.position) - t.radius_hit() <= radius:
				t.apply_status(kind, dur, val)


func ally_status_area(team: int, pos: Vector2, radius: float, kind: String, dur: float, val: float) -> void:
	for u in units:
		if u.team == team and u.hp > 0.0 and pos.distance_to(u.position) - u.radius_hit() <= radius:
			u.apply_status(kind, dur, val)


func heal_area(team: int, pos: Vector2, radius: float, amount: float) -> void:
	for u in units:
		if u.team == team and u.hp > 0.0 and u.hp < u.max_hp and pos.distance_to(u.position) <= radius:
			u.hp = minf(u.max_hp, u.hp + amount)


func add_zone(team: int, pos: Vector2, radius: float, dur: float, dps: float, col: Color):
	var z = ZoneScript.new()
	z.setup(team, pos, radius, dur, dps, col, self)
	add_child(z)
	zones.append(z)
	return z


func _echo_data(team: int, data: Dictionary, lvl_mult: float = 1.0, balance: float = 1.0) -> Dictionary:
	var last: String = last_troop[team]
	if last == "" or not cards.has(last):
		return data
	var frac := float(data["echo_frac"])
	var src: Dictionary = scale_card(cards[last], lvl_mult, balance)  # copiée au niveau du Pantin
	src["hp"] = float(src["hp"]) * frac
	src["dmg"] = float(src["dmg"]) * frac
	src["name"] = Lang.mark("Écho")
	src["art_id"] = last
	if data.has("hero_ability"):
		src["hero_ability"] = data["hero_ability"]
	if data.get("evolved", false):
		src["evolved"] = true
	return src


# La carte telle que `team` la joue : à son niveau, équilibrage de la saison compris. L'IA juge ses cartes avec ces valeurs.
func card_for(team: int, id: String) -> Dictionary:
	var level := int(levels[team].get(id, 1))
	var balance := float(dmg_mult.get(id, 1.0))
	var evolved := evo_ready(team, id)  # la prochaine pose sera évoluée : l'IA lit ces valeurs-là
	var key := "%d/%s/%d/%f/%s" % [team, id, level, balance, str(evolved)]
	if not _cards_at_level.has(key):
		var source: Dictionary = cards[id].duplicate(true)
		if evolved:
			apply_evolution(source)
		_cards_at_level[key] = scale_card(source, Profile.stat_mult(level), balance)
	return _cards_at_level[key]


# Puissance d'un camp d'après son niveau de roi : les seuils de l'IA (« beaucoup de points de vie ») la suivent.
func ref_mult(team: int) -> float:
	return Profile.stat_mult(int(king_levels[team]))


static func tower_share(data: Dictionary) -> float:
	return float(data.get("tower_share", SPELL_TOWER_DAMAGE))


func cast_spell(team: int, data: Dictionary, pos: Vector2) -> void:
	Sfx.play("bolt" if data["spell_kind"] == "chain_bolt" else "spell")
	var shown_points: Array = []  # positions que l'animation doit montrer (éclairs, boucliers)
	var zones_before := zones.size()
	var share := tower_share(data)
	match data["spell_kind"]:
		"chain_bolt":
			shown_points = _chain_bolt(team, pos, int(data["bolt_targets"]), float(data["bolt_dmg"]), float(data["bolt_reach"]), share)
		"fire_zone":
			var col := Color(data["color"], 0.35)
			var fz = add_zone(team, pos, float(data["zone_radius"]), float(data["zone_time"]), float(data["zone_dps"]), col)
			fz.tower_factor = share
			if data.has("zone_slow"):
				fz.slow = float(data["zone_slow"])
		"blast":
			damage_area(team, pos, float(data["blast_radius"]), float(data["blast_dmg"]), share)
			status_area(team, pos, float(data["blast_radius"]), "stun", float(data["blast_stun"]), 1.0)
			fx.burst(pos, Color(1.0, 0.95, 0.5), 18, 90.0, 0.5)
			fx.ring(pos, float(data["blast_radius"]), Color(1.0, 0.9, 0.4), 0.45)
		"time_zone":
			var z = add_zone(team, pos, float(data["zone_radius"]), float(data["zone_time"]), float(data.get("zone_dps", 0.0)), Color(0.55, 0.45, 0.95, 0.3))
			z.slow = float(data["zone_slow"])
			z.tower_factor = share
		"pull_zone":
			var pz = add_zone(team, pos, float(data["zone_radius"]), float(data["zone_time"]), float(data["zone_dps"]), Color(0.7, 0.85, 0.95, 0.3))
			pz.pull = float(data["zone_pull"])
			pz.tower_factor = share
		"summon_zone":
			var count := int(data["summon_count"])
			for i in count:
				var ang := TAU * float(i) / float(count)
				var where := (pos + Vector2(cos(ang), sin(ang)) * float(data["area"]) * 0.45).clamp(ARENA.position + Vector2(10, 10), ARENA.end - Vector2(10, 10))
				spawn_token(team, data["summon_token"], where, int(levels[team].get(String(data.get("id", "")), 1)))
		"shield_zone":
			for u in units:
				if u.team == team and u.hp > 0.0 and not u.is_building and pos.distance_to(u.position) - u.radius_hit() <= float(data["zone_radius"]):
					u.add_shield(float(data["zone_shield"]))
					shown_points.append(u.position)
			damage_area(team, pos, float(data["zone_radius"]), float(data.get("blast_dmg", 0.0)), share)  # onde au lancement
			fx.ring(pos, float(data["zone_radius"]), Color(0.75, 0.9, 1.0), 0.6)
		"meteor":
			var mz = add_zone(team, pos, float(data["meteor_radius"]), float(data["meteor_delay"]), 0.0, Color(1.0, 0.45, 0.1, 0.25))
			mz.tower_factor = share
			mz.impact = {"dmg": float(data["meteor_dmg"]), "stun": float(data.get("meteor_stun", 0.0))}
		"rage_zone":
			var rz = add_zone(team, pos, float(data["zone_radius"]), float(data["zone_time"]), float(data.get("zone_dps", 0.0)), Color(0.95, 0.25, 0.35, 0.25))
			rz.tower_factor = share
			rz.rage = float(data["zone_rage"])
			rz.haste = float(data["zone_haste"])
		"heal_zone":
			var hz = add_zone(team, pos, float(data["zone_radius"]), float(data["zone_time"]), float(data.get("zone_dps", 0.0)), Color(0.35, 0.9, 0.5, 0.3))
			hz.tower_factor = share
			hz.hps = float(data["zone_hps"])
	# la zone au sol reste visible, mais discrète : ce sont les objets de l'animation qu'on regarde
	for i in range(zones_before, zones.size()):
		zones[i].col.a *= 0.45
	_animate_spell(data, pos, shown_points)
	if data.has("hero_ability"):
		var h: Dictionary = data["hero_ability"]
		var m = add_zone(team, pos, 45.0, float(h["mark_time"]), 0.0, Color(1.0, 0.85, 0.2, 0.12))
		m.click = h
		m.tower_factor = share  # la capacité de héros suit la part du sort
	fx.ring(pos, float(data.get("area", 100.0)), Color(data["color"]).lightened(0.2), 0.4)


# Lance l'animation du sort (purement visuelle).
func _animate_spell(data: Dictionary, pos: Vector2, shown_points: Array):
	if sim:
		return null
	var anim = SpellFxScript.new()
	var r := float(data.get("zone_radius", data.get("blast_radius", data.get("meteor_radius", data.get("area", 100.0)))))
	anim.setup(String(data.get("id", "")), pos, r, SpellFxScript.duration_for(data), float(data.get("meteor_delay", 0.0)), shown_points, self)
	add_child(anim)
	spell_animations.append(anim)
	spell_animations = spell_animations.filter(func(a): return is_instance_valid(a) and not a.is_queued_for_deletion())
	return anim


# Renvoie les positions frappées, dans l'ordre.
func _chain_bolt(team: int, pos: Vector2, n: int, dmg: float, reach: float, share: float = SPELL_TOWER_DAMAGE) -> Array:
	var struck: Array = []
	var hit: Array = []
	var cur := pos
	var dd := dmg
	for i in n:
		var best = null
		var bd := INF
		var lim := reach * 1.4 if i == 0 else reach
		for e in units + towers:
			if e.team == team or e.hp <= 0.0 or hit.has(e):
				continue
			var dist: float = cur.distance_to(e.position)
			if dist <= lim and dist < bd:
				bd = dist
				best = e
		if best == null:
			break
		var dealt := dd * (share if towers.has(best) else 1.0)
		best.take_damage(dealt)
		if best.has_method("reset_aggro"):
			best.reset_aggro()  # l'éclair fait changer la cible des troupes touchées
		fx.text(best.position, str(int(dealt)), Color(1, 0.95, 0.4))
		hit.append(best)
		struck.append(best.position)
		cur = best.position
		dd *= 0.85
	return struck


func _trigger_mark(z) -> void:  # les zones cliquables viennent toutes d'un sort
	var c: Dictionary = z.click
	var r := float(c["radius"])
	match c["ability"]:
		"burst":
			damage_area(z.team, z.position, r, float(c["dmg"]), z.tower_factor)
			status_area(z.team, z.position, r, "stun", float(c["time"]), 1.0)
			fx.bolt(z.position + Vector2(0, -150), z.position)
			fx.ring(z.position, r, Color(1, 0.9, 0.3), 0.5)
		"heal_burst":
			heal_area(z.team, z.position, r, float(c["heal"]))
			fx.ring(z.position, r, Color(0.4, 1.0, 0.6), 0.6)
			fx.burst(z.position, Color(0.5, 1.0, 0.65), 12, 50.0, 0.7)
		"stasis":
			status_area(z.team, z.position, r, "stun", float(c["time"]), 1.0)
			fx.ring(z.position, r, Color(0.7, 0.6, 1.0), 0.6)
		"fire_burst":
			damage_area(z.team, z.position, r, float(c["dmg"]), z.tower_factor)
			fx.ring(z.position, r, Color(1.0, 0.5, 0.15), 0.5)
			add_zone(z.team, z.position, r, 0.5, 0.0, Color(1.0, 0.45, 0.1, 0.4))
	z.time_left = 0.0


func activate_hero(u) -> void:
	Sfx.play("hero")
	stat_hero += 1
	var h: Dictionary = u.d["hero_ability"]
	var r := float(h["radius"])
	match h["ability"]:
		"roots":
			status_area(u.team, u.position, r, "root", float(h["time"]), 1.0)
			add_zone(u.team, u.position, r, 0.6, 0.0, Color(0.35, 0.6, 0.2, 0.4))
		"blizzard":
			status_area(u.team, u.position, r, "stun", float(h["time"]), 1.0)
			add_zone(u.team, u.position, r, 0.8, 0.0, Color(0.6, 0.9, 1.0, 0.4))
		"inferno":
			add_zone(u.team, u.position, r, float(h["time"]), float(h["dps"]), Color(1.0, 0.45, 0.1, 0.4))
		"impulse":
			for o in units:
				if o.team != u.team and o.hp > 0.0 and not o.is_building and u.position.distance_to(o.position) <= r:
					var dir: Vector2 = (o.position - u.position).normalized()
					if h.has("dmg"):
						o.take_damage(float(h["dmg"]))  # la tornade blesse aussi (facultatif)
					o.position = (o.position + dir * float(h["push"])).clamp(ARENA.position + Vector2(10, 10), ARENA.end - Vector2(10, 10))
			fx.ring(u.position, r, Color(0.7, 0.5, 1.0), 0.5)
		"clone":
			var cd: Dictionary = u.d.duplicate(true)
			cd.erase("hero_ability")
			cd["expire"] = float(h["time"])
			cd["hp"] = u.max_hp * 0.5
			cd["name"] = Lang.mark("Clone")
			spawn_token(u.team, cd, u.position + Vector2(0, 26))
		"buff_allies":
			# Applique une liste de statuts [type, durée, valeur] aux alliés proches (y compris le héros).
			for st in h["statuses"]:
				ally_status_area(u.team, u.position, r, String(st[0]), float(st[1]), float(st[2]))
			fx.ring(u.position, maxf(r, 30.0), Color(0.5, 0.9, 1.0), 0.5)
		"summon":
			var n := int(h["count"])
			for i in n:
				var ang := TAU * float(i) / float(n)
				spawn_token(u.team, h["token"], u.position + Vector2(cos(ang), sin(ang)) * 26.0, int(u.d.get("level", 1)))
			fx.ring(u.position, 40.0, Color(0.7, 1.0, 0.7), 0.5)
		"snipe":
			var best = null
			for o in units:
				if o.team != u.team and o.hp > 0.0 and u.position.distance_to(o.position) <= r:
					if best == null or o.hp > best.hp:
						best = o
			if best != null:
				best.take_damage(float(h["dmg"]))
				fx.bolt(u.position, best.position)
				fx.text(best.position, str(int(h["dmg"])), Color(1, 0.9, 0.4))
		"volley":
			damage_area(u.team, u.position, r, float(h["dmg"]))
			fx.ring(u.position, r, Color(1.0, 0.9, 0.5), 0.5)
			add_zone(u.team, u.position, r, 0.5, 0.0, Color(1.0, 0.9, 0.5, 0.25))
		"quake":
			damage_area(u.team, u.position, r, float(h["dmg"]))
			status_area(u.team, u.position, r, "stun", float(h["time"]), 1.0)
			add_zone(u.team, u.position, r, 0.7, 0.0, Color(0.6, 0.4, 0.2, 0.45))
			fx.ring(u.position, r * 1.2, Color(0.8, 0.6, 0.3), 0.5)
		"terror":
			status_area(u.team, u.position, r, "stun", float(h["time"]), 1.0)
			add_zone(u.team, u.position, r, 0.8, 0.0, Color(0.7, 0.55, 0.9, 0.4))
		"acid":
			add_zone(u.team, u.position, r, float(h["time"]), float(h["dps"]), Color(0.6, 0.9, 0.2, 0.35))
	u.hero_cd = float(h["cooldown"])


func _try_hero_click(mp: Vector2) -> bool:
	for u in units:
		if u.team != 0 or u.hp <= 0.0 or not u.d.has("hero_ability"):
			continue
		if mp.distance_to(u.position) > u.radius_hit() + 10.0:
			continue
		var h: Dictionary = u.d["hero_ability"]
		if u.hero_cd <= 0.0 and elixir[0] >= float(h["cost"]):
			elixir[0] -= float(h["cost"])
			activate_hero(u)
		return true
	for z in zones:
		if z.team == 0 and not z.click.is_empty() and mp.distance_to(z.position) <= 50.0:
			var cost := float(z.click["cost"])
			if elixir[0] >= cost:
				elixir[0] -= cost
				stat_hero += 1
				_trigger_mark(z)
			return true
	return false


# L'IA n'utilise une capacité que lorsqu'elle rapporte quelque chose (règles dans hero_brain.gd).
func ai_heroes(team: int) -> void:
	var profile: Dictionary = ai_profiles[team]
	for u in units:
		if u.team != team or u.hp <= 0.0 or u.hero_cd > 0.0 or not u.d.has("hero_ability"):
			continue
		var cost := float(u.d["hero_ability"]["cost"])
		if elixir[team] >= cost and HeroBrain.should_use(self, u) and HeroBrain.pays_off(profile, HeroBrain.value(self, u, profile), cost):
			elixir[team] -= cost
			activate_hero(u)
	for z in zones.duplicate():
		if z.team != team or z.click.is_empty() or z.time_left <= 0.0 or elixir[team] < float(z.click["cost"]):
			continue
		if HeroBrain.should_trigger(self, z) and HeroBrain.pays_off(profile, HeroBrain.mark_value(self, z, profile), float(z.click["cost"])):
			elixir[team] -= float(z.click["cost"])
			stat_hero += 1
			_trigger_mark(z)


func play_slot(team: int, slot: int, pos: Vector2) -> void:
	var id: String = hands[team][slot]
	elixir[team] -= cards[id]["cost"]
	sim_plays[team][id] = int(sim_plays[team].get(id, 0)) + 1
	spawn(team, id, pos)
	if ranked:
		Profile.record_card_use(id)
	hands[team][slot] = queues[team].pop_front()
	queues[team].append(id)
	if team == 0 and tutorial != null:
		tutorial.on_play(id)


func try_deploy(mp: Vector2) -> void:
	if selected < 0 or not ARENA.has_point(mp):
		return
	var id: String = hands[0][selected]
	if cards[id].get("type", "troop") != "spell" and mp.x > CX - BAND - 10.0:
		return
	if elixir[0] < cards[id]["cost"]:
		Sfx.play("error")
		return
	play_slot(0, selected, mp)
	selected = -1
	dragging = false


# Troupes sur lesquelles l'IA peut lancer ce sort : les ennemies pour un sort offensif ; pour un soin, ses troupes blessées ;
# pour une exaltation, ses troupes (les bâtiments n'en profitent pas).
func ai_spell_targets(team: int, data: Dictionary) -> Array:
	var kind: String = data["spell_kind"]
	var out: Array = []
	for e in units:
		if e.hp <= 0.0:
			continue
		match kind:
			"heal_zone":
				if e.team == team and e.hp < e.max_hp * 0.75:
					out.append(e)
			"rage_zone", "shield_zone":
				if e.team == team and not e.is_building:
					out.append(e)
			_:
				if e.team != team:
					out.append(e)
	return out


func ai_tick(team: int, dt: float) -> void:
	ai_t[team] -= dt
	if ai_t[team] > 0.0:
		return
	var profile: Dictionary = ai_profiles[team]
	if profile["kind"] == "random":
		var move := AiBrain.random_action(self, team)
		if move.is_empty():
			ai_t[team] = 0.5
			return
		play_slot(team, int(move["slot"]), move["pos"])
		ai_t[team] = randf_range(ai_gap[0], ai_gap[1])
		return
	var action := AiBrain.decide(self, team, profile)
	if not action.is_empty():
		play_slot(team, int(action["slot"]), action["pos"])
	var think: Array = profile["think"]
	ai_t[team] = randf_range(float(think[0]), float(think[1]))


# ---------- Boucle ----------

# Aide de test : capture d'écran (--shot=chemin --shotat=secondes de match), aussi pendant la pause.
func _process(delta: float) -> void:
	if state == "paused" or (shot_path != "" and tutorial != null and tutorial.frozen):
		elapsed += delta
	if shot_path != "" and not shot_done and elapsed >= shot_time:
		shot_done = true
		get_viewport().get_texture().get_image().save_png(shot_path)
		get_tree().quit()


func _physics_process(delta: float) -> void:
	if state != "playing" or (tutorial != null and tutorial.frozen):
		return
	var opposed: bool = tutorial == null or tutorial.opponent_active
	elapsed += delta
	if opposed:
		time_left -= delta
	if time_left <= 0.0:
		_end_by_time()
		if state != "playing":
			return
	var rate := 1.0 / ELIXIR_BASE
	if overtime:
		rate *= 3.0
	elif time_left <= 60.0:
		rate *= 2.0
	for t in 2:
		elixir[t] = minf(10.0, elixir[t] + rate * delta)
	if opposed:
		ai_tick(1, delta)
		ai_heroes(1)
	if autotest or sim:
		ai_tick(0, delta)
		ai_heroes(0)
	for u in units:
		u.tick(delta)
	for z in zones.duplicate():
		z.tick(delta)
		if z.time_left <= 0.0:
			zones.erase(z)
			z.queue_free()
	for t in towers:
		t.tick(delta)
	_separate()
	_cleanup()
	_check_towers()
	if tutorial != null and state == "playing":
		tutorial.update()
	if hud != null:
		hud.queue_redraw()


func _separate() -> void:
	var n := units.size()
	for i in n:
		var a = units[i]
		for j in range(i + 1, n):
			var b = units[j]
			var diff: Vector2 = b.position - a.position
			var dd := diff.length()
			var minr: float = a.radius_hit() + b.radius_hit()
			if dd < minr and dd > 0.01:
				var push := diff / dd * (minr - dd) * 0.25
				if a.is_building:
					b.position += push * 2.0
				elif b.is_building:
					a.position -= push * 2.0
				else:
					a.position -= push
					b.position += push


func _cleanup() -> void:
	for u in units.duplicate():
		if u.hp <= 0.0:
			if u.revives_left > 0:
				u.revives_left -= 1
				stat_revive += 1
				u.hp = u.max_hp * float(u.d.get("revive_hp", 0.5))
				u.stun_t = 0.8
				fx.ring(u.position, u.radius_hit() * 3.5, Color(0.9, 0.95, 1.0), 0.6)
				fx.text(u.position + Vector2(0, -10), tr("Renaît !"), Color(0.9, 0.95, 1.0))
				continue
			Sfx.play("die")
			_death_effect(u)
			fx.ring(u.position, u.radius_hit() * 2.2, Color(u.d["color"]).lightened(0.3), 0.4)
			if u.d.has("death_blast"):
				var b: Dictionary = u.d["death_blast"]
				damage_area(u.team, u.position, float(b["radius"]), float(b["dmg"]))
				fx.ring(u.position, float(b["radius"]), Color(1.0, 0.85, 0.5), 0.3)
			if u.d.has("death_zone"):
				var dz: Dictionary = u.d["death_zone"]
				var zone = add_zone(u.team, u.position, float(dz["radius"]), float(dz["time"]), 0.0, Color(0.6, 0.55, 0.5, 0.35))
				zone.slow = float(dz["slow"])
			if u.d.has("death_token"):
				var n := int(u.d.get("death_count", 1))
				for i in n:
					var a := TAU * float(i) / float(n)
					spawn_token(u.team, u.d["death_token"], u.position + Vector2(cos(a), sin(a)) * 18.0, int(u.d.get("level", 1)))
					stat_token += 1
			units.erase(u)
			u.queue_free()


# Effets de mort : silhouette qui s'efface et petits débris.
func _death_effect(u) -> void:
	if sim:
		return
	var col := Color(u.d["color"]).lightened(0.3)
	if u.has_art():
		var r: float = u.d["radius"]
		var tex: Texture2D = Art.unit_textures(String(u.d["art_id"]))[Art.dir_index(u.face)]
		fx.ghost(u.position, tex, Art.sprite_rect(r), Vector2(0.0, r * 0.6))
	fx.burst(u.position, col, 6 if u.is_building else 5, 36.0, 0.5)


func crowns(team: int) -> int:
	var c := 0
	for t in towers:
		if t.team != team and t.hp <= 0.0:
			c += 3 if t.kind == "king" else 1
	return mini(c, 3)


# Points de vie de la tour encore debout la plus abîmée (tour du roi comprise). Les tours détruites comptent
# déjà dans les couronnes : le départage ne se fait qu'à couronnes égales.
func weakest_tower_hp(team: int) -> float:
	var weakest := INF
	for t in towers:
		if t.team == team and t.hp > 0.0:
			weakest = minf(weakest, t.hp)
	return weakest


func _check_towers() -> void:
	for t in towers:
		if t.hp <= 0.0 and not t.counted:
			t.counted = true
			Sfx.play("tower_fall")
			fx.ring(t.position, 90.0, Color(1.0, 0.7, 0.2), 0.7)
			fx.ring(t.position, 55.0, Color(1.0, 1.0, 0.8), 0.5)
			fx.burst(t.position, Color(0.75, 0.65, 0.55), 22, 110.0, 0.9)
			fx.burst(t.position, Color(1.0, 0.7, 0.2), 14, 80.0, 0.6)
			if t.kind == "king":
				_end_game(1 - t.team, Lang.mark("Tour du roi détruite"))
				return
			for k in towers:
				if k.team == t.team and k.kind == "king":
					k.active = true
			if overtime:
				_end_by_crowns(Lang.mark("Mort subite"))
				return


func _end_by_crowns(reason: String) -> void:
	var c0 := crowns(0)
	var c1 := crowns(1)
	if c0 > c1:
		_end_game(0, reason)
	elif c1 > c0:
		_end_game(1, reason)


func _end_by_time() -> void:
	var c0 := crowns(0)
	var c1 := crowns(1)
	if c0 != c1:
		_end_by_crowns(Lang.mark("Temps écoulé"))
		return
	if not overtime:
		overtime = true
		time_left = OT_TIME
		return
	# le camp qui possède la tour avec le moins de points de vie perd
	var h0 := weakest_tower_hp(0)
	var h1 := weakest_tower_hp(1)
	if h0 > h1:
		_end_game(0, Lang.mark("Départage à la tour la plus faible"))
	elif h1 > h0:
		_end_game(1, Lang.mark("Départage à la tour la plus faible"))
	else:
		_end_game(-1, Lang.mark("Égalité parfaite"))


func _end_game(winning_team: int, reason: String) -> void:
	state = "over"
	winner = winning_team
	if sim:
		return
	if pause_menu != null:
		pause_menu.button.visible = false
	if tutorial != null:
		tutorial.hide_panel()
	result_sub = "%s  (%d - %d)" % [tr(reason), crowns(0), crowns(1)]
	reward_text = ""
	if not autotest and tutorial == null:
		# noté avant les récompenses : l'Elo retenu est celui d'avant le match
		MatchLog.append(MatchLog.path_for(Profile.save_path), MatchLog.record(self, reason, Profile.elo))
	if ranked and not autotest:
		# Seul le mode compétitif change l'Elo et donne des récompenses.
		var alive := 0
		for t in towers:
			if t.team == 0 and t.hp > 0.0:
				alive += 1
		var res := Profile.record_ranked_result(winner, crowns(0), alive)
		reward_text = "Elo %+d  (%d)" % [res["delta"], res["elo"]]
		if not res["reward"].is_empty():
			var rw: Dictionary = res["reward"]
			reward_text += (tr("   |   coffre %d étoiles  +  %s pièces") if rw["stars"] > 1 else tr("   |   coffre %d étoile  +  %s pièces")) % [rw["stars"], Profile.fmt(rw["coins"])]
		if res.has("season_end"):
			var se: Dictionary = res["season_end"]
			reward_text += tr("\nFin de saison %d : Elo %d, place %d sur %d") % [se["season"], se["elo"], se["rank"], se["players"]]
	if winner == 0:
		result_text = Lang.mark("VICTOIRE")
	elif winner == 1:
		result_text = Lang.mark("DÉFAITE")
	else:
		result_text = Lang.mark("ÉGALITÉ")
	Sfx.stop_music()
	Sfx.play(["win", "lose", "draw"][winner] if winner >= 0 and winner <= 1 else "draw")
	if autotest:
		print("AUTOTEST fin: %s | %s | durée simulée %.0fs | capacités héros %d | évolutions %d | résurrections %d | ferrailleurs %d" % [result_text, result_sub, elapsed, stat_hero, stat_evo, stat_revive, stat_token])
		get_tree().quit()
	hud.queue_redraw()


# ---------- Entrées ----------

# ---------- Pause ----------

func pause_game() -> void:
	if state != "playing":
		return
	state = "paused"
	selected = -1
	dragging = false
	if pause_menu != null:
		pause_menu.open()
	hud.queue_redraw()


func resume_game() -> void:
	if state != "paused":
		return
	state = "playing"
	if pause_menu != null:
		pause_menu.close()
	Sfx.save_settings()
	hud.queue_redraw()


# Abandon : défaite immédiate (compte comme une défaite en compétitif).
func forfeit() -> void:
	if state != "playing" and state != "paused":
		return
	if pause_menu != null:
		pause_menu.close()
	_end_game(1, Lang.mark("Abandon"))


func _input(event: InputEvent) -> void:
	if state == "paused":
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			resume_game()
		return
	if event is InputEventMouseButton:
		var mp := get_global_mouse_position()
		if state == "over":
			if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				get_tree().change_scene_to_file("res://scenes/menu.tscn")
			return
		if tutorial != null and tutorial.frozen:
			return  # un message à lire : seuls ses boutons répondent
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			selected = -1
			dragging = false
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if _try_hero_click(mp):
					return
				for i in 4:
					if card_rect(i).has_point(mp):
						if selected == i:
							selected = -1
							dragging = false
						else:
							selected = i
							dragging = true
						return
				if selected >= 0:
					try_deploy(mp)
			elif dragging:
				dragging = false
				if ARENA.has_point(mp):
					try_deploy(mp)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if selected >= 0:
			selected = -1
			dragging = false
		else:
			pause_game()


# ---------- Décor ----------

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.09, 0.11, 0.17))
	var bg = Art.arena_texture()
	if bg != null:
		# Fond illustré (chaîne Blender) : herbe, rivière, ponts, chemins et arbres.
		draw_texture_rect(bg, ARENA, false)
		draw_rect(ARENA, Color(0.2, 0.12, 0.05), false, 5.0)
		return
	var cols := 32
	var rows := 15
	var tw := ARENA.size.x / cols
	var th := ARENA.size.y / rows
	for cx in cols:
		for cy in rows:
			var c := Color(0.36, 0.62, 0.27) if (cx + cy) % 2 == 0 else Color(0.33, 0.58, 0.25)
			draw_rect(Rect2(ARENA.position.x + cx * tw, ARENA.position.y + cy * th, tw + 0.5, th + 0.5), c)
	# Chemins de pierre entre les tours et les ponts
	var stone := Color(0.78, 0.7, 0.52)
	for by in BRIDGES:
		draw_rect(Rect2(ARENA.position.x + 120, by - 24, ARENA.size.x - 240, 48), Color(stone, 0.55))
		draw_rect(Rect2(ARENA.position.x + 120, by - 24, ARENA.size.x - 240, 48), Color(0.5, 0.42, 0.28, 0.5), false, 2.0)
	for kx in [150.0, 1130.0]:
		draw_circle(Vector2(kx, 290), 48, Color(stone, 0.5))
		draw_arc(Vector2(kx, 290), 48, 0, TAU, 32, Color(0.5, 0.42, 0.28, 0.5), 2.0)
	# Rivière avec reflets
	draw_rect(Rect2(CX - BAND, ARENA.position.y, BAND * 2.0, ARENA.size.y), Color(0.25, 0.55, 0.85))
	draw_rect(Rect2(CX - BAND, ARENA.position.y, 5, ARENA.size.y), Color(0.15, 0.4, 0.7))
	draw_rect(Rect2(CX + BAND - 5, ARENA.position.y, 5, ARENA.size.y), Color(0.15, 0.4, 0.7))
	for i in 14:
		var wy := ARENA.position.y + 18.0 + i * 37.0
		var wx := CX - 14.0 + (i % 3) * 9.0
		draw_line(Vector2(wx, wy), Vector2(wx + 18.0, wy), Color(1, 1, 1, 0.4), 2.0)
	# Ponts en planches
	for by in BRIDGES:
		var br := Rect2(CX - BAND - 8, by - 30, BAND * 2.0 + 16, 60)
		draw_rect(br, Color(0.58, 0.4, 0.22))
		for k in 7:
			draw_line(Vector2(br.position.x + 6 + k * 10.0, br.position.y), Vector2(br.position.x + 6 + k * 10.0, br.end.y), Color(0.38, 0.25, 0.12), 1.5)
		draw_line(br.position, Vector2(br.end.x, br.position.y), Color(0.3, 0.2, 0.1), 4.0)
		draw_line(Vector2(br.position.x, br.end.y), br.end, Color(0.3, 0.2, 0.1), 4.0)
	# Arbres décoratifs sur les bords
	for tx in range(125, 1180, 62):
		if absf(tx - CX) < 55.0:
			continue
		for ty in [58.0, 543.0]:
			draw_circle(Vector2(tx, ty) + Vector2(2, 3), 14.0, Color(0, 0, 0, 0.2))
			draw_circle(Vector2(tx, ty), 14.0, Color(0.16, 0.4, 0.17))
			draw_circle(Vector2(tx - 3, ty - 3), 8.0, Color(0.24, 0.52, 0.25))
	draw_rect(ARENA, Color(0.2, 0.12, 0.05), false, 5.0)
