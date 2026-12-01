"""Le constructeur de decks bat-il la méthode actuelle ? Chaque essai donne la même collection aux deux méthodes.

Usage (depuis la racine du projet) :
    python outils/decks/comparer.py modele.json --scenario ligue --variete 0.1 --essais 3000
Le jeu ne doit pas être modifié pendant les matchs.
"""
import argparse
import json
import math
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "equilibrage"))
import banc  # noqa: E402

SCENARIOS = ("ligue", "complet")


def run(model, trials, scenario, variety, seed, workers=12, godot=banc.DEFAULT_GODOT, ai="difficile"):
    """Joue les essais et renvoie un résultat par match (deux par essai)."""
    results = []
    with tempfile.TemporaryDirectory() as tmp:
        procs = []
        for w, (first, count) in enumerate(banc.split_blocks(trials, workers)):
            out = os.path.join(tmp, "worker_%d.jsonl" % w)
            log = open(os.path.join(tmp, "worker_%d.log" % w), "w", encoding="utf-8")
            cmd = [godot, "--headless", "--path", os.path.join(banc.ROOT, "jeu"), "res://tools/deck_bench.tscn", "--",
                   "--model=%s" % os.path.abspath(model), "--scenario=%s" % scenario, "--variety=%f" % variety,
                   "--first=%d" % first, "--count=%d" % count, "--seed=%d" % seed, "--ai=%s" % ai, "--out=%s" % out]
            procs.append((subprocess.Popen(cmd, stdout=log, stderr=subprocess.STDOUT), out, log, count))
        for proc, out, log, count in procs:
            proc.wait()
            log.close()
            with open(log.name, encoding="utf-8", errors="replace") as f:
                text = f.read()
            errors = [line for line in text.splitlines() if "SCRIPT ERROR" in line or line.startswith("ERROR:")]
            if proc.returncode != 0 or errors:
                raise RuntimeError("un processus de la comparaison a échoué (code %s) :\n%s"
                                   % (proc.returncode, "\n".join(errors[:10]) or text[-2000:]))
            with open(out, encoding="utf-8") as f:
                part = [json.loads(line) for line in f if line.strip()]
            if len(part) != 2 * count:
                raise RuntimeError("résultats incomplets : %d au lieu de %d" % (len(part), 2 * count))
            results.extend(part)
    return results


def new_score(match):
    """Score de la nouvelle méthode : 1 victoire, 0 défaite, 0,5 égalité."""
    if match["winner"] == -1:
        return 0.5
    return 1.0 if match["winner"] == match["new_team"] else 0.0


def summary(results, top=8):
    """Taux de victoire de la nouvelle méthode et sa marge à 95 % (les deux matchs d'un essai comptent ensemble),
    cartes communes avec la méthode actuelle, variété de ses decks et cartes qu'elle joue le plus."""
    by_trial = {}
    for m in results:
        by_trial.setdefault(m["trial"], []).append(m)
    scores = [sum(new_score(m) for m in ms) / len(ms) for ms in by_trial.values()]
    n = len(scores)
    mean = sum(scores) / n
    variance = sum((s - mean) ** 2 for s in scores) / max(n - 1, 1)
    firsts = [ms[0] for ms in by_trial.values()]
    same_deck = [m for m in firsts if sorted(m["new"]) == sorted(m["old"])]
    used = {}
    for m in firsts:
        for card in m["new"]:
            used[card] = used.get(card, 0) + 1
    most = sorted(used.items(), key=lambda item: (-item[1], item[0]))[:top]
    return {"trials": n, "rate": 100.0 * mean, "margin": 196.0 * math.sqrt(variance / n),
            "shared": sum(len(set(m["new"]) & set(m["old"])) for m in firsts) / n,
            "again": sum(len(set(m["new"]) & set(m["again"])) for m in firsts) / n,
            "identical": len(same_deck),
            "different_cards": len(used),
            "most_used": [(card, 100.0 * count / n) for card, count in most],
            "build_ms": sum(m["build_ms"] for m in firsts) / n}


def line(data):
    comma = lambda v: ("%.1f" % v).replace(".", ",")
    return ("%d essais : la nouvelle méthode gagne %s %% ± %s ; cartes communes avec l'actuelle %s sur 8 ; "
            "deux decks de la même collection en partagent %s sur 8 ; %d cartes différentes jouées ; construction %s ms"
            % (data["trials"], comma(data["rate"]), comma(data["margin"]), comma(data["shared"]),
               comma(data["again"]), data["different_cards"], comma(data["build_ms"])))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("modele")
    parser.add_argument("--essais", type=int, default=3000)
    parser.add_argument("--scenario", choices=SCENARIOS, default="ligue")
    parser.add_argument("--variete", type=float, default=0.1)
    parser.add_argument("--graine", type=int, default=1)
    parser.add_argument("--processus", type=int, default=max(1, (os.cpu_count() or 4) - 4))
    parser.add_argument("--godot", default=banc.DEFAULT_GODOT)
    parser.add_argument("--bruts", help="écrit aussi les résultats de chaque match (une ligne par match)")
    args = parser.parse_args()
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    results = run(args.modele, args.essais, args.scenario, args.variete, args.graine, args.processus, args.godot)
    if args.bruts:
        with open(args.bruts, "w", encoding="utf-8") as f:
            for m in results:
                f.write(json.dumps(m) + "\n")
    data = summary(results)
    print(line(data))
    print("Cartes les plus jouées : " + ", ".join("%s %.0f %%" % item for item in data["most_used"]))


if __name__ == "__main__":
    main()
