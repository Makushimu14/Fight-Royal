"""Ce qui fait un bon deck : analyse de matchs entre decks tirés au hasard (sans dépendance externe).

Des modèles de plus en plus riches prédisent le vainqueur à partir des deux decks :
    forme        seulement le coût moyen et le nombre de cartes de chaque rôle, sans savoir quelles cartes ;
    cartes       la force propre de chaque carte ;
    composition  les cartes et la forme ;
    paires       en plus, les paires de cartes présentes dans un même deck.
Ils apprennent sur un jeu de matchs et sont jugés sur un autre, jamais vu.

Usage (depuis la racine du projet) :
    python outils/decks/analyse.py apprentissage.jsonl verification.jsonl --rapport outils/decks/RAPPORT_DECKS.md
Les matchs viennent de : python outils/equilibrage/banc.py --matchs 80000 --graine 5001 --bruts apprentissage.jsonl
"""
import argparse
import glob
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))

TANK_HP = 1100  # même seuil que les tactiques de l'IA (voir IA.md)
MELEE_RANGE = 30
AREA_FIELDS = ("splash", "chain", "aura_dps", "death_blast", "deploy_blast", "puddle", "trail")
# les sorts qui frappent une surface ou plusieurs ennemis (les soins, boucliers et exaltations sans dégâts n'en sont pas)
SPELL_DAMAGE = ("blast_dmg", "zone_dps", "bolt_dmg", "meteor_dmg")

# rôle : (nom affiché, nombre à partir duquel les decks sont regroupés)
ROLES = {
    "sorts": ("Sorts", 4),
    "batiments": ("Bâtiments", 3),
    "colosses": ("Troupes résistantes (%d PV et plus)" % TANK_HP, 3),
    "fonceurs": ("Troupes qui ne visent que les tours", 2),
    "tireurs": ("Troupes qui attaquent à distance", 4),
    "zone": ("Cartes à dégâts de zone", 5),
    "pas_cheres": ("Cartes à 2 élixirs ou moins", 3),
    "cheres": ("Cartes à 5 élixirs ou plus", 4),
}
COST_STEPS = (3.0, 3.5, 4.0, 4.5)
RIDGES = {"cartes": 2.0, "composition": 5.0, "bonus": 0.1}
PAIR_RIDGES = (60.0, 200.0, 600.0, 2000.0)


def load_cards(folder=os.path.join(ROOT, "jeu", "data", "cards")):
    cards = {}
    for path in glob.glob(os.path.join(folder, "*.json")):
        with open(path, encoding="utf-8") as f:
            cards[os.path.basename(path)[:-5]] = json.load(f)
    return cards


def roles_of(card):
    """Rôles que tient une carte dans un deck."""
    kind = card.get("type", "troop")
    out = set()
    if kind == "spell":
        out.add("sorts")
        if any(card.get(k, 0) > 0 for k in SPELL_DAMAGE) and card.get("area", 0) > 0:
            out.add("zone")
    else:
        if any(k in card for k in AREA_FIELDS):
            out.add("zone")
        if kind == "building":
            out.add("batiments")
        else:
            if card["hp"] >= TANK_HP:
                out.add("colosses")
            if card.get("targets") == "towers":
                out.add("fonceurs")
            elif card["range"] > MELEE_RANGE:
                out.add("tireurs")
    if card["cost"] <= 2:
        out.add("pas_cheres")
    if card["cost"] >= 5:
        out.add("cheres")
    return out


def mean_cost(deck, cards):
    return sum(cards[c]["cost"] for c in deck) / len(deck)


def cost_group(value):
    """Tranche de coût moyen : 0 (moins de 3) à 4 (4,5 et plus)."""
    return sum(1 for step in COST_STEPS if value >= step)


def cost_label(group):
    if group == 0:
        return "moins de %s" % _number(COST_STEPS[0])
    if group == len(COST_STEPS):
        return "%s et plus" % _number(COST_STEPS[-1])
    return "de %s à moins de %s" % (_number(COST_STEPS[group - 1]), _number(COST_STEPS[group]))


def _number(value):
    return ("%g" % value).replace(".", ",")


def role_counts(deck, cards):
    counts = {r: 0 for r in ROLES}
    for card in deck:
        for r in roles_of(cards[card]):
            counts[r] += 1
    return counts


def composition_features(deck, cards):
    """{nom: valeur} : le coût moyen et, pour chaque rôle, la tranche du nombre de cartes (regroupées au-delà du plafond)."""
    cost = mean_cost(deck, cards)
    out = {"coût moyen": cost - 3.5, "coût moyen²": (cost - 3.5) ** 2}
    for role, count in role_counts(deck, cards).items():
        out["%s=%d" % (role, min(count, ROLES[role][1]))] = 1.0
    return out


def deck_features(deck, cards, level):
    """Description d'un deck selon la richesse du modèle."""
    out = {} if level == "forme" else {"carte:" + c: 1.0 for c in deck}
    if level in ("forme", "composition", "paires"):
        out.update({"compo:" + k: v for k, v in composition_features(deck, cards).items()})
    if level == "paires":
        ordered = sorted(deck)
        for i, first in enumerate(ordered):
            for second in ordered[i + 1:]:
                out["paire:%s+%s" % (first, second)] = 1.0
    return out


def stat_mult(level):
    """Comme Profile.stat_mult dans le jeu : +10 % des statistiques de base par niveau."""
    return 1.0 + 0.1 * (level - 1)


def team_bonus(match, team):
    """Valeur des niveaux et des formes du deck d'un camp, pour les matchs qui les précisent (banc.py --mix)."""
    out = {}
    if "levels" in match:
        out["bonus:niveau"] = sum(math.log(stat_mult(level)) for level in match["levels"][team].values())
    if "forms" in match:
        # {carte: [évolution, héros]} ou {carte: {"evo", "hero"}}
        owned = [(f["evo"], f["hero"]) if isinstance(f, dict) else tuple(f) for f in match["forms"][team].values()]
        out["bonus:evo"] = float(sum(bool(e) for e, _ in owned))
        out["bonus:hero"] = float(sum(bool(h) for _, h in owned))
    return out


def score_of(match):
    """Score du camp 0 : 1 victoire, 0 défaite, 0,5 égalité."""
    return 1.0 if match["winner"] == 0 else (0.0 if match["winner"] == 1 else 0.5)


def build_rows(matches, cards, level, index):
    """[(indices, valeurs, score)] : différence entre les deux decks. `index` {nom: numéro} s'enrichit s'il est ouvert."""
    grow = not index
    names = []
    for m in matches:
        diff = dict(deck_features(m["decks"][0], cards, level))
        diff.update(team_bonus(m, 0))
        other = dict(deck_features(m["decks"][1], cards, level))
        other.update(team_bonus(m, 1))
        for k, v in other.items():
            diff[k] = diff.get(k, 0.0) - v
        names.append((diff, score_of(m)))
    if grow:
        for diff, _ in names:
            for k in diff:
                if k not in index:
                    index[k] = len(index)
    rows = []
    for diff, y in names:
        pairs = [(index[k], v) for k, v in diff.items() if v != 0.0 and k in index]
        rows.append(([i for i, _ in pairs], [v for _, v in pairs], y))
    return rows


def sigmoid(x):
    if x < -35.0:
        return 0.0
    if x > 35.0:
        return 1.0
    return 1.0 / (1.0 + math.exp(-x))


def _softplus(x):
    return x if x > 35.0 else math.log1p(math.exp(x))


def _objective(weights, rows, ridge):
    """Coût (log-vraisemblance négative pénalisée) et son gradient. Le dernier poids est l'avantage du camp 0."""
    side = len(weights) - 1
    loss = 0.0
    grad = [0.0] * len(weights)
    for i in range(side):
        loss += 0.5 * ridge[i] * weights[i] * weights[i]
        grad[i] = ridge[i] * weights[i]
    for ids, values, y in rows:
        z = weights[side] + sum(weights[i] * v for i, v in zip(ids, values))
        loss += _softplus(z) - y * z
        err = sigmoid(z) - y
        for i, v in zip(ids, values):
            grad[i] += err * v
        grad[side] += err
    return loss, grad


def _dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def fit(rows, ridge, iterations=150, memory=8, tolerance=1e-7):
    """Régression logistique pénalisée par L-BFGS. `ridge` : pénalité de chaque caractéristique.

    Renvoie les poids, le dernier étant l'avantage du camp 0.
    """
    w = [0.0] * (len(ridge) + 1)
    loss, grad = _objective(w, rows, ridge)
    history = []
    scale = 4.0 / max(len(rows), 1)
    for _ in range(iterations):
        q = list(grad)
        alphas = []
        for s, y, rho in reversed(history):
            a = rho * _dot(s, q)
            alphas.append(a)
            q = [qi - a * yi for qi, yi in zip(q, y)]
        if history:
            s, y, _ = history[-1]
            gamma = _dot(s, y) / _dot(y, y)
        else:
            gamma = scale
        q = [gamma * qi for qi in q]
        for (s, y, rho), a in zip(history, reversed(alphas)):
            b = rho * _dot(y, q)
            q = [qi + (a - b) * si for qi, si in zip(q, s)]
        slope = -_dot(grad, q)
        if slope >= 0:
            break
        step = 1.0
        while True:
            trial = [wi - step * qi for wi, qi in zip(w, q)]
            new_loss, new_grad = _objective(trial, rows, ridge)
            if new_loss <= loss + 1e-4 * step * slope or step < 1e-6:
                break
            step *= 0.5
        s = [a - b for a, b in zip(trial, w)]
        y = [a - b for a, b in zip(new_grad, grad)]
        sy = _dot(s, y)
        if sy > 1e-12:
            history = (history + [(s, y, 1.0 / sy)])[-memory:]
        done = loss - new_loss < tolerance * max(abs(loss), 1.0)
        w, loss, grad = trial, new_loss, new_grad
        if done:
            break
    return w


def evaluate(weights, rows):
    """(erreur logarithmique moyenne, part des matchs sans égalité dont le vainqueur est bien prédit en %)."""
    side = len(weights) - 1
    loss, right, decided = 0.0, 0.0, 0
    for ids, values, y in rows:
        z = weights[side] + sum(weights[i] * v for i, v in zip(ids, values))
        loss += _softplus(z) - y * z
        if y != 0.5:
            decided += 1
            right += 0.5 if z == 0.0 else (1.0 if (z > 0.0) == (y == 1.0) else 0.0)
    return loss / len(rows), 100.0 * right / max(decided, 1)


def train(matches, cards, level, pair_ridge=60.0):
    """Modèle appris : {"level", "index" {nom: numéro}, "weights"}."""
    index = {}
    rows = build_rows(matches, cards, level, index)
    ridge = [0.0] * len(index)
    for name, i in index.items():
        kind = name.split(":", 1)[0]
        ridge[i] = {"carte": RIDGES["cartes"], "compo": RIDGES["composition"], "paire": pair_ridge, "bonus": RIDGES["bonus"]}[kind]
    return {"level": level, "index": index, "weights": fit(rows, ridge)}


def test(model, matches, cards):
    return evaluate(model["weights"], build_rows(matches, cards, model["level"], model["index"]))


def deck_score(model, deck, cards):
    """Valeur d'un deck selon le modèle."""
    total = 0.0
    for name, value in deck_features(deck, cards, model["level"]).items():
        if name in model["index"]:
            total += model["weights"][model["index"][name]] * value
    return total


def favourite_rate(model, matches, cards, share=0.25):
    """Parmi la part `share` des matchs où le modèle voit le plus grand écart entre les decks, taux de victoire (en %)
    du deck qu'il préfère, et nombre de ces matchs."""
    gaps = []
    for m in matches:
        gap = deck_score(model, m["decks"][0], cards) - deck_score(model, m["decks"][1], cards)
        s = score_of(m)
        gaps.append((abs(gap), s if gap >= 0 else 1.0 - s))
    gaps.sort(key=lambda g: -g[0])
    kept = gaps[:max(1, int(len(gaps) * share))]
    return 100.0 * sum(g[1] for g in kept) / len(kept), len(kept)


def losses(model, matches, cards):
    """Erreur logarithmique du modèle sur chaque match."""
    rows = build_rows(matches, cards, model["level"], model["index"])
    return [evaluate(model["weights"], [row])[0] for row in rows]


def gain(worse, better):
    """Baisse moyenne de l'erreur entre deux listes d'erreurs sur les mêmes matchs, et sa marge à 95 %."""
    diffs = [a - b for a, b in zip(worse, better)]
    mean = sum(diffs) / len(diffs)
    variance = sum((d - mean) ** 2 for d in diffs) / max(len(diffs) - 1, 1)
    return mean, 1.96 * math.sqrt(variance / len(diffs))


def expected_by_group(model, matches, cards, group_of):
    """{groupe: taux de victoire (en %) que le modèle prévoit pour les decks de ce groupe}."""
    weights = model["weights"]
    rows = build_rows(matches, cards, model["level"], model["index"])
    games, total = {}, {}
    for m, (ids, values, _) in zip(matches, rows):
        p = sigmoid(weights[-1] + sum(weights[i] * v for i, v in zip(ids, values)))
        for team, value in ((0, p), (1, 1.0 - p)):
            g = group_of(m["decks"][team], cards)
            games[g] = games.get(g, 0) + 1
            total[g] = total.get(g, 0.0) + value
    return {g: 100.0 * total[g] / games[g] for g in sorted(games)}


def rates_by_group(matches, cards, group_of):
    """{groupe: (nombre de decks, taux de victoire en %)} pour un classement des decks."""
    games, wins = {}, {}
    for m in matches:
        s = score_of(m)
        for team, value in ((0, s), (1, 1.0 - s)):
            g = group_of(m["decks"][team], cards)
            games[g] = games.get(g, 0) + 1
            wins[g] = wins.get(g, 0.0) + value
    return {g: (games[g], 100.0 * wins[g] / games[g]) for g in sorted(games)}


def choose_pair_ridge(matches, cards, candidates=PAIR_RIDGES):
    """Pénalité des paires choisie sur la dernière partie des matchs d'apprentissage, sans toucher à la vérification."""
    cut = int(len(matches) * 0.85)
    scores = {}
    for ridge in candidates:
        scores[ridge] = test(train(matches[:cut], cards, "paires", ridge), matches[cut:], cards)[0]
    return min(scores, key=scores.get), scores


LEVELS = ("forme", "cartes", "composition", "paires")


def group_table(model, matches, cards, group_of):
    """{groupe: (nombre de decks, taux de victoire, taux attendu d'après les cartes)}."""
    expected = expected_by_group(model, matches, cards, group_of)
    return {g: (games, rate, expected[g]) for g, (games, rate) in rates_by_group(matches, cards, group_of).items()}


def margin_of(games):
    """Marge à 95 %, en points, d'un taux de victoire mesuré sur `games` decks (au pire, près de 50 %)."""
    return 196.0 * math.sqrt(0.25 / games)


def strength_by_type(model, cards):
    """{type de carte: (nombre de cartes, force moyenne apprise)}."""
    found = {}
    for cid, card in cards.items():
        name = "carte:" + cid
        if name in model["index"]:
            found.setdefault(card.get("type", "troop"), []).append(model["weights"][model["index"][name]])
    return {kind: (len(w), sum(w) / len(w)) for kind, w in sorted(found.items())}


def analyse(learning, checking, cards):
    pair_ridge, ridge_scores = choose_pair_ridge(learning, cards)
    side = sum(score_of(m) for m in learning) / len(learning)
    base = [([], [], score_of(m)) for m in checking]
    results = {"aucune": evaluate([math.log(side / (1.0 - side))], base)}
    models, errors, favourites = {}, {}, {}
    for level in LEVELS:
        models[level] = train(learning, cards, level, pair_ridge)
        results[level] = test(models[level], checking, cards)
        errors[level] = losses(models[level], checking, cards)
        favourites[level] = favourite_rate(models[level], checking, cards)
    gains = {"composition": gain(errors["cartes"], errors["composition"]),
             "paires": gain(errors["composition"], errors["paires"])}
    groupings = {"coût moyen": lambda d, c: cost_group(mean_cost(d, c))}
    for role, (_, top) in ROLES.items():
        groupings[role] = lambda d, c, r=role, t=top: min(role_counts(d, c)[r], t)
    groups, checked = {}, {}
    for key, group_of in groupings.items():
        groups[key] = group_table(models["cartes"], learning, cards, group_of)
        checked[key] = group_table(models["cartes"], checking, cards, group_of)
    return {"learning": len(learning), "checking": len(checking), "pair_ridge": pair_ridge, "ridge_scores": ridge_scores,
            "results": results, "gains": gains, "favourites": favourites, "groups": groups,
            "checked": checked, "types": strength_by_type(models["cartes"], cards), "models": models}


def _percent(value):
    return ("%.1f %%" % value).replace(".", ",")


def _points(value):
    return ("%+.1f" % value).replace(".", ",")


def _checked_gap(entry):
    """Écart mesuré sur les matchs jamais vus, avec sa marge ; en gras s'il la dépasse."""
    if entry is None:
        return "—"
    games, rate, expected = entry
    gap, margin = rate - expected, margin_of(games)
    text = "%s ± %s" % (_points(gap), ("%.1f" % margin).replace(".", ","))
    return "**%s**" % text if abs(gap) > margin else text


def report(data):
    """Rapport Markdown."""
    lines = ["# Ce qui fait un bon deck", "",
             "%d matchs pour apprendre et %d autres, jamais vus, pour vérifier. Decks tirés au hasard parmi les 100 cartes, "
             "formes normales, IA difficile des deux côtés, niveau 1." % (data["learning"], data["checking"]), "",
             "## Prévoir le vainqueur (matchs de vérification)", "",
             "| Ce que le modèle regarde | Vainqueur bien prédit | Erreur (plus bas = mieux) |", "|---|---|---|"]
    names = {"aucune": "Rien (pile ou face)", "forme": "La composition seule, sans savoir quelles cartes",
             "cartes": "La force de chaque carte", "composition": "Les cartes et la composition",
             "paires": "Les cartes, la composition et les paires"}
    for key, name in names.items():
        loss, right = data["results"][key]
        lines.append("| %s | %s | %s |" % (name, _percent(right), ("%.4f" % loss).replace(".", ",")))
    lines += ["", "Baisse de l'erreur sur les mêmes matchs, avec sa marge à 95 % (un gain plus grand que sa marge n'est pas dû au hasard) :", ""]
    for key, label in (("composition", "Ajouter la composition aux cartes"), ("paires", "Ajouter ensuite les paires")):
        mean, margin = data["gains"][key]
        lines.append("- %s : %s ± %s" % (label, ("%.4f" % mean).replace(".", ","), ("%.4f" % margin).replace(".", ",")))
    lines += ["", "## Quand le modèle voit un net écart entre les decks", "",
              "Sur le quart des matchs de vérification où l'écart prévu est le plus grand, le deck préféré gagne :", "",
              "| Critère | Victoires du deck préféré |", "|---|---|"]
    names = {"forme": "Composition seule, sans savoir quelles cartes", "cartes": "Force des cartes",
             "composition": "Cartes et composition", "paires": "Cartes, composition et paires"}
    for key, name in names.items():
        rate, count = data["favourites"][key]
        lines.append("| %s | %s (%d matchs) |" % (name, _percent(rate), count))
    lines += ["", "## Taux de victoire selon la composition (matchs d'apprentissage)", "",
              "« Attendu » : le taux prévu d'après la seule force des cartes de ces decks. L'écart (en points) montre ce que la "
              "composition ajoute ou retire en plus des cartes. La dernière colonne remesure cet écart sur les matchs jamais "
              "vus, avec sa marge à 95 % : seuls les écarts en gras la dépassent (avec une quarantaine de lignes, un ou deux "
              "peuvent encore la dépasser par hasard).", ""]
    titles = {"coût moyen": "Coût moyen en élixir"}
    titles.update({role: label for role, (label, _) in ROLES.items()})
    for key, title in titles.items():
        column = "Coût moyen" if key == "coût moyen" else "Nombre"
        lines += ["### " + title, "", "| %s | Decks | Victoires | Attendu | Écart | Écart vérifié |" % column,
                  "|---|---|---|---|---|---|"]
        for group, (games, rate, expected) in data["groups"][key].items():
            if key == "coût moyen":
                label = cost_label(group)
            else:
                label = "%d et plus" % group if group == ROLES[key][1] else str(group)
            lines.append("| %s | %d | %s | %s | %s | %s |" % (label, games, _percent(rate), _percent(expected),
                                                          _points(rate - expected), _checked_gap(data["checked"][key].get(group))))
        lines.append("")
    pairs = sorted(((w, n) for n, i in data["models"]["paires"]["index"].items() if n.startswith("paire:")
                    for w in [data["models"]["paires"]["weights"][i]]), reverse=True)
    kinds = {"troop": "Troupes", "spell": "Sorts", "building": "Bâtiments"}
    lines += ["## Force moyenne des cartes par type", "",
              "Poids moyen appris par le modèle « force de chaque carte » (0 = neutre ; positif = fait gagner).", "",
              "| Type | Cartes | Force moyenne |", "|---|---|---|"]
    for kind, (count, mean) in data["types"].items():
        lines.append("| %s | %d | %s |" % (kinds.get(kind, kind), count, ("%+.3f" % mean).replace(".", ",")))
    lines.append("")
    tried = " ; ".join("%s → %s" % (_number(r), ("%.4f" % s).replace(".", ",")) for r, s in sorted(data["ridge_scores"].items()))
    lines += ["## Paires les plus marquées", "",
              "Pénalités essayées (erreur sur la fin des matchs d'apprentissage) : %s." % tried, "",
              "Poids appris (pénalité %s) ; à ne retenir que si les paires améliorent la prévision ci-dessus." % _number(data["pair_ridge"]), "",
              "| Paire | Poids |", "|---|---|"]
    for weight, name in pairs[:10] + pairs[-5:]:
        lines.append("| %s | %s |" % (name[len("paire:"):].replace("+", " + "), ("%+.3f" % weight).replace(".", ",")))
    return "\n".join(lines) + "\n"


def export_model(model, cards):
    """Le modèle tel que le lit le constructeur de decks du jeu (jeu/scripts/deck_builder.gd)."""
    def weight(name):
        i = model["index"].get(name)
        return 0.0 if i is None else round(model["weights"][i], 4)

    out = {"level": weight("bonus:niveau"), "evo": weight("bonus:evo"), "hero": weight("bonus:hero"),
           "cards": {cid: {"force": weight("carte:" + cid), "roles": sorted(roles_of(cards[cid]))} for cid in sorted(cards)},
           "cost": [0.0, 0.0], "roles": {}, "pairs": {}}
    if model["level"] in ("composition", "paires"):
        out["cost"] = [weight("compo:coût moyen"), weight("compo:coût moyen²")]
        out["roles"] = {role: [weight("compo:%s=%d" % (role, n)) for n in range(top + 1)] for role, (_, top) in ROLES.items()}
    if model["level"] == "paires":
        out["pairs"] = {name[len("paire:"):]: weight(name) for name in sorted(model["index"]) if name.startswith("paire:")}
    return out


def read_matches(path):
    with open(path, encoding="utf-8") as f:
        return [json.loads(line) for line in f if line.strip()]


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("apprentissage")
    parser.add_argument("verification")
    parser.add_argument("--rapport")
    parser.add_argument("--modele", help="écrit le modèle « composition » en JSON")
    args = parser.parse_args()
    data = analyse(read_matches(args.apprentissage), read_matches(args.verification), load_cards())
    text = report(data)
    if args.rapport:
        with open(args.rapport, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
    if args.modele:
        model = data["models"]["composition"]
        with open(args.modele, "w", encoding="utf-8", newline="\n") as f:
            json.dump({n: round(model["weights"][i], 4) for n, i in sorted(model["index"].items())}, f, ensure_ascii=False, indent=1)
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")  # la console Windows ne sait pas tout afficher
    print(text)


if __name__ == "__main__":
    main()
