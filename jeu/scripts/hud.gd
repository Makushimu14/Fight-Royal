extends Node2D
# Interface : chrono, couronnes, élixir, main de 4 cartes, résultat.

const Lib := preload("res://scripts/draw_lib.gd")
const UiTheme := preload("res://scripts/ui_theme.gd")

var main
var font: Font


func _ready() -> void:
	font = ThemeDB.fallback_font


func _text(pos: Vector2, s: String, size: int, col: Color, width: float = -1.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(font, pos, s, align, width, size, col)


func _draw() -> void:
	if main == null:
		return
	var t := maxf(0.0, main.time_left)
	var label := "%d:%02d" % [int(t) / 60, int(t) % 60]
	if main.overtime:
		label = tr("PROLONGATION %s") % label
	_text(Vector2(110, 28), label, 22, Color(1, 1, 1))
	_text(Vector2(440, 28), tr("Vous %d  -  %d Ennemi") % [main.crowns(0), main.crowns(1)], 22, Color(1, 0.9, 0.4), 400, HORIZONTAL_ALIGNMENT_CENTER)
	if main.ranked:
		var king_txt := tr("  -  roi niv %s") % Profile.fmt(int(main.opponent["king_level"])) if main.opponent.has("king_level") else ""
		_text(Vector2(790, 28), "%s  (Elo %d%s)" % [main.opponent["name"], int(main.opponent["elo"]), king_txt], 18, Color(1, 0.6, 0.55), 390, HORIZONTAL_ALIGNMENT_RIGHT)
		var lr := int(main.opponent.get("last_rank", 0))
		if lr >= 1 and lr <= 1000:
			_text(Vector2(790, 48), tr("Saison %d : n° %d") % [int(main.opponent["last_season"]), lr], 15, Color(1, 0.85, 0.3), 390, HORIZONTAL_ALIGNMENT_RIGHT)
	if main.tutorial == null:  # le tutoriel occupe cette place
		_text(Vector2(830, 600), tr("Clic sur une carte puis sur ta moitié"), 14, Color(1, 1, 1, 0.6))
		_text(Vector2(830, 620), tr("de l'arène, ou glisser-déposer."), 14, Color(1, 1, 1, 0.6))
		_text(Vector2(830, 640), tr("Clic droit : annuler. Échap : pause."), 14, Color(1, 1, 1, 0.6))

	# Zone de déploiement
	if main.selected >= 0 and main.state == "playing":
		var zone := Rect2(main.ARENA.position.x, main.ARENA.position.y, main.CX - main.BAND - 10.0 - main.ARENA.position.x, main.ARENA.size.y)
		var sid: String = main.hands[0][main.selected]
		var sdata: Dictionary = main.cards[sid]
		var is_spell: bool = sdata.get("type", "troop") == "spell"
		var mp: Vector2 = get_global_mouse_position()
		if is_spell:
			if main.ARENA.has_point(mp):
				var area := float(sdata["area"])
				draw_circle(mp, area, Color(sdata["color"], 0.2))
				draw_arc(mp, area, 0, TAU, 32, Color(sdata["color"], 0.9), 3.0)
				draw_set_transform(mp)
				Lib.draw_card_art(self, sdata, 16.0)
				draw_set_transform(Vector2.ZERO)
		else:
			draw_rect(zone, Color(0.3, 0.6, 1.0, 0.12))
			if zone.has_point(mp):
				draw_set_transform(mp)
				Lib.draw_card_art(self, sdata, float(sdata["radius"]))
				draw_set_transform(Vector2.ZERO)

	# Élixir
	var el: float = main.elixir[0]
	var bar := Rect2(330, 698, 460, 12)
	draw_rect(bar, Color(0, 0, 0, 0.6))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * el / 10.0, bar.size.y)), Color(0.8, 0.25, 0.9))
	for i in range(1, 10):
		draw_line(Vector2(bar.position.x + bar.size.x * i / 10.0, bar.position.y), Vector2(bar.position.x + bar.size.x * i / 10.0, bar.end.y), Color(0, 0, 0, 0.5), 1.0)
	draw_circle(Vector2(300, 702), 16, Color(0.8, 0.25, 0.9))
	draw_arc(Vector2(300, 702), 16, 0, TAU, 24, Color(1, 1, 1), 2.0)
	_text(Vector2(282, 709), str(int(el)), 20, Color(1, 1, 1), 36, HORIZONTAL_ALIGNMENT_CENTER)

	# Carte suivante
	_text(Vector2(215, 600), tr("Suivante"), 13, Color(1, 1, 1, 0.7), 80, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_card(main.queues[0][0], Rect2(225, 608, 60, 72), false, true)

	# Main
	for i in 4:
		_draw_card(main.hands[0][i], main.card_rect(i), i == main.selected, el >= main.cards[main.hands[0][i]]["cost"])
		if main.tutorial != null and main.hands[0][i] == main.tutorial.highlight_card():
			draw_rect(main.card_rect(i).grow(6.0), Color(1.0, 0.9, 0.2), false, 4.0)  # la carte demandée

	if main.state == "over":
		draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.55))
		var col := Color(0.4, 1, 0.5) if main.result_text == "VICTOIRE" else (Color(1, 0.4, 0.4) if main.result_text == "DÉFAITE" else Color(1, 1, 0.6))
		_text(Vector2(0, 320), tr(main.result_text), 72, col, 1280, HORIZONTAL_ALIGNMENT_CENTER)
		_text(Vector2(0, 370), main.result_sub, 24, Color(1, 1, 1), 1280, HORIZONTAL_ALIGNMENT_CENTER)
		if main.reward_text != "":
			_text(Vector2(0, 420), main.reward_text, 24, Color(1.0, 0.85, 0.3), 1280, HORIZONTAL_ALIGNMENT_CENTER)
		_text(Vector2(0, 470), tr("Clic pour continuer"), 20, Color(1, 1, 1, 0.8), 1280, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_card(id: String, r: Rect2, sel: bool, affordable: bool) -> void:
	var data: Dictionary = main.cards[id]
	var f: Dictionary = main.forms[0].get(id, {})
	var evo: bool = f.get("evo", false) and data.has("evolution")
	var hero: bool = f.get("hero", false) and data.has("hero")
	var ready: bool = evo and main.evo_ready(0, id)
	var t := Time.get_ticks_msec() / 1000.0
	var pulse := 0.5 + 0.5 * sin(t * 4.0)
	if sel:
		r.position.y -= 14.0
	# lueur extérieure de la forme spéciale
	if evo or hero:
		var glow: Color = UiTheme.FORM_HERO if hero and not evo else UiTheme.FORM_EVO
		draw_rect(r.grow(4.0), Color(glow, (0.45 + 0.3 * pulse) if (ready or hero) else 0.25))
	draw_rect(r, Color(0.15, 0.17, 0.27))
	var inner := r.grow(-4.0)
	draw_rect(inner, Color(data["color"]).darkened(0.35))
	# fond teinté : violet (évolution), jaune (héros), diagonale pour les deux
	if evo and hero:
		draw_colored_polygon(PackedVector2Array([inner.position, Vector2(inner.end.x, inner.position.y), Vector2(inner.position.x, inner.end.y)]), Color(UiTheme.FORM_EVO, 0.45))
		draw_colored_polygon(PackedVector2Array([Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)]), Color(UiTheme.FORM_HERO, 0.4))
	elif evo:
		draw_rect(inner, Color(UiTheme.FORM_EVO, 0.45 if ready else 0.22))
	elif hero:
		draw_rect(inner, Color(UiTheme.FORM_HERO, 0.4))
	var art_r := minf(inner.size.x, inner.size.y) * 0.24
	draw_set_transform(inner.get_center() + Vector2(-4, -8))
	Lib.draw_card_art(self, data, art_r, ready, hero, t)
	draw_set_transform(Vector2.ZERO)
	if r.size.x > 80:
		var shown := tr(String(data["name"]))
		var nsize := 15 if shown.length() <= 10 else 12
		_text(Vector2(r.position.x, r.end.y - 8), shown, nsize, Color(1, 1, 1), r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		draw_circle(r.position + Vector2(14, 14), 14, Color(0.8, 0.25, 0.9))
		_text(Vector2(r.position.x + 4, r.position.y + 21), str(data["cost"]), 18, Color(1, 1, 1), 20, HORIZONTAL_ALIGNMENT_CENTER)
		_text(Vector2(r.position.x + 6, r.end.y - 26), tr("Niv %s") % Profile.fmt(int(main.levels[0].get(id, 1))), 11, Color(1, 0.9, 0.5))
		# icônes de forme : gemme violette (allumée quand l'évolution est prête) et étoile dorée
		var icon_y := r.position.y + 16.0
		if evo:
			Lib.draw_gem(self, Vector2(r.end.x - 17, icon_y), 11.0, ready)
			icon_y += 26.0
		if hero:
			Lib.draw_star(self, Vector2(r.end.x - 17, icon_y), 11.0)
		if ready or hero:
			Lib.draw_sparkles(self, inner.get_center() + Vector2(0, 8), 26.0, ready, hero, t, int(id.hash() % 100))
	var border: Color = Color(1, 0.95, 0.4) if sel else UiTheme.rarity_color(String(data.get("rarity", "commune")))
	draw_rect(r, border, false, 3.0)
	if not affordable:
		draw_rect(r, Color(0, 0, 0, 0.5))
