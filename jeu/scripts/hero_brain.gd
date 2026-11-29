extends RefCounted
# Quand l'IA utilise une capacité de héros : seulement si elle rapporte quelque chose à cet instant.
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
			return _worth_control(u.team, _enemies_near(main, u.team, u.position, r).filter(func(o): return not o.is_building))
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
