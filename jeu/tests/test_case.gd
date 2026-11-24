extends RefCounted
# Classe de base des tests unitaires : assertions simples et création d'une arène isolée.
# Les méthodes test_* d'une classe sont lancées par tests/test_runner.gd.

var host: Node
var failures: Array = []
var assertions := 0


func check(cond: bool, msg: String = "") -> void:
	assertions += 1
	if not cond:
		failures.append(msg if msg != "" else "condition fausse")


func eq(actual, expected, msg: String = "") -> void:
	assertions += 1
	if actual != expected:
		failures.append("%s (attendu %s, obtenu %s)" % [msg, str(expected), str(actual)])


func near(actual: float, expected: float, eps: float = 0.001, msg: String = "") -> void:
	assertions += 1
	if absf(actual - expected) > eps:
		failures.append("%s (attendu %s ± %s, obtenu %s)" % [msg, str(expected), str(eps), str(actual)])


# Crée une instance du match, sans boucle physique automatique : les tests la font avancer à la main.
func new_arena() -> Node:
	var arena = load("res://scenes/main.tscn").instantiate()
	host.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	return arena


func free_arena(arena: Node) -> void:
	if arena != null and is_instance_valid(arena):
		arena.get_parent().remove_child(arena)
		arena.free()
