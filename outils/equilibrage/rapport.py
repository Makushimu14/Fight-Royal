"""Écrit le rapport d'équilibrage (Markdown) à partir d'un résumé produit par banc.py.

Usage : python outils/equilibrage/rapport.py outils/equilibrage/reference.json outils/equilibrage/RAPPORT.md
"""
import json
import sys

import stats

TYPES = {"troop": "troupe", "building": "bâtiment", "spell": "sort"}
# Seuils de force (taux de victoire attendu d'un deck contenant la carte, le reste étant moyen)
VERY_STRONG, STRONG, WEAK, VERY_WEAK = 62.0, 56.0, 44.0, 38.0


# La force mesurée est celle d'une carte entre les mains de l'IA qui joue les matchs.
LIMITS = [
    "La force est mesurée **entre les mains de l'IA actuelle**, qui joue de façon simple :",
    "- elle choisit au hasard une carte de sa main et la joue dès qu'elle en a l'élixir ;",
    "- elle pose troupes et bâtiments à un endroit au hasard de son camp, sans regarder où sont les ennemis ;",
    "- elle lance ses sorts sur une troupe au hasard, sans viser les groupes ni attendre le bon moment.",
    "",
    "Une carte qui demande du placement ou du moment (bâtiment, sort de contrôle, soutien) est donc **sous-estimée**, "
    "et une carte qui fonce seule sur les tours est **surestimée**, car cette IA ne défend pas. "
    "Mesuré le 25/11/2026 : environ une tourelle posée sur quatre ne tire pas une seule fois.",
    "",
    "Les verdicts sont fiables pour comparer des cartes de même rôle ; entre rôles différents, à confirmer avec une IA plus habile.",
]


def verdict(strength):
    if strength >= VERY_STRONG:
        return "beaucoup trop forte"
    if strength >= STRONG:
        return "trop forte"
    if strength <= VERY_WEAK:
        return "beaucoup trop faible"
    if strength <= WEAK:
        return "trop faible"
    return "correcte"


def table(rows):
    lines = ["| Rang | Carte | Type | Coût | Force | Victoires brutes | Verdict |", "|---|---|---|---|---|---|---|"]
    for rank, r in rows:
        lines.append("| %d | %s | %s | %d | %.1f | %.1f ± %.1f %% (%d) | %s |" % (
            rank, r["name"], TYPES.get(r["type"], r["type"]), r["cost"], r["strength"], r["winrate"], r["margin"], r["games"],
            verdict(r["strength"])))
    return "\n".join(lines)


def build(report, title="Rapport d'équilibrage"):
    cards = report["cards"]
    ranked = list(enumerate(cards, 1))
    counts = {}
    for r in cards:
        counts[verdict(r["strength"])] = counts.get(verdict(r["strength"]), 0) + 1
    settings = report.get("settings", {})
    out = ["# " + title, ""]
    out.append("%d matchs IA contre IA (IA %s, graine %s, niveau %s, formes %s)." % (
        report["matches"], settings.get("ai", "au hasard"), settings.get("seed", "?"), settings.get("level", 1), "oui" if settings.get("forms") else "non"))
    out += ["", "## Comment lire ce rapport", ""]
    out += LIMITS
    out += ["", "## Qualité de la mesure", "",
            "- Avantage du camp bleu : %.1f %% (50 %% = aucun)" % report["side_0_rate"],
            "- Égalités : %.1f %% ; durée moyenne : %.0f s ; matchs sans aucune tour détruite : %.1f %%" % (
                report["draw_rate"], report["mean_duration"], report["no_tower_rate"]),
            "- Fiabilité (accord entre deux moitiés indépendantes des matchs) : %.2f sur 1" % report.get("reliability", 0.0),
            "",
            "**Force** : taux de victoire attendu d'un deck contenant la carte, toutes les autres étant moyennes (50 = dans la moyenne).",
            "",
            "## Bilan", ""]
    for label in ["beaucoup trop forte", "trop forte", "correcte", "trop faible", "beaucoup trop faible"]:
        out.append("- %s : %d cartes" % (label.capitalize(), counts.get(label, 0)))
    for key, heading, names in (("type", "Par type", TYPES), ("rarity", "Par rareté", {}), ("cost", "Par coût en élixir", {})):
        out += ["", "## " + heading, "", "| Groupe | Cartes | Force moyenne |", "|---|---|---|"]
        for group, (n, mean) in sorted(stats.group_means(cards, key).items(), key=lambda kv: str(kv[0])):
            out.append("| %s | %d | %.1f |" % (names.get(group, group), n, mean))
    out += ["", "## Les 15 plus fortes", "", table(ranked[:15]),
            "", "## Les 15 plus faibles", "", table(ranked[-15:][::-1]),
            "", "## Toutes les cartes", "", table(ranked), ""]
    return "\n".join(out)


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(2)
    with open(sys.argv[1], encoding="utf-8") as f:
        report = json.load(f)
    with open(sys.argv[2], "w", encoding="utf-8", newline="\n") as f:
        f.write(build(report))
    print("rapport écrit : " + sys.argv[2])


if __name__ == "__main__":
    main()
