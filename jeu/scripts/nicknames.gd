extends RefCounted
# Pseudos des joueurs fictifs, dans le style de vrais joueurs en ligne : prénom et chiffres, mots collés, tirets bas,
# « xX_..._Xx », leet, petites phrases... Tous inventés. La liste est fixe (graine constante) : un joueur garde son
# pseudo d'un lancement à l'autre. Pas de doublon, même en ignorant majuscules et minuscules.

const MAX_LENGTH := 16
const SEED := 424242

const FIRSTS := [
	"Lucas", "Emma", "Enzo", "Lea", "Mathis", "Chloe", "Nathan", "Ines", "Theo", "Manon", "Hugo", "Camille", "Louis", "Sarah",
	"Tom", "Jade", "Noah", "Lina", "Maxou", "Julie", "Kevin", "Laura", "Dylan", "Clara", "Yanis", "Zoe", "Adam", "Eva",
	"Axel", "Marie", "Rayan", "Nina", "Sacha", "Lola", "Liam", "Alice", "Evan", "Romane", "Mehdi", "Juliette", "Leo", "Anais",
	"Max", "Sofia", "Paul", "Oceane", "Alex", "Mia", "Quentin", "Elise", "Bastien", "Yasmine", "Antoine", "Pauline", "Nico",
	"Amelie", "Jules", "Agathe", "Diego", "Maelys", "Kenji", "Aya", "Marco", "Luna", "Ethan", "Rose", "Killian", "Margaux",
]
const ADJECTIVES := [
	"Dark", "Mega", "Super", "Ultra", "Silent", "Crazy", "Lucky", "Wild", "Tiny", "Big", "Red", "Blue", "Black", "Frozen",
	"Toxic", "Sneaky", "Lazy", "Angry", "Happy", "Royal", "Golden", "Shadow", "Cyber", "Pixel", "Turbo", "Hyper", "Mystic",
	"Savage", "Chill", "Epic", "Rapid", "Iron", "Night", "Solar", "Ghost", "Mad", "Cool", "Petit", "Grand", "Vieux",
]
const NOUNS := [
	"Wolf", "Dragon", "Ninja", "Panda", "Tiger", "Falcon", "Knight", "Wizard", "Slayer", "Hunter", "Sniper", "Gamer",
	"Viking", "Samurai", "Pirate", "Phoenix", "Raven", "Fox", "Bear", "Shark", "Cobra", "Koala", "Potato", "Banana",
	"Cookie", "Taco", "Nugget", "Goblin", "Titan", "Reaper", "King", "Queen", "Boss", "Rider", "Archer", "Golem",
	"Loup", "Renard", "Requin", "Pingouin", "Chaton", "Cactus", "Croissant", "Baguette", "Fromage", "Licorne",
]
const PHRASES := [
	"JeSuisNul", "TropFort", "PasAujourdhui", "GGEasy", "NoobMaster", "OneMoreGame", "AFKpermanent", "ToujoursPremier",
	"SansPitie", "Zero_Stress", "ElixirAddict", "TourDown", "RushMid", "LastHit", "TryHard", "JustForFun", "MamanJArrive",
	"PlusDElixir", "ChefDeClan", "LeBoss", "LaLegende", "NeRageQuit", "SkillIssue", "BrutePower", "KingOfBridge",
]
const SUFFIXES := ["", "FR", "YT", "TV", "HD", "Pro", "OP", "GG", "Off", "Jr", "Zz", "xD", "LeVrai", "974", "59", "13", "75", "69", "33", "06"]

static var _list: PackedStringArray = PackedStringArray()


static func _pick(rng: RandomNumberGenerator, values: Array) -> String:
	return values[rng.randi() % values.size()]


# Remplace quelques lettres par des chiffres (a->4, e->3, i->1, o->0).
static func _leet(word: String, rng: RandomNumberGenerator) -> String:
	var out := word
	for pair in [["a", "4"], ["e", "3"], ["i", "1"], ["o", "0"]]:
		if rng.randf() < 0.6:
			out = out.replace(pair[0], pair[1])
	return out


static func _compose(rng: RandomNumberGenerator) -> String:
	var first := _pick(rng, FIRSTS)
	var adj := _pick(rng, ADJECTIVES)
	var noun := _pick(rng, NOUNS)
	match rng.randi() % 14:
		0:
			return "%s%d" % [first, rng.randi_range(1, 99)]
		1:
			return "%s_%d" % [first.to_lower(), rng.randi_range(1996, 2014)]
		2:
			return adj + noun
		3:
			return "%s_%s" % [adj, noun]
		4:
			return "%s%s%d" % [adj, noun, rng.randi_range(1, 99)]
		5:
			return "xX_%s_Xx" % noun
		6:
			return noun + _pick(rng, SUFFIXES)
		7:
			return first + _pick(rng, SUFFIXES)
		8:
			return "%s.%s" % [first.to_lower(), noun.to_lower()]
		9:
			return _leet((adj + noun).to_lower(), rng)
		10:
			return _pick(rng, PHRASES) + ("" if rng.randf() < 0.5 else str(rng.randi_range(1, 999)))
		11:
			return "%s%s" % [["Le", "La", "Mr", "Lil", "Itz", "iam", "Sir"][rng.randi() % 7], noun]
		12:
			return "%s%s" % [noun.to_lower(), str(rng.randi_range(10, 9999))]
		_:
			return "%s le %s" % [first, noun.to_lower()]


static func _build(count: int) -> PackedStringArray:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var used := {}
	var out := PackedStringArray()
	while out.size() < count:
		var n := _compose(rng)
		if n.length() > MAX_LENGTH:
			continue
		if used.has(n.to_lower()):
			n += str(rng.randi_range(2, 999))
			if n.length() > MAX_LENGTH or used.has(n.to_lower()):
				continue
		used[n.to_lower()] = true
		out.append(n)
	return out


# Pseudo du joueur numéro `index` parmi `count` joueurs.
static func at(index: int, count: int) -> String:
	if _list.size() < count:
		_list = _build(count)
	return _list[posmod(index, _list.size())]
