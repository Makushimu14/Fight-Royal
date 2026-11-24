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
	queue_redraw()


func _draw() -> void:
	if not click.is_empty():
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 150.0)
		draw_circle(Vector2.ZERO, 30.0, Color(1.0, 0.85, 0.2, 0.25 + 0.2 * pulse))
		draw_arc(Vector2.ZERO, 30.0, 0, TAU, 24, Color(1.0, 0.85, 0.2), 3.0)
		draw_string(ThemeDB.fallback_font, Vector2(-30, 5), "CLIC", HORIZONTAL_ALIGNMENT_CENTER, 60, 13, Color(1, 1, 1))
		return
	var a := clampf(time_left / total, 0.0, 1.0)
	draw_circle(Vector2.ZERO, radius, Color(col.r, col.g, col.b, col.a * (0.4 + 0.6 * a)))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 32, Color(col.r, col.g, col.b, 0.8), 2.0)
