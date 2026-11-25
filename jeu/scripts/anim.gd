extends RefCounted
# Animations procédurales des sprites : pose (décalage + échelle autour des pieds) selon l'état de la troupe.
# Les sprites Blender sont fixes (8 directions) ; marche, respiration, coup et apparition sont donc simulés par déformation.

const SPAWN_TIME := 0.32
const ATTACK_TIME := 0.36  # durée de la frappe puis du retour après le coup
const WINDUP_TIME := 0.22  # la préparation commence ce temps avant le coup
const STRIKE_UNTIL := 0.55  # part restante de l'animation en dessous de laquelle on passe de la frappe au retour
const WALK_FREQ := 11.0
const STEP_PX := 7.0  # distance parcourue par image du cycle de marche (les pieds ne glissent pas)


# Dépassement léger en fin de course (rebond de l'apparition).
static func ease_out_back(k: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	var x := clampf(k, 0.0, 1.0) - 1.0
	return 1.0 + c3 * x * x * x + c1 * x * x


# moving : 0 à 1 (vitesse de marche lissée) ; t : temps d'animation ; atk : 1 au coup, puis tombe à 0 ; age : secondes depuis l'apparition.
# Renvoie {"offset": Vector2 (vers l'avant selon face), "scale": Vector2}.
static func pose(moving: float, t: float, atk: float, age: float, face: Vector2) -> Dictionary:
	var scale := Vector2.ONE
	var offset := Vector2.ZERO
	# respiration au repos, rebond de marche
	var breathe := sin(t * 2.6) * 0.018 * (1.0 - moving)
	var step := sin(t * WALK_FREQ)
	offset.y = -absf(step) * 3.2 * moving
	scale.y += breathe + step * 0.035 * moving
	scale.x -= breathe * 0.5 + step * 0.02 * moving
	# coup : élan vers la cible puis retour, écrasement
	var a := clampf(atk, 0.0, 1.0)
	offset += face * 6.0 * a
	scale.x += 0.12 * a
	scale.y -= 0.12 * a
	# apparition : grandit depuis les pieds avec un léger rebond
	if age < SPAWN_TIME:
		var k := ease_out_back(age / SPAWN_TIME)
		scale *= maxf(k, 0.01)
	return {"offset": offset, "scale": scale}
