extends RefCounted
# Dessin procédural des personnages (repli pour les cartes qui n'ont pas encore d'illustration Blender).
# Les fonctions dessinent autour de l'origine du CanvasItem passé en paramètre.

const Art := preload("res://scripts/art.gd")


static func draw_body(ci: CanvasItem, r: float, col: Color, ring: Color, f: Vector2, icon: String, flash: float = 0.0) -> void:
	var body := col.lerp(Color(1, 1, 1), clampf(flash, 0.0, 1.0))
	var p := f.rotated(PI / 2.0)
	ci.draw_circle(Vector2(2, 3), r, Color(0, 0, 0, 0.25))
	ci.draw_circle(Vector2.ZERO, r, ring)
	ci.draw_circle(Vector2.ZERO, r - 3.0, body)
	# visage orienté vers la direction regardée
	ci.draw_circle(f * r * 0.3, r * 0.34, Color(1.0, 0.86, 0.7))
	ci.draw_circle(f * r * 0.42 + p * r * 0.13, r * 0.06, Color(0.1, 0.1, 0.1))
	ci.draw_circle(f * r * 0.42 - p * r * 0.13, r * 0.06, Color(0.1, 0.1, 0.1))
	draw_icon(ci, icon, r, f)


# Petit badge de niveau, ancré à droite de `right_center` (à gauche d'une barre de vie).
static func draw_level_badge(ci: CanvasItem, right_center: Vector2, level: int, col: Color) -> void:
	var text := Profile.fmt(level)
	var font := ThemeDB.fallback_font
	var w := maxf(16.0, font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 8.0)
	var rect := Rect2(right_center.x - w, right_center.y - 7.0, w, 14.0)
	ci.draw_rect(rect, Color(0.08, 0.1, 0.16, 0.9))
	ci.draw_rect(rect, col, false, 1.5)
	ci.draw_string(font, Vector2(rect.position.x, rect.position.y + 11.0), text, HORIZONTAL_ALIGNMENT_CENTER, w, 10, Color(1, 1, 1))


static func draw_card_art(ci: CanvasItem, data: Dictionary, r: float) -> void:
	# Illustration issue de la chaîne Blender si elle existe, sinon dessin par code.
	var tex = Art.card_texture(String(data.get("id", "")))
	if tex != null:
		var s := r * 4.2
		ci.draw_texture_rect(tex, Rect2(-s / 2.0, -s * 0.56, s, s), false)
		return
	match data.get("type", "troop"):
		"spell":
			draw_spell_icon(ci, data["spell_kind"], r * 1.3, data["color"])
		"building":
			draw_building(ci, r, data["color"], Color(0.2, 0.5, 1.0))
		_:
			draw_body(ci, r, data["color"], Color(0.2, 0.5, 1.0), Vector2.RIGHT, data.get("icon", ""))


static func draw_spell_icon(ci: CanvasItem, kind: String, r: float, col: Color) -> void:
	ci.draw_circle(Vector2.ZERO, r, col.darkened(0.35))
	ci.draw_arc(Vector2.ZERO, r, 0, TAU, 24, col.lightened(0.2), 3.0)
	match kind:
		"chain_bolt":
			var pts := PackedVector2Array([Vector2(0.25, -0.95) * r, Vector2(-0.35, -0.1) * r, Vector2(0.2, -0.05) * r, Vector2(-0.3, 0.95) * r])
			ci.draw_polyline(pts, Color(1.0, 0.95, 0.4), 4.0)
		"fire_zone":
			var flame := PackedVector2Array([Vector2(0.0, -0.9) * r, Vector2(0.45, -0.2) * r, Vector2(0.55, 0.35) * r, Vector2(0.2, 0.8) * r, Vector2(-0.2, 0.8) * r, Vector2(-0.55, 0.35) * r, Vector2(-0.4, -0.15) * r, Vector2(-0.1, -0.35) * r])
			ci.draw_colored_polygon(flame, Color(1.0, 0.55, 0.1))
			var core := PackedVector2Array([Vector2(0.0, -0.3) * r, Vector2(0.25, 0.25) * r, Vector2(0.1, 0.6) * r, Vector2(-0.1, 0.6) * r, Vector2(-0.25, 0.25) * r])
			ci.draw_colored_polygon(core, Color(1.0, 0.9, 0.4))
		"time_zone":
			ci.draw_arc(Vector2.ZERO, r * 0.6, 0, TAU, 20, Color(1, 1, 1, 0.9), 2.5)
			ci.draw_line(Vector2.ZERO, Vector2(0, -r * 0.45), Color(1, 1, 1), 2.5)
			ci.draw_line(Vector2.ZERO, Vector2(r * 0.32, r * 0.15), Color(1, 1, 1), 2.5)


static func draw_building(ci: CanvasItem, r: float, col: Color, ring: Color) -> void:
	ci.draw_circle(Vector2(2, 3), r, Color(0, 0, 0, 0.3))
	ci.draw_circle(Vector2.ZERO, r, ring)
	ci.draw_circle(Vector2.ZERO, r - 3.0, Color(0.55, 0.53, 0.5))
	ci.draw_circle(Vector2.ZERO, r * 0.62, col.darkened(0.3))
	ci.draw_circle(Vector2.ZERO, r * 0.4, col)
	ci.draw_circle(Vector2(-r * 0.1, -r * 0.1), r * 0.14, col.lightened(0.6))


static func draw_icon(ci: CanvasItem, icon: String, r: float, f: Vector2) -> void:
	var p := f.rotated(PI / 2.0)
	var wood := Color(0.5, 0.33, 0.15)
	var steel := Color(0.9, 0.92, 0.97)
	match icon:
		"sword":
			ci.draw_line(f * r * 0.7, f * r * 1.8, steel, 3.0)
			ci.draw_line(f * r * 0.95 + p * r * 0.4, f * r * 0.95 - p * r * 0.4, Color(0.75, 0.6, 0.2), 3.0)
		"bow":
			var c := f * r * 0.6
			var a0 := f.angle() - 1.0
			var a1 := f.angle() + 1.0
			ci.draw_arc(c, r * 0.95, a0, a1, 12, wood, 3.0)
			ci.draw_line(c + Vector2.from_angle(a0) * r * 0.95, c + Vector2.from_angle(a1) * r * 0.95, Color(1, 1, 1, 0.7), 1.0)
			ci.draw_line(c - f * r * 0.2, c + f * r * 1.0, steel, 1.5)
		"crossbow":
			ci.draw_line(-f * r * 0.2, f * r * 1.4, wood, 3.0)
			ci.draw_line(f * r * 0.9 + p * r * 0.55, f * r * 0.9 - p * r * 0.55, Color(0.3, 0.2, 0.1), 3.0)
			ci.draw_circle(f * r * 1.4, 2.0, steel)
		"club":
			ci.draw_line(f * r * 0.5, f * r * 1.5, wood, 4.0)
			ci.draw_circle(f * r * 1.5, r * 0.3, Color(0.35, 0.22, 0.1))
		"hammer":
			ci.draw_line(f * r * 0.4, f * r * 1.5, wood, 5.0)
			ci.draw_line(f * r * 1.5 + p * r * 0.5, f * r * 1.5 - p * r * 0.5, Color(0.5, 0.5, 0.55), 9.0)
		"shield":
			ci.draw_arc(f * r * 0.75, r * 0.7, f.angle() - 1.1, f.angle() + 1.1, 10, Color(0.85, 0.85, 0.95), 5.0)
			ci.draw_line(f * r * 0.4 + p * r * 0.6, f * r * 1.4 + p * r * 0.6, steel, 2.5)
		"dagger":
			ci.draw_line(f * r * 0.6 + p * r * 0.7, f * r * 1.3 + p * r * 0.7, steel, 2.0)
			ci.draw_line(f * r * 0.6 - p * r * 0.7, f * r * 1.3 - p * r * 0.7, steel, 2.0)
		"staff":
			ci.draw_line(-f * r * 0.3 + p * r * 0.75, f * r * 1.1 + p * r * 0.75, wood, 3.0)
			ci.draw_circle(f * r * 1.1 + p * r * 0.75, r * 0.3, Color(0.85, 0.45, 1.0))
		_:
			pass
