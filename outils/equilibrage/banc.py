"""Banc d'essai d'équilibrage de Fight Royal : lance des matchs IA contre IA en parallèle et résume la force des cartes.

Usage (depuis la racine du projet) :
    python outils/equilibrage/banc.py --matchs 24000 --sortie outils/equilibrage/resultats.json
    python outils/equilibrage/banc.py --matchs 6000 --reglages outils/equilibrage/essai.json
Voir EQUILIBRAGE.md.
"""
import argparse
import glob
import json
import math
import os
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import stats  # noqa: E402

DEFAULT_GODOT = r"D:\Godot\Godot_v4.7.1-stable_win64_console.exe"
CARDS_PER_DECK = 8


def load_cards():
    info = {}
    for path in glob.glob(os.path.join(ROOT, "jeu", "data", "cards", "*.json")):
        with open(path, encoding="utf-8") as f:
            card = json.load(f)
        info[os.path.basename(path)[:-5]] = {"name": card["name"], "cost": card["cost"],
                                            "type": card.get("type", "troop"), "rarity": card.get("rarity", "")}
    return info


def matches_per_block(card_count):
    return 2 * (card_count // (CARDS_PER_DECK * 2))


def split_blocks(blocks, workers):
    """[(premier bloc, nombre de blocs)] : répartition sans trou ni doublon."""
    base, extra = divmod(blocks, workers)
    out, start = [], 0
    for w in range(workers):
        size = base + (1 if w < extra else 0)
        if size:
            out.append((start, size))
            start += size
    return out


def forms_argument(forms):
    """Option du jeu pour les formes jouées : True (évolutions et héros), "evo" ou "hero"."""
    if forms is True:
        return "--forms"
    if forms not in ("evo", "hero"):
        raise ValueError("formes inconnues : %r" % (forms,))
    return "--forms=%s" % forms


def run(matches, workers, seed, godot, step=None, adjust=None, forms=False, level=1, quiet=False, ai="difficile", duel=None, profiles=None, mix=False):
    """Joue au moins `matches` matchs et renvoie la liste des résultats."""
    info = load_cards()
    per_block = matches_per_block(len(info)) * (2 if duel else 1)
    blocks = max(1, math.ceil(matches / per_block))
    results = []
    started = time.time()
    with tempfile.TemporaryDirectory() as tmp:
        procs = []
        for w, (first, count) in enumerate(split_blocks(blocks, workers)):
            out = os.path.join(tmp, "worker_%d.jsonl" % w)
            log = open(os.path.join(tmp, "worker_%d.log" % w), "w", encoding="utf-8")
            cmd = [godot, "--headless", "--path", os.path.join(ROOT, "jeu"), "res://tools/bench.tscn", "--",
                   "--first=%d" % first, "--blocks=%d" % count, "--seed=%d" % seed, "--level=%d" % level, "--out=%s" % out, "--ai=%s" % ai]
            if duel:
                cmd.append("--duel=%s" % duel)
            if profiles:
                cmd.append("--profiles=%s" % os.path.abspath(profiles))
            if step:
                cmd.append("--step=%f" % step)
            if adjust:
                cmd.append("--adjust=%s" % os.path.abspath(adjust))
            if forms:
                cmd.append(forms_argument(forms))
            if mix:
                cmd.append("--mix")
            procs.append((subprocess.Popen(cmd, stdout=log, stderr=subprocess.STDOUT), out, log, count))
        for proc, out, log, count in procs:
            proc.wait()
            log.close()
            with open(log.name, encoding="utf-8", errors="replace") as f:
                text = f.read()
            errors = [line for line in text.splitlines() if "SCRIPT ERROR" in line or line.startswith("ERROR:")]
            if proc.returncode != 0 or errors:
                raise RuntimeError("un processus du banc a échoué (code %s) :\n%s" % (proc.returncode, "\n".join(errors[:10]) or text[-2000:]))
            with open(out, encoding="utf-8") as f:
                part = [json.loads(line) for line in f if line.strip()]
            expected = count * per_block
            if len(part) != expected:
                raise RuntimeError("résultats incomplets : %d au lieu de %d" % (len(part), expected))
            results.extend(part)
    if not quiet:
        print("%d matchs joués en %.0f s (%d processus)" % (len(results), time.time() - started, workers))
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--matchs", type=int, default=6000)
    parser.add_argument("--processus", type=int, default=max(1, (os.cpu_count() or 4) - 4))
    parser.add_argument("--graine", type=int, default=1)
    parser.add_argument("--pas", type=float, default=None, help="durée simulée d'une étape, en secondes (défaut 1/15)")
    parser.add_argument("--niveau", type=int, default=1)
    parser.add_argument("--formes", nargs="?", const=True, default=False, choices=["evo", "hero"],
                        help="evo : toutes les cartes avec leur évolution ; hero : avec leur héros ; sans valeur : les deux")
    parser.add_argument("--mix", action="store_true",
                        help="niveau et formes tirés au hasard pour chaque carte (outils/decks, écrire avec --bruts)")
    parser.add_argument("--reglages", help="fichier JSON {carte: facteur} à essayer sans modifier les fiches")
    parser.add_argument("--sortie", help="écrit le résumé en JSON")
    parser.add_argument("--ia", default="difficile", choices=["facile", "normale", "difficile"], help="IA des deux camps")
    parser.add_argument("--duel", help="fait s'affronter deux IA, par exemple difficile,facile")
    parser.add_argument("--bruts", help="écrit aussi les résultats de chaque match (une ligne par match)")
    parser.add_argument("--godot", default=os.environ.get("GODOT", DEFAULT_GODOT))
    args = parser.parse_args()
    results = run(args.matchs, args.processus, args.graine, args.godot, args.pas, args.reglages, args.formes, args.niveau,
                  ai=args.ia, duel=args.duel, mix=args.mix)
    if args.duel:
        first, second = args.duel.split(",")
        rate, margin = stats.duel_rate(results)
        print("%s bat %s : %.1f %% des matchs (± %.1f)" % (first, second, rate, margin))
        return
    if args.bruts:
        with open(args.bruts, "w", encoding="utf-8", newline="\n") as f:
            for r in results:
                f.write(json.dumps(r) + "\n")
    report = stats.summary(results, load_cards())
    report["reliability"] = round(stats.split_half_reliability(results), 3)
    report["settings"] = {"ai": args.ia, "seed": args.graine, "step": args.pas or 1.0 / 15.0, "level": args.niveau, "forms": args.formes,
                          "adjust": os.path.basename(args.reglages) if args.reglages else ""}
    if args.sortie:
        with open(args.sortie, "w", encoding="utf-8", newline="\n") as f:
            json.dump(report, f, ensure_ascii=False, indent=1)
    cards = report["cards"]
    print("camp 0 : %.1f %% | égalités %.1f %% | durée moyenne %.0f s | sans tour détruite %.1f %% | fiabilité %.2f"
          % (report["side_0_rate"], report["draw_rate"], report["mean_duration"], report["no_tower_rate"], report["reliability"]))
    for title, rows in (("Les plus fortes", cards[:10]), ("Les plus faibles", cards[-10:])):
        print("\n" + title)
        for r in rows:
            print("  %5.1f  (brut %5.1f ± %.1f, %d apparitions)  %s [%s, %d]"
                  % (r["strength"], r["winrate"], r["margin"], r["games"], r["name"], r["type"], r["cost"]))


if __name__ == "__main__":
    main()
