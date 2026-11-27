extends Node2D
# Effets visuels éphémères : projectiles, nombres de dégâts, anneaux d'impact.

var items: Array = []
var muted := false  # simulation sans affichage : aucun effet n'est créé


func projectile(a: Vector2, b: Vector2, col: Color) -> void:
	if muted:
		return
	items.append({"k": "proj", "a": a, "b": b, "t": 0.0, "dur": 0.15, "col": col})


func bolt(a: Vector2, b: Vector2) -> void:
	if muted:
		return
	var pts := PackedVector2Array([a])
	var perp := (b - a).orthogonal().normalized()
	for i in range(1, 6):
		pts.append(a.lerp(b, i / 6.0) + perp * randf_range(-12.0, 12.0))
	pts.append(b)
	items.append({"k": "bolt", "pts": pts, "t": 0.0, "dur": 0.25, "col": Color(1.0, 0.95, 0.5)})


func text(pos: Vector2, s: String, col: Color) -> void:
	if muted:
		return
	items.append({"k": "text", "a": pos + Vector2(randf_range(-8.0, 8.0), -14.0), "s": s, "t": 0.0, "dur": 0.7, "col": col})


func ring(pos: Vector2, r: float, col: Color, dur: float = 0.35) -> void:
	if muted:
		return
	items.append({"k": "ring", "a": pos, "r": r, "t": 0.0, "dur": dur, "col": col})


# Gerbe de petites particules qui retombent (étincelles, poussière, débris).
func burst(pos: Vector2, col: Color, n: int, speed: float, dur: float = 0.45) -> void:
	if muted:
		return
	for i in n:
		var a := randf() * TAU
		var v := Vector2(cos(a), sin(a) * 0.7) * speed * randf_range(0.5, 1.0)
		items.append({"k": "dot", "a": pos, "v": v, "t": 0.0, "dur": dur * randf_range(0.7, 1.0), "col": col, "sz": randf_range(1.8, 3.4)})


# Silhouette qui s'efface quand une troupe meurt : elle s'écrase et monte un peu.
func ghost(pos: Vector2, tex: Texture2D, rect: Rect2, feet: Vector2) -> void:
	if muted:
		return
	items.append({"k": "ghost", "a": pos, "tex": tex, "rect": rect, "feet": feet, "t": 0.0, "dur": 0.4, "col": Color(1, 1, 1)})


func _process(delta: float) -> void:
	for it in items:
		it["t"] += delta
	items = items.filter(func(it): return it["t"] < it["dur"])
	if items.size() > 250:
		items = items.slice(items.size() - 250)
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	for it in items:
		var k: float = it["t"] / it["dur"]
		var col: Color = it["col"]
		match it["k"]:
			"proj":
				var pos: Vector2 = it["a"].lerp(it["b"], k)
				var back: Vector2 = it["a"].lerp(it["b"], maxf(0.0, k - 0.25))
				draw_line(back, pos, Color(col, 0.7), 3.0)
				draw_circle(pos, 3.5, col)
			"text":
				var pos2: Vector2 = it["a"] + Vector2(0, -26.0 * k)
				var c2 := Color(col, 1.0 - k * k)
				draw_string_outline(font, pos2, it["s"], HORIZONTAL_ALIGNMENT_CENTER, 60, 15, 4, Color(0, 0, 0, c2.a))
				draw_string(font, pos2, it["s"], HORIZONTAL_ALIGNMENT_CENTER, 60, 15, c2)
			"bolt":
				draw_polyline(it["pts"], Color(col, 0.35 * (1.0 - k)), 9.0)
				draw_polyline(it["pts"], Color(1.0, 1.0, 0.9, 1.0 - k), 3.0)
			"dot":
				var p: Vector2 = it["a"] + it["v"] * it["t"] + Vector2(0, 40.0 * it["t"] * it["t"])
				draw_circle(p, it["sz"] * (1.0 - 0.5 * k), Color(col, 1.0 - k))
			"ghost":
				var rect: Rect2 = it["rect"]
				var feet: Vector2 = it["feet"]
				draw_set_transform(it["a"] + feet + Vector2(0, -14.0 * k), 0.0, Vector2(1.0 + 0.25 * k, 1.0 - 0.7 * k))
				draw_texture_rect(it["tex"], Rect2(rect.position - feet, rect.size), false, Color(1, 1, 1, 0.7 * (1.0 - k)))
				draw_set_transform(Vector2.ZERO)
			"ring":
				var rr: float = it["r"] * (0.35 + 0.65 * k)
				draw_arc(it["a"], rr, 0, TAU, 28, Color(col, 1.0 - k), 3.0)
