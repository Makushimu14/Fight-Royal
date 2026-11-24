extends RefCounted
# Adversaires du mode compétitif : des joueurs fictifs dont l'Elo est proche de celui du joueur.
# L'Elo de l'adversaire fixe sa réactivité, le niveau de ses cartes et la fréquence de ses évolutions et héros.

const MATCH_RANGE := 100  # écart d'Elo maximal entre le joueur et son adversaire
const MAX_ELO_FOR_STRENGTH := 5000.0

const FIRST_NAMES := [
	"Aldric", "Brunhild", "Cormac", "Dahlia", "Edmund", "Freya", "Gareth", "Hilda", "Ivar", "Jocelyn",
	"Kaelen", "Liora", "Magnus", "Nyssa", "Osric", "Petra", "Quentin", "Rowan", "Sigrid", "Thorne",
	"Ulric", "Vesna", "Wulf", "Xanthe", "Yorick", "Zelda",
]
const LAST_NAMES := [
	"Brisefer", "Cendrelune", "Dragonnet", "Écumeur", "Forgeciel", "Givrépine", "Hautbois", "Ironclad",
	"Joyeuse", "Lamenoire", "Mordillon", "Nuitvive", "Orageux", "Pierrefeu", "Quenotte", "Ronceloup",
	"Sablier", "Tempête", "Vaillant", "Zéphyr",
]


# Force de l'adversaire entre 0 (Elo 0) et 1 (Elo 5000 et plus).
static func strength(elo: int) -> float:
	return clampf(float(elo) / MAX_ELO_FOR_STRENGTH, 0.0, 1.0)


static func random_name(rng: RandomNumberGenerator) -> String:
	return "%s %s" % [FIRST_NAMES[rng.randi() % FIRST_NAMES.size()], LAST_NAMES[rng.randi() % LAST_NAMES.size()]]


static func make_opponent(player_elo: int, king_level: int, rng: RandomNumberGenerator) -> Dictionary:
	var elo := maxi(0, player_elo + rng.randi_range(-MATCH_RANGE, MATCH_RANGE))
	var s := strength(elo)
	var level := maxi(1, king_level + int(round(float(elo - player_elo) / 100.0)))
	return {
		"name": random_name(rng),
		"elo": elo,
		"level": level,
		"gap": [lerpf(4.0, 1.3, s), lerpf(8.0, 3.0, s)],  # délai entre deux actions de l'IA, en secondes
		"form_chance": lerpf(0.2, 0.9, s),  # chance qu'une carte du deck soit en évolution ou en héros
	}
