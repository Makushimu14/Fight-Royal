extends Node2D
# Tour du roi ou de princesse, dessinée en château vu du dessus.

const Lib := preload("res://scripts/draw_lib.gd")
const Art := preload("res://scripts/art.gd")
# Les tours de princesse atteignent la fin du pont : de la tour (x=260) au bord du pont (x=610), 350 pixels.
const PRINCESS_RANGE := 365.0
const KING_RANGE := 250.0

var team := 0
var level := 1
var kind := "princess"
var hp := 0.0
var max_hp := 0.0
var dmg := 0.0
var rng := 0.0
var atk := 1.0
var cd := 0.0
var active := true
var counted := false
var main
var aim := Vector2.RIGHT
var hit_t := 0.0


func setup(t: int, k: String, m, lvl: int = 1) -> void:
	level = lvl
	team = t
	kind = k
	main = m
	aim = Vector2.RIGHT if t == 0 else Vector2.LEFT
	if k == "king":
		max_hp = 2400.0
		dmg = 60.0
		rng = KING_RANGE
		atk = 1.0
		active = false
	else:
		max_hp = 1400.0
		dmg = 55.0
		rng = PRINCESS_RANGE
		atk = 0.8
	var mult := Profile.stat_mult(lvl)
	max_hp *= mult
	dmg *= mult
	hp = max_hp


func radius_hit() -> float:
	return 32.0 if kind == "king" else 26.0


func apply_status(_kind: String, _dur: float, _val: float = 1.0) -> void:
	pass


func take_damage(a: float, _src = null) -> void:
	hp -= a
	hit_t = 0.1
	if kind == "king":
		active = true


func tick(delta: float) -> void:
	hit_t = maxf(0.0, hit_t - delta)
	cd = maxf(0.0, cd - delta)
	if hp <= 0.0 or not active:
		queue_redraw()
		return
	if cd <= 0.0:
		var u = main.nearest_enemy_unit(team, position, rng)
		if u != null:
			u.take_damage(dmg)
			Sfx.play("tower_shoot")
			cd = atk
			aim = (u.position - position).normalized()
			main.fx.projectile(position + aim * 16.0, u.position, Color(1.0, 0.9, 0.5))
			main.fx.text(u.position, str(int(dmg)), Color(0.7, 0.85, 1.0) if team == 0 else Color(1.0, 0.65, 0.55))
	queue_redraw()


# Tour illustrée (chaîne Blender) : ombre, image de la tour ou des ruines, puis barre de vie.
func _draw_sprite(h: float, col: Color) -> bool:
	var tex = Art.ruins_texture() if hp <= 0.0 else Art.tower_texture(kind, team)
	if tex == null:
		return false
	if hp <= 0.0:
		var s := h * 4.0
		draw_texture_rect(tex, Rect2(-s / 2.0, -s * 0.62, s, s), false)
		return true
	draw_set_transform(Vector2(0, h * 0.5), 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2(3, 3), h * 1.25, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	# secousse quand la tour est touchée
	var shake := Vector2(sin(hit_t * 260.0) * 2.5, 0.0) if hit_t > 0.0 else Vector2.ZERO
	draw_set_transform(shake)
	draw_texture_rect(tex, Art.tower_rect(h), false)
	draw_set_transform(Vector2.ZERO)
	if hit_t > 0.0:
		draw_circle(Vector2(0, -h * 0.5), h * 0.9, Color(1, 1, 1, 0.35 * clampf(hit_t / 0.1, 0.0, 1.0)))
	if kind == "king" and not active:
		draw_string(ThemeDB.fallback_font, Vector2(-8, -h * 2.4), "zZ", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.85))
	_draw_bar(h, col)
	return true


func _draw() -> void:
	var h := radius_hit()
	var col := Color(0.25, 0.55, 1.0) if team == 0 else Color(0.95, 0.3, 0.3)
	var stone := Color(0.66, 0.64, 0.62)
	if _draw_sprite(h, col):
		return
	if hp <= 0.0:
		draw_rect(Rect2(-h, -h, h * 2.0, h * 2.0), Color(0.35, 0.33, 0.3, 0.9))
		for i in 5:
			var o := Vector2(cos(i * 1.7), sin(i * 2.3)) * h * 0.55
			draw_rect(Rect2(o - Vector2(6, 6), Vector2(12, 12)), Color(0.2, 0.19, 0.18))
		return
	draw_rect(Rect2(-h + 3, -h + 4, h * 2.0, h * 2.0), Color(0, 0, 0, 0.25))
	var base := stone.lerp(Color(1, 1, 1), hit_t / 0.1)
	draw_rect(Rect2(-h, -h, h * 2.0, h * 2.0), base.darkened(0.35))
	draw_rect(Rect2(-h + 3, -h + 3, h * 2.0 - 6, h * 2.0 - 6), base)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var c := Vector2(sx * (h - 6.0), sy * (h - 6.0))
			draw_circle(c, 8.0, base.darkened(0.25))
			draw_circle(c, 5.0, col)
	draw_rect(Rect2(-h * 0.55, -h * 0.55, h * 1.1, h * 1.1), col.darkened(0.2))
	draw_rect(Rect2(-h * 0.55 + 3, -h * 0.55 + 3, h * 1.1 - 6, h * 1.1 - 6), col)
	if kind == "king":
		var gold := Color(1.0, 0.82, 0.2)
		draw_colored_polygon(PackedVector2Array([Vector2(-13, 7), Vector2(-13, -8), Vector2(-6, -1), Vector2(0, -12), Vector2(6, -1), Vector2(13, -8), Vector2(13, 7)]), gold)
		draw_polyline(PackedVector2Array([Vector2(-13, 7), Vector2(-13, -8), Vector2(-6, -1), Vector2(0, -12), Vector2(6, -1), Vector2(13, -8), Vector2(13, 7), Vector2(-13, 7)]), Color(0.5, 0.35, 0.05), 2.0)
		if not active:
			draw_string(ThemeDB.fallback_font, Vector2(-8, -h - 18), "zZ", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.85))
	else:
		draw_circle(Vector2.ZERO, 9.0, Color(0.2, 0.2, 0.22))
		draw_line(Vector2.ZERO, aim * 19.0, Color(0.15, 0.15, 0.17), 6.0)
	_draw_bar(h, col)


# Barre de vie, niveau du roi et points de vie sous la tour.
func _draw_bar(h: float, col: Color) -> void:
	var w := h * 2.0
	var y := h + 6.0
	draw_rect(Rect2(-w / 2.0, y, w, 6.0), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(-w / 2.0, y, w * clampf(hp / max_hp, 0.0, 1.0), 6.0), col.lightened(0.2))
	Lib.draw_level_badge(self, Vector2(-w / 2.0 - 2.0, y + 3.0), level, col)
	draw_string_outline(ThemeDB.fallback_font, Vector2(-w / 2.0, y + 20), str(int(hp)), HORIZONTAL_ALIGNMENT_CENTER, w, 13, 4, Color(0, 0, 0, 0.8))
	draw_string(ThemeDB.fallback_font, Vector2(-w / 2.0, y + 20), str(int(hp)), HORIZONTAL_ALIGNMENT_CENTER, w, 13, Color(1, 1, 1))
