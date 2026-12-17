extends RefCounted
# Statistiques d'une carte telles que le menu des decks les montre : ce que la carte vaut vraiment en match.
# Chaque ligne est {"label", "value"} ; {"title"} ouvre le détail d'une créature invoquée.
# Les bonus qui dépendent de la situation (élan, rage, achèvement...) ne sont pas comptés.

const MainScript := preload("res://scripts/main.gd")

const MELEE := 30.0  # portée à partir de laquelle une troupe tire (même seuil que le combat)


const FORMS := ["normal", "evo", "hero"]


# `card` : la fiche d'origine ; elle est mise au niveau demandé avec le même calcul qu'en match.
# `form` : "normal", "evo" (évolution) ou "hero" (la capacité, puis la carte, qui garde ses statistiques normales).
static func rows(card: Dictionary, lvl_mult: float, balance: float = 1.0, form: String = "normal") -> Array:
	var source: Dictionary = card.duplicate(true)
	if form == "evo":
		MainScript.apply_evolution(source)
	var data: Dictionary = MainScript.scale_card(source, lvl_mult, balance)
	var spell := String(data.get("type", "troop")) == "spell"
	var own: Array = _spell_rows(data, MainScript.tower_share(data)) if spell else _unit_rows(data)
	if form != "hero":
		return own
	var out: Array = _hero_rows(data["hero"], MainScript.tower_share(data) if spell else 1.0)
	out.append({"title": _t("La carte garde ses statistiques normales :")})
	out.append_array(own)
	return out


# Traduit un texte (ce fichier n'est pas un nœud : pas de tr()).
static func _t(text: String) -> String:
	return TranslationServer.translate(text)


static func _number(value: float) -> String:
	return Lang.decimal(("%.2f" % value).trim_suffix("0").trim_suffix("0").trim_suffix("."))


static func _percent(ratio: float) -> String:
	return "%d %%" % roundi(ratio * 100.0)


static func _times(mult: float) -> String:
	return "x" + _number(mult)


# La capacité de héros. `share` : part des dégâts subie par les tours pour la zone cliquable d'un sort.
static func _hero_rows(hero: Dictionary, share: float) -> Array:
	var kind := String(hero["ability"])
	var out: Array = [_row(_t("Coût d'activation"), _t("%d élixir") % int(hero["cost"]))]
	if hero.has("mark_time"):
		out.append(_row(_t("Zone à cliquer pendant"), _seconds(float(hero["mark_time"]))))
	else:
		out.append(_row(_t("Recharge"), _seconds(float(hero["cooldown"]))))
	if hero.has("dmg"):
		var dmg := float(hero["dmg"])
		out.append(_row(_t("Dégâts"), amount(dmg)))
		out.append(_row(_t("Dégâts sur tour couronnée"), _t("non visée") if kind == "snipe" else amount(dmg * share)))
	if hero.has("dps"):
		var total := float(hero["dps"]) * float(hero["time"])
		out.append(_row(_t("Durée"), _seconds(float(hero["time"]))))
		out.append(_row(_t("Dégâts au total"), amount(total)))
		out.append(_row(_t("Dégâts sur tour couronnée"), amount(total * share)))
		out.append(_row(_t("Dégâts par seconde"), amount(float(hero["dps"]))))
	elif kind == "clone":
		out.append(_row(_t("Clone à la moitié des PV, pendant"), _seconds(float(hero["time"]))))
	elif hero.has("time"):
		out.append(_row(_t("Immobilise") if kind == "roots" else _t("Étourdit"), _seconds(float(hero["time"]))))
	if hero.has("heal"):
		out.append(_row(_t("Soins"), amount(float(hero["heal"]))))
	if hero.has("push"):
		out.append(_row(_t("Repousse de"), str(int(hero["push"]))))
	var self_only := float(hero["radius"]) <= MELEE
	for status in hero.get("statuses", []):
		var value := float(status[2])
		var during := _seconds(float(status[1]))
		match String(status[0]):
			"shield":
				out.append(_row(_t("Bouclier donné"), amount(value)))
			"guard":
				out.append(_row(_t("Dégâts subis, %s") % during, "-" + _percent(1.0 - value)))
			"rage":
				out.append(_row(_t("Vitesse d'attaque, %s") % during, "+" + _percent(value - 1.0)))
			"haste":
				out.append(_row(_t("Vitesse de marche, %s") % during, "+" + _percent(value - 1.0)))
	if kind == "buff_allies" and self_only:
		out.append(_row(_t("Profite à"), _t("lui seul")))
	elif kind != "summon" and kind != "clone":
		out.append(_row(_t("Portée") if kind == "snipe" else _t("Rayon d'action"), str(int(hero["radius"]))))
	if hero.has("token"):
		out.append({"title": _t("Appelle : %d x %s") % [int(hero["count"]), _t(hero["token"]["name"])]})
		out.append_array(_token_rows(hero["token"]))
	return out


# Ce que la troupe fait de particulier quand elle se bat ou meurt.
static func _ability_rows(data: Dictionary) -> Array:
	var out: Array = []
	if data.has("burst"):
		out.append(_row(_t("Double frappe"), _t("1 coup sur %d") % int(data["burst"]["every"])))
	if data.has("execute"):
		out.append(_row(_t("Cible sous %s de PV, dégâts") % _percent(float(data["execute"]["hp_frac"])), _times(float(data["execute"]["mult"]))))
	if data.has("enrage"):
		var rage: Dictionary = data["enrage"]
		var under := _percent(float(rage["hp_frac"]))
		out.append(_row(_t("Sous %s de PV, attaque") % under, _times(float(rage["atk_mult"]))))
		out.append(_row(_t("Sous %s de PV, marche") % under, _times(float(rage["speed_mult"]))))
	if data.has("frenzy"):
		var frenzy: Dictionary = data["frenzy"]
		out.append(_row(_t("Frénésie, vitesse d'attaque"), "%s à %s" % [_times(float(frenzy["start"])), _times(float(frenzy["max"]))]))
	if data.has("ramp"):
		out.append(_row(_t("Même cible, dégâts en plus par coup"), "+" + _percent(float(data["ramp"]["step"]))))
		out.append(_row(_t("Même cible, dégâts jusqu'à"), _times(float(data["ramp"]["max"]))))
	if data.has("charge"):
		var charge: Dictionary = data["charge"]
		out.append(_row(_t("Élan après une course de"), str(int(charge["distance"]))))
		out.append(_row(_t("Élan, dégâts"), _times(float(charge["mult"]))))
		out.append(_row(_t("Élan, marche"), _times(float(charge.get("speed", 1.0)))))
	if data.has("giant_slayer"):
		out.append(_row(_t("Contre les troupes, en plus"), _percent(float(data["giant_slayer"])) + _t(" de leurs PV")))
	if data.has("lifesteal"):
		out.append(_row(_t("Vol de vie"), _percent(float(data["lifesteal"]))))
	if data.has("mark"):
		var mark: Dictionary = data["mark"]
		out.append(_row(_t("Cible marquée %s, dégâts subis") % _seconds(float(mark["time"])), "+" + _percent(float(mark["bonus"]))))
	if data.has("slow_on_hit"):
		var slow: Dictionary = data["slow_on_hit"]
		out.append(_row(_t("Ralentit la cible"), "%s, %s" % [_percent(1.0 - float(slow["mult"])), _seconds(float(slow["time"]))]))
	if data.has("slow_splash"):
		out.append(_row(_t("Ralentit autour, rayon"), str(int(data["slow_splash"]))))
	if data.has("stun_every"):
		out.append(_row(_t("Étourdit un coup sur %d") % int(data["stun_every"]["every"]), _seconds(float(data["stun_every"]["time"]))))
	if data.has("pull"):
		out.append(_row(_t("Attire la cible de"), str(int(data["pull"]))))
	if data.has("knockback"):
		out.append(_row(_t("Repousse la cible de"), str(int(data["knockback"]))))
	if bool(data.get("stealth", false)):
		out.append(_row(_t("Invisible jusqu'à son 1er coup"), _t("oui")))
	if int(data.get("revives", 0)) > 0:
		out.append(_row(_t("Ressuscite"), _t("%d fois") % int(data["revives"])))
		out.append(_row(_t("Revient avec, en PV"), _percent(float(data.get("revive_hp", 0.5)))))
	if float(data.get("shield_regen", 0.0)) > 0.0:
		out.append(_row(_t("Bouclier reformé sans dégâts après"), _seconds(float(data["shield_regen"]))))
	if data.has("echo_frac"):
		out.append(_row(_t("Copie la dernière troupe à"), _percent(float(data["echo_frac"]))))
	return out


# Les petites valeurs gardent une décimale (« 3,8 ») : arrondies à l'entier, elles tromperaient.
static func amount(value: float) -> String:
	if value < 10.0:
		return Lang.decimal(("%.1f" % value).trim_suffix(".0"))
	return Profile.fmt(roundi(value))


static func _seconds(value: float) -> String:
	return Lang.decimal(("%.1f" % value).trim_suffix(".0")) + " s"


static func _row(label: String, value: String) -> Dictionary:
	return {"label": label, "value": value}


# Dégâts par seconde d'une troupe qui frappe sans interruption ; la rafale (un coup sur N doublé) est comptée.
static func damage_per_second(data: Dictionary) -> float:
	var per_second := float(data.get("dmg", 0.0)) / maxf(float(data.get("atk_speed", 1.0)), 0.01)
	if data.has("burst"):
		per_second *= 1.0 + 1.0 / float(data["burst"]["every"])
	return per_second


static func _unit_rows(data: Dictionary) -> Array:
	var out: Array = [_row(_t("Points de vie"), amount(float(data["hp"])))]
	if float(data.get("shield", 0.0)) > 0.0:
		out.append(_row(_t("Bouclier"), amount(float(data["shield"]))))
	var count := int(data.get("count", 1))
	if count > 1:
		out.append(_row(_t("Nombre"), str(count)))
	var building: bool = String(data.get("type", "troop")) == "building"
	out.append_array(_attack_rows(data, building))  # les valeurs sont celles d'une seule troupe
	if count > 1 and float(data.get("dmg", 0.0)) > 0.0:
		out.insert(out.size() - 1, _row(_t("Par seconde à %d") % count, amount(damage_per_second(data) * count)))  # avant la distance
	if float(data.get("dmg", 0.0)) > 0.0:
		out.append(_row(_t("Un coup toutes les"), _seconds(float(data["atk_speed"]))))
	if not building:
		out.append(_row(_t("Vitesse de marche"), str(int(data["speed"]))))
		if String(data.get("targets", "all")) == "towers":
			out.append(_row(_t("Ne vise que"), _t("les tours")))
	if data.has("lifetime"):
		out.append(_row(_t("Durée de vie"), _seconds(float(data["lifetime"]))))
	out.append_array(_extra_rows(data))
	if data.has("spawn_token"):
		out.append({"title": _t("Invoque : %s, toutes les %s") % [_t(data["spawn_token"]["name"]), _seconds(float(data["spawn_interval"]))]})
		out.append_array(_token_rows(data["spawn_token"]))
	if data.has("death_token"):
		out.append({"title": _t("À sa mort : %d x %s") % [int(data.get("death_count", 1)), _t(data["death_token"]["name"])]})
		out.append_array(_token_rows(data["death_token"]))
	return out


static func _token_rows(token: Dictionary) -> Array:
	var out: Array = [_row(_t("Points de vie"), amount(float(token["hp"])))]
	out.append_array(_attack_rows(token, false))
	return out


# Dégâts, dégâts sur une tour couronnée, dégâts par seconde et distance de frappe d'une troupe ou d'un bâtiment.
static func _attack_rows(data: Dictionary, building: bool) -> Array:
	var dmg := float(data.get("dmg", 0.0))
	if dmg <= 0.0:
		var none: Array = [_row(_t("Dégâts par coup"), _t("aucun")), _row(_t("Dégâts sur tour couronnée"), _t("aucun"))]
		if data.has("aura_dps"):
			none.append(_row(_t("Dégâts par seconde"), amount(float(data["aura_dps"]["dps"]))))
			none.append(_row(_t("Distance de frappe"), _t("%d autour") % int(data["aura_dps"]["radius"])))
		return none
	var reach := float(data.get("range", 0.0))
	# les bâtiments armés ne visent que les troupes ; les troupes frappent les tours avec leurs dégâts complets
	return [
		_row(_t("Dégâts par coup"), amount(dmg)),
		_row(_t("Dégâts sur tour couronnée"), _t("non visée") if building else amount(dmg)),
		_row(_t("Dégâts par seconde"), amount(damage_per_second(data))),
		_row(_t("Distance de frappe"), str(int(reach)) if reach > MELEE else _t("au contact")),
	]


static func _extra_rows(data: Dictionary) -> Array:
	var out: Array = []
	if data.has("splash"):
		out.append(_row(_t("Dégâts de zone, rayon"), str(int(data["splash"]))))
	if data.has("chain"):
		out.append(_row(_t("Ricochet"), _t("%d cibles") % int(data["chain"]["targets"])))
		out.append(_row(_t("Ricochet, portée du saut"), str(int(data["chain"]["reach"]))))
		out.append(_row(_t("Ricochet, force gardée"), _percent(float(data["chain"]["falloff"]))))
	out.append_array(_ability_rows(data))
	if data.has("deploy_blast"):
		out.append(_row(_t("Frappe à l'arrivée"), amount(float(data["deploy_blast"]["dmg"]))))
		out.append(_row(_t("Frappe à l'arrivée, rayon"), str(int(data["deploy_blast"]["radius"]))))
		if float(data["deploy_blast"].get("stun", 0.0)) > 0.0:
			out.append(_row(_t("Frappe à l'arrivée, étourdit"), _seconds(float(data["deploy_blast"]["stun"]))))
	if data.has("death_blast"):
		out.append(_row(_t("Explosion à sa mort"), amount(float(data["death_blast"]["dmg"]))))
		out.append(_row(_t("Explosion, rayon"), str(int(data["death_blast"]["radius"]))))
	if data.has("death_zone"):
		var zone: Dictionary = data["death_zone"]
		out.append(_row(_t("À sa mort, ralentit de"), "%s, %s" % [_percent(1.0 - float(zone["slow"])), _seconds(float(zone["time"]))]))
		out.append(_row(_t("Zone de mort, rayon"), str(int(zone["radius"]))))
	if data.has("aura_dps"):
		if float(data.get("dmg", 0.0)) > 0.0:
			out.append(_row(_t("Aura, dégâts par seconde"), amount(float(data["aura_dps"]["dps"]))))
		out.append(_row(_t("Aura de dégâts, rayon"), str(int(data["aura_dps"]["radius"]))))
	for pair in [["trail", _t("Traînée, dégâts par seconde"), _t("Traînée, durée"), _t("Traînée, rayon")],
			["puddle", _t("Flaque, dégâts par seconde"), _t("Flaque, durée"), _t("Flaque, rayon")]]:
		if data.has(pair[0]):
			var ground: Dictionary = data[pair[0]]
			out.append(_row(pair[1], amount(float(ground["dps"]))))
			out.append(_row(pair[2], _seconds(float(ground["time"]))))
			out.append(_row(pair[3], str(int(ground["radius"]))))
	if data.has("thorns"):
		out.append(_row(_t("Épines, par coup reçu"), amount(float(data["thorns"]["dmg"]))))
	if data.has("heal_aura"):
		out.append(_row(_t("Soins aux alliés par seconde"), amount(float(data["heal_aura"]["hps"]))))
		out.append(_row(_t("Soins aux alliés, rayon"), str(int(data["heal_aura"]["radius"]))))
	if data.has("guard_aura"):
		out.append(_row(_t("Alliés proches, dégâts subis"), "-" + _percent(1.0 - float(data["guard_aura"]["mult"]))))
		out.append(_row(_t("Protection, rayon"), str(int(data["guard_aura"]["radius"]))))
	if data.has("haste_aura"):
		out.append(_row(_t("Alliés proches, vitesse de marche"), "+" + _percent(float(data["haste_aura"]["mult"]) - 1.0)))
		out.append(_row(_t("Accélération, rayon"), str(int(data["haste_aura"]["radius"]))))
	if data.has("aura_slow"):
		out.append(_row(_t("Ennemis proches, ralentis de"), _percent(1.0 - float(data["aura_slow"]["mult"]))))
		out.append(_row(_t("Ralentissement, rayon"), str(int(data["aura_slow"]["radius"]))))
	if data.has("taunt"):
		out.append(_row(_t("Attire les ennemis, rayon"), str(int(data["taunt"]))))
	if float(data.get("regen", 0.0)) > 0.0:
		out.append(_row(_t("Se soigne hors combat, par seconde"), amount(float(data["regen"]))))
		if data.has("regen_share"):  # même en combat, et la soigneuse en profite aussi
			out.append(_row(_t("Soins autour d'elle, par seconde"), amount(float(data["regen"]) * 0.5)))
			out.append(_row(_t("Soins autour d'elle, rayon"), str(int(data["regen_share"]))))
	return out


# Un sort : sa durée à la place des points de vie. Les tours couronnées ne subissent qu'une part de ses dégâts.
static func _spell_rows(data: Dictionary, share: float) -> Array:
	var out: Array = []
	if data.has("zone_time"):
		out.append(_row(_t("Durée"), _seconds(float(data["zone_time"]))))
	if data.has("meteor_delay"):
		out.append(_row(_t("Délai avant l'impact"), _seconds(float(data["meteor_delay"]))))
	for key in ["bolt_dmg", "blast_dmg", "meteor_dmg"]:
		if data.has(key):
			var chained: bool = key == "bolt_dmg"
			out.append(_row(_t("Dégâts (1re cible)") if chained else _t("Dégâts"), amount(float(data[key]))))
			out.append(_row(_t("Dégâts sur tour couronnée"), amount(float(data[key]) * share)))
	if data.has("zone_dps"):
		var per_second := float(data["zone_dps"])
		var total := per_second * float(data["zone_time"])
		out.append(_row(_t("Dégâts au total"), amount(total)))
		out.append(_row(_t("Dégâts sur tour couronnée"), amount(total * share)))
		out.append(_row(_t("Dégâts par seconde"), amount(per_second)))
		out.append(_row(_t("Par seconde sur la tour"), amount(per_second * share)))
	if data.has("bolt_targets"):
		out.append(_row(_t("Cibles touchées au plus"), str(int(data["bolt_targets"]))))
	for key in ["blast_radius", "meteor_radius", "zone_radius"]:
		if data.has(key):
			out.append(_row(_t("Rayon de la zone"), str(int(data[key]))))
	for key in ["blast_stun", "meteor_stun"]:
		if float(data.get(key, 0.0)) > 0.0:
			out.append(_row(_t("Étourdit"), _seconds(float(data[key]))))
	if data.has("zone_slow"):
		out.append(_row(_t("Ralentit les ennemis de"), _percent(1.0 - float(data["zone_slow"]))))
	if data.has("zone_pull"):
		out.append(_row(_t("Aspire vers le centre, vitesse"), str(int(data["zone_pull"]))))
	if data.has("zone_rage"):
		out.append(_row(_t("Alliés, vitesse d'attaque"), "+" + _percent(float(data["zone_rage"]) - 1.0)))
	if data.has("zone_haste"):
		out.append(_row(_t("Alliés, vitesse de marche"), "+" + _percent(float(data["zone_haste"]) - 1.0)))
	if data.has("zone_hps"):
		out.append(_row(_t("Soins par seconde"), amount(float(data["zone_hps"]))))
	if data.has("zone_shield"):
		out.append(_row(_t("Bouclier donné"), amount(float(data["zone_shield"]))))
	if data.has("summon_token"):
		out.append({"title": _t("Invoque : %d x %s") % [int(data["summon_count"]), _t(data["summon_token"]["name"])]})
		out.append_array(_token_rows(data["summon_token"]))
	return out
