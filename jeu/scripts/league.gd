extends RefCounted
# Ligue de joueurs fictifs : 5 000 profils qui servent d'adversaires et de classement.
# Chaque joueur a un Elo « objectif » : l'Elo qu'il atteindra à la fin de la saison. Pendant la saison, son Elo
# progresse en même temps que celui du joueur (tout le monde commence à 0). À la fin, les places sont attribuées.

const PLAYER_COUNT := 5000
const TOP_RANK := 1000  # places affichées en début de partie
const SEASON_GAMES := 500
const MAX_ELO := 20000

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


# Nom unique et stable d'un joueur d'après son numéro.
static func name_for(index: int) -> String:
	var combos := FIRST_NAMES.size() * LAST_NAMES.size()
	var base := "%s %s" % [FIRST_NAMES[index % FIRST_NAMES.size()], LAST_NAMES[(index / FIRST_NAMES.size()) % LAST_NAMES.size()]]
	var round_no := index / combos
	return base if round_no == 0 else "%s %d" % [base, round_no + 1]


# Elo de fin de saison tiré au hasard : la plupart entre 500 et 3 500, une minorité au-dessus de 5 000.
static func draw_target(rng: RandomNumberGenerator) -> int:
	var x: float
	if rng.randf() < 0.85:
		x = rng.randfn(1500.0, 900.0)
	else:
		x = 2500.0 + rng.randf() * rng.randf() * 4500.0
	return clampi(int(x), 0, MAX_ELO)


static func initial_targets(count: int, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	for i in count:
		out.append(draw_target(rng))
	return out


# Elo d'un joueur fictif après `games` parties de la saison (progression linéaire de 0 à son objectif).
static func current_elo(target: int, games: int) -> int:
	var f := clampf(float(games) / float(SEASON_GAMES), 0.0, 1.0)
	return int(round(float(target) * f))


# Place d'un Elo parmi les joueurs fictifs : 1 + nombre de joueurs strictement meilleurs.
static func rank_of(elo: int, values: Array) -> int:
	var better := 0
	for v in values:
		if int(v) > elo:
			better += 1
	return better + 1


# Place de chaque joueur (1 = meilleur), départage par numéro. Renvoie un tableau de places, indexé comme les objectifs.
static func assign_ranks(targets: Array) -> Array:
	var order: Array = top_indices(targets, targets.size())
	var ranks: Array = []
	ranks.resize(targets.size())
	for pos in order.size():
		ranks[order[pos]] = pos + 1
	return ranks


# Les `count` meilleurs joueurs (numéros), du meilleur au moins bon.
static func top_indices(values: Array, count: int) -> Array:
	var idx: Array = []
	for i in values.size():
		idx.append(i)
	idx.sort_custom(func(a, b): return int(values[a]) > int(values[b]) or (int(values[a]) == int(values[b]) and a < b))
	return idx.slice(0, mini(count, idx.size()))


# Objectifs de la saison suivante : les joueurs gardent une partie de leur niveau.
static func next_season_targets(targets: Array, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	for t in targets:
		out.append(clampi(int(round(0.7 * float(t) + 0.3 * float(draw_target(rng)))), 0, MAX_ELO))
	return out
