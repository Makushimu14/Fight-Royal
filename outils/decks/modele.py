"""Apprend les modèles que le constructeur de decks utilise, et les juge sur des matchs jamais vus.

Deux sortes de matchs sont mêlées : ceux à decks tirés au hasard (force des cartes, composition, paires) et ceux où le
niveau et les formes de chaque carte sont aussi tirés au hasard (banc.py avec mix=True : ce que valent un niveau,
une évolution et un héros).

Usage (depuis la racine du projet) :
    python outils/decks/modele.py --apprentissage a.jsonl mix_a.jsonl --verification v.jsonl mix_v.jsonl --dossier modeles/
Écrit modele_cartes.json, modele_composition.json et modele_paires.json dans le dossier.
"""
import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import analyse  # noqa: E402

KINDS = ("cartes", "composition", "paires")


def read_all(paths):
    out = []
    for path in paths:
        out.extend(analyse.read_matches(path))
    return out


def learn(learning, cards, pair_ridge, kinds=KINDS):
    return {kind: analyse.train(learning, cards, kind, pair_ridge) for kind in kinds}


def write_models(models, cards, folder):
    os.makedirs(folder, exist_ok=True)
    paths = {}
    for kind, model in models.items():
        paths[kind] = os.path.join(folder, "modele_%s.json" % kind)
        with open(paths[kind], "w", encoding="utf-8", newline="\n") as f:
            json.dump(analyse.export_model(model, cards), f, ensure_ascii=False, separators=(",", ":"))
    return paths


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apprentissage", nargs="+", required=True)
    parser.add_argument("--verification", nargs="+", required=True)
    parser.add_argument("--dossier", required=True)
    parser.add_argument("--penalite-paires", type=float, default=200.0, help="voir RAPPORT_DECKS.md")
    args = parser.parse_args()
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    cards = analyse.load_cards()
    models = learn(read_all(args.apprentissage), cards, args.penalite_paires)
    write_models(models, cards, args.dossier)
    for path in args.verification:
        checking = analyse.read_matches(path)
        print("\nVérification : %s (%d matchs)" % (os.path.basename(path), len(checking)))
        for kind, model in models.items():
            loss, right = analyse.test(model, checking, cards)
            print("  %-12s vainqueur bien prédit %.1f %%, erreur %.4f" % (kind, right, loss))
    for kind, model in models.items():
        exported = analyse.export_model(model, cards)
        print("%s : un niveau de plus (1 → 2) %+.3f, évolution %+.3f, héros %+.3f"
              % (kind, exported["level"] * 0.0953, exported["evo"], exported["hero"]))


if __name__ == "__main__":
    main()
