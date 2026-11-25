extends Node2D
# Zone au sol temporaire : flaque de dégâts ou effet visuel d'une capacité.

var team := 0
var radius := 50.0
var total := 1.0
var time_left := 1.0
var dps := 0.0
var col := Color(1, 1, 1, 0.3)
var main
var slow := 1.0
var hps := 0.0  # soins par seconde aux alliés de la zone (Source de Vie)
var pull := 0.0  # pixels par seconde vers le centre (Tornade)
var rage := 1.0  # accélération d'attaque et de marche des alliés dans la zone (Cri des anciens)
var haste := 1.0
var impact := {}  # frappe retardée : {"dmg", "stun"} appliqués quand le délai s'achève (Météore)
var click := {}  # capacité de héros à déclencher en cliquant sur la zone (sorts héros)


func setup(t: int, pos: Vector2, r: float, dur: float, dmg_per_sec: float, c: Color, m) -> void:
	team = t
	position = pos
	radius = r
	total = maxf(dur, 0.01)
	time_left = dur
	dps = dmg_per_sec
	col = c
	main = m


func tick(delta: float) -> void:
	time_left -= delta
	if dps > 0.0:
		main.damage_area(team, position, radius, dps * delta)
	if slow < 1.0:
		main.status_area(team, position, radius, "slow", 0.3, slow)
	if hps > 0.0:
		main.heal_area(team, position, radius, hps * delta)
	if pull > 0.0:
		for u in main.units:
			if u.team != team and u.hp > 0.0 and not u.is_building and position.distance_to(u.position) <= radius + u.radius_hit():
				u.position = u.position.move_toward(position, pull * delta)
	if rage > 1.0:
		main.ally_status_area(team, position, radius, "rage", 0.3, rage)
	if haste > 1.0:
		main.ally_status_area(team, position, radius, "haste", 0.3, haste)
	if not impact.is_empty() and time_left <= 0.0:
		_strike()
	queue_redraw()


func _strike() -> void:
	main.damage_area(team, position, radius, float(impact["dmg"]))
	if float(impact["stun"]) > 0.0:
		main.status_area(team, position, radius, "stun", float(impact["stun"]), 1.0)
	main.fx.ring(position, radius, Color(1.0, 0.6, 0.2), 0.55)
	main.fx.burst(position, Color(1.0, 0.55, 0.15), 26, 130.0, 0.7)
	main.fx.burst(position, Color(0.55, 0.45, 0.4), 18, 90.0, 0.8)
	Sfx.play("tower_fall")
	impact = {}


func _draw() -> void:
	if not click.is_empty():
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 150.0)
		draw_circle(Vector2.ZERO, 30.0, Color(1.0, 0.85, 0.2, 0.25 + 0.2 * pulse))
		draw_arc(Vector2.ZERO, 30.0, 0, TAU, 24, Color(1.0, 0.85, 0.2), 3.0)
		draw_string(ThemeDB.fallback_font, Vector2(-30, 5), "CLIC", HORIZONTAL_ALIGNMENT_CENTER, 60, 13, Color(1, 1, 1))
		return
	if not impact.is_empty():
		# cible au sol qui se remplit, et rocher enflammé qui tombe
		var k := 1.0 - clampf(time_left / total, 0.0, 1.0)
		draw_arc(Vector2.ZERO, radius, 0, TAU, 40, Color(1.0, 0.4, 0.1, 0.9), 3.0)
		draw_circle(Vector2.ZERO, radius * k, Color(1.0, 0.45, 0.1, 0.25))
		var rock := Vector2(90.0, -260.0) * (1.0 - k)
		draw_line(rock + Vector2(30, -85) * 0.7, rock, Color(1.0, 0.6, 0.15, 0.7), 12.0)
		draw_circle(rock, 17.0, Color(1.0, 0.45, 0.1))
		draw_circle(rock, 10.0, Color(0.35, 0.22, 0.18))
		return
	var a := clampf(time_left / total, 0.0, 1.0)
	draw_circle(Vector2.ZERO, radius, Color(col.r, col.g, col.b, col.a * (0.4 + 0.6 * a)))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 32, Color(col.r, col.g, col.b, 0.8), 2.0)
