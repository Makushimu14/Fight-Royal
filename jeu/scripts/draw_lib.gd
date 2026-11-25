extends RefCounted
# Dessin procédural des personnages (repli pour les cartes qui n'ont pas encore d'illustration Blender).
# Les fonctions dessinent autour de l'origine du CanvasItem passé en paramètre.

const Art := preload("res://scripts/art.gd")
const UiTheme := preload("res://scripts/ui_theme.gd")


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


# ---------- Formes évolution (violet) et héros (jaune) ----------

# Couleurs de l'aura, de l'extérieur vers l'intérieur : le héros est doré, l'évolution violette, les deux se cumulent.
static func form_colors(evo: bool, hero: bool) -> Array:
	var out: Array = []
	if hero:
		out.append(UiTheme.FORM_HERO)
	if evo:
		out.append(UiTheme.FORM_EVO)
	return out


# Teinte appliquée à l'image d'une troupe en forme spéciale.
static func tint_for(evo: bool, hero: bool) -> Color:
	var c := Color(1, 1, 1)
	if evo:
		c = c.lerp(UiTheme.FORM_EVO, 0.3)
	if hero:
		c = c.lerp(UiTheme.FORM_HERO, 0.28)
	return c


# Disque lumineux sous les pieds, qui pulse (origine du CanvasItem = centre de la troupe de rayon r).
static func draw_form_ground(ci: CanvasItem, r: float, evo: bool, hero: bool, t: float) -> void:
	var cols := form_colors(evo, hero)
	if cols.is_empty():
		return
	var pulse := 0.5 + 0.5 * sin(t * 4.0)
	ci.draw_set_transform(Vector2(0, r * 0.6), 0.0, Vector2(1.0, 0.42))
	for k in cols.size():
		var c: Color = cols[k]
		var rad := r * (1.95 - 0.4 * k)
		ci.draw_circle(Vector2.ZERO, rad, Color(c, 0.16 + 0.1 * pulse))
		ci.draw_circle(Vector2.ZERO, rad * 0.7, Color(c, 0.2))
		ci.draw_arc(Vector2.ZERO, rad, 0, TAU, 36, Color(c, 0.85), 2.5)
	ci.draw_set_transform(Vector2.ZERO)


# Halo derrière une image : copies agrandies et teintées de la même image.
static func draw_halo_texture(ci: CanvasItem, tex: Texture2D, rect: Rect2, evo: bool, hero: bool, t: float) -> void:
	var cols := form_colors(evo, hero)
	var pulse := 0.5 + 0.5 * sin(t * 4.0)
	for k in cols.size():
		var c: Color = cols[k]
		var spread := rect.size.x * (0.1 + 0.07 * (cols.size() - 1 - k))
		ci.draw_texture_rect(tex, rect.grow(spread), false, Color(c.r, c.g, c.b, 0.28 + 0.18 * pulse))
		ci.draw_texture_rect(tex, rect.grow(spread * 0.5), false, Color(c.r, c.g, c.b, 0.45))


# Halo d'une troupe dessinée par code (sans image).
static func draw_halo_circle(ci: CanvasItem, center: Vector2, r: float, evo: bool, hero: bool, t: float) -> void:
	var cols := form_colors(evo, hero)
	var pulse := 0.5 + 0.5 * sin(t * 4.0)
	for k in cols.size():
		var c: Color = cols[k]
		ci.draw_circle(center, r * (1.5 - 0.15 * k), Color(c, 0.2 + 0.12 * pulse))
		ci.draw_arc(center, r * (1.25 - 0.1 * k), 0, TAU, 28, Color(c, 0.9), 3.0)


# Petites étincelles qui montent autour de la troupe.
static func draw_sparkles(ci: CanvasItem, center: Vector2, radius: float, evo: bool, hero: bool, t: float, seed: int = 0) -> void:
	var cols := form_colors(evo, hero)
	if cols.is_empty():
		return
	for i in 7:
		var c: Color = cols[i % cols.size()]
		var ph := fmod(t * 0.7 + float((i * 37 + seed) % 100) / 100.0, 1.0)
		var ang := float(i) * TAU / 7.0 + t * 0.8
		var rr := radius * (0.8 + 0.35 * sin(ang * 2.0 + t))
		var pos := center + Vector2(cos(ang) * rr, radius * 0.5 - ph * radius * 1.7)
		var a := sin(ph * PI)
		var s := 2.0 + radius * 0.12 * a
		ci.draw_colored_polygon(PackedVector2Array([
			pos + Vector2(0, -s), pos + Vector2(s * 0.3, -s * 0.3), pos + Vector2(s, 0), pos + Vector2(s * 0.3, s * 0.3),
			pos + Vector2(0, s), pos + Vector2(-s * 0.3, s * 0.3), pos + Vector2(-s, 0), pos + Vector2(-s * 0.3, -s * 0.3)]), Color(c.lightened(0.45), a))


# Gemme violette (évolution). lit = false : gemme éteinte (évolution pas encore prête).
static func draw_gem(ci: CanvasItem, c: Vector2, r: float, lit: bool = true) -> void:
	var base: Color = UiTheme.FORM_EVO if lit else Color(0.35, 0.3, 0.42)
	var pts := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.85, -r * 0.2), c + Vector2(0, r), c + Vector2(-r * 0.85, -r * 0.2)])
	ci.draw_colored_polygon(pts, base)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.85, -r * 0.2), c + Vector2(0, -r * 0.2)]), base.lightened(0.4))
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 0.2), c + Vector2(-r * 0.85, -r * 0.2), c + Vector2(0, r)]), base.darkened(0.25))
	ci.draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), Color(0.1, 0.05, 0.2), 1.5)


# Étoile dorée à cinq branches (héros).
static func draw_star(ci: CanvasItem, c: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var rad := r if i % 2 == 0 else r * 0.45
		var a := -PI / 2.0 + i * PI / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * rad)
	ci.draw_colored_polygon(pts, UiTheme.FORM_HERO)
	var line := PackedVector2Array(pts)
	line.append(pts[0])
	ci.draw_polyline(line, Color(0.45, 0.3, 0.02), 1.5)


static func draw_card_art(ci: CanvasItem, data: Dictionary, r: float, evo: bool = false, hero: bool = false, t: float = 0.0) -> void:
	# Illustration issue de la chaîne Blender si elle existe, sinon dessin par code.
	var tex = Art.card_texture(String(data.get("id", "")))
	if tex != null:
		var s := r * 4.2
		var rect := Rect2(-s / 2.0, -s * 0.56, s, s)
		if evo or hero:
			draw_halo_texture(ci, tex, rect, evo, hero, t)
		ci.draw_texture_rect(tex, rect, false, tint_for(evo, hero))
		return
	if evo or hero:
		draw_halo_circle(ci, Vector2.ZERO, r, evo, hero, t)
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
		"blast":
			for k in 8:
				var a := TAU * float(k) / 8.0
				ci.draw_line(Vector2.from_angle(a) * r * 0.25, Vector2.from_angle(a) * r * 0.85, Color(1.0, 0.95, 0.5), 3.0)
			ci.draw_circle(Vector2.ZERO, r * 0.22, Color(1.0, 0.95, 0.5))
		"meteor":
			ci.draw_line(Vector2(0.75, -0.75) * r, Vector2(0.0, 0.1) * r, Color(1.0, 0.6, 0.15), r * 0.35)
			ci.draw_circle(Vector2(-0.1, 0.2) * r, r * 0.42, Color(0.4, 0.26, 0.2))
		"rage_zone":
			for k in 3:
				ci.draw_arc(Vector2.ZERO, r * (0.25 + 0.22 * k), -0.9, 0.9, 12, Color(1.0, 0.85, 0.85), 3.0)
				ci.draw_arc(Vector2.ZERO, r * (0.25 + 0.22 * k), PI - 0.9, PI + 0.9, 12, Color(1.0, 0.85, 0.85), 3.0)
		"pull_zone":
			for k in 4:
				ci.draw_arc(Vector2(0, (k - 1.5) * r * 0.32), r * (0.2 + 0.18 * k), 0.2, TAU - 0.9, 14, Color(0.95, 0.98, 1.0), 2.5)
		"summon_zone":
			for k in 5:
				ci.draw_circle(Vector2.from_angle(TAU * k / 5.0) * r * 0.55, r * 0.17, Color(1, 1, 1, 0.95))
		"shield_zone":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-0.55, -0.55) * r, Vector2(0.55, -0.55) * r, Vector2(0.45, 0.2) * r, Vector2(0.0, 0.75) * r, Vector2(-0.45, 0.2) * r]), Color(0.9, 0.95, 1.0))
		"heal_zone":
			ci.draw_rect(Rect2(-r * 0.15, -r * 0.6, r * 0.3, r * 1.2), Color(1, 1, 1, 0.95))
			ci.draw_rect(Rect2(-r * 0.6, -r * 0.15, r * 1.2, r * 0.3), Color(1, 1, 1, 0.95))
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
