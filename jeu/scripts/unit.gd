extends Node2D
# Troupe déployée dans l'arène. Les capacités viennent des champs de la fiche (d).
# Champs optionnels : regen, regen_share, slow_on_hit, slow_splash, splash, puddle,
# hero_ability (capacité active du héros), evolved (forme évolution active).

const Lib := preload("res://scripts/draw_lib.gd")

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
	face =Vector2.RIGHT if team == 0 else Vector2.LEFT
	if d.has("hero_ability"):
		hero_cd = 3.0


func radius_hit() -> float:
	return d["radius"]


func take_damage(a: float) -> void:
	hp -= a
	idle_t = 0.0
	hit_t = 0.1


func apply_status(kind: String, dur: float, val: float = 1.0) -> void:
	match kind:
		"slow":
			if slow_t <= 0.0:
				slow_mult = val
			else:
				slow_mult = minf(slow_mult, val)
			slow_t = maxf(slow_t, dur)
		"stun":
			stun_t = maxf(stun_t, dur)
		"root":
			root_t = maxf(root_t, dur)


func _attack() -> void:
	idle_t = 0.0
	var tp: Vector2 = target.position
	var dmg: float = d["dmg"]
	if d.has("splash"):
		main.damage_area(team, tp, float(d["splash"]), dmg)
	else:
		target.take_damage(dmg)
	if d.has("slow_on_hit"):
		var s: Dictionary = d["slow_on_hit"]
		target.apply_status("slow", float(s["time"]), float(s["mult"]))
		if d.has("slow_splash"):
			main.status_area(team, tp, float(d["slow_splash"]), "slow", float(s["time"]), float(s["mult"]))
	if d.has("puddle"):
		var p: Dictionary = d["puddle"]
		main.add_zone(team, tp, float(p["radius"]), float(p["time"]), float(p["dps"]), Color(0.95, 0.5, 0.15, 0.35))
	cd = d["atk_speed"]
	var fcol := Color(0.7, 0.85, 1.0) if team == 0 else Color(1.0, 0.65, 0.55)
	if float(d["range"]) > 30.0:
		main.fx.projectile(position + face * float(d["radius"]), tp, Color(d["color"]).lightened(0.4))
	else:
		main.fx.ring(tp, 18.0, Color(1, 1, 1), 0.18)
	main.fx.text(tp, str(int(dmg)), fcol)


func tick(delta: float) -> void:
	hit_t = maxf(0.0, hit_t - delta)
	hero_cd = maxf(0.0, hero_cd - delta)
	slow_t = maxf(0.0, slow_t - delta)
	stun_t = maxf(0.0, stun_t - delta)
	root_t = maxf(0.0, root_t - delta)
	idle_t += delta
	var sm := slow_mult if slow_t > 0.0 else 1.0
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
	if is_building:
		if d.has("aura_slow"):
			var a: Dictionary = d["aura_slow"]
			main.status_area(team, position, float(a["radius"]), "slow", 0.3, float(a["mult"]))
		queue_redraw()
		return
	if stun_t > 0.0:
		queue_redraw()
		return
	cd = maxf(0.0, cd - delta * sm)
	if target != null and (not is_instance_valid(target) or target.hp <= 0.0):
		target = null
	if target == null or d["targets"] == "all":
		target = main.find_target(self)
	if target == null:
		queue_redraw()
		return
	var tp: Vector2 = target.position
	var dist: float = position.distance_to(tp) - target.radius_hit()
	var to_t := tp - position
	if to_t.length() > 1.0:
		face = to_t.normalized()
	if dist <= d["range"] + d["radius"]:
		if cd <= 0.0:
			_attack()
	elif root_t <= 0.0:
		var wp: Vector2 = main.waypoint(position, tp)
		var dir := wp - position
		if dir.length() > 1.0:
			face = dir.normalized()
		var step: float = d["speed"] * delta * sm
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


func _draw() -> void:
	var r: float = d["radius"]
	var ring := Color(0.2, 0.5, 1.0) if team == 0 else Color(0.95, 0.25, 0.25)
	if is_building:
		Lib.draw_building(self, r, d["color"], ring)
		if life_total > 0.0:
			draw_arc(Vector2.ZERO, r + 4.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(life_t / life_total, 0.0, 1.0), 24, Color(1, 1, 1, 0.7), 2.0)
	else:
		Lib.draw_body(self, r, d["color"], ring, face, d.get("icon", ""), hit_t / 0.1)
	if int(d["count"]) == 1:
		var nm: String = d["name"]
		draw_string_outline(ThemeDB.fallback_font, Vector2(-45, r + 14), nm, HORIZONTAL_ALIGNMENT_CENTER, 90, 11, 3, Color(0, 0, 0, 0.8))
		draw_string(ThemeDB.fallback_font, Vector2(-45, r + 14), nm, HORIZONTAL_ALIGNMENT_CENTER, 90, 11, Color(1, 1, 1, 0.95))
	if slow_t > 0.0:
		draw_arc(Vector2.ZERO, r + 2.0, 0, TAU, 20, Color(0.6, 0.9, 1.0, 0.9), 2.0)
	if root_t > 0.0:
		draw_arc(Vector2.ZERO, r + 4.0, 0, TAU, 20, Color(0.5, 0.35, 0.15, 0.95), 3.0)
	if stun_t > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(-6, -r - 12), "***", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 0.4))
	if d.get("evolved", false):
		draw_circle(Vector2(r - 2, -r + 2), 4.0, Color(0.4, 1.0, 0.5))
	if d.has("hero_ability"):
		if hero_cd <= 0.0:
			draw_arc(Vector2.ZERO, r + 5.0, 0, TAU, 24, Color(1.0, 0.85, 0.2), 3.0)
		else:
			var h: Dictionary = d["hero_ability"]
			var frac := 1.0 - hero_cd / maxf(0.1, float(h["cooldown"]))
			draw_arc(Vector2.ZERO, r + 5.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(frac, 0.0, 1.0), 24, Color(0.6, 0.55, 0.2), 3.0)
	if hp < max_hp:
		var w := maxf(24.0, r * 2.0)
		var y := -r - 9.0
		draw_rect(Rect2(-w / 2.0, y, w, 5.0), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-w / 2.0, y, w * clampf(hp / max_hp, 0.0, 1.0), 5.0), ring)
