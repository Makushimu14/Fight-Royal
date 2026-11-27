extends RefCounted
# Statistiques d'une carte telles que le menu des decks les montre : ce que la carte vaut vraiment en match.
# Chaque ligne est {"label", "value"} ; {"title"} ouvre le détail d'une créature invoquée.
# Les bonus qui dépendent de la situation (élan, rage, achèvement...) ne sont pas comptés.

const MainScript := preload("res://scripts/main.gd")

const MELEE := 30.0  # portée à partir de laquelle une troupe tire (même seuil que le combat)


# `card` : la fiche d'origine ; elle est mise au niveau demandé avec le même calcul qu'en match.
static func rows(card: Dictionary, lvl_mult: float, balance: float = 1.0) -> Array:
	var data: Dictionary = MainScript.scale_card(card, lvl_mult, balance)
	if String(data.get("type", "troop")) == "spell":
		return _spell_rows(data, MainScript.tower_share(data))
	return _unit_rows(data)


# Les petites valeurs gardent une décimale (« 3,8 ») : arrondies à l'entier, elles tromperaient.
static func amount(value: float) -> String:
	if value < 10.0:
		return ("%.1f" % value).trim_suffix(".0").replace(".", ",")
	return Profile.fmt(roundi(value))


static func _seconds(value: float) -> String:
	return ("%.1f" % value).trim_suffix(".0").replace(".", ",") + " s"


static func _row(label: String, value: String) -> Dictionary:
	return {"label": label, "value": value}


# Dégâts par seconde d'une troupe qui frappe sans interruption ; la rafale (un coup sur N doublé) est comptée.
static func damage_per_second(data: Dictionary) -> float:
	var per_second := float(data.get("dmg", 0.0)) / maxf(float(data.get("atk_speed", 1.0)), 0.01)
	if data.has("burst"):
		per_second *= 1.0 + 1.0 / float(data["burst"]["every"])
	return per_second


static func _unit_rows(data: Dictionary) -> Array:
	var out: Array = [_row("Points de vie", amount(float(data["hp"])))]
	if float(data.get("shield", 0.0)) > 0.0:
		out.append(_row("Bouclier", amount(float(data["shield"]))))
	var count := int(data.get("count", 1))
	if count > 1:
		out.append(_row("Nombre", str(count)))
	var building: bool = String(data.get("type", "troop")) == "building"
	out.append_array(_attack_rows(data, building))  # les valeurs sont celles d'une seule troupe
	if count > 1 and float(data.get("dmg", 0.0)) > 0.0:
		out.insert(out.size() - 1, _row("Par seconde à %d" % count, amount(damage_per_second(data) * count)))  # avant la distance
	if data.has("lifetime"):
		out.append(_row("Durée de vie", _seconds(float(data["lifetime"]))))
	out.append_array(_extra_rows(data))
	if data.has("spawn_token"):
		out.append({"title": "Invoque : %s, toutes les %s" % [data["spawn_token"]["name"], _seconds(float(data["spawn_interval"]))]})
		out.append_array(_token_rows(data["spawn_token"]))
	if data.has("death_token"):
		out.append({"title": "À sa mort : %d x %s" % [int(data.get("death_count", 1)), data["death_token"]["name"]]})
		out.append_array(_token_rows(data["death_token"]))
	return out


static func _token_rows(token: Dictionary) -> Array:
	var out: Array = [_row("Points de vie", amount(float(token["hp"])))]
	out.append_array(_attack_rows(token, false))
	return out


# Dégâts, dégâts sur une tour couronnée, dégâts par seconde et distance de frappe d'une troupe ou d'un bâtiment.
static func _attack_rows(data: Dictionary, building: bool) -> Array:
	var dmg := float(data.get("dmg", 0.0))
	if dmg <= 0.0:
		var none: Array = [_row("Dégâts par coup", "aucun"), _row("Dégâts sur tour couronnée", "aucun")]
		if data.has("aura_dps"):
			none.append(_row("Dégâts par seconde", amount(float(data["aura_dps"]["dps"]))))
			none.append(_row("Distance de frappe", "%d autour" % int(data["aura_dps"]["radius"])))
		return none
	var reach := float(data.get("range", 0.0))
	# les bâtiments armés ne visent que les troupes ; les troupes frappent les tours avec leurs dégâts complets
	return [
		_row("Dégâts par coup", amount(dmg)),
		_row("Dégâts sur tour couronnée", "non visée" if building else amount(dmg)),
		_row("Dégâts par seconde", amount(damage_per_second(data))),
		_row("Distance de frappe", str(int(reach)) if reach > MELEE else "au contact"),
	]


static func _extra_rows(data: Dictionary) -> Array:
	var out: Array = []
	if data.has("splash"):
		out.append(_row("Dégâts de zone, rayon", str(int(data["splash"]))))
	if data.has("chain"):
		out.append(_row("Ricochet", "%d cibles" % int(data["chain"]["targets"])))
	if data.has("deploy_blast"):
		out.append(_row("Frappe à l'arrivée", amount(float(data["deploy_blast"]["dmg"]))))
	if data.has("death_blast"):
		out.append(_row("Explosion à sa mort", amount(float(data["death_blast"]["dmg"]))))
	if data.has("aura_dps") and float(data.get("dmg", 0.0)) > 0.0:
		out.append(_row("Aura, dégâts par seconde", amount(float(data["aura_dps"]["dps"]))))
	if data.has("trail"):
		out.append(_row("Traînée, dégâts par seconde", amount(float(data["trail"]["dps"]))))
	if data.has("puddle"):
		out.append(_row("Flaque, dégâts par seconde", amount(float(data["puddle"]["dps"]))))
	if data.has("thorns"):
		out.append(_row("Épines, par coup reçu", amount(float(data["thorns"]["dmg"]))))
	if data.has("heal_aura"):
		out.append(_row("Soins aux alliés par seconde", amount(float(data["heal_aura"]["hps"]))))
	if float(data.get("regen", 0.0)) > 0.0:
		out.append(_row("Se soigne hors combat, par seconde", amount(float(data["regen"]))))
		if data.has("regen_share"):  # même en combat, et la soigneuse en profite aussi
			out.append(_row("Soins autour d'elle, par seconde", amount(float(data["regen"]) * 0.5)))
	return out


# Un sort : sa durée à la place des points de vie. Les tours couronnées ne subissent qu'une part de ses dégâts.
static func _spell_rows(data: Dictionary, share: float) -> Array:
	var out: Array = []
	if data.has("zone_time"):
		out.append(_row("Durée", _seconds(float(data["zone_time"]))))
	if data.has("meteor_delay"):
		out.append(_row("Délai avant l'impact", _seconds(float(data["meteor_delay"]))))
	for key in ["bolt_dmg", "blast_dmg", "meteor_dmg"]:
		if data.has(key):
			var chained: bool = key == "bolt_dmg"
			out.append(_row("Dégâts (1re cible)" if chained else "Dégâts", amount(float(data[key]))))
			out.append(_row("Dégâts sur tour couronnée", amount(float(data[key]) * share)))
	if data.has("zone_dps"):
		var per_second := float(data["zone_dps"])
		var total := per_second * float(data["zone_time"])
		out.append(_row("Dégâts au total", amount(total)))
		out.append(_row("Dégâts sur tour couronnée", amount(total * share)))
		out.append(_row("Dégâts par seconde", amount(per_second)))
		out.append(_row("Par seconde sur la tour", amount(per_second * share)))
	if data.has("bolt_targets"):
		out.append(_row("Cibles touchées au plus", str(int(data["bolt_targets"]))))
	for key in ["blast_radius", "meteor_radius", "zone_radius"]:
		if data.has(key):
			out.append(_row("Rayon de la zone", str(int(data[key]))))
	if data.has("zone_hps"):
		out.append(_row("Soins par seconde", amount(float(data["zone_hps"]))))
	if data.has("zone_shield"):
		out.append(_row("Bouclier donné", amount(float(data["zone_shield"]))))
	if data.has("summon_token"):
		out.append({"title": "Invoque : %d x %s" % [int(data["summon_count"]), data["summon_token"]["name"]]})
		out.append_array(_token_rows(data["summon_token"]))
	return out
