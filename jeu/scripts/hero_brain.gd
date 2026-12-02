extends RefCounted
# Quand l'IA utilise une capacité de héros : seulement si elle rapporte assez à cet instant.
# Deux conditions : la situation s'y prête (règles ci-dessous), et ce qu'elle rapporte, estimé en élixir comme pour les
# sorts, vaut largement son coût (poids « hero_need » d'ai_brain.gd).
# Les zones testées ici sont celles où la capacité agit réellement (voir activate_hero et _trigger_mark dans main.gd).
#
# - Dégâts : au moins deux ennemis dans la zone, ou un seul qu'elle achève, ou un seul qui attaque une de ses tours.
# - Paralysie, immobilisation, poussée, zone qui dure : au moins deux ennemis, ou un seul qui attaque une de ses
#   troupes ou de ses tours. Un ennemi déjà paralysé (ou immobilisé) ne compte pas.
# - Renforts : un des alliés concernés est en train de combattre. La hâte seule sert à avancer : elle attend au
#   contraire qu'un des alliés concernés ne combatte pas encore.
# - Tir de précision : la cible encaisse au moins la moitié des dégâts du tir.
# - Soin : un allié de la zone est blessé.
# - Invocations et clone : dès qu'un ennemi approche.

const AiBrain := preload("res://scripts/ai_brain.gd")

const SNIPE_WORTH := 0.5  # part des dégâts d'un tir de précision qui doit servir
const HURT := 0.75  # un allié est blessé sous cette part de ses points de vie


# Vrai si la troupe héroïque `u` doit utiliser sa capacité maintenant.
static func should_use(main, u) -> bool:
	var h: Dictionary = u.d["hero_ability"]
	var r := float(h["radius"])
	if h["ability"] != "buff_allies" and _enemies_near(main, u.team, u.position, float(h.get("trigger_radius", r))).is_empty():
		return false
	match h["ability"]:
		"volley":
			return _worth_damage(u.team, _enemies_in_area(main, u.team, u.position, r), float(h["dmg"]))
		"quake":
			var shaken := _enemies_in_area(main, u.team, u.position, r)
			return _worth_damage(u.team, shaken, float(h["dmg"])) or _worth_control(u.team, _not_stunned(shaken))
		"blizzard", "terror":
			return _worth_control(u.team, _not_stunned(_enemies_in_area(main, u.team, u.position, r)))
		"roots":
			return _worth_control(u.team, _enemies_in_area(main, u.team, u.position, r).filter(func(o): return o.root_t <= 0.0 and o.stun_t <= 0.0))
		"impulse":
			var swept: Array = _enemies_near(main, u.team, u.position, r).filter(func(o): return not o.is_building)
			return _worth_control(u.team, swept) or (h.has("dmg") and _worth_damage(u.team, swept, float(h["dmg"])))
		"inferno", "acid":
			return _worth_control(u.team, _enemies_in_area(main, u.team, u.position, r))
		"snipe":
			return _worth_snipe(_enemies_near(main, u.team, u.position, r), float(h["dmg"]))
		"buff_allies":
			if _enemies_near(main, u.team, u.position, float(h.get("trigger_radius", r))).is_empty():
				return false
			return _worth_buff(main, u, h)
	return true  # invocations et clone


# Vrai si la capacité de la marque `z` (sort héroïque) doit être déclenchée maintenant.
static func should_trigger(main, z) -> bool:
	var c: Dictionary = z.click
	var r := float(c["radius"])
	match c["ability"]:
		"heal_burst":
			for o in main.units:
				if o.team == z.team and o.hp > 0.0 and o.hp < o.max_hp * HURT and z.position.distance_to(o.position) <= r:
					return true
			return false
		"fire_burst":
			return _worth_damage(z.team, _enemies_in_area(main, z.team, z.position, r), float(c["dmg"]))
		"burst":
			var struck := _enemies_in_area(main, z.team, z.position, r)
			return _worth_damage(z.team, struck, float(c["dmg"])) or _worth_control(z.team, _not_stunned(struck))
		"stasis":
			return _worth_control(z.team, _not_stunned(_enemies_in_area(main, z.team, z.position, r)))
	return false


# ---------- Ce que rapporte une capacité, en élixir à peu près ----------

const CONTROL_ENGAGED := 0.6  # part de la valeur d'un ennemi gagnée en l'arrêtant 4 s pendant qu'il combat
const CONTROL_IDLE := 0.15  # la même, s'il ne combat pas encore
const CONTROL_TIME := 4.0
const ROOT_SHARE := 0.6  # un ennemi immobilisé peut encore frapper ce qui est à sa portée


# La capacité vaut-elle son prix ? `value` : ce qu'elle rapporte ; `cost` : ce qu'elle coûte.
static func pays_off(profile: Dictionary, value: float, cost: float) -> bool:
	var need := AiBrain.weight(profile, "hero_need")
	return need <= 0.0 or value >= cost * need


# Dégâts : la part de chaque ennemi que la capacité entame, davantage quand elle l'achève, plus les tours touchées.
static func _damage_value(foes: Array, dmg: float) -> float:
	var total := 0.0
	for o in foes:
		var share := clampf(dmg / maxf(o.hp + o.shield, 1.0), 0.0, 1.0)
		total += AiBrain.unit_value(o) * (1.0 if share >= 1.0 else share * 0.75)
	return total


static func _towers_value(main, team: int, pos: Vector2, radius: float, dmg: float, profile: Dictionary) -> float:
	var hit: Array = main.towers.filter(func(t): return t.team != team and t.hp > 0.0 and pos.distance_to(t.position) - t.radius_hit() <= radius)
	return AiBrain.tower_value(main, team, hit, dmg, profile)


static func _control_value(foes: Array, time: float, share: float = 1.0) -> float:
	var total := 0.0
	for o in foes:
		total += AiBrain.unit_value(o) * (CONTROL_ENGAGED if o.in_reach else CONTROL_IDLE)
	return total * clampf(time / CONTROL_TIME, 0.0, 1.0) * share


# Renforts : ce que chaque allié concerné y gagne. La rage compte pendant un combat, la hâte surtout pour rejoindre
# l'ennemi, la garde et le bouclier selon les coups qu'ils épargnent.
static func _buff_value(main, u, h: Dictionary) -> float:
	var r := float(h["radius"])
	var total := 0.0
	for a in main.units:
		if a.team != u.team or a.hp <= 0.0 or u.position.distance_to(a.position) - a.radius_hit() > r:
			continue
		var fighting := _fights(main, a)
		var gain := 0.0
		for s in h["statuses"]:
			var time := clampf(float(s[1]) / CONTROL_TIME, 0.0, 1.0)
			match String(s[0]):
				"rage":
					gain += (float(s[2]) - 1.0) * time if fighting else 0.0
				"haste":
					if not a.is_building:
						gain += (float(s[2]) - 1.0) * time * (0.1 if fighting else 0.3)
				"guard":
					gain += (1.0 - float(s[2])) * time if fighting else 0.0
				"shield":
					gain += clampf(float(s[2]) / maxf(a.max_hp, 1.0), 0.0, 1.0) * (0.8 if fighting else 0.2)
		total += AiBrain.unit_value(a) * gain
	return total


# Ce que valent des créatures invoquées, comme AiBrain.unit_value les comptera une fois sur le plateau.
static func _tokens_value(main, team: int, level: int, h: Dictionary) -> float:
	var hp := float(h["token"].get("hp", 0.0)) * Profile.stat_mult(level)
	return float(h["count"]) * clampf(hp / main.ref_mult(team) / 350.0, 0.2, 2.5)


# Ce que rapporte maintenant la capacité de la troupe héroïque `u`.
static func value(main, u, profile: Dictionary = {}) -> float:
	var h: Dictionary = u.d["hero_ability"]
	var r := float(h["radius"])
	match h["ability"]:
		"volley":
			return _damage_value(_enemies_in_area(main, u.team, u.position, r), float(h["dmg"])) + _towers_value(main, u.team, u.position, r, float(h["dmg"]), profile)
		"quake":
			var shaken := _enemies_in_area(main, u.team, u.position, r)
			return _damage_value(shaken, float(h["dmg"])) + _control_value(_not_stunned(shaken), float(h["time"])) + _towers_value(main, u.team, u.position, r, float(h["dmg"]), profile)
		"blizzard", "terror":
			return _control_value(_not_stunned(_enemies_in_area(main, u.team, u.position, r)), float(h["time"]))
		"roots":
			return _control_value(_enemies_in_area(main, u.team, u.position, r).filter(func(o): return o.root_t <= 0.0 and o.stun_t <= 0.0), float(h["time"]), ROOT_SHARE)
		"impulse":
			var swept: Array = _enemies_near(main, u.team, u.position, r).filter(func(o): return not o.is_building)
			return _control_value(swept, 2.0) + (_damage_value(swept, float(h["dmg"])) if h.has("dmg") else 0.0)
		"inferno", "acid":
			# une zone qui dure : les ennemis en sortent souvent avant la fin
			return _damage_value(_enemies_in_area(main, u.team, u.position, r), float(h["dps"]) * float(h["time"]) * 0.55)
		"snipe":
			var best = null
			for o in _enemies_near(main, u.team, u.position, r):
				if best == null or o.hp > best.hp:
					best = o
			return 0.0 if best == null else _damage_value([best], float(h["dmg"]))
		"buff_allies":
			return _buff_value(main, u, h)
		"summon":
			return _tokens_value(main, u.team, int(u.d.get("level", 1)), h)
		"clone":
			return AiBrain.unit_value(u) * 0.6
	return 0.0


# Ce que rapporte maintenant le déclenchement de la marque `z`.
static func mark_value(main, z, profile: Dictionary = {}) -> float:
	var c: Dictionary = z.click
	var r := float(c["radius"])
	match c["ability"]:
		"heal_burst":
			var healed := 0.0
			for o in main.units:
				if o.team == z.team and o.hp > 0.0 and z.position.distance_to(o.position) <= r:
					healed += clampf(minf(o.max_hp - o.hp, float(c["heal"])) / (380.0 * main.ref_mult(z.team)), 0.0, 2.5)
			return healed
		"fire_burst", "burst":
			var struck := _enemies_in_area(main, z.team, z.position, r)
			var total := _damage_value(struck, float(c["dmg"])) + _towers_value(main, z.team, z.position, r, float(c["dmg"]) * z.tower_factor, profile)
			if c["ability"] == "burst":
				total += _control_value(_not_stunned(struck), float(c["time"]))
			return total
		"stasis":
			return _control_value(_not_stunned(_enemies_in_area(main, z.team, z.position, r)), float(c["time"]))
	return 0.0


# Ennemis dont le centre est à moins de `radius` (déclenchement, poussée, tir de précision).
static func _enemies_near(main, team: int, pos: Vector2, radius: float) -> Array:
	return main.units.filter(func(o): return o.team != team and o.hp > 0.0 and pos.distance_to(o.position) <= radius)


# Ennemis touchés par une zone de dégâts ou d'effet : leur bord suffit (comme damage_area et status_area).
static func _enemies_in_area(main, team: int, pos: Vector2, radius: float) -> Array:
	return main.units.filter(func(o): return o.team != team and o.hp > 0.0 and pos.distance_to(o.position) - o.radius_hit() <= radius)


static func _not_stunned(foes: Array) -> Array:
	return foes.filter(func(o): return o.stun_t <= 0.0)


# Vrai si la troupe `o` est en train de frapper une troupe (ou, avec `towers_only`, une tour) du camp `team`.
static func _attacks(o, team: int, towers_only: bool = false) -> bool:
	if not o.in_reach or o.target == null or not is_instance_valid(o.target) or o.target.team != team:
		return false
	return not towers_only or "kind" in o.target


static func _worth_damage(team: int, foes: Array, dmg: float) -> bool:
	if foes.size() >= 2:
		return true
	return foes.size() == 1 and (foes[0].hp + foes[0].shield <= dmg or _attacks(foes[0], team, true))


static func _worth_control(team: int, foes: Array) -> bool:
	if foes.size() >= 2:
		return true
	return foes.size() == 1 and _attacks(foes[0], team)


# Le tir vise l'ennemi qui a le plus de points de vie : il ne doit pas être gaspillé sur une petite cible.
static func _worth_snipe(foes: Array, dmg: float) -> bool:
	var most := 0.0
	for o in foes:
		most = maxf(most, o.hp + o.shield)
	return most >= dmg * SNIPE_WORTH


static func _worth_buff(main, u, h: Dictionary) -> bool:
	var haste_only: bool = h["statuses"].all(func(s): return String(s[0]) == "haste")
	var r := float(h["radius"])
	for a in main.units:
		if a.team != u.team or a.hp <= 0.0 or u.position.distance_to(a.position) - a.radius_hit() > r:
			continue
		if haste_only:
			if not a.is_building and not _fights(main, a):
				return true
		elif _fights(main, a):
			return true
	return false


# Un allié combat quand il frappe un ennemi, ou quand un ennemi (troupe ou tour) le frappe.
static func _fights(main, a) -> bool:
	if a.in_reach and a.target != null and is_instance_valid(a.target) and a.target.team != a.team:
		return true
	for o in main.units:
		if o.team != a.team and o.hp > 0.0 and o.in_reach and o.target == a:
			return true
	for t in main.towers:
		if t.team != a.team and t.hp > 0.0 and t.target == a:
			return true
	return false
