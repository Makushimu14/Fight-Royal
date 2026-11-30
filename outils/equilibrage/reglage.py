"""Correction des cartes à partir du banc d'équilibrage.

Un « facteur » rend une carte plus forte (> 1) ou plus faible (< 1). La fiche corrigée est calculée ici, et c'est
exactement elle que le banc mesure puis que l'on applique : ce qui est mesuré est ce qui sera dans le jeu.
Changent : points de vie, dégâts, soins, boucliers, effets annexes, créatures invoquées (évolution comprise),
la part copiée par le Pantin Écho et le bonus des zones d'exaltation. Ne changent pas : coût, vitesse, portée, rayons,
capacités de héros.

Usage (depuis la racine du projet) :
    python outils/equilibrage/reglage.py regler --cartes colosse_ancien,paladin --journal reglage.json
    python outils/equilibrage/reglage.py appliquer recettes.json

Recette d'une carte : {"facteur": f, "pv": facteur à part pour les points de vie, "retouches": {champ: valeur},
"evolution": bloc qui remplace toute l'évolution (pour pouvoir en retirer un effet),
"hero": bloc qui remplace toute la capacité de héros}.
Les fichiers corrections_<date>.json gardent la trace des recettes déjà appliquées.
"""
import argparse
import copy
import json
import math
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import banc  # noqa: E402
import stats  # noqa: E402

CARD_DIR = os.path.join(ROOT, "jeu", "data", "cards")
PLAIN = ["hp", "dmg", "shield", "bolt_dmg", "zone_dps", "zone_hps", "blast_dmg", "meteor_dmg", "zone_shield", "regen"]
NESTED = [("death_blast", "dmg"), ("deploy_blast", "dmg"), ("aura_dps", "dps"), ("trail", "dps"), ("puddle", "dps"),
          ("thorns", "dmg"), ("heal_aura", "hps")]
TOKENS = ["death_token", "spawn_token", "summon_token"]
BONUSES = ["zone_rage", "zone_haste"]  # 1,35 = +35 % : c'est le bonus qui est multiplié

# Une unité de logarithme du facteur déplace la force d'environ 40 à 60 points (mesuré avec le banc).
SENSITIVITY = 60.0
LIMITS = (0.5, 1.8)
TARGET_BAND = (45.0, 55.0)


def rounded(value):
    """Valeurs lisibles : multiples de 10 au-delà de 500, de 5 au-delà de 100, entiers ensuite."""
    if value >= 500:
        return int(round(value / 10.0)) * 10
    if value >= 100:
        return int(round(value / 5.0)) * 5
    return max(1, int(round(value)))


def _scale_block(block, factor):
    for key in PLAIN:
        if isinstance(block.get(key), (int, float)) and block[key] > 0:
            block[key] = rounded(block[key] * factor)
    for key, field in NESTED:
        if key in block:
            block[key] = dict(block[key])
            block[key][field] = rounded(block[key][field] * factor)
    for key in TOKENS:
        if key in block:
            block[key] = copy.deepcopy(block[key])
            _scale_block(block[key], factor)
    if "echo_frac" in block:
        block["echo_frac"] = round(min(0.95, block["echo_frac"] * factor), 2)
    for key in BONUSES:
        if key in block:
            block[key] = round(1.0 + (block[key] - 1.0) * factor, 2)


def scale(card, factor):
    """Nouvelle fiche corrigée (l'originale n'est pas modifiée)."""
    out = copy.deepcopy(card)
    _scale_block(out, factor)
    if "evolution" in out:
        _scale_block(out["evolution"], factor)
    # un sort sans aucune valeur de ce genre (ralentissement pur) : c'est sa durée qui change
    if out == card and "zone_time" in out:
        out["zone_time"] = round(out["zone_time"] * factor, 1)
        if "zone_time" in out.get("evolution", {}):
            out["evolution"]["zone_time"] = round(out["evolution"]["zone_time"] * factor, 1)
    return out


def merge(card, changes):
    """Remplace des champs précis ; les sous-dictionnaires (évolution, effets) sont fusionnés."""
    out = copy.deepcopy(card)
    for key, value in changes.items():
        if isinstance(value, dict) and isinstance(out.get(key), dict):
            out[key] = merge(out[key], value)
        else:
            out[key] = copy.deepcopy(value)
    return out


def correct(card, recipe):
    """Applique une recette de correction : {"facteur": f, "pv": facteur à part pour les points de vie, "retouches": {...}}."""
    factor = recipe.get("facteur", 1.0)
    out = scale(card, factor)
    if "pv" in recipe:
        out["hp"] = rounded(card["hp"] * recipe["pv"])
    out = merge(out, recipe.get("retouches", {}))
    if "evolution" in recipe:
        out["evolution"] = copy.deepcopy(recipe["evolution"])
    if "hero" in recipe:
        out["hero"] = copy.deepcopy(recipe["hero"])
    return out


def next_factor(factor, strength, damping=1.0):
    """Facteur à essayer ensuite d'après la force mesurée."""
    if TARGET_BAND[0] <= strength <= TARGET_BAND[1]:
        return factor
    moved = factor * math.exp(damping * (50.0 - strength) / SENSITIVITY)
    return round(min(LIMITS[1], max(LIMITS[0], moved)), 3)


def read_card(card_id):
    with open(os.path.join(CARD_DIR, card_id + ".json"), encoding="utf-8") as f:
        return json.load(f)


def write_card(card_id, card):
    with open(os.path.join(CARD_DIR, card_id + ".json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(card, f, ensure_ascii=False, indent="\t")
        f.write("\n")


def measure(candidates, matches, workers, seed, godot):
    """Force de chaque carte candidate (fiches complètes), toutes essayées dans les mêmes matchs."""
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, "candidates.json")
        with open(path, "w", encoding="utf-8") as f:
            json.dump(candidates, f, ensure_ascii=False)
        results = banc.run(matches, workers, seed, godot, adjust=path, quiet=True)
    report = stats.summary(results, banc.load_cards())
    return {r["id"]: r["strength"] for r in report["cards"]}


def tune(args):
    cards = args.cartes.split(",")
    originals = {c: read_card(c) for c in cards}
    log = {"cards": cards, "originals": originals, "rounds": []}
    if os.path.exists(args.journal):
        with open(args.journal, encoding="utf-8") as f:
            log = json.load(f)
        originals = log["originals"]
    factors = dict(log["rounds"][-1]["next"]) if log["rounds"] else {c: 1.0 for c in cards}
    for _ in range(args.essais):
        number = len(log["rounds"]) + 1
        strengths = measure({c: scale(originals[c], factors[c]) for c in cards}, args.matchs, args.processus, args.graine + number, args.godot)
        # on amortit au fil des essais pour converger sans osciller
        damping = 1.0 if number <= 2 else 0.7
        following = {c: next_factor(factors[c], strengths[c], damping) for c in cards}
        log["rounds"].append({"factors": factors, "strengths": {c: strengths[c] for c in cards}, "next": following})
        with open(args.journal, "w", encoding="utf-8", newline="\n") as f:
            json.dump(log, f, ensure_ascii=False, indent=1)
        print("essai %d" % number)
        for c in cards:
            print("  %-18s facteur %.3f -> force %.1f%s" % (c, factors[c], strengths[c],
                  "" if following[c] == factors[c] else "  (essayer %.3f)" % following[c]))
        if following == factors:
            outside = [c for c in cards if not TARGET_BAND[0] <= strengths[c] <= TARGET_BAND[1]]
            print("toutes les cartes sont dans la cible" if not outside
                  else "facteurs à leur limite, hors de la cible : " + ", ".join(outside))
            break
        factors = following


def apply(args):
    """Écrit les recettes dans les fiches. Une recette part des fiches actuelles : elle ne s'applique qu'une fois."""
    with open(args.recettes, encoding="utf-8") as f:
        recipes = json.load(f)
    for card_id, recipe in recipes.items():
        write_card(card_id, correct(read_card(card_id), recipe))
        print("%s : corrigée" % card_id)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="command", required=True)
    t = sub.add_parser("regler", help="essais successifs jusqu'à ramener les cartes près de 50")
    t.add_argument("--cartes", required=True)
    t.add_argument("--journal", required=True)
    t.add_argument("--essais", type=int, default=1)
    t.add_argument("--matchs", type=int, default=8400)
    t.add_argument("--processus", type=int, default=max(1, (os.cpu_count() or 4) - 4))
    t.add_argument("--graine", type=int, default=500)
    t.add_argument("--godot", default=os.environ.get("GODOT", banc.DEFAULT_GODOT))
    t.set_defaults(run=tune)
    a = sub.add_parser("appliquer", help="écrit un fichier de recettes dans les fiches (une seule fois)")
    a.add_argument("recettes")
    a.set_defaults(run=apply)
    args = parser.parse_args()
    args.run(args)


if __name__ == "__main__":
    main()
