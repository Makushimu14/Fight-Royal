"""Statistiques du banc d'équilibrage (sans dépendance externe).

Un résultat de match est un dictionnaire : {"decks": [[ids camp 0], [ids camp 1]], "winner": 0, 1 ou -1, ...}.
Deux mesures par carte :
  - le taux de victoire brut des decks qui la contiennent (une égalité compte pour une demi-victoire) ;
  - la force propre, par régression logistique sur tous les matchs : elle retire l'effet des cartes voisines et
    adverses. Elle s'exprime comme le taux de victoire attendu d'un deck contenant la carte, tout le reste étant moyen.
"""
import math


def score_of(match):
    """Score du camp 0 : 1 victoire, 0 défaite, 0,5 égalité."""
    return 1.0 if match["winner"] == 0 else (0.0 if match["winner"] == 1 else 0.5)


def raw_rates(matches):
    """{carte: (apparitions, taux de victoire)}."""
    games, wins = {}, {}
    for m in matches:
        s = score_of(m)
        for team, value in ((0, s), (1, 1.0 - s)):
            for card in m["decks"][team]:
                games[card] = games.get(card, 0) + 1
                wins[card] = wins.get(card, 0.0) + value
    return {c: (games[c], wins[c] / games[c]) for c in games}


def margin_95(rate, games):
    """Demi-largeur de l'intervalle de confiance à 95 % d'un taux."""
    if games <= 0:
        return 1.0
    return 1.96 * math.sqrt(max(rate * (1.0 - rate), 0.0025) / games)


def duel_rate(matches):
    """Taux de victoire (en %) de la première IA d'un duel, et sa marge à 95 %. Égalité = demi-victoire."""
    if not matches:
        return 0.0, 100.0
    total = 0.0
    for m in matches:
        s = score_of(m)
        total += s if m["first_ai_team"] == 0 else 1.0 - s
    rate = total / len(matches)
    return 100.0 * rate, 100.0 * margin_95(rate, len(matches))


def sigmoid(x):
    if x < -35.0:
        return 0.0
    if x > 35.0:
        return 1.0
    return 1.0 / (1.0 + math.exp(-x))


def ratings(matches, ridge=2.0, iterations=60):
    """Régression logistique : P(camp 0 gagne) = sigmoid(côté + somme(forces camp 0) - somme(forces camp 1)).

    Descente de Newton coordonnée par coordonnée (diagonale), avec une pénalité qui ramène vers zéro les cartes peu vues.
    Renvoie ({carte: force}, avantage du camp 0).
    """
    cards = sorted({c for m in matches for deck in m["decks"] for c in deck})
    index = {c: i for i, c in enumerate(cards)}
    rows = [([index[c] for c in m["decks"][0]], [index[c] for c in m["decks"][1]], score_of(m)) for m in matches]
    weights = [0.0] * len(cards)
    side = 0.0
    for _ in range(iterations):
        grad = [-ridge * w for w in weights]
        hess = [ridge] * len(cards)
        side_grad, side_hess = 0.0, 1e-6
        for plus, minus, y in rows:
            z = side + sum(weights[i] for i in plus) - sum(weights[i] for i in minus)
            p = sigmoid(z)
            err, curve = y - p, max(p * (1.0 - p), 1e-6)
            for i in plus:
                grad[i] += err
                hess[i] += curve
            for i in minus:
                grad[i] -= err
                hess[i] += curve
            side_grad += err
            side_hess += curve
        # 16 cartes bougent ensemble dans chaque match : on amortit le pas pour que la descente converge
        step = 0.25
        biggest = 0.0
        for i in range(len(cards)):
            delta = step * grad[i] / hess[i]
            weights[i] += delta
            biggest = max(biggest, abs(delta))
        side += step * side_grad / side_hess
        if biggest < 1e-4:
            break
    mean = sum(weights) / max(len(weights), 1)
    return {c: weights[index[c]] - mean for c in cards}, side


def strength_percent(weight):
    return 100.0 * sigmoid(weight)


def correlation(a, b):
    """Corrélation de Pearson entre deux dictionnaires sur leurs clés communes."""
    keys = sorted(set(a) & set(b))
    if len(keys) < 3:
        return 0.0
    xs, ys = [a[k] for k in keys], [b[k] for k in keys]
    mx, my = sum(xs) / len(xs), sum(ys) / len(ys)
    num = sum((x - mx) * (y - my) for x, y in zip(xs, ys))
    den = math.sqrt(sum((x - mx) ** 2 for x in xs) * sum((y - my) ** 2 for y in ys))
    return num / den if den > 0 else 0.0


def split_half_reliability(matches):
    """Accord entre les forces mesurées sur deux moitiés indépendantes des matchs (blocs pairs et impairs)."""
    even = [m for m in matches if m.get("block", 0) % 2 == 0]
    odd = [m for m in matches if m.get("block", 0) % 2 == 1]
    if not even or not odd:
        return 0.0
    return correlation(ratings(even)[0], ratings(odd)[0])


def summary(matches, cards_info):
    """Résumé complet. cards_info : {carte: {"name", "cost", "type", "rarity"}}."""
    rates = raw_rates(matches)
    weights, side = ratings(matches)
    rows = []
    for card, (games, rate) in rates.items():
        info = cards_info.get(card, {})
        rows.append({
            "id": card, "name": info.get("name", card), "cost": info.get("cost", 0), "type": info.get("type", "troop"),
            "rarity": info.get("rarity", ""), "games": games, "winrate": round(100.0 * rate, 2),
            "margin": round(100.0 * margin_95(rate, games), 2), "strength": round(strength_percent(weights[card]), 2),
        })
    rows.sort(key=lambda r: -r["strength"])
    total = len(matches)
    side_zero = sum(score_of(m) for m in matches) / total if total else 0.0
    return {
        "matches": total,
        "side_0_rate": round(100.0 * side_zero, 2),
        "draw_rate": round(100.0 * sum(1 for m in matches if m["winner"] == -1) / total, 2) if total else 0.0,
        "mean_duration": round(sum(m.get("duration", 0.0) for m in matches) / total, 1) if total else 0.0,
        "no_tower_rate": round(100.0 * sum(1 for m in matches if m.get("crowns") == [0, 0]) / total, 2) if total else 0.0,
        "cards": rows,
    }


def group_means(rows, key):
    """Force moyenne par groupe (type, coût ou rareté) : {groupe: (nombre de cartes, force moyenne)}."""
    groups = {}
    for r in rows:
        groups.setdefault(r[key], []).append(r["strength"])
    return {g: (len(v), sum(v) / len(v)) for g, v in groups.items()}
