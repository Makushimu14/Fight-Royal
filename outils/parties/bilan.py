"""Bilan des parties jouées par le joueur, d'après le journal écrit par le jeu (profile_parties.jsonl).

    python outils/parties/bilan.py
    python outils/parties/bilan.py --fichier chemin/profile_parties.jsonl --rapport bilan.md

Le journal reste sur le PC. Avec peu de parties, les écarts entre cartes ne veulent rien dire : chaque taux est donné
avec sa marge, et une carte n'est signalée que si sa marge reste entièrement au-dessus (ou en dessous) de l'ensemble.
"""
import argparse
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEFAULT_LOG = os.path.join(os.environ.get("APPDATA", ""), "Godot", "app_userdata", "Fight Royal", "profile_parties.jsonl")
MIN_GAMES = 10  # en dessous, une carte n'est pas montrée
FEW_GAMES = 50  # en dessous, le bilan prévient qu'il ne permet pas de conclure sur les cartes


def load(path):
    """Les matchs lisibles du journal ; les lignes abîmées sont comptées à part."""
    matches, broken = [], 0
    with open(path, encoding="utf-8") as f:
        for line in f:
            if not line.strip():
                continue
            try:
                entry = json.loads(line)
                entry["result"], entry["decks"][1], entry["mode"]
            except (ValueError, KeyError, IndexError, TypeError):
                broken += 1
                continue
            matches.append(entry)
    return matches, broken


def score(matches):
    """Part de victoires ; une égalité compte pour une demie."""
    points = sum({"win": 1.0, "draw": 0.5}.get(m["result"], 0.0) for m in matches)
    return points / len(matches) if matches else 0.0


def interval(rate, count, z=1.96):
    """Intervalle de Wilson à 95 % : reste sensé avec peu de parties."""
    if count == 0:
        return 0.0, 1.0
    centre = (rate + z * z / (2 * count)) / (1 + z * z / count)
    half = z * math.sqrt(rate * (1 - rate) / count + z * z / (4 * count * count)) / (1 + z * z / count)
    return max(0.0, centre - half), min(1.0, centre + half)


def groups(matches):
    """Les matchs rangés par adversaire : niveau d'entraînement ou compétitif."""
    out = {}
    for m in matches:
        name = "Compétitif" if m["mode"] == "ranked" else "Entraînement " + m.get("difficulty", "?")
        out.setdefault(name, []).append(m)
    return out


def card_rows(matches, team, minimum=MIN_GAMES):
    """Pour les cartes d'un camp (0 : les tiennes, 1 : l'adversaire) : ton taux de victoire quand elles sont dans ce deck."""
    seen = {}
    for m in matches:
        for card in m["decks"][team]:
            seen.setdefault(card, []).append(m)
    overall = score(matches)
    rows = []
    for card, found in seen.items():
        if len(found) < minimum:
            continue
        rate = score(found)
        low, high = interval(rate, len(found))
        played = sum(m.get("played", [{}, {}])[team].get(card, 0) for m in found) / len(found)
        mark = "au-dessus" if low > overall else "en dessous" if high < overall else ""
        rows.append({"card": card, "games": len(found), "rate": rate, "low": low, "high": high, "played": played, "mark": mark})
    return sorted(rows, key=lambda r: (r["rate"], r["card"]))


def card_names():
    names = {}
    folder = os.path.join(ROOT, "jeu", "data", "cards")
    if os.path.isdir(folder):
        for file in os.listdir(folder):
            if file.endswith(".json"):
                with open(os.path.join(folder, file), encoding="utf-8") as f:
                    data = json.load(f)
                names[file[:-5]] = data.get("name", file[:-5])
    return names


def percent(value):
    return "%.0f %%" % (100 * value)


def table(rows, names):
    if not rows:
        return ["Aucune carte n'a encore %d parties." % MIN_GAMES]
    out = ["| Carte | Parties | Tes victoires | Marge | Poses par partie | Écart net |", "|---|---|---|---|---|---|"]
    for r in rows:
        out.append("| %s | %d | %s | %s à %s | %.1f | %s |" % (
            names.get(r["card"], r["card"]), r["games"], percent(r["rate"]), percent(r["low"]), percent(r["high"]), r["played"], r["mark"]))
    return out


def report(matches, broken=0, names=None):
    names = names or {}
    out = ["# Bilan de tes parties", ""]
    if not matches:
        return "\n".join(out + ["Aucune partie notée."]) + "\n"
    out.append("%d parties, du %s au %s." % (len(matches), matches[0].get("date", "?")[:10], matches[-1].get("date", "?")[:10]))
    if broken:
        out.append("%d ligne(s) illisible(s) ignorée(s)." % broken)
    out += ["", "## Contre qui", "", "| Adversaire | Parties | Victoires | Marge | Durée moyenne | Abandons |", "|---|---|---|---|---|---|"]
    for name, found in sorted(groups(matches).items()):
        rate = score(found)
        low, high = interval(rate, len(found))
        length = sum(m.get("duration", 0) for m in found) / len(found)
        quits = sum(1 for m in found if m.get("reason") == "Abandon")
        out.append("| %s | %d | %s | %s à %s | %d s | %d |" % (name, len(found), percent(rate), percent(low), percent(high), length, quits))
    ranked = [m for m in matches if m["mode"] == "ranked"]
    if ranked:
        out += ["", "Elo avant la première partie classée notée : %d ; avant la dernière : %d. Meilleur : %d." % (
            ranked[0].get("elo", 0), ranked[-1].get("elo", 0), max(m.get("elo", 0) for m in ranked))]
    if len(matches) < FEW_GAMES:
        out += ["", "**Moins de %d parties : trop peu pour juger les cartes.**" % FEW_GAMES]
    out += ["", "## Cartes de l'adversaire", "", "Tes victoires quand la carte est en face. Les plus bas en premier.", ""]
    out += table(card_rows(matches, 1), names)
    out += ["", "## Tes cartes", "", "Tes victoires quand la carte est dans ton deck. Si ton deck change peu, ces cartes ne se distinguent pas entre elles.", ""]
    out += table(card_rows(matches, 0), names)
    out += ["", "Un « écart net » est une marge à 95 % entièrement d'un côté du résultat d'ensemble. Sur des dizaines de cartes, quelques écarts apparaissent par hasard. Niveaux, formes et difficulté ne sont pas séparés dans ces deux tableaux."]
    return "\n".join(out) + "\n"


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--fichier", default=DEFAULT_LOG)
    parser.add_argument("--rapport", help="écrit aussi le bilan dans ce fichier")
    args = parser.parse_args(argv)
    if not os.path.isfile(args.fichier):
        print("Aucun journal à cet endroit : %s (joue une partie d'abord)." % args.fichier)
        return 1
    matches, broken = load(args.fichier)
    text = report(matches, broken, card_names())
    if args.rapport:
        with open(args.rapport, "w", encoding="utf-8") as f:
            f.write(text)
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
