extends RefCounted
# IA tactique : lit la situation (menaces, couloirs, élixir) puis choisit une carte ET un endroit.
#  1. Défendre là où les ennemis arrivent, avec la carte la mieux adaptée (zone contre les essaims, bâtiment contre ceux qui
#     foncent sur les tours, gros dégâts contre les colosses).
#  2. Lancer un sort seulement s'il rapporte assez : viser le groupe le plus rentable, finir une tour, soigner des blessés.
#  3. Sans menace, garder de l'élixir puis attaquer : un colosse part de loin, les autres au pont ; soutenir son attaque.
# Tout est réglable par un « profil » : c'est la base sur laquelle un apprentissage pourra ajuster les poids.

const PRESETS := {
	# comportement d'origine : carte et endroit au hasard
	"facile": {"kind": "random"},
	# tactique mais imparfaite : réfléchit moins vite, se trompe parfois, hésite entre ses meilleures idées
	"normale": {"kind": "tactical", "think": [1.1, 2.2], "mistake": 0.3, "top": 3, "save": 7.0, "spell_need": 0.75, "aim_error": 30.0},
	# tactique au mieux de ses capacités, avec les réglages trouvés par apprentissage (outils/apprentissage, voir IA.md)
	"difficile": {"kind": "tactical", "think": [0.4, 0.9], "mistake": 0.0, "top": 1, "save": 9.65, "spell_need": 1.03, "aim_error": 0.0,
		"weights": {
			"alert": 2.83, "defense_credit": 1.09, "defense_priority": 1.23, "overkill_margin": 1.12, "overkill_factor": 0.56,
			"area_vs_swarm": 1.77, "vs_tank": 1.68, "lure_bonus": 11.92, "melee_ahead": 34.5, "ranged_back": 173.5,
			"building_back": 147.3, "guard_lead": 1.92, "support_score": 1.77, "support_gap": 101.9, "tank_score": 1.49,
			"tank_elixir": 8.87, "attack_score": 0.69, "rusher_bonus": 0.48, "strength_weight": 0.17, "ranged_depth": 108.0,
			"leader_discount": 2.06, "counter_elixir": 9.59, "wave": 3.24, "wave_heavy": 2.09, "patience": 39.8,
			"patience_push": 1.02, "spell_priority": 1.67, "tower_chip": 0.27, "king_wake": 2.7, "flip_bonus": 4.55,
			"locked_bonus": 0.95, "tank_first": 0.28, "stun_pause": 1.14, "release": 0.9, "hero_need": 2.3,
		}},
}

# Les réglages de décision que l'apprentissage peut ajuster (outils/apprentissage). Un profil les remplace dans son
# dictionnaire « weights » ; sans lui, l'IA joue avec les valeurs ci-dessous, choisies à la main.
const WEIGHTS := {
	# défense
	"alert": 1.4,  # menace à partir de laquelle on défend
	"defense_credit": 0.75,  # part de nos troupes en place déduite de la menace
	"defense_priority": 2.0,  # poids d'une défense face à une attaque
	"overkill_margin": 3.0,  # au-delà de ce surcoût par rapport à la menace, la carte est pénalisée
	"overkill_factor": 0.75,
	"area_vs_swarm": 1.8,
	"vs_tank": 1.5,
	"lure_bonus": 18.0,  # bâtiment contre les troupes qui foncent sur les tours
	"melee_ahead": 34.0,  # distance devant la menace d'un défenseur au corps à corps
	"ranged_back": 130.0,
	"building_back": 90.0,
	"guard_lead": 1.35,
	# attaque
	"support_score": 1.7,
	"support_gap": 80.0,  # distance derrière la troupe soutenue
	"tank_score": 1.6,
	"tank_elixir": 9.0,  # élixir à partir duquel le colosse part de tout au fond
	"attack_score": 0.8,
	"rusher_bonus": 0.7,
	"strength_weight": 0.3,
	"ranged_depth": 150.0,
	"leader_discount": 2.5,  # élixir gardé en moins quand une attaque est lancée
	"counter_elixir": 9.4,  # élixir pour contre-attaquer pendant qu'on est attaqué
	"wave": 5.0,
	"wave_heavy": 9.0,
	# patience et sorts
	"patience": 28.0,
	"patience_push": 1.2,
	"spell_priority": 3.0,
	"tower_chip": 0.25,
	"king_wake": 3.0,
	"flip_bonus": 4.0,
	# tactiques contre les tours (elles gardent leur cible tant qu'on ne les paralyse pas)
	"locked_bonus": 0.4,  # envoyer des renforts pendant qu'une tour tire sur notre troupe résistante
	"tank_first": 0.3,  # ouvrir l'attaque avec la troupe résistante, retenir les fragiles
	"stun_pause": 0.8,  # sort : valeur de 100 dégâts de tour évités en la paralysant
	"release": 0.8,  # sort : libérer une troupe fragile pour que la tour reprenne une troupe résistante
	# capacités de héros
	"hero_need": 2.0,  # ce que la capacité doit rapporter, en fois son coût (0 : aucune exigence)
}

const MELEE_RANGE := 60.0
const TOUGH := 1100.0  # points de vie à partir desquels une troupe peut encaisser les tirs d'une tour
const FRAGILE := 700.0  # en dessous, elle ne devrait pas ouvrir une attaque
const MARGIN := 34.0  # distance minimale entre la rivière et le point où l'IA pose une carte
const SEE_THREAT := -130.0  # un ennemi est une menace dès qu'il approche de la rivière (profondeur dans notre camp)


# Un profil désigné par son nom, ou donné tel quel (le banc essaie ainsi des réglages qui ne sont pas dans PRESETS).
static func profile_of(value: Variant) -> Dictionary:
	return value if value is Dictionary else PRESETS[value]


static func weight(profile: Dictionary, name: String) -> float:
	var own: Dictionary = profile.get("weights", {})
	return float(own.get(name, WEIGHTS[name]))


# Profil d'un adversaire classé d'après sa force (0 à 1, selon son Elo) : les débutants jouent au hasard,
# puis l'adversaire devient tactique, réfléchit plus vite et se trompe de moins en moins.
static func for_strength(s: float) -> Dictionary:
	if s < 0.08:
		return PRESETS["facile"].duplicate(true)
	var k := clampf((s - 0.08) / 0.72, 0.0, 1.0)
	var best: Dictionary = PRESETS["difficile"]
	var weights := {}
	for name in best["weights"]:
		weights[name] = lerpf(WEIGHTS[name], best["weights"][name], k)
	return {"kind": "tactical", "think": [lerpf(1.8, 0.4, k), lerpf(3.4, 0.9, k)], "mistake": lerpf(0.6, 0.0, k),
		"top": 3 if k < 0.6 else 1, "save": lerpf(6.0, best["save"], k), "spell_need": lerpf(0.6, best["spell_need"], k),
		"aim_error": lerpf(55.0, 0.0, k), "weights": weights}


# ---------- Repères : « profondeur » = distance à la rivière, positive dans notre camp ----------

static func forward(team: int) -> float:
	return 1.0 if team == 0 else -1.0


static func depth_of(main, team: int, pos: Vector2) -> float:
	return (main.CX - pos.x) * forward(team)


# Position à `depth` de la rivière, dans notre camp (positif) ou chez l'adversaire (négatif).
static func spot(main, team: int, depth: float, y: float) -> Vector2:
	return Vector2(main.CX - depth * forward(team), y)


# Ramène une position dans la zone où l'on a le droit de poser troupes et bâtiments.
static func legal(main, team: int, pos: Vector2) -> Vector2:
	# marge : les groupes se répartissent autour du point posé, aucun ne doit déborder sur la rivière
	var depth := clampf(depth_of(main, team, pos), main.BAND + MARGIN, 480.0)
	return Vector2(main.CX - depth * forward(team), clampf(pos.y, main.ARENA.position.y + 20.0, main.ARENA.end.y - 20.0))


static func lane_of(main, y: float) -> int:
	return 0 if absf(y - float(main.BRIDGES[0])) <= absf(y - float(main.BRIDGES[1])) else 1


# ---------- Lecture de la situation ----------
# Les cartes de la main sont lues à leur niveau (main.card_for). Les grandeurs sont ensuite rapportées à la puissance d'un
# camp (main.ref_mult) : à niveaux égaux, l'IA juge ainsi une partie de haut niveau comme une partie de niveau 1.

# Ce que vaut une troupe sur le plateau, en élixir à peu près.
static func unit_value(u) -> float:
	var base: float
	if u.d.has("cost"):
		base = float(u.d["cost"]) / maxf(1.0, float(u.d.get("count", 1)))
	else:
		base = clampf(u.max_hp / u.main.ref_mult(u.team) / 350.0, 0.2, 2.5)
	return base * (0.4 + 0.6 * clampf(u.hp / maxf(u.max_hp, 1.0), 0.0, 1.0))


# Menaces par couloir : {"value", "units", "front" (la plus avancée chez nous), "swarm", "tank", "rushers"}.
static func threats(main, team: int) -> Array:
	var out: Array = []
	for lane in 2:
		out.append({"value": 0.0, "units": [], "front": null, "swarm": false, "tank": false, "rushers": false, "defense": 0.0})
	var small := [0, 0]
	for u in main.units:
		if u.hp <= 0.0 or u.is_building:
			continue
		var depth := depth_of(main, team, u.position)
		var lane := lane_of(main, u.position.y)
		if u.team != team:
			if depth < SEE_THREAT or u.stealthed:
				continue
			var t: Dictionary = out[lane]
			t["value"] += unit_value(u) * clampf(0.6 + depth / 400.0, 0.4, 1.7)
			t["units"].append(u)
			if t["front"] == null or depth > depth_of(main, team, t["front"].position):
				t["front"] = u
			var sturdiness: float = u.max_hp / main.ref_mult(u.team)
			if sturdiness < 330.0:
				small[lane] += 1
			if sturdiness > 1500.0:
				t["tank"] = true
			if String(u.d.get("targets", "all")) == "towers":
				t["rushers"] = true
		elif depth > SEE_THREAT and String(u.d.get("targets", "all")) == "all":
			out[lane]["defense"] += unit_value(u)
	for lane in 2:
		out[lane]["swarm"] = small[lane] >= 3
	for u in main.units:
		if u.team == team and u.hp > 0.0 and u.is_building:
			var lane2 := lane_of(main, u.position.y)
			out[lane2]["defense"] += unit_value(u) * 0.6
	return out


# Ce que sait faire une carte de la main de `team` : au niveau où elle est jouée, rapporté à la puissance de son camp.
static func hand_traits(main, team: int, id: String) -> Dictionary:
	return traits(main.card_for(team, id), main.ref_mult(team))


# Ce qu'une carte sait faire. `ref` : puissance à laquelle rapporter ses points de vie et ses dégâts.
static func traits(card: Dictionary, ref: float = 1.0) -> Dictionary:
	var kind := String(card.get("type", "troop"))
	var count := float(card.get("count", 1))
	var hp := float(card.get("hp", 0.0)) * count / ref
	var dps := float(card.get("dmg", 0.0)) * count / maxf(0.1, float(card.get("atk_speed", 1.0))) / ref
	return {
		"kind": kind, "cost": float(card["cost"]), "hp": hp, "dps": dps,
		"ranged": float(card.get("range", 0.0)) > MELEE_RANGE,
		"area": card.has("splash") or card.has("chain") or card.has("aura_dps"),
		"swarm": int(card.get("count", 1)) >= 3,
		"rusher": String(card.get("targets", "all")) == "towers",
		"tank": hp >= 1700.0,
		"anti_tank": card.has("giant_slayer") or card.has("ramp") or dps >= 150.0,
		"turret": kind == "building" and float(card.get("dmg", 0.0)) > 0.0,
		"lure": card.has("taunt"),
		"spawner": card.has("spawn_token"),
		"support": card.has("haste_aura") or card.has("guard_aura") or card.has("heal_aura") or card.has("regen_share"),
	}


# Qualité d'une carte pour arrêter une menace.
static func defense_score(info: Dictionary, threat: Dictionary, profile: Dictionary = {}) -> float:
	var score: float = (info["dps"] + info["hp"] * 0.07 + (25.0 if info["spawner"] else 0.0)) / info["cost"]
	if info["rusher"]:
		return score * 0.15  # elle ignore les troupes : mauvaise défense
	if threat["swarm"]:
		score *= weight(profile, "area_vs_swarm") if info["area"] else (1.15 if info["swarm"] else 0.8)
	if threat["tank"]:
		if info["anti_tank"] or info["swarm"]:
			score *= weight(profile, "vs_tank")
	if info["kind"] == "building":
		if threat["rushers"]:
			if info["lure"] or info["turret"]:
				# attirer ou abattre un fonceur vaut bien plus que quelques troupes
				score = score * 1.9 + weight(profile, "lure_bonus")
			else:
				score *= 1.1
		elif info["turret"]:
			score *= 1.15
		elif not info["spawner"]:
			score *= 0.55
	if info["ranged"] and info["kind"] == "troop":
		score *= 1.12
	return score


# Où poser une carte de défense dans le couloir menacé.
static func defense_spot(main, team: int, info: Dictionary, lane: int, threat: Dictionary, profile: Dictionary = {}) -> Vector2:
	var front = threat["front"]
	var front_depth := depth_of(main, team, front.position)
	var lane_y: float = main.BRIDGES[lane]
	if info["kind"] == "building":
		# vers le centre : le bâtiment attire et couvre, assez en avant des tours
		var y := lerpf(lane_y, (float(main.BRIDGES[0]) + float(main.BRIDGES[1])) * 0.5, 0.45)
		return legal(main, team, spot(main, team, clampf(front_depth + weight(profile, "building_back"), 100.0, 230.0), y))
	if info["ranged"]:
		var side := -34.0 if lane == 0 else 34.0
		return legal(main, team, spot(main, team, clampf(front_depth + weight(profile, "ranged_back"), 90.0, 400.0), front.position.y + side * 0.5))
	# au corps à corps : juste devant la menace, côté de nos tours
	return legal(main, team, spot(main, team, front_depth + weight(profile, "melee_ahead"), front.position.y))


# Fin de match : il faut marquer, on attaque plus volontiers.
static func pressing(main) -> bool:
	return main.overtime or main.time_left < 60.0


# ---------- Sorts ----------

static func _spell_radius(card: Dictionary) -> float:
	return float(card.get("zone_radius", card.get("blast_radius", card.get("meteor_radius", card.get("area", 100.0)))))


# Dégâts qu'une troupe subirait à peu près.
static func spell_damage(card: Dictionary) -> float:
	match String(card.get("spell_kind", "")):
		"blast":
			return float(card.get("blast_dmg", 0.0))
		"meteor":
			return float(card.get("meteor_dmg", 0.0))
		"chain_bolt":
			return float(card.get("bolt_dmg", 0.0)) * 0.75
		"fire_zone", "time_zone", "pull_zone":
			return float(card.get("zone_dps", 0.0)) * float(card.get("zone_time", 0.0)) * 0.55
	return 0.0


# ---------- Tours et départage ----------

# « tower_chip » (voir WEIGHTS) : des dégâts qui ne changent rien au départage rapprochent quand même de la destruction.
const KING_CHIP := 0.1  # la tour du roi est loin d'être détruite et ne compte au départage que très abîmée


# Vrai si, à cet instant, le départage donnerait la victoire à `team` (couronnes égales, sa tour la plus faible tient mieux).
static func leads_tiebreak(main, team: int) -> bool:
	return main.crowns(0) == main.crowns(1) and main.weakest_tower_hp(team) > main.weakest_tower_hp(1 - team)


# Ce que rapportent `damage` points de dégâts sur chacune des tours adverses `hit`.
# La règle de fin de match : à couronnes égales, le camp qui a la tour avec le moins de points de vie perd.
static func tower_value(main, team: int, hit: Array, damage: float, profile: Dictionary = {}) -> float:
	if hit.is_empty() or damage <= 0.0:
		return 0.0
	# des points de vie de tour : ils montent avec le niveau de leur camp
	var scale: float = (220.0 if pressing(main) else 380.0) * main.ref_mult(1 - team)
	var value := 0.0
	var finishes := false
	for t in hit:
		if damage >= t.hp:
			finishes = true
			value += 40.0 if t.kind == "king" else 12.0  # le sort achève la tour (le roi : la partie)
	var tied_crowns: bool = main.crowns(0) == main.crowns(1)
	for t in hit:
		if damage >= t.hp:
			continue
		var king: bool = t.kind == "king"
		if king:
			value += damage * KING_CHIP / scale
			if not t.active:
				value -= weight(profile, "king_wake")  # la toucher quand elle dort la réveille
		else:
			# à couronnes inégales, seules les tours détruites comptent : tout dégât rapproche d'une couronne
			value += damage * (weight(profile, "tower_chip") if tied_crowns else 1.0) / scale
	if finishes or not tied_crowns:
		return value
	var before: float = main.weakest_tower_hp(1 - team)
	var after := before
	for t in hit:
		after = minf(after, t.hp - damage)
	value += (before - after) / scale
	var mine: float = main.weakest_tower_hp(team)
	if pressing(main) and before >= mine and after < mine:
		value += weight(profile, "flip_bonus")  # passer devant au départage
	return value


# ---------- Tactiques contre les tours ----------

# La troupe qu'une tour est en train de viser (null si aucune).
static func tower_target(tower):
	var u = tower.target
	if u == null or not is_instance_valid(u) or u.hp <= 0.0:
		return null
	return u


# Capable d'encaisser les tirs d'une tour adverse, d'autant plus forts que le camp d'en face a un niveau élevé.
static func is_tough(u) -> bool:
	return (u.hp + u.shield) / u.main.ref_mult(1 - u.team) >= TOUGH


# Notre troupe résistante qu'une tour adverse de ce couloir (ou la tour du roi) a prise pour cible : {} sinon.
# Tant que la tour la garde, les troupes arrivant derrière elle ne craignent rien.
static func drawn_tank(main, team: int, lane: int):
	for t in main.towers:
		if t.team == team or t.hp <= 0.0 or t.stun_t > 0.0:
			continue
		if t.kind != "king" and lane_of(main, t.position.y) != lane:
			continue
		var u = tower_target(t)
		if u != null and u.team == team and is_tough(u):
			return u
	return null


# Ce que rapporte un sort qui touche une tour occupée à tirer sur une de nos troupes : les tirs évités pendant la
# paralysie, et la cible fragile libérée si la tour doit ensuite reprendre une troupe résistante plus proche.
# `duration` vaut 0 pour un éclair, qui fait seulement changer de cible.
static func stun_value(main, team: int, tower, duration: float, profile: Dictionary = {}) -> float:
	var current = tower_target(tower)
	if current == null or current.team != team or tower.stun_t > 0.0:
		return 0.0
	var value: float = tower.dmg * duration / tower.atk / (100.0 * main.ref_mult(tower.team)) * weight(profile, "stun_pause")
	var following = main.nearest_enemy_unit(tower.team, tower.position, tower.rng)
	if following != null and following != current and is_tough(following) and not is_tough(current):
		value += unit_value(current) * weight(profile, "release")
	return value


# Vrai si une troupe résistante, autre que cette carte, attend dans la main pour ouvrir l'attaque.
static func _tough_in_hand(main, team: int, slot: int) -> bool:
	for other in 4:
		if other == slot:
			continue
		var info := hand_traits(main, team, main.hands[team][other])
		if info["kind"] == "troop" and info["hp"] >= TOUGH:
			return true
	return false


# Meilleur endroit pour un sort et ce qu'il rapporte (en élixir à peu près). {"value", "pos"}.
# `tie_aware` à faux : l'ancienne notation, la même pour toutes les tours (sert à comparer deux IA au banc).
static func spell_option(main, team: int, card: Dictionary, tie_aware: bool = true, profile: Dictionary = {}) -> Dictionary:
	var kind := String(card["spell_kind"])
	var radius := _spell_radius(card)
	var best := {"value": 0.0, "pos": Vector2.ZERO}
	var anchors: Array = []
	var allies := kind in ["heal_zone", "shield_zone", "rage_zone"]
	for u in main.units:
		if u.hp > 0.0 and (u.team == team) == allies and not u.is_building:
			anchors.append(u.position)
	if not allies:
		for t in main.towers:
			if t.team != team and t.hp > 0.0:
				anchors.append(t.position)
	var damage := spell_damage(card)
	var struck_limit := int(card.get("bolt_targets", 999))
	for at in anchors:
		var value := 0.0
		var struck := 0
		for u in main.units:
			if u.hp <= 0.0 or at.distance_to(u.position) - u.radius_hit() > radius:
				continue
			if allies:
				if u.team != team or u.is_building:
					continue
				match kind:
					"heal_zone":
						value += clampf((u.max_hp - u.hp) / (380.0 * main.ref_mult(team)), 0.0, 2.5)
					"shield_zone":
						value += unit_value(u) * (0.75 if u.in_reach else 0.2)
					"rage_zone":
						value += unit_value(u) * (0.7 if u.in_reach else 0.25)
				continue
			if u.team == team or struck >= struck_limit:
				continue
			struck += 1
			var worth := unit_value(u)
			if damage > 0.0:
				var share := clampf(damage / maxf(u.hp + u.shield, 1.0), 0.0, 1.0)
				value += worth * (1.0 if share >= 1.0 else share * 0.75)
			# contrôle : surtout utile contre des ennemis qui attaquent déjà chez nous
			var engaged: bool = u.in_reach and depth_of(main, team, u.position) > -60.0
			if kind == "time_zone":
				value += worth * (0.9 if engaged else 0.3) * (1.0 - float(card.get("zone_slow", 1.0)))
			elif kind == "blast" and float(card.get("blast_stun", 0.0)) >= 1.5:
				value += worth * (0.5 if engaged else 0.15)
			elif kind == "pull_zone":
				value += worth * (0.2 if engaged else 0.05)
		if not allies and damage > 0.0:
			var tower_damage: float = damage * main.tower_share(card)
			var hit_towers: Array = []
			for t in main.towers:
				if t.team != team and t.hp > 0.0 and at.distance_to(t.position) - t.radius_hit() <= radius:
					hit_towers.append(t)
			if kind == "blast" or kind == "chain_bolt":
				var pause: float = float(card.get("blast_stun", 0.0)) if kind == "blast" else 0.0
				for t in hit_towers:
					value += stun_value(main, team, t, pause, profile)
			if tie_aware:
				value += tower_value(main, team, hit_towers, tower_damage, profile)
			else:
				for t in hit_towers:
					value += 12.0 if tower_damage >= t.hp else tower_damage / ((220.0 if pressing(main) else 380.0) * main.ref_mult(1 - team))
		if kind == "summon_zone":
			value = 0.0
			for u in main.units:
				if u.team != team and u.hp > 0.0 and at.distance_to(u.position) <= radius + 60.0 and depth_of(main, team, u.position) > SEE_THREAT:
					value += unit_value(u) * 0.7
		if value > best["value"]:
			best = {"value": value, "pos": at}
	return best


# ---------- Patience ----------

# Depuis combien de secondes la carte attend dans la main (l'IA note son arrivée à la première réflexion).
static func waited(main, team: int, id: String) -> float:
	var since: Dictionary = main.ai_waiting[team]
	for held in since.keys():
		if not main.hands[team].has(held):
			since.erase(held)
	if not since.has(id):
		since[id] = main.elapsed
	return main.elapsed - float(since[id])


# 1 pour une carte qui vient d'arriver, puis de moins en moins (jusqu'à 0,15) tant qu'elle reste bloquée avec de l'élixir.
static func demand(main, team: int, id: String, profile: Dictionary = {}) -> float:
	var held := waited(main, team, id)
	if main.elixir[team] < 8.0:
		return 1.0
	# « patience » : secondes au bout desquelles l'IA accepte presque n'importe quel moment pour une carte bloquée
	return clampf(1.0 - held / weight(profile, "patience"), 0.15, 1.0)


# ---------- Décision ----------

# Toutes les actions possibles avec la main actuelle : [{"slot", "pos", "score", "why"}], la meilleure d'abord.
static func options(main, team: int, profile: Dictionary) -> Array:
	var out: Array = []
	var elixir: float = main.elixir[team]
	var danger := threats(main, team)
	var urgent := -1
	var urgency := 0.0
	var guarded := _guarded_lane(main, team) if bool(profile.get("tie_aware", true)) else -1
	for lane in 2:
		var need: float = danger[lane]["value"] - danger[lane]["defense"] * weight(profile, "defense_credit")
		if lane == guarded and need > 0.0:
			need *= weight(profile, "guard_lead")
		if need > urgency and danger[lane]["front"] != null:
			urgency = need
			urgent = lane
	var under_attack := urgency >= weight(profile, "alert")
	for slot in 4:
		var id: String = main.hands[team][slot]
		var card: Dictionary = main.card_for(team, id)
		if elixir < float(card["cost"]):
			continue
		var info := hand_traits(main, team, id)
		var patience := demand(main, team, id, profile)
		if info["kind"] == "spell":
			var aim := spell_option(main, team, card, bool(profile.get("tie_aware", true)), profile)
			var need2: float = float(card["cost"]) * float(profile.get("spell_need", 0.9)) * patience
			if aim["value"] >= need2 and aim["value"] > 0.0:
				# un sort très rentable passe avant le reste
				out.append({"slot": slot, "pos": aim["pos"], "score": weight(profile, "spell_priority") + (aim["value"] - need2), "why": "sort"})
			continue
		if under_attack:
			var threat: Dictionary = danger[urgent]
			var score := defense_score(info, threat, profile) / 25.0
			# inutile de sortir bien plus cher que la menace
			if info["cost"] > threat["value"] + weight(profile, "overkill_margin"):
				score *= weight(profile, "overkill_factor")
			out.append({"slot": slot, "pos": defense_spot(main, team, info, urgent, threat, profile), "score": weight(profile, "defense_priority") + score, "why": "défense"})
		var attack := _attack_option(main, team, slot, info, profile, danger, under_attack)
		if not attack.is_empty():
			# une carte qui attend depuis longtemps devient prioritaire quand l'élixir s'accumule
			attack["score"] += (1.0 - patience) * weight(profile, "patience_push")
			if attack["why"] == "attente" and patience < 0.5:
				attack["why"] = "patience"
			out.append(attack)
	out.sort_custom(func(a, b): return a["score"] > b["score"])
	return out


# Le couloir à protéger en priorité : en fin de match, quand on mène au départage, celui de sa tour de princesse la plus faible.
static func _guarded_lane(main, team: int) -> int:
	if not pressing(main) or not leads_tiebreak(main, team):
		return -1
	var weakest = null
	for t in main.towers:
		if t.team == team and t.kind == "princess" and t.hp > 0.0 and (weakest == null or t.hp < weakest.hp):
			weakest = t
	return -1 if weakest == null else lane_of(main, weakest.position.y)


static func _attack_option(main, team: int, slot: int, info: Dictionary, profile: Dictionary, danger: Array, under_attack: bool) -> Dictionary:
	var elixir: float = main.elixir[team]
	# le couloir le plus intéressant : la tour de princesse adverse la plus abîmée, et peu défendue
	var lane := 0
	var best := -INF
	for candidate in 2:
		var weakness := 0.0
		var tower_alive := false
		for t in main.towers:
			if t.team != team and t.kind == "princess" and lane_of(main, t.position.y) == candidate and t.hp > 0.0:
				tower_alive = true
				weakness = 1.0 - t.hp / t.max_hp
		var score: float = weakness * 3.0 - danger[candidate]["value"] * 0.1 + (0.0 if tower_alive else 0.8)
		if score > best:
			best = score
			lane = candidate
	var wave: Dictionary = main.ai_push[team]
	var in_wave: bool = not wave.is_empty() and main.elapsed < float(wave["until"])
	if in_wave:
		lane = int(wave["lane"])
	var lane_y: float = main.BRIDGES[lane]
	# une attaque déjà lancée à soutenir : notre troupe la plus avancée qui a assez de vie
	var leader = null
	for u in main.units:
		if u.team == team and u.hp > 0.0 and not u.is_building and u.hp > 600.0 * main.ref_mult(team) and depth_of(main, team, u.position) < 330.0:
			if leader == null or depth_of(main, team, u.position) < depth_of(main, team, leader.position):
				leader = u
	var strength: float = (info["dps"] + info["hp"] * 0.05) / info["cost"] / 40.0
	# une tour adverse tire sur notre troupe résistante : c'est le moment d'envoyer les autres derrière elle
	var relay: float = weight(profile, "locked_bonus")
	if relay > 0.0 and info["kind"] == "troop" and info["hp"] < TOUGH and elixir >= info["cost"] and (not under_attack or elixir >= weight(profile, "counter_elixir")):
		var shield_bearer = drawn_tank(main, team, lane)
		if shield_bearer != null:
			var behind_tank := spot(main, team, maxf(main.BAND + 22.0, depth_of(main, team, shield_bearer.position) + weight(profile, "support_gap")), shield_bearer.position.y)
			return {"slot": slot, "pos": legal(main, team, behind_tank), "score": weight(profile, "support_score") + relay + strength * weight(profile, "strength_weight"), "why": "relais"}
	if leader != null and info["kind"] == "troop" and (info["ranged"] or info["support"] or info["area"]) and elixir >= info["cost"] + 1.0:
		var behind := spot(main, team, maxf(main.BAND + 20.0, depth_of(main, team, leader.position) + weight(profile, "support_gap")), leader.position.y)
		return {"slot": slot, "pos": legal(main, team, behind), "score": weight(profile, "support_score") + strength * weight(profile, "strength_weight"), "why": "soutien"}
	# sous la pression, on ne contre-attaque dans l'autre couloir que si l'élixir déborde
	if under_attack and (elixir < weight(profile, "counter_elixir") or danger[lane]["value"] > 0.5):
		return {}
	var save := float(profile.get("save", 8.5))
	if leader != null:
		save -= weight(profile, "leader_discount")  # une attaque est lancée : on la nourrit
	if in_wave:
		save = minf(save, float(info["cost"]) + 0.5)  # les renforts suivent aussitôt
	if elixir < save:
		return {}
	if info["kind"] == "building":
		if info["spawner"]:
			return {"slot": slot, "pos": legal(main, team, spot(main, team, 200.0, lane_y)), "score": 1.1 + strength * 0.2, "why": "production"}
		# un bâtiment de soutien accompagne des troupes en train de se battre dans notre camp
		if info["support"] or info["lure"]:
			for u in main.units:
				if u.team == team and u.hp > 0.0 and not u.is_building and u.in_reach and depth_of(main, team, u.position) > 0.0:
					return {"slot": slot, "pos": legal(main, team, u.position - Vector2(forward(team) * 50.0, 0.0)), "score": 1.2, "why": "soutien"}
		# les autres bâtiments attendent une menace ; on ne les sort que pour ne pas gaspiller d'élixir
		return {"slot": slot, "pos": legal(main, team, spot(main, team, 130.0, (float(main.BRIDGES[0]) + float(main.BRIDGES[1])) * 0.5)), "score": 0.15, "why": "attente"}
	if info["tank"]:
		# le colosse part de l'arrière : le temps d'accumuler l'élixir pour le soutenir
		var depth := 300.0 if elixir >= weight(profile, "tank_elixir") else 120.0
		var opening: float = weight(profile, "tank_first") if leader == null else 0.0
		return {"slot": slot, "pos": legal(main, team, spot(main, team, depth, lane_y + randf_range(-14.0, 14.0))), "score": weight(profile, "tank_score") + opening + strength * 0.1, "why": "attaque lourde"}
	var score2: float = weight(profile, "attack_score") + strength * weight(profile, "strength_weight") + (weight(profile, "rusher_bonus") if info["rusher"] else 0.0)
	# ouvrir l'attaque : la troupe résistante d'abord, les fragiles attendent derrière elle
	if leader == null and info["kind"] == "troop":
		if info["hp"] >= TOUGH:
			score2 += weight(profile, "tank_first")
		elif info["hp"] < FRAGILE and not info["rusher"] and _tough_in_hand(main, team, slot):
			score2 -= weight(profile, "tank_first")
	var where := spot(main, team, main.BAND + 22.0 if not info["ranged"] else weight(profile, "ranged_depth"), lane_y + randf_range(-18.0, 18.0))
	return {"slot": slot, "pos": legal(main, team, where), "score": score2, "why": "attaque"}


# Coup au hasard : le comportement de l'IA facile, et les erreurs des IA imparfaites. Renvoie {} si la carte tirée est trop chère.
static func random_action(main, team: int) -> Dictionary:
	var slot := randi() % 4
	var id: String = main.hands[team][slot]
	var card: Dictionary = main.cards[id]
	if main.elixir[team] < card["cost"]:
		return {}
	if card.get("type", "troop") == "spell":
		var targets: Array = main.ai_spell_targets(team, card)
		if targets.is_empty():
			return {}
		return {"slot": slot, "pos": targets.pick_random().position, "why": "hasard"}
	var x := randf_range(700.0, 1050.0)
	if team == 0:
		x = 1280.0 - x
	return {"slot": slot, "pos": Vector2(x, float(main.BRIDGES[randi() % 2]) + randf_range(-30.0, 30.0)), "why": "hasard"}


# La décision d'une IA tactique à cet instant : {} si elle préfère attendre.
# (les cartes bloquées finissent toujours par être jouées : voir demand)
static func decide(main, team: int, profile: Dictionary) -> Dictionary:
	if randf() < float(profile.get("mistake", 0.0)):
		return random_action(main, team)
	var choices := options(main, team, profile)
	if choices.is_empty():
		return _spill(main, team)
	var pick := 0
	var top := mini(int(profile.get("top", 1)), choices.size())
	if top > 1:
		pick = randi() % top
	var action: Dictionary = choices[pick]
	# une carte « d'attente » ne se joue que si l'élixir déborde
	if action["why"] == "attente" and main.elixir[team] < 9.7:
		return {}
	if action["why"] in ["attaque", "attaque lourde"]:
		var wave: Dictionary = main.ai_push[team]
		if wave.is_empty() or main.elapsed >= float(wave["until"]):
			var length := weight(profile, "wave_heavy" if action["why"] == "attaque lourde" else "wave")
			main.ai_push[team] = {"lane": lane_of(main, action["pos"].y), "until": main.elapsed + length}
	var error := float(profile.get("aim_error", 0.0))
	if error > 0.0:
		var moved: Vector2 = action["pos"] + Vector2(randf_range(-error, error), randf_range(-error, error))
		action["pos"] = moved if action["why"] == "sort" else legal(main, team, moved)
	return action


# Élixir plein et aucune idée : jouer la troupe la moins chère plutôt que de gaspiller.
static func _spill(main, team: int) -> Dictionary:
	if main.elixir[team] < 9.7:
		return {}
	var best := {}
	var cheapest := INF
	for slot in 4:
		var card: Dictionary = main.cards[main.hands[team][slot]]
		if card.get("type", "troop") != "spell" and float(card["cost"]) < cheapest:
			cheapest = float(card["cost"])
			best = {"slot": slot, "pos": legal(main, team, spot(main, team, 260.0, float(main.BRIDGES[randi() % 2]))), "why": "débordement"}
	return best
