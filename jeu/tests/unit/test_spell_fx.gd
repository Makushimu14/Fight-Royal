extends "res://tests/test_case.gd"
# Animations des sorts : chaque sort montre les objets qu'il représente, sans rien changer aux règles.

const SpellFx := preload("res://scripts/spell_fx.gd")
const Art := preload("res://scripts/art.gd")

# les objets qu'on doit voir pour chaque sort
const EXPECTED := {
	"eclair_chaine": ["storm_cloud"], "tempete_eclairs": ["storm_cloud"], "tonnerre": ["storm_cloud", "rock_chip"],
	"boule_roc": ["boulder", "rock_chip"], "volee_fleches": ["arrow"], "pluie_braises": ["fireball", "flame"],
	"nuage_toxique": ["toxic_puff"], "gel_soudain": ["crystal", "snowflake"], "hiver_eternel": ["snowflake", "crystal"],
	"vague_temporelle": ["clock"], "marais_gluant": ["swamp"], "tornade": ["tornado", "rock_chip"], "egide": ["shield"],
	"invasion_rats": ["sewer", "rat"], "cri_anciens": ["horn"], "source_vie": ["fountain", "cross"], "meteore": ["meteor", "fireball", "flame"],
}

var a: Node


func before_each() -> void:
	Profile._default_profile(false)
	Profile.king_level = 1
	Profile.match_mode = "training"
	a = new_arena()


func after_each() -> void:
	free_arena(a)


func _spells() -> Array:
	return Profile.cards.keys().filter(func(id): return Profile.cards[id].get("type", "troop") == "spell")


# Toutes les images de l'animation d'un sort, échantillonnées sur toute sa durée.
func _frames(id: String, step: float = 0.05) -> Array:
	var data: Dictionary = Profile.cards[id]
	var dur := SpellFx.duration_for(data)
	var r := float(data.get("zone_radius", data.get("blast_radius", data.get("meteor_radius", data.get("area", 100.0)))))
	var pts: Array = [Vector2(-60, 0), Vector2(10, 40), Vector2(70, -10)]
	var out: Array = []
	var t := 0.0
	while t < dur:
		out.append({"t": t, "ops": SpellFx.frame(id, r, t, dur, float(data.get("meteor_delay", 0.0)), pts, 7), "dur": dur, "r": r})
		t += step
	return out


func _sprites(ops: Array) -> Array:
	return ops.filter(func(o): return o["k"] == "sprite")


func test_every_spell_of_the_game_has_an_animation_showing_its_objects() -> void:
	var spells := _spells()
	eq(spells.size(), EXPECTED.size(), "un attendu par sort")
	for id in spells:
		var seen := {}
		for f in _frames(id):
			for o in _sprites(f["ops"]):
				seen[o["tex"]] = true
		for tex in EXPECTED.get(id, []):
			check(seen.has(tex), "%s montre « %s » : %s" % [id, tex, str(seen.keys())])


func test_every_object_image_exists() -> void:
	for id in _spells():
		for f in _frames(id, 0.1):
			for o in _sprites(f["ops"]):
				check(Art.fx_texture(o["tex"]) != null, "image jeu/art/fx/%s.png" % o["tex"])


func test_animation_values_stay_sane() -> void:
	for id in _spells():
		for f in _frames(id, 0.08):
			for o in _sprites(f["ops"]):
				var p: Vector2 = o["pos"]
				check(not is_nan(p.x) and not is_nan(p.y) and p.length() < 700.0, "%s : position %s" % [id, str(p)])
				check(o["alpha"] > 0.0 and o["alpha"] <= 1.0, "%s : opacité %s" % [id, str(o["alpha"])])
				check(absf(o["size"].x) > 0.0 and o["size"].y > 0.0 and o["size"].y < 400.0, "%s : taille %s" % [id, str(o["size"])])


func test_something_is_visible_at_the_moment_the_spell_is_cast() -> void:
	for id in _spells():
		var early: Array = _frames(id).filter(func(f): return f["t"] >= 0.15 and f["t"] <= 0.35)
		check(early.any(func(f): return _sprites(f["ops"]).size() > 0), "%s visible dès le lancement" % id)


func test_animations_fade_out_at_the_end() -> void:
	for id in _spells():
		var data: Dictionary = Profile.cards[id]
		var dur := SpellFx.duration_for(data)
		var last: Array = _sprites(SpellFx.frame(id, 120.0, dur - 0.02, dur, float(data.get("meteor_delay", 0.0)), [Vector2.ZERO], 7))
		var loud: Array = last.filter(func(o): return o["alpha"] > 0.6)
		check(loud.is_empty(), "%s s'efface avant de disparaître : %d objets encore nets" % [id, loud.size()])


func test_animations_are_reproducible_and_move() -> void:
	for id in _spells():
		eq(SpellFx.frame(id, 120.0, 0.4, 3.0, 1.4, [Vector2.ZERO], 7), SpellFx.frame(id, 120.0, 0.4, 3.0, 1.4, [Vector2.ZERO], 7), "même image : " + id)
		check(SpellFx.frame(id, 120.0, 0.2, 3.0, 1.4, [Vector2.ZERO], 7) != SpellFx.frame(id, 120.0, 0.45, 3.0, 1.4, [Vector2.ZERO], 7), "l'image bouge : " + id)


func test_unknown_spell_draws_nothing() -> void:
	eq(SpellFx.frame("inconnu", 100.0, 0.2, 1.0, 0.0, [], 1), [])


func test_zone_spell_animation_lasts_as_long_as_its_zone() -> void:
	for id in ["tornade", "pluie_braises", "marais_gluant", "cri_anciens"]:
		near(SpellFx.duration_for(Profile.cards[id]), float(Profile.cards[id]["zone_time"]), 0.001, id)


func test_meteor_rock_falls_and_arrives_at_the_impact_time() -> void:
	var delay := 1.4
	var heights: Array = []
	for t in [0.1, 0.7, 1.39]:
		for o in _sprites(SpellFx.frame("meteore", 100.0, t, delay + 0.9, delay, [], 3)):
			if o["tex"] == "meteor":
				heights.append(o["pos"].y)
	check(heights.size() == 3 and heights[0] < heights[1] and heights[1] < heights[2], "il descend : " + str(heights))
	check(heights[2] > -60.0, "il touche le sol à l'impact")
	check(_sprites(SpellFx.frame("meteore", 100.0, 1.5, delay + 0.9, delay, [], 3)).all(func(o): return o["tex"] != "meteor"), "puis il explose")


func test_casting_every_spell_creates_its_animation() -> void:
	for id in _spells():
		var before: int = a.spell_animations.size()
		a.spawn(0, id, Vector2(600, 300))
		var anim = a.spell_animations[a.spell_animations.size() - 1]
		check(a.spell_animations.size() > 0 and anim.card_id == id, "animation lancée : %s (%d avant)" % [id, before])
		eq(anim.position, Vector2(600, 300))


func test_chain_lightning_animation_follows_the_struck_enemies() -> void:
	a.spawn(1, "titan", Vector2(620, 300))
	a.spawn(1, "titan", Vector2(690, 300))
	a.spawn(0, "eclair_chaine", Vector2(600, 300))
	var anim = a.spell_animations[a.spell_animations.size() - 1]
	check(anim.points.size() >= 2, "points frappés : %d" % anim.points.size())
	near(anim.points[0].x, 20.0, 0.5, "positions relatives au point visé")


func test_aegis_animation_puts_a_shield_on_each_protected_ally() -> void:
	a.spawn(0, "brute", Vector2(600, 300))
	a.spawn(0, "brute", Vector2(640, 320))
	a.spawn(1, "brute", Vector2(620, 340))
	a.spawn(0, "egide", Vector2(600, 300))
	eq(a.spell_animations[a.spell_animations.size() - 1].points.size(), 2)


func test_animation_stops_during_pause_and_removes_itself() -> void:
	a.spawn(0, "tonnerre", Vector2(600, 300))
	var anim = a.spell_animations[a.spell_animations.size() - 1]
	anim._process(0.2)
	near(anim.t, 0.2, 0.001)
	a.state = "paused"
	anim._process(0.5)
	near(anim.t, 0.2, 0.001, "figée pendant la pause")
	a.state = "playing"
	anim._process(5.0)
	check(anim.is_queued_for_deletion(), "elle disparaît à la fin")


# L'animation est purement visuelle : les dégâts d'un sort instantané restent immédiats.
func test_instant_damage_is_unchanged() -> void:
	a.spawn(1, "titan", Vector2(600, 300))
	var foe = a.units[0]
	a.spawn(0, "boule_roc", Vector2(600, 300))
	check(foe.hp < foe.max_hp, "dégâts appliqués dès le lancement")
