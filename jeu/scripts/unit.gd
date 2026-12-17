extends Node2D
# Troupe ou bâtiment déployé dans l'arène. Les capacités viennent des champs de la fiche (d).
# Champs optionnels : regen, regen_share, slow_on_hit, slow_splash, splash, puddle, trail, shield, shield_regen,
# burst, frenzy, enrage, mark, guard_aura, lifesteal, aura_dps, chain, charge, knockback, haste_aura,
# aura_slow, heal_aura, thorns, execute, stun_every, ramp, pull, giant_slayer, stealth, death_blast, death_zone, death_token, revives, spawn_token,
# hero_ability (capacité active du héros), evolved (forme évolution active).

const Lib := preload("res://scripts/draw_lib.gd")
const Art := preload("res://scripts/art.gd")
const Anim := preload("res://scripts/anim.gd")

var team := 0
var face := Vector2.RIGHT
var hit_t := 0.0
var d := {}
var hp := 0.0
var max_hp := 0.0
var cd := 0.0
var main
var target = null
var flash_to := Vector2.ZERO
var flash_t := 0.0
var slow_t := 0.0
var slow_mult := 1.0
var stun_t := 0.0
var root_t := 0.0
var idle_t := 0.0
var hero_cd := 0.0
var revives_left := 0
var is_building := false
var life_total := 0.0
var life_t := 0.0
var trail_t := 0.0
# Statuts du lot 2
var shield := 0.0
var shield_max := 0.0
var shield_idle := 0.0
var vuln_t := 0.0
var vuln_mult := 0.0  # bonus de dégâts subis (0,2 = +20 %)
var guard_t := 0.0
var guard_mult := 1.0  # multiplicateur de dégâts subis (0,85 = -15 %)
var haste_t := 0.0
var haste_mult := 1.0
var rage_t := 0.0
var rage_mult := 1.0
# Effets chiffrés en cours, chacun avec sa durée : nom -> [[valeur, temps restant], …].
# Les champs « *_mult » et « *_t » ci-dessus reflètent le plus fort et le temps qu'il lui reste.
var _effects := {}
# nom -> [préfixe des champs, valeur sans effet, true si la plus petite valeur est la plus forte]
const VALUED_EFFECTS := {
	"slow": ["slow", 1.0, true], "guard": ["guard", 1.0, true], "haste": ["haste", 1.0, false],
	"rage": ["rage", 1.0, false], "vulnerable": ["vuln", 0.0, false],
}
var frenzy_hits := 0
var attack_count := 0
var stealthed := false  # furtif : ni les troupes ni les tours ne le voient tant qu'il n'a pas frappé
var ramp_stacks := 0  # coups consécutifs sur la même cible (dégâts croissants)
var _ramp_target = null
var charge_dist := 0.0  # élan accumulé en marchant, dépensé par le coup suivant (charge)
var spawn_t := 1.0
# Animation
var age := 0.0
var move_amt := 0.0
var walk_dist := 0.0  # distance totale parcourue : choisit l'image du cycle de marche
var atk_anim := 0.0
var in_reach := false  # la cible est à portée de coup : la troupe se bat
var _last_pos := Vector2.ZERO
# Verrouillage de cible : une troupe qui attaque ne change plus de cible tant qu'elle est vivante,
# sauf étourdissement ou éclair (voir reset_aggro).
var locked := false


func setup(t: int, data: Dictionary, m) -> void:
	team = t
	d = data
	main = m
	max_hp = data["hp"]
	hp = max_hp
	cd = 0.6
	revives_left = int(data.get("revives", 0))
	is_building = data.get("type", "troop") == "building"
	life_total = float(data.get("lifetime", data.get("expire", 0.0)))
	life_t = life_total
	shield_max = float(data.get("shield", 0.0))
	shield = shield_max
	stealthed = bool(data.get("stealth", false))
	face = Vector2.RIGHT if team == 0 else Vector2.LEFT
	_last_pos = position
	if d.has("hero_ability"):
		hero_cd = 3.0


func radius_hit() -> float:
	return d["radius"]


func take_damage(a: float) -> void:
	var dmg := a
	if vuln_t > 0.0:
		dmg *= 1.0 + vuln_mult
	if guard_t > 0.0:
		dmg *= guard_mult
	shield_idle = 0.0
	if shield > 0.0:
		var absorbed := minf(shield, dmg)
		shield -= absorbed
		dmg -= absorbed
	hp -= dmg
	idle_t = 0.0
	hit_t = 0.1


# Auras portées par la troupe ou le bâtiment.
func _tick_auras(delta: float) -> void:
	if d.has("haste_aura"):
		var ha: Dictionary = d["haste_aura"]
		main.ally_status_area(team, position, float(ha["radius"]), "haste", 0.3, float(ha["mult"]))
	if d.has("aura_dps"):
		var ad: Dictionary = d["aura_dps"]
		main.damage_area(team, position, float(ad["radius"]), float(ad["dps"]) * delta)
	if d.has("aura_slow"):
		var sl: Dictionary = d["aura_slow"]
		main.status_area(team, position, float(sl["radius"]), "slow", 0.3, float(sl["mult"]))
	if d.has("heal_aura"):
		var he: Dictionary = d["heal_aura"]
		main.heal_area(team, position, float(he["radius"]), float(he["hps"]) * delta)


# Dégâts renforcés selon la cible : achèvement, chasseur de géants, acharnement sur la même cible.
func _boosted_damage(foe, dmg: float) -> float:
	var out := dmg
	if d.has("ramp"):
		if foe != _ramp_target:
			_ramp_target = foe
			ramp_stacks = 0
		out *= minf(float(d["ramp"]["max"]), 1.0 + float(d["ramp"]["step"]) * ramp_stacks)
		ramp_stacks += 1
	if d.has("execute") and foe.hp <= foe.max_hp * float(d["execute"]["hp_frac"]):
		out *= float(d["execute"]["mult"])
	if d.has("giant_slayer") and not ("kind" in foe):
		out += foe.max_hp * float(d["giant_slayer"])
	return out


func _deal(foe, at: Vector2, dmg: float) -> void:
	if d.has("splash"):
		main.damage_area(team, at, float(d["splash"]), dmg)
	else:
		foe.take_damage(dmg)


func _slow_hit(foe, at: Vector2) -> void:
	if not d.has("slow_on_hit"):
		return
	var s: Dictionary = d["slow_on_hit"]
	foe.apply_status("slow", float(s["time"]), float(s["mult"]))
	if d.has("slow_splash"):
		main.status_area(team, at, float(d["slow_splash"]), "slow", float(s["time"]), float(s["mult"]))


func _stun_hit(foe) -> void:
	if d.has("stun_every") and attack_count % int(d["stun_every"]["every"]) == 0:
		foe.apply_status("stun", float(d["stun_every"]["time"]))
		if foe.has_method("reset_aggro"):
			foe.reset_aggro()


# Effets d'un coup porté par la troupe : étourdissement, attraction, épines de la cible.
func _after_hit(foe) -> void:
	_stun_hit(foe)
	if "kind" in foe:
		return
	if d.has("pull") and not foe.is_building:
		var gap: float = foe.position.distance_to(position) - foe.radius_hit() - float(d["radius"])
		if gap > 0.0:
			foe.position = foe.position.move_toward(position, minf(float(d["pull"]), gap))
	# Épines : seul un attaquant au corps à corps se pique.
	if foe.d.has("thorns") and float(d["range"]) <= 30.0:
		take_damage(float(foe.d["thorns"]["dmg"]))


# Invoque des jetons à intervalle régulier (Nid de ronces, Nécromancienne).
func _tick_spawner(delta: float) -> void:
	if not d.has("spawn_token"):
		return
	spawn_t -= delta
	if spawn_t <= 0.0:
		spawn_t = float(d["spawn_interval"])
		main.spawn_token(team, d["spawn_token"], position + Vector2(face.x * (radius_hit() + 14.0), randf_range(-16.0, 16.0)), int(d.get("level", 1)))


# Bâtiment armé : tire sur la troupe ennemie la plus proche à sa portée.
func _tick_turret(delta: float) -> void:
	if stun_t > 0.0:
		return
	cd = maxf(0.0, cd - delta * (slow_mult if slow_t > 0.0 else 1.0) * attack_speed_factor())
	if cd > 0.0:
		return
	var foe = main.nearest_enemy_unit(team, position, float(d["range"]))
	if foe == null:
		return
	cd = d["atk_speed"]
	face = (foe.position - position).normalized()
	attack_count += 1
	var at: Vector2 = foe.position
	_deal(foe, at, float(d["dmg"]))
	_slow_hit(foe, at)
	if d.has("chain"):
		target = foe
		_chain_attack(at, float(d["dmg"]))
		target = null
	_stun_hit(foe)
	Sfx.play("tower_shoot")
	main.fx.projectile(position + Vector2(0, -radius_hit()), foe.position, Color(d["color"]).lightened(0.4))
	main.fx.text(foe.position, str(int(d["dmg"])), Color(0.7, 0.85, 1.0) if team == 0 else Color(1.0, 0.65, 0.55))


# Ricochet : après la cible, l'attaque saute d'ennemi en ennemi, de moins en moins forte.
func _chain_attack(from: Vector2, dmg: float) -> void:
	var c: Dictionary = d["chain"]
	var hit: Array = [target]
	var cur := from
	var power := dmg
	for i in int(c["targets"]) - 1:
		var best = null
		var bd := float(c["reach"])
		for e in main.units:
			if e.team == team or e.hp <= 0.0 or e.stealthed or hit.has(e):
				continue
			var dist: float = cur.distance_to(e.position)
			if dist <= bd:
				bd = dist
				best = e
		if best == null:
			return
		power *= float(c["falloff"])
		best.take_damage(power)
		main.fx.bolt(cur, best.position)
		hit.append(best)
		cur = best.position


# Recul : repousse une troupe frappée (ni les bâtiments ni les tours).
func _knock_back(foe, push: float) -> void:
	if "kind" in foe or foe.is_building:
		return
	var away: Vector2 = (foe.position - position).normalized()
	foe.position = (foe.position + away * push).clamp(main.ARENA.position + Vector2(10, 10), main.ARENA.end - Vector2(10, 10))


# Règle de ciblage : le verrouillage ne vaut que pendant que la troupe attaque, c'est-à-dire tant que sa cible est à portée
# de coup. Dès qu'elle n'attaque plus, elle reprend à chaque instant la troupe ennemie la plus proche (voir find_target).
func _release_unreachable_target() -> void:
	if locked and target != null and position.distance_to(target.position) - target.radius_hit() > d["range"] + d["radius"]:
		locked = false


# Annule le verrouillage : la troupe choisira à nouveau sa cible (étourdissement, éclair).
func reset_aggro() -> void:
	locked = false
	target = null


func add_shield(amount: float) -> void:
	shield += amount
	shield_idle = 0.0


func apply_status(kind: String, dur: float, val: float = 1.0) -> void:
	if VALUED_EFFECTS.has(kind):
		_add_effect(kind, dur, val)
		return
	match kind:
		"stun":
			stun_t = maxf(stun_t, dur)
			reset_aggro()
		"root":
			root_t = maxf(root_t, dur)
		"shield":
			add_shield(val)


# Une même valeur réappliquée prolonge l'effet ; une autre valeur s'ajoute à côté, avec sa propre durée.
func _add_effect(kind: String, dur: float, val: float) -> void:
	var list: Array = _effects.get(kind, [])
	var known := false
	for e in list:
		if is_equal_approx(e[0], val):
			e[1] = maxf(e[1], dur)
			known = true
			break
	if not known:
		list.append([val, dur])
	_effects[kind] = list
	_refresh_effect(kind)


func _tick_effects(delta: float) -> void:
	for kind in _effects.keys():
		var list: Array = _effects[kind]
		for k in range(list.size() - 1, -1, -1):
			list[k][1] -= delta
			if list[k][1] <= 0.000001:
				list.remove_at(k)
		_refresh_effect(kind)


# Seul le plus fort des effets en cours agit (ils ne s'additionnent pas).
func _refresh_effect(kind: String) -> void:
	var info: Array = VALUED_EFFECTS[kind]
	var value: float = info[1]
	var left := 0.0
	for e in _effects.get(kind, []):
		var stronger: bool = e[0] < value if info[2] else e[0] > value
		if left <= 0.0 or stronger:
			value = e[0]
			left = e[1]
	set(info[0] + "_mult", value)
	set(info[0] + "_t", left)


# Multiplicateur de vitesse d'attaque dû à la frénésie : monte à chaque coup jusqu'au plafond.
func frenzy_factor() -> float:
	if not d.has("frenzy"):
		return 1.0
	var f: Dictionary = d["frenzy"]
	return clampf(float(f["start"]) + float(f["step"]) * float(frenzy_hits), 0.0, float(f["max"]))


func enraged() -> bool:
	return d.has("enrage") and hp <= max_hp * float(d["enrage"]["hp_frac"])


func attack_speed_factor() -> float:
	var f := (rage_mult if rage_t > 0.0 else 1.0) * frenzy_factor()
	if enraged():
		f *= float(d["enrage"]["atk_mult"])
	return f


# Vrai quand la troupe a pris assez d'élan : elle accélère et son prochain coup est renforcé.
func is_charged() -> bool:
	return d.has("charge") and charge_dist >= float(d["charge"]["distance"])


func move_speed_factor() -> float:
	var f := (slow_mult if slow_t > 0.0 else 1.0) * (haste_mult if haste_t > 0.0 else 1.0)
	if is_charged():
		f *= float(d["charge"].get("speed", 1.0))
	if enraged():
		f *= float(d["enrage"]["speed_mult"])
	return f


func _attack() -> void:
	idle_t = 0.0
	atk_anim = 1.0
	locked = true
	attack_count += 1
	var tp: Vector2 = target.position
	var dmg: float = d["dmg"]
	if is_charged():
		dmg *= float(d["charge"]["mult"])
		main.fx.ring(tp, 34.0, Color(1.0, 0.85, 0.3), 0.3)
	charge_dist = 0.0
	stealthed = false
	dmg = _boosted_damage(target, dmg)
	# Rafale : une attaque sur N touche deux fois.
	var hits := 1
	if d.has("burst") and attack_count % int(d["burst"]["every"]) == 0:
		hits = 2
	for i in hits:
		_deal(target, tp, dmg)
	if d.has("chain"):
		_chain_attack(tp, dmg)
	if d.has("knockback"):
		_knock_back(target, float(d["knockback"]))
	_after_hit(target)
	if d.has("lifesteal"):
		hp = minf(max_hp, hp + dmg * hits * float(d["lifesteal"]))
	_slow_hit(target, tp)
	if d.has("mark"):
		var mk: Dictionary = d["mark"]
		target.apply_status("vulnerable", float(mk["time"]), float(mk["bonus"]))
	if d.has("puddle"):
		var p: Dictionary = d["puddle"]
		main.add_zone(team, tp, float(p["radius"]), float(p["time"]), float(p["dps"]), Color(0.95, 0.5, 0.15, 0.35))
	frenzy_hits += 1
	cd = d["atk_speed"]
	var fcol := Color(0.7, 0.85, 1.0) if team == 0 else Color(1.0, 0.65, 0.55)
	if float(d["range"]) > 30.0:
		Sfx.play("shoot")
		main.fx.projectile(position + face * float(d["radius"]), tp, Color(d["color"]).lightened(0.4))
		if hits == 2:
			main.fx.projectile(position + face * float(d["radius"]) + Vector2(0, 6), tp, Color(d["color"]).lightened(0.4))
	else:
		Sfx.play("hit")
		main.fx.ring(tp, 18.0, Color(1, 1, 1), 0.18)
		main.fx.burst(tp, Color(1.0, 0.95, 0.7), 4, 22.0, 0.25)
	main.fx.text(tp, str(int(dmg * hits)), fcol)


func tick(delta: float) -> void:
	age += delta
	atk_anim = maxf(0.0, atk_anim - delta / Anim.ATTACK_TIME)
	var stepped := position.distance_to(_last_pos)
	var moved := stepped > 0.05
	if moved:
		walk_dist += stepped
	_last_pos = position
	move_amt = move_toward(move_amt, 1.0 if moved else 0.0, delta * 8.0)
	hit_t = maxf(0.0, hit_t - delta)
	hero_cd = maxf(0.0, hero_cd - delta)
	stun_t = maxf(0.0, stun_t - delta)
	root_t = maxf(0.0, root_t - delta)
	_tick_effects(delta)
	idle_t += delta
	# Le bouclier se reforme après un moment sans dégâts (évolution de la Sentinelle).
	var reform := float(d.get("shield_regen", 0.0))
	if reform > 0.0:
		shield_idle += delta
		if shield_idle >= reform and shield < shield_max:
			shield = shield_max
	var slow_f := slow_mult if slow_t > 0.0 else 1.0
	var regen: float = d.get("regen", 0.0)
	if regen > 0.0:
		if idle_t >= 2.0 and hp < max_hp:
			hp = minf(max_hp, hp + regen * delta)
		if d.has("regen_share"):
			main.heal_area(team, position, float(d["regen_share"]), regen * 0.5 * delta)
	if life_total > 0.0:
		life_t -= delta
		if is_building:
			hp -= max_hp / life_total * delta
		if life_t <= 0.0:
			hp = 0.0
			return
	_tick_auras(delta)
	if is_building:
		if d.has("guard_aura"):
			var bg: Dictionary = d["guard_aura"]
			main.ally_status_area(team, position, float(bg["radius"]), "guard", 0.3, float(bg["mult"]))
		_tick_spawner(delta)
		if float(d["dmg"]) > 0.0:
			_tick_turret(delta)
		queue_redraw()
		return
	if d.has("guard_aura"):
		var g: Dictionary = d["guard_aura"]
		main.ally_status_area(team, position, float(g["radius"]), "guard", 0.3, float(g["mult"]))
	if stun_t > 0.0:
		in_reach = false
		queue_redraw()
		return
	_tick_spawner(delta)
	cd = maxf(0.0, cd - delta * slow_f * attack_speed_factor())
	if target != null and (not is_instance_valid(target) or target.hp <= 0.0):
		target = null
		locked = false
	_release_unreachable_target()
	if target == null or (d["targets"] == "all" and not locked):
		target = main.find_target(self)
	if target == null:
		in_reach = false
		queue_redraw()
		return
	var tp: Vector2 = target.position
	var dist: float = position.distance_to(tp) - target.radius_hit()
	var to_t := tp - position
	if to_t.length() > 1.0:
		face = to_t.normalized()
	in_reach = dist <= d["range"] + d["radius"]
	if in_reach:
		if cd <= 0.0:
			_attack()
	elif root_t <= 0.0:
		var wp: Vector2 = main.waypoint(position, tp)
		var dir := wp - position
		if dir.length() > 1.0:
			face = dir.normalized()
		var step: float = d["speed"] * delta * move_speed_factor()
		charge_dist += minf(step, dir.length())
		if dir.length() > step:
			position += dir.normalized() * step
		else:
			position = wp
		if d.has("trail"):
			trail_t -= delta
			if trail_t <= 0.0:
				var tr: Dictionary = d["trail"]
				trail_t = float(tr["interval"])
				main.add_zone(team, position, float(tr["radius"]), float(tr["time"]), float(tr["dps"]), Color(1.0, 0.5, 0.1, 0.4))
	queue_redraw()


# Forme spéciale : évolution active (violet) et/ou capacité de héros (jaune).
func form_state() -> Array:
	return [bool(d.get("evolved", false)), d.has("hero_ability")]


func _anim_time() -> float:
	return Time.get_ticks_msec() / 1000.0 + float(get_instance_id() % 50) / 10.0


# Vrai quand la troupe marche et possède un cycle de marche dessiné.
func is_walking() -> bool:
	return move_amt > 0.25 and not Art.walk_textures(String(d.get("art_id", ""))).is_empty()


# Image d'attaque à montrer : 0 préparation (juste avant le coup), 1 frappe, 2 retour, -1 pas d'attaque.
func attack_frame() -> int:
	if atk_anim > Anim.STRIKE_UNTIL:
		return 1
	if atk_anim > 0.0:
		return 2
	if in_reach and cd <= Anim.WINDUP_TIME:
		return 0
	return -1


# Vrai quand la troupe montre une image d'attaque dessinée.
func is_attack_pose() -> bool:
	return attack_frame() >= 0 and not Art.attack_textures(String(d.get("art_id", ""))).is_empty()


# Image à afficher : attaque, sinon cycle de marche (selon la distance parcourue), sinon image fixe de la direction regardée.
func sprite_texture() -> Texture2D:
	var id := String(d["art_id"])
	var dir := Art.dir_index(face)
	if is_attack_pose():
		return Art.attack_textures(id)[attack_frame() * Art.DIRECTIONS + dir]
	if is_walking():
		var frame := int(walk_dist / Anim.STEP_PX) % Art.WALK_FRAMES
		return Art.walk_textures(id)[frame * Art.DIRECTIONS + dir]
	return Art.unit_textures(id)[dir]


func has_art() -> bool:
	return not is_building and Art.has_unit_art(String(d.get("art_id", "")))


func has_building_art() -> bool:
	return is_building and Art.building_texture(String(d.get("art_id", ""))) != null


# Troupe illustrée : ombre, anneau d'équipe sous les pieds, puis l'image de la direction regardée.
func _draw_sprite(r: float, ring: Color) -> void:
	var feet := Vector2(0.0, r * 0.6)
	draw_set_transform(feet, 0.0, Vector2(1.0, 0.42))
	draw_circle(Vector2(2, 2), r * 1.05, Color(0, 0, 0, 0.28))
	draw_arc(Vector2.ZERO, r * 1.1, 0, TAU, 28, ring, 3.0)
	draw_set_transform(Vector2.ZERO)
	var tex: Texture2D = sprite_texture()
	var fs := form_state()
	var evo: bool = fs[0]
	var hero: bool = fs[1]
	var t := _anim_time()
	if evo or hero:
		Lib.draw_form_ground(self, r, evo, hero, t)
	# pose animée : déformation autour des pieds
	# avec de vraies images de marche, le rebond vient des images : on ne le double pas par code
	var attacking := is_attack_pose()
	# avec de vraies images d'attaque, l'élan par code reste discret
	var pose := Anim.pose(0.0 if is_walking() or attacking else move_amt, t, atk_anim * (0.3 if attacking else 1.0), age, face)
	draw_set_transform(feet + pose["offset"], 0.0, pose["scale"])
	var rect := Art.attack_rect(r) if attacking else Art.sprite_rect(r)
	rect.position -= feet
	if evo or hero:
		Lib.draw_halo_texture(self, tex, rect, evo, hero, t)
	draw_texture_rect(tex, rect, false, Lib.tint_for(evo, hero))
	draw_set_transform(Vector2.ZERO)
	if evo or hero:
		Lib.draw_sparkles(self, Vector2(0, -r * 0.5), r, evo, hero, t, get_instance_id() % 100)
	if hit_t > 0.0:
		draw_circle(Vector2(0, -r * 0.4), r * 0.9, Color(1, 1, 1, 0.35 * clampf(hit_t / 0.1, 0.0, 1.0)))


func _draw() -> void:
	modulate.a = 0.45 if stealthed else 1.0
	var r: float = d["radius"]
	var ring := Color(0.2, 0.5, 1.0) if team == 0 else Color(0.95, 0.25, 0.25)
	if is_building:
		if has_building_art():
			var tex: Texture2D = Art.building_texture(String(d["art_id"]))
			draw_set_transform(Vector2(0, r * 0.5), 0.0, Vector2(1.0, 0.42))
			draw_circle(Vector2(2, 2), r * 1.05, Color(0, 0, 0, 0.28))
			draw_arc(Vector2.ZERO, r * 1.1, 0, TAU, 28, ring, 3.0)
			draw_set_transform(Vector2.ZERO)
			var bfs := form_state()
			var bt := _anim_time()
			if bfs[0] or bfs[1]:
				Lib.draw_form_ground(self, r, bfs[0], bfs[1], bt)
			var bfeet := Vector2(0.0, r * 0.5)
			var bpose := Anim.pose(0.0, bt, 0.0, age, Vector2.ZERO)
			draw_set_transform(bfeet, 0.0, bpose["scale"])
			var brect := Art.building_rect(r)
			brect.position -= bfeet
			if bfs[0] or bfs[1]:
				Lib.draw_halo_texture(self, tex, brect, bfs[0], bfs[1], bt)
			draw_texture_rect(tex, brect, false, Lib.tint_for(bfs[0], bfs[1]))
			draw_set_transform(Vector2.ZERO)
			if bfs[0] or bfs[1]:
				Lib.draw_sparkles(self, Vector2(0, -r), r, bfs[0], bfs[1], bt, get_instance_id() % 100)
		else:
			Lib.draw_building(self, r, d["color"], ring)
		if life_total > 0.0:
			draw_arc(Vector2.ZERO, r + 4.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(life_t / life_total, 0.0, 1.0), 24, Color(1, 1, 1, 0.7), 2.0)
	elif has_art():
		_draw_sprite(r, ring)
	else:
		var ffs := form_state()
		var ft := _anim_time()
		if ffs[0] or ffs[1]:
			Lib.draw_form_ground(self, r, ffs[0], ffs[1], ft)
			Lib.draw_halo_circle(self, Vector2(0, -r * 0.1), r, ffs[0], ffs[1], ft)
		Lib.draw_body(self, r, d["color"], ring, face, d.get("icon", ""), hit_t / 0.1)
		if ffs[0] or ffs[1]:
			Lib.draw_sparkles(self, Vector2(0, -r * 0.3), r, ffs[0], ffs[1], ft, get_instance_id() % 100)
	if int(d["count"]) == 1:
		var nm: String = tr(d["name"])
		draw_string_outline(ThemeDB.fallback_font, Vector2(-45, r + 14), nm, HORIZONTAL_ALIGNMENT_CENTER, 90, 11, 3, Color(0, 0, 0, 0.8))
		draw_string(ThemeDB.fallback_font, Vector2(-45, r + 14), nm, HORIZONTAL_ALIGNMENT_CENTER, 90, 11, Color(1, 1, 1, 0.95))
	if slow_t > 0.0:
		draw_arc(Vector2.ZERO, r + 2.0, 0, TAU, 20, Color(0.6, 0.9, 1.0, 0.9), 2.0)
	if root_t > 0.0:
		draw_arc(Vector2.ZERO, r + 4.0, 0, TAU, 20, Color(0.5, 0.35, 0.15, 0.95), 3.0)
	if stun_t > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(-6, -r - 12), "***", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 0.4))
	if shield > 0.0:
		draw_arc(Vector2.ZERO, r + 3.0, 0, TAU, 24, Color(0.75, 0.9, 1.0, 0.95), 3.0)
	if guard_t > 0.0:
		draw_arc(Vector2.ZERO, r + 7.0, 0, TAU, 24, Color(0.35, 0.55, 1.0, 0.8), 2.0)
	if rage_t > 0.0 or enraged():
		draw_arc(Vector2.ZERO, r + 9.0, 0, TAU, 24, Color(1.0, 0.5, 0.15, 0.85), 2.0)
	if haste_t > 0.0:
		draw_arc(Vector2.ZERO, r + 11.0, 0, TAU, 24, Color(1.0, 0.95, 0.4, 0.8), 2.0)
	if vuln_t > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(r - 2, -r - 4), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 0.3, 0.3))
	if d.has("hero_ability"):
		if hero_cd <= 0.0:
			draw_arc(Vector2.ZERO, r + 5.0, 0, TAU, 24, Color(1.0, 0.85, 0.2), 3.0)
		else:
			var h: Dictionary = d["hero_ability"]
			var frac := 1.0 - hero_cd / maxf(0.1, float(h["cooldown"]))
			draw_arc(Vector2.ZERO, r + 5.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(frac, 0.0, 1.0), 24, Color(0.6, 0.55, 0.2), 3.0)
	# Barre de vie toujours visible, avec le niveau de la carte à gauche.
	var w := maxf(24.0, r * 2.0)
	var y := -r - 9.0
	draw_rect(Rect2(-w / 2.0, y, w, 5.0), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(-w / 2.0, y, w * clampf(hp / max_hp, 0.0, 1.0), 5.0), ring)
	Lib.draw_level_badge(self, Vector2(-w / 2.0 - 2.0, y + 2.5), int(d.get("level", 1)), ring)
