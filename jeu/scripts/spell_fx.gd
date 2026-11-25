extends Node2D
# Animations des sorts : on voit les objets que chaque sort représente (flèches qui pleuvent, rocher qui tombe, tornade...).
# Purement visuel : les dégâts et les effets restent gérés par le jeu. Les objets sont des images rendues par Blender
# (jeu/art/fx, voir outils/blender/fr_props.py). `frame()` décrit l'image à l'instant t sans rien dessiner : c'est testable.

const Art := preload("res://scripts/art.gd")
const Anim := preload("res://scripts/anim.gd")

# durées des sorts instantanés (les sorts de zone durent aussi longtemps que leur zone)
const INSTANT := {"eclair_chaine": 0.9, "tempete_eclairs": 1.3, "tonnerre": 1.0, "boule_roc": 1.0, "volee_fleches": 1.2,
	"hiver_eternel": 2.6, "egide": 1.3, "invasion_rats": 1.3}
const METEOR_AFTERMATH := 0.9
const BOLT_START := Vector2(0.0, -150.0)  # le nuage d'orage est au-dessus du premier ennemi frappé

var card_id := ""
var radius := 100.0
var duration := 1.0
var delay := 0.0  # météore : temps avant l'impact
var points: Array = []  # positions touchées (éclairs) ou protégées (égide), relatives au point visé
var seed_value := 0
var t := 0.0
var main


func setup(id: String, at: Vector2, r: float, dur: float, impact_delay: float, hit_points: Array, m) -> void:
	card_id = id
	position = at
	radius = r
	duration = maxf(dur, 0.1)
	delay = impact_delay
	main = m
	points = hit_points.map(func(p): return p - at)
	seed_value = int(at.x * 7.0 + at.y * 13.0) % 1000
	z_index = 40


# Durée de l'animation d'un sort d'après sa fiche.
static func duration_for(data: Dictionary) -> float:
	var id := String(data.get("id", ""))
	if data.get("spell_kind", "") == "meteor":
		return float(data["meteor_delay"]) + METEOR_AFTERMATH
	if data.has("zone_time") and data.get("spell_kind", "") != "shield_zone":
		return float(data["zone_time"])
	return float(INSTANT.get(id, 1.0))


func _process(delta: float) -> void:
	if main != null and main.state == "paused":
		return
	t += delta
	if t >= duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	for op in frame(card_id, radius, t, duration, delay, points, seed_value):
		match op["k"]:
			"sprite":
				var tex = Art.fx_texture(op["tex"])
				if tex == null:
					continue
				var s: Vector2 = op["size"]
				var mirror := Vector2(-1.0 if s.x < 0.0 else 1.0, 1.0)
				s = s.abs()
				draw_set_transform(op["pos"], op["rot"], mirror)
				draw_texture_rect(tex, Rect2(-s / 2.0, s), false, Color(1, 1, 1, op["alpha"]))
				draw_set_transform(Vector2.ZERO)
			"line":
				draw_polyline(op["points"], op["col"], op["width"])
			"disc":
				draw_circle(op["pos"], op["r"], op["col"])
			"arc":
				draw_arc(op["pos"], op["r"], op["from"], op["to"], 40, op["col"], op["width"])


# ---------- Briques ----------

static func _sprite(ops: Array, tex: String, pos: Vector2, size: float, alpha: float = 1.0, rot: float = 0.0, stretch: Vector2 = Vector2.ONE) -> void:
	if alpha <= 0.01 or size <= 1.0:
		return
	ops.append({"k": "sprite", "tex": tex, "pos": pos, "size": Vector2(size, size) * stretch, "rot": rot, "alpha": clampf(alpha, 0.0, 1.0)})


static func _disc(ops: Array, pos: Vector2, r: float, col: Color) -> void:
	if col.a > 0.01 and r > 0.3:
		ops.append({"k": "disc", "pos": pos, "r": r, "col": col})


static func _arc(ops: Array, pos: Vector2, r: float, col: Color, width: float, from: float = 0.0, to: float = TAU) -> void:
	if col.a > 0.01 and r > 0.5:
		ops.append({"k": "arc", "pos": pos, "r": r, "col": col, "width": width, "from": from, "to": to})


# Éclair en zigzag ; sa forme change plusieurs fois par seconde (step).
static func _bolt(ops: Array, a: Vector2, b: Vector2, step: int, key: int, alpha: float, width: float = 3.0) -> void:
	if alpha <= 0.01:
		return
	var pts := PackedVector2Array([a])
	var perp := (b - a).orthogonal().normalized()
	for i in range(1, 7):
		pts.append(a.lerp(b, i / 7.0) + perp * (_rand(key, i, step) - 0.5) * 30.0)
	pts.append(b)
	ops.append({"k": "line", "points": pts, "col": Color(1.0, 0.85, 0.3, 0.45 * alpha), "width": width * 3.2})
	ops.append({"k": "line", "points": pts, "col": Color(1.0, 1.0, 0.92, alpha), "width": width})


# Hasard reproductible entre 0 et 1.
static func _rand(a: int, b: int, c: int = 0) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233 + c * 37.719) * 43758.5453, 1.0)


# Point au hasard (reproductible) dans le disque de rayon r.
static func _spot(seed_v: int, i: int, r: float) -> Vector2:
	var angle := _rand(seed_v, i, 1) * TAU
	return Vector2(cos(angle), sin(angle)) * sqrt(_rand(seed_v, i, 2)) * r


static func _fade(t_now: float, dur: float, tail: float) -> float:
	return clampf((dur - t_now) / maxf(tail, 0.01), 0.0, 1.0)


static func _pop(age: float, time: float = 0.25) -> float:
	return 0.0 if age <= 0.0 else (1.0 if age >= time else Anim.ease_out_back(age / time))


# Éclats qui jaillissent d'un impact puis retombent.
static func _debris(ops: Array, seed_v: int, age: float, count: int, reach: float, size: float, life: float = 0.7) -> void:
	if age < 0.0 or age > life:
		return
	var k := age / life
	for i in count:
		var angle := TAU * i / float(count) + _rand(seed_v, i, 5)
		var speed := reach * (0.55 + 0.45 * _rand(seed_v, i, 6))
		var p := Vector2(cos(angle), sin(angle) * 0.6) * speed * k + Vector2(0, -70.0 * sin(PI * k))
		_sprite(ops, "rock_chip", p, size * (0.7 + 0.6 * _rand(seed_v, i, 7)), 1.0 - k * k, angle + age * 9.0)


# ---------- Chorégraphies ----------

static func frame(id: String, r: float, t_now: float, dur: float, impact: float, pts: Array, seed_v: int) -> Array:
	var ops: Array = []
	var end := _fade(t_now, dur, 0.35)
	var step := int(t_now * 18.0)
	match id:
		"eclair_chaine", "tempete_eclairs":
			var big := id == "tempete_eclairs"
			var targets: Array = pts if not pts.is_empty() else [Vector2.ZERO]
			var sky: Vector2 = targets[0] + BOLT_START
			var cloud_alpha := minf(1.0, t_now / 0.12) * end
			if big:
				for side in [-1.0, 0.0, 1.0]:
					var c: Vector2 = Vector2(side * r * 0.75, -170.0 - 22.0 * (1.0 - absf(side)))
					_sprite(ops, "storm_cloud", c + Vector2(sin(t_now * 3.0 + side) * 6.0, 0), 150.0, cloud_alpha)
					# éclairs perdus dans la zone
					if int(t_now * 9.0 + side * 3.0) % 3 == 0 and t_now < dur - 0.3:
						_bolt(ops, c + Vector2(0, 30), _spot(seed_v + int(t_now * 9.0), int(side) + 2, r), step, 40 + int(side), end * 0.8, 2.0)
			else:
				_sprite(ops, "storm_cloud", sky, 130.0 * _pop(t_now, 0.15), cloud_alpha)
			for i in targets.size():
				var start := 0.1 + i * (0.05 if big else 0.07)
				var age := t_now - start
				if age < 0.0 or age > 0.4:
					continue
				var from: Vector2 = (Vector2(targets[i].x * 0.4, -165.0) if big else sky + Vector2(0, 28)) if (i == 0 or big) else targets[i - 1]
				var a := 1.0 - age / 0.4
				_bolt(ops, from, targets[i], step, i, a, 3.5 if i == 0 else 2.6)
				_disc(ops, targets[i], 20.0 * a, Color(1.0, 0.97, 0.6, 0.7 * a))
		"tonnerre":
			_sprite(ops, "storm_cloud", Vector2(0, -190), 190.0 * _pop(t_now, 0.14), end)
			if t_now < 0.4:
				var a2 := 1.0 - t_now / 0.4
				_bolt(ops, Vector2(0, -160), Vector2.ZERO, step, 1, a2, 7.0)
				_bolt(ops, Vector2(-30, -150), Vector2(-18, 0), step, 2, a2 * 0.8, 3.0)
				_bolt(ops, Vector2(28, -152), Vector2(22, 4), step, 3, a2 * 0.8, 3.0)
				_disc(ops, Vector2.ZERO, r * 0.55 * a2, Color(1.0, 0.98, 0.75, 0.6 * a2))
			for w in 3:
				var age2 := t_now - 0.08 - 0.12 * w
				if age2 > 0.0 and age2 < 0.45:
					_arc(ops, Vector2.ZERO, r * (0.2 + 0.85 * age2 / 0.45), Color(1.0, 0.9, 0.35, 1.0 - age2 / 0.45), 7.0 - 2.0 * w)
			_debris(ops, seed_v, t_now - 0.08, 10, r * 1.1, 22.0)
		"boule_roc":
			var fall := 0.2
			if t_now < fall:
				var k := t_now / fall
				var p := Vector2(-190.0, -250.0) * (1.0 - k * k)
				for g in 4:
					_disc(ops, p + Vector2(-190.0, -250.0).normalized() * (28.0 + 20.0 * g), 15.0 - 3.0 * g, Color(0.82, 0.76, 0.66, 0.5 - 0.1 * g))
				_sprite(ops, "boulder", p, 104.0, 1.0, k * 7.0)
			else:
				var age3 := t_now - fall
				var squash := 1.0 + 0.35 * maxf(0.0, 1.0 - age3 / 0.18)
				_sprite(ops, "boulder", Vector2(0, -12), 104.0, end, 0.5, Vector2(squash, 2.0 - squash))
				_arc(ops, Vector2.ZERO, r * minf(1.2, 0.4 + age3 * 3.0), Color(0.88, 0.8, 0.65, maxf(0.0, 1.0 - age3 / 0.4)), 6.0)
				_debris(ops, seed_v, age3, 11, r * 1.5, 26.0)
		"volee_fleches":
			var slant := Vector2(-80.0, -240.0)
			var count := int(clampf(r * 0.28, 24.0, 52.0))
			for i in count:
				var begin := _rand(seed_v, i, 9) * 0.35
				var age4 := t_now - begin
				if age4 < 0.0:
					continue
				var spot := _spot(seed_v, i, r * 0.95)
				var k2 := minf(1.0, age4 / 0.2)
				var tilt := -0.32
				_sprite(ops, "arrow", spot + slant * (1.0 - k2) + Vector2(0, -18), 52.0, end, tilt)
				if k2 >= 1.0 and age4 < 0.34:
					_disc(ops, spot, 9.0 * (1.0 - (age4 - 0.2) / 0.14), Color(0.9, 0.82, 0.65, 0.7))
		"pluie_braises":
			var drops := int(dur / 0.09)
			for i in drops:
				var born := i * 0.09
				var age5 := t_now - born
				if age5 < 0.0 or age5 > 1.1:
					continue
				var spot2 := _spot(seed_v, i, r * 0.92)
				if age5 < 0.4:
					var k3 := age5 / 0.4
					_sprite(ops, "fireball", spot2 + Vector2(55.0, -230.0) * (1.0 - k3), 62.0, end, 0.23)
				else:
					var k4 := (age5 - 0.4) / 0.7
					_disc(ops, spot2, 16.0 * (1.0 - k4), Color(1.0, 0.7, 0.2, 0.55 * (1.0 - k4)))
					_sprite(ops, "flame", spot2 + Vector2(0, -15), 60.0 * (1.0 - 0.45 * k4), (1.0 - k4) * end, 0.1 * sin(t_now * 14.0 + i))
		"nuage_toxique":
			var puffs := int(clampf(r / 11.0, 9.0, 15.0))
			for i in puffs:
				var base := _spot(seed_v, i, r * 0.78)
				var swirl := base.rotated(t_now * (0.25 + 0.25 * _rand(seed_v, i, 3)))
				var pulse := 1.0 + 0.14 * sin(t_now * 3.0 + i)
				_sprite(ops, "toxic_puff", swirl, r * 0.78 * pulse * _pop(t_now - 0.03 * i, 0.3), 0.8 * _fade(t_now, dur, 0.7), 0.12 * sin(t_now * 1.7 + i * 2.0))
			for i in 14:
				var k5 := fposmod(t_now * 0.8 + _rand(seed_v, i, 11), 1.0)
				_disc(ops, _spot(seed_v + 3, i, r * 0.8) + Vector2(0, -42.0 * k5), 3.5 * (1.0 - k5), Color(0.75, 1.0, 0.3, 0.9 * end))
		"gel_soudain":
			var shards := int(clampf(r / 9.0, 11.0, 18.0))
			for i in shards:
				var spot3 := _spot(seed_v, i, r * 0.85)
				var grow := _pop(t_now - 0.02 * i, 0.2)
				var h := 52.0 + 30.0 * _rand(seed_v, i, 4)
				_sprite(ops, "crystal", spot3 + Vector2(0, -h * 0.35 * grow), h * grow, _fade(t_now, dur, 0.5), 0.25 * (_rand(seed_v, i, 8) - 0.5))
			for i in 16:
				var k6 := fposmod(t_now * 0.7 + _rand(seed_v, i, 12), 1.0)
				_sprite(ops, "snowflake", _spot(seed_v + 5, i, r) + Vector2(0, -60.0 * (1.0 - k6)), 17.0, sin(PI * k6) * end, t_now * 2.0 + i)
		"hiver_eternel":
			var open := _pop(t_now, 0.3)
			_disc(ops, Vector2.ZERO, r * minf(1.0, t_now / 0.25), Color(0.8, 0.93, 1.0, 0.3 * end))
			_sprite(ops, "snowflake", Vector2(0, -34), r * 0.9 * open, 0.95 * end, t_now * 0.9)
			for i in 18:
				var angle2 := TAU * i / 18.0
				var grow2 := _pop(t_now - 0.12 - 0.012 * i, 0.2)
				_sprite(ops, "crystal", Vector2(cos(angle2), sin(angle2) * 0.92) * r * 0.82 + Vector2(0, -18.0 * grow2), 58.0 * grow2, end, 0.3 * cos(angle2))
			for i in 46:
				var k7 := fposmod(t_now * 0.9 + _rand(seed_v, i, 13), 1.0)
				var p2 := _spot(seed_v + 7, i, r * 1.05) + Vector2(14.0 * sin(t_now * 3.0 + i), -150.0 * (1.0 - k7))
				_sprite(ops, "snowflake", p2, 13.0 + 11.0 * _rand(seed_v, i, 14), minf(1.0, k7 * 4.0) * end, t_now * 2.5 + i)
		"vague_temporelle":
			var a3 := _fade(t_now, dur, 0.5)
			for w2 in 3:
				var k8 := fposmod(t_now * 0.75 + w2 / 3.0, 1.0)
				_arc(ops, Vector2.ZERO, r * k8, Color(0.68, 0.5, 1.0, (1.0 - k8) * 0.9 * a3), 6.0)
			var face := Vector2(0, -26.0 + 4.0 * sin(t_now * 2.5))
			var size := r * 0.72 * _pop(t_now, 0.35)
			_sprite(ops, "clock", face, size, 0.92 * a3, 0.08 * sin(t_now * 2.0))
			for hand in [[-5.0, 0.30, 4.0], [-0.9, 0.20, 6.0]]:
				var tip: Vector2 = face + Vector2.from_angle(t_now * hand[0] - PI / 2.0) * size * hand[1]
				ops.append({"k": "line", "points": PackedVector2Array([face, tip]), "col": Color(0.3, 0.17, 0.48, a3), "width": hand[2]})
			for i in 8:
				var orbit := Vector2.from_angle(TAU * i / 8.0 - t_now * 1.3) * r * 0.82
				_sprite(ops, "clock", orbit, 24.0 * _pop(t_now - 0.04 * i), 0.75 * a3, -t_now * 3.0)
		"marais_gluant":
			var a4 := _fade(t_now, dur, 0.7)
			for i in 7:
				var spot4 := Vector2.ZERO if i == 0 else Vector2.from_angle(TAU * i / 6.0 + 0.4) * r * 0.58
				_sprite(ops, "swamp", spot4, (r * 0.95 if i == 0 else r * 0.62) * _pop(t_now - 0.05 * i, 0.35), 0.9 * a4)
			for i in 20:
				var k9 := fposmod(t_now * (0.55 + 0.4 * _rand(seed_v, i, 15)) + _rand(seed_v, i, 16), 1.0)
				var p3 := _spot(seed_v + 9, i, r * 0.85) + Vector2(0, -16.0 * k9)
				_disc(ops, p3, 2.0 + 6.0 * k9, Color(0.62, 0.8, 0.25, 0.85 * a4 * (1.0 - k9 * k9)))
				if k9 > 0.82:
					_arc(ops, p3, 4.0 + 12.0 * (k9 - 0.82) / 0.18, Color(0.75, 0.95, 0.35, a4 * (1.0 - k9) * 5.0), 2.0)
		"tornade":
			var a5 := _fade(t_now, dur, 0.45)
			var grow3 := _pop(t_now, 0.3)
			var sway := Vector2(10.0 * sin(t_now * 5.0), 0)
			for i in 22:
				var k10 := fposmod(t_now * 0.8 + _rand(seed_v, i, 17), 1.0)
				var ang := _rand(seed_v, i, 18) * TAU + t_now * 6.0 + k10 * 5.0
				var orbit2 := Vector2(cos(ang), sin(ang) * 0.5) * r * (1.0 - 0.8 * k10) + Vector2(0, -95.0 * k10)
				_sprite(ops, "rock_chip", orbit2, 10.0 + 8.0 * _rand(seed_v, i, 19), a5 * sin(PI * k10), ang * 2.0)
			for w3 in 3:
				var from := fposmod(t_now * 7.0 + w3 * TAU / 3.0, TAU)
				_arc(ops, Vector2.ZERO, r * (0.45 + 0.22 * w3), Color(0.88, 0.95, 1.0, 0.6 * a5), 3.0, from, from + 2.2)
			var funnel := minf(r * 1.55, 250.0) * grow3
			_sprite(ops, "tornado", sway + Vector2(0, -funnel * 0.36), funnel, 0.93 * a5, 0.07 * sin(t_now * 9.0), Vector2(1.0 + 0.09 * sin(t_now * 17.0), 1.0))
		"egide":
			var k11 := minf(1.0, t_now / dur)
			_arc(ops, Vector2.ZERO, r * minf(1.0, t_now / 0.25), Color(0.65, 0.87, 1.0, 0.9 * end), 5.0)
			_disc(ops, Vector2.ZERO, r * minf(1.0, t_now / 0.25), Color(0.7, 0.88, 1.0, 0.18 * end))
			_sprite(ops, "shield", Vector2(0, -40.0 - 40.0 * k11), r * 0.78 * _pop(t_now, 0.3), end)
			for i in pts.size():
				_sprite(ops, "shield", pts[i] + Vector2(0, -42.0 - 5.0 * sin(t_now * 6.0 + i)), 44.0 * _pop(t_now - 0.1 - 0.04 * i), end)
			for i in 10:
				var edge := Vector2.from_angle(TAU * i / 10.0 + t_now * 1.5) * r
				_sprite(ops, "shield", edge, 25.0 * _pop(t_now - 0.025 * i), 0.8 * end)
		"invasion_rats":
			var open2 := _pop(t_now, 0.2)
			_sprite(ops, "sewer", Vector2(0, 4), 132.0 * open2, end)
			for i in 7:
				var jump := t_now - 0.1 - 0.08 * i
				if jump > 0.0 and jump < 0.7:
					var kr := jump / 0.7
					var out_dir := Vector2.from_angle(TAU * i / 7.0)
					var where := out_dir * maxf(r * 1.5, 105.0) * kr + Vector2(0, -75.0 * sin(PI * kr) - 6.0)
					_sprite(ops, "rat", where, 66.0, minf(1.0, (0.7 - jump) / 0.15), -0.35 * cos(PI * kr) * (-1.0 if out_dir.x < 0.0 else 1.0), Vector2(-1.0 if out_dir.x < 0.0 else 1.0, 1.0))
			for i in 14:
				var age6 := t_now - 0.04 * i
				if age6 > 0.0 and age6 < 0.55:
					var k12 := age6 / 0.55
					var dir := Vector2.from_angle(TAU * i / 14.0)
					_disc(ops, dir * r * 0.85 * k12 + Vector2(0, -22.0 * sin(PI * k12)), 8.0 * (1.0 - k12), Color(0.66, 0.55, 0.42, 0.85 * (1.0 - k12)))
		"cri_anciens":
			var a6 := _fade(t_now, dur, 0.5)
			var shake := Vector2(sin(t_now * 40.0), cos(t_now * 33.0)) * 2.5 * maxf(0.0, sin(t_now * 5.0))
			for w4 in 4:
				var k13 := fposmod(t_now * 1.1 + w4 / 4.0, 1.0)
				_arc(ops, Vector2.ZERO, r * k13, Color(1.0, 0.3, 0.33, (1.0 - k13) * a6), 7.0 * (1.0 - k13) + 2.0)
				_arc(ops, Vector2(36, -52), 18.0 + 52.0 * k13, Color(1.0, 0.45, 0.45, (1.0 - k13) * a6), 4.0, -1.1, 0.7)
			_sprite(ops, "horn", Vector2(0, -42) + shake, 110.0 * _pop(t_now, 0.3), a6, -0.12 + 0.06 * sin(t_now * 5.0))
		"source_vie":
			var a7 := _fade(t_now, dur, 0.5)
			for w5 in 2:
				var k14 := fposmod(t_now * 0.6 + w5 * 0.5, 1.0)
				_arc(ops, Vector2.ZERO, r * k14, Color(0.45, 1.0, 0.62, (1.0 - k14) * 0.8 * a7), 5.0)
			_sprite(ops, "fountain", Vector2(0, -34), minf(r * 1.15, 175.0) * _pop(t_now, 0.35), a7)
			for i in 16:
				var k15 := fposmod(t_now * 0.65 + _rand(seed_v, i, 20), 1.0)
				var p4 := _spot(seed_v + 11, i, r * 0.88) + Vector2(5.0 * sin(t_now * 3.0 + i), -62.0 * k15)
				_sprite(ops, "cross", p4, 15.0 + 11.0 * _rand(seed_v, i, 21), sin(PI * k15) * a7)
		"meteore":
			if t_now < impact:
				var k16 := t_now / maxf(impact, 0.01)
				var eased := k16 * k16
				var from2 := Vector2(250.0, -420.0)
				var p5 := from2 * (1.0 - eased) + Vector2(0, -28)
				var sz := 75.0 + 85.0 * eased
				for g2 in 6:
					var back := from2.normalized() * (sz * 0.34 + 24.0 * g2)
					_sprite(ops, "fireball", p5 + back + Vector2(7.0 * sin(t_now * 22.0 + g2 * 2.0), 0), sz * (0.5 - 0.055 * g2), 0.85 - 0.11 * g2, 0.55)
				_sprite(ops, "meteor", p5, sz, 1.0)
			else:
				var age7 := t_now - impact
				var k17 := age7 / METEOR_AFTERMATH
				if age7 < 0.25:
					_disc(ops, Vector2.ZERO, r * (0.5 + 2.4 * age7), Color(1.0, 0.85, 0.35, 0.85 * (1.0 - age7 / 0.25)))
				_arc(ops, Vector2.ZERO, r * minf(1.35, 0.35 + age7 * 2.6), Color(1.0, 0.55, 0.12, maxf(0.0, 1.0 - k17 * 1.4)), 10.0)
				for i in 13:
					var spot5 := Vector2.ZERO if i == 0 else _spot(seed_v, i, r * 0.85)
					var size2 := 112.0 if i == 0 else 42.0 + 26.0 * _rand(seed_v, i, 22)
					_sprite(ops, "flame", spot5 + Vector2(0, -size2 * 0.28), size2 * _pop(age7 - 0.015 * i, 0.12) * (1.0 - 0.5 * k17), 1.0 - k17, 0.1 * sin(t_now * 15.0 + i))
				_debris(ops, seed_v, age7, 14, r * 1.7, 30.0, 0.8)
	return ops
