"""Tests des statistiques du banc : python -m unittest discover -s outils/equilibrage"""
import random
import unittest

import banc
import rapport
import stats


def synthetic(strengths, matches=4000, seed=1, side=0.0):
    """Matchs fabriqués à partir de forces connues."""
    rng = random.Random(seed)
    cards = list(strengths)
    out = []
    for i in range(matches):
        rng.shuffle(cards)
        a, b = cards[:3], cards[3:6]
        p = stats.sigmoid(side + sum(strengths[c] for c in a) - sum(strengths[c] for c in b))
        out.append({"decks": [list(a), list(b)], "winner": 0 if rng.random() < p else 1, "block": i // 10, "crowns": [0, 0]})
    return out


KNOWN = {"tres_forte": 1.0, "forte": 0.5, "a": 0.0, "b": 0.0, "c": 0.0, "d": 0.0, "faible": -0.5, "tres_faible": -1.0}


class RawRates(unittest.TestCase):
    def test_wins_losses_and_draws(self):
        matches = [{"decks": [["x"], ["y"]], "winner": 0}, {"decks": [["x"], ["y"]], "winner": 1},
                   {"decks": [["x"], ["y"]], "winner": -1}, {"decks": [["x"], ["y"]], "winner": 0}]
        rates = stats.raw_rates(matches)
        self.assertEqual(rates["x"], (4, 0.625))
        self.assertEqual(rates["y"], (4, 0.375))

    def test_margin_shrinks_with_more_games(self):
        self.assertGreater(stats.margin_95(0.5, 100), stats.margin_95(0.5, 10000))
        self.assertAlmostEqual(stats.margin_95(0.5, 10000), 0.0098, places=3)
        self.assertEqual(stats.margin_95(0.5, 0), 1.0)


class Ratings(unittest.TestCase):
    def test_recovers_known_strengths(self):
        weights, _ = stats.ratings(synthetic(KNOWN, 6000))
        order = sorted(weights, key=lambda c: -weights[c])
        self.assertEqual(order[:2], ["tres_forte", "forte"])
        self.assertEqual(order[-2:], ["faible", "tres_faible"])
        for card, true in KNOWN.items():
            self.assertAlmostEqual(weights[card], true, delta=0.15, msg=card)

    def test_measures_side_advantage(self):
        _, side = stats.ratings(synthetic(KNOWN, 6000, side=0.6))
        self.assertAlmostEqual(side, 0.6, delta=0.12)

    def test_equal_cards_are_all_around_fifty_percent(self):
        weights, _ = stats.ratings(synthetic({c: 0.0 for c in KNOWN}, 4000))
        for card, w in weights.items():
            self.assertAlmostEqual(stats.strength_percent(w), 50.0, delta=3.0, msg=card)

    def test_split_half_agreement_is_high_when_cards_differ(self):
        self.assertGreater(stats.split_half_reliability(synthetic(KNOWN, 6000)), 0.95)


class Summary(unittest.TestCase):
    def test_summary_is_sorted_and_complete(self):
        report = stats.summary(synthetic(KNOWN, 1000), {"forte": {"name": "Forte", "cost": 3, "type": "spell", "rarity": "rare"}})
        self.assertEqual(report["matches"], 1000)
        strengths = [r["strength"] for r in report["cards"]]
        self.assertEqual(strengths, sorted(strengths, reverse=True))
        row = [r for r in report["cards"] if r["id"] == "forte"][0]
        self.assertEqual((row["name"], row["cost"], row["type"]), ("Forte", 3, "spell"))
        self.assertEqual(report["no_tower_rate"], 100.0)

    def test_group_means(self):
        rows = [{"type": "a", "strength": 40.0}, {"type": "a", "strength": 60.0}, {"type": "b", "strength": 70.0}]
        self.assertEqual(stats.group_means(rows, "type"), {"a": (2, 50.0), "b": (1, 70.0)})

    def test_correlation(self):
        a = {"x": 1, "y": 2, "z": 3}
        self.assertAlmostEqual(stats.correlation(a, {"x": 2, "y": 4, "z": 6}), 1.0)
        self.assertAlmostEqual(stats.correlation(a, {"x": 3, "y": 2, "z": 1}), -1.0)


class Report(unittest.TestCase):
    def test_verdicts_follow_thresholds(self):
        self.assertEqual(rapport.verdict(70), "beaucoup trop forte")
        self.assertEqual(rapport.verdict(58), "trop forte")
        self.assertEqual(rapport.verdict(50), "correcte")
        self.assertEqual(rapport.verdict(42), "trop faible")
        self.assertEqual(rapport.verdict(30), "beaucoup trop faible")

    def test_report_lists_every_card(self):
        report = stats.summary(synthetic(KNOWN, 500), {})
        report["reliability"] = 0.9
        text = rapport.build(report)
        for card in KNOWN:
            self.assertIn("| %s |" % card, text)
        self.assertIn("500 matchs", text)
        self.assertIn("## Par type", text)


class Runner(unittest.TestCase):
    def test_blocks_are_shared_without_gap_or_overlap(self):
        for blocks, workers in [(1, 12), (25, 12), (2000, 12), (7, 3)]:
            parts = banc.split_blocks(blocks, workers)
            covered = [b for first, count in parts for b in range(first, first + count)]
            self.assertEqual(covered, list(range(blocks)))
            self.assertLessEqual(len(parts), workers)

    def test_one_hundred_cards_give_twelve_matches_per_block(self):
        self.assertEqual(len(banc.load_cards()), 100)
        self.assertEqual(banc.matches_per_block(100), 12)


if __name__ == "__main__":
    unittest.main()
