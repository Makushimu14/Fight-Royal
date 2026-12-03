"""Apprentissage de l'IA de Fight Royal : cherche de meilleurs réglages de décision en faisant jouer des milliers de matchs.

Méthode (« entropie croisée ») : à chaque génération, on tire des variantes autour des réglages actuels, chacune joue
contre l'IA de référence (celle d'avant l'apprentissage), et les réglages repartent de la moyenne des meilleures.
Toutes les variantes d'une génération jouent les mêmes affiches, ce qui réduit la part de la chance.

Usage (depuis la racine du projet) :
    python outils/apprentissage/apprendre.py apprendre --journal apprentissage.json --generations 8
    python outils/apprentissage/apprendre.py apprendre --journal suite.json --depart-jeu --formes tout   (repart de l'IA difficile du jeu)
    python outils/apprentissage/apprendre.py verifier apprentissage.json --matchs 6000
Voir IA.md.
"""
import argparse
import json
import math
import os
import random
import re
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "outils", "equilibrage"))
import banc  # noqa: E402
import stats  # noqa: E402

# réglage : (valeur choisie à la main, minimum, maximum). Les deux premiers sont dans le profil, les autres dans « weights ».
TOP_LEVEL = ("save", "spell_need")
SPACE = {
    "save": (7.8, 4.0, 9.8), "spell_need": (0.85, 0.3, 1.5),
    "alert": (1.4, 0.4, 4.0), "defense_credit": (0.75, 0.0, 1.5), "defense_priority": (2.0, 0.8, 3.6),
    "overkill_margin": (3.0, 0.0, 6.0), "overkill_factor": (0.75, 0.3, 1.0), "area_vs_swarm": (1.8, 1.0, 3.5),
    "vs_tank": (1.5, 1.0, 3.0), "lure_bonus": (18.0, 0.0, 40.0), "melee_ahead": (34.0, 10.0, 90.0),
    "ranged_back": (130.0, 60.0, 220.0), "building_back": (90.0, 30.0, 160.0), "guard_lead": (1.35, 1.0, 2.5),
    "support_score": (1.7, 0.5, 3.0), "support_gap": (80.0, 30.0, 160.0), "tank_score": (1.6, 0.5, 3.0),
    "tank_elixir": (9.0, 7.0, 10.0), "attack_score": (0.8, 0.2, 2.0), "rusher_bonus": (0.7, 0.0, 2.0),
    "strength_weight": (0.3, 0.0, 1.2), "ranged_depth": (150.0, 70.0, 300.0), "leader_discount": (2.5, 0.0, 5.0),
    "counter_elixir": (9.4, 6.0, 10.0), "wave": (5.0, 0.0, 12.0), "wave_heavy": (9.0, 2.0, 16.0),
    "patience": (28.0, 8.0, 60.0), "patience_push": (1.2, 0.0, 3.0), "spell_priority": (3.0, 1.0, 4.5),
    "tower_chip": (0.25, 0.0, 1.5), "king_wake": (3.0, 0.0, 8.0), "flip_bonus": (4.0, 0.0, 12.0),
    "locked_bonus": (0.4, 0.0, 2.0), "tank_first": (0.3, 0.0, 1.5), "stun_pause": (0.8, 0.0, 3.0), "release": (0.8, 0.0, 2.5),
    "hero_need": (2.0, 0.0, 5.0),
}
BASE_PROFILE = {"kind": "tactical", "think": [0.4, 0.9], "mistake": 0.0, "top": 1, "aim_error": 0.0}


def to_unit(name, value):
    _, low, high = SPACE[name]
    return (value - low) / (high - low)


def from_unit(name, unit):
    _, low, high = SPACE[name]
    return round(low + (high - low) * min(1.0, max(0.0, unit)), 3)


def start_mean():
    return {n: to_unit(n, SPACE[n][0]) for n in SPACE}


def profile(units):
    """Profil d'IA correspondant à des réglages exprimés entre 0 et 1."""
    values = {n: from_unit(n, units[n]) for n in SPACE}
    out = dict(BASE_PROFILE)
    for name in TOP_LEVEL:
        out[name] = values.pop(name)
    out["weights"] = values
    return out


def game_difficile():
    """Profil de l'IA difficile écrit dans le jeu (ai_brain.gd, PRESETS) : réglages de départ d'un nouvel apprentissage.
    Les réglages que ce profil ne cite pas gardent leur valeur par défaut."""
    with open(os.path.join(ROOT, "jeu", "scripts", "ai_brain.gd"), encoding="utf-8") as f:
        text = f.read()
    block = text[text.index('"difficile": {'):]
    block = block[:block.index("\n}")]
    values = {n: SPACE[n][0] for n in SPACE}
    for name, value in re.findall(r'"(\w+)": (-?[\d.]+)', block):
        if name in values:
            values[name] = float(value)
    return values


def units_of(values):
    return {n: to_unit(n, values[n]) for n in SPACE}


def sample(mean, spread, count, rng):
    """La moyenne elle-même, puis des variantes tirées autour d'elle."""
    out = [dict(mean)]
    while len(out) < count:
        out.append({n: min(1.0, max(0.0, rng.gauss(mean[n], spread[n]))) for n in mean})
    return out


def update(mean, spread, candidates, scores, elite, floor):
    """Nouvelle moyenne et nouvel écart d'après les `elite` meilleures variantes (les premières pèsent davantage)."""
    best = sorted(range(len(candidates)), key=lambda i: -scores[i])[:elite]
    weights = [math.log(elite + 0.5) - math.log(rank + 1) for rank in range(elite)]
    total = sum(weights)
    new_mean, new_spread = {}, {}
    for n in mean:
        new_mean[n] = sum(w * candidates[i][n] for w, i in zip(weights, best)) / total
        # l'écart se mesure autour de l'ancienne moyenne : il reste large tant qu'on avance dans une direction
        variance = sum(w * (candidates[i][n] - mean[n]) ** 2 for w, i in zip(weights, best)) / total
        new_spread[n] = max(floor, 0.5 * spread[n] + 0.5 * math.sqrt(variance))
    return new_mean, new_spread


FORMS = {"aucune": False, "evo": "evo", "hero": "hero", "tout": True}


def duel(first, second, matches, workers, seed, godot, forms=False):
    """Taux de victoire (en %) du profil `first` contre `second`, et sa marge. Chacun est un profil ou un nom.
    `forms` : formes jouées par les deux camps (False, "evo", "hero" ou True pour les deux)."""
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, "profils.json")
        named = {}
        names = []
        for key, value in (("premier", first), ("second", second)):
            if isinstance(value, dict):
                named[key] = value
                names.append(key)
            else:
                names.append(value)
        with open(path, "w", encoding="utf-8") as f:
            json.dump(named, f)
        results = banc.run(matches, workers, seed, godot, quiet=True, duel=",".join(names), profiles=path, forms=forms)
    return stats.duel_rate(results)


def learn(args):
    if os.path.exists(args.journal):
        with open(args.journal, encoding="utf-8") as f:
            log = json.load(f)
    else:
        start = units_of(game_difficile()) if args.depart_jeu else start_mean()
        log = {"baseline": profile(start), "generations": [], "mean": start,
               "spread": {n: args.ecart for n in SPACE}, "forms": args.formes}
    rng = random.Random(args.graine + len(log["generations"]))
    for _ in range(args.generations):
        number = len(log["generations"]) + 1
        started = time.time()
        candidates = sample(log["mean"], log["spread"], args.variantes, rng)
        seed = args.graine + 97 * number
        with ThreadPoolExecutor(max_workers=args.processus) as pool:
            rates = list(pool.map(lambda c: duel(profile(c), log["baseline"], args.matchs, 1, seed, args.godot, FORMS[log.get("forms", "aucune")])[0], candidates))
        log["mean"], log["spread"] = update(log["mean"], log["spread"], candidates, rates, args.elite, args.plancher)
        ordered = sorted(rates, reverse=True)
        log["generations"].append({"mean_rate": rates[0], "best": ordered[0], "elite": sum(ordered[:args.elite]) / args.elite,
                                   "profile": profile(log["mean"])})
        with open(args.journal, "w", encoding="utf-8", newline="\n") as f:
            json.dump(log, f, ensure_ascii=False, indent=1)
        print("génération %d (%.0f s) : réglages de départ de la génération %.1f %%, moyenne des %d meilleures %.1f %%, meilleure %.1f %%"
              % (number, time.time() - started, rates[0], args.elite, log["generations"][-1]["elite"], ordered[0]), flush=True)


def check(args):
    """Mesure les réglages appris sur des matchs jamais vus pendant l'apprentissage."""
    with open(args.journal, encoding="utf-8") as f:
        log = json.load(f)
    learned = profile(log["mean"])
    for label, other in (("l'IA difficile d'avant", log["baseline"]), ("l'IA normale", "normale"), ("l'IA facile", "facile")):
        count = args.matchs if other is log["baseline"] else min(args.matchs, 1008)
        rate, margin = duel(learned, other, count, args.processus, args.graine, args.godot, FORMS[log.get("forms", "aucune")])
        print("IA apprise contre %s : %.1f %% (± %.1f, %d matchs)" % (label, rate, margin, count), flush=True)
    base = log["baseline"]
    changed = {n: (float(base.get(n, base["weights"].get(n, SPACE[n][0]))), from_unit(n, log["mean"][n])) for n in SPACE}
    print("réglages (avant -> après), les plus déplacés d'abord :")
    for name, (before, after) in sorted(changed.items(), key=lambda kv: -abs(to_unit(kv[0], kv[1][1]) - to_unit(kv[0], kv[1][0]))):
        print("  %-17s %7.2f -> %7.2f" % (name, before, after))
    print(json.dumps(learned, ensure_ascii=False))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="command", required=True)
    for name, run, seed in (("apprendre", learn, 7000), ("verifier", check, 424242)):
        p = sub.add_parser(name)
        if name == "apprendre":
            p.add_argument("--journal", required=True)
            p.add_argument("--generations", type=int, default=8)
            p.add_argument("--variantes", type=int, default=24)
            p.add_argument("--elite", type=int, default=6)
            p.add_argument("--matchs", type=int, default=576, help="matchs joués par chaque variante")
            p.add_argument("--ecart", type=float, default=0.18, help="écart de départ des variantes (0 à 1)")
            p.add_argument("--plancher", type=float, default=0.05)
            p.add_argument("--depart-jeu", action="store_true", help="repart de l'IA difficile écrite dans le jeu (sinon : réglages à la main)")
            p.add_argument("--formes", choices=sorted(FORMS), default="aucune", help="formes jouées par les deux camps pendant l'apprentissage")
        else:
            p.add_argument("journal")
            p.add_argument("--matchs", type=int, default=6000)
        p.add_argument("--graine", type=int, default=seed)
        p.add_argument("--processus", type=int, default=max(1, (os.cpu_count() or 4) - 4))
        p.add_argument("--godot", default=os.environ.get("GODOT", banc.DEFAULT_GODOT))
        p.set_defaults(run=run)
    args = parser.parse_args()
    args.run(args)


if __name__ == "__main__":
    main()
