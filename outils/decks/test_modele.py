"""Tests des modèles exportés et de la comparaison : python -m unittest discover -s outils/decks"""
import json
import math
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import analyse  # noqa: E402
import comparer  # noqa: E402
import modele  # noqa: E402
from test_analyse import fake_cards, fake_matches  # noqa: E402


class BonusTest(unittest.TestCase):
    def test_level_follows_the_game_scale(self):
        self.assertAlmostEqual(analyse.stat_mult(1), 1.0)
        self.assertAlmostEqual(analyse.stat_mult(11), 2.0)

    def test_matches_without_levels_have_no_bonus(self):
        self.assertEqual(analyse.team_bonus({"decks": [[], []], "winner": 0}, 0), {})

    def test_bonus_adds_levels_and_forms_of_a_deck(self):
        match = {"levels": [{"a": 1, "b": 11}, {}],
                 "forms": [{"a": {"evo": True, "hero": False}, "b": {"evo": True, "hero": True}}, {}]}
        out = analyse.team_bonus(match, 0)
        self.assertAlmostEqual(out["bonus:niveau"], math.log(2.0))
        self.assertEqual((out["bonus:evo"], out["bonus:hero"]), (2.0, 1.0))

    def test_the_value_of_a_level_and_of_forms_is_learned(self):
        import random
        cards = fake_cards()
        rng = random.Random(11)
        matches = []
        for m in fake_matches(cards, 6000, 11, lambda deck: 0.0):
            levels = [{c: rng.randint(1, 6) for c in deck} for deck in m["decks"]]
            forms = [{c: {"evo": rng.random() < 0.4, "hero": rng.random() < 0.4} for c in deck} for deck in m["decks"]]
            power = [3.0 * sum(math.log(analyse.stat_mult(v)) for v in levels[t].values())
                     + 0.4 * sum(f["evo"] for f in forms[t].values()) for t in (0, 1)]
            winner = 0 if rng.random() < analyse.sigmoid(power[0] - power[1]) else 1
            matches.append({"decks": m["decks"], "winner": winner, "levels": levels, "forms": forms})
        found = analyse.export_model(analyse.train(matches, cards, "cartes"), cards)
        self.assertAlmostEqual(found["level"], 3.0, delta=0.4)
        self.assertAlmostEqual(found["evo"], 0.4, delta=0.08)
        self.assertAlmostEqual(found["hero"], 0.0, delta=0.08)


class ExportTest(unittest.TestCase):
    @staticmethod
    def exported_value(model, deck, cards):
        """La valeur d'un deck calculée comme le fait deck_builder.gd."""
        value = sum(model["cards"][c]["force"] for c in deck)
        gap = analyse.mean_cost(deck, cards) - 3.5
        value += model["cost"][0] * gap + model["cost"][1] * gap * gap
        for role, table in model["roles"].items():
            count = sum(role in model["cards"][c]["roles"] for c in deck)
            value += table[min(count, len(table) - 1)]
        for i, first in enumerate(sorted(deck)):
            for second in sorted(deck)[i + 1:]:
                value += model["pairs"].get("%s+%s" % (first, second), 0.0)
        return value

    def test_an_exported_model_values_decks_like_the_learned_one(self):
        cards = fake_cards()
        matches = fake_matches(cards, 1500, 12, lambda d: 0.7 if "t00" in d else 0.0)
        for kind in modele.KINDS:
            model = analyse.train(matches, cards, kind, 200.0)
            out = analyse.export_model(model, cards)
            for m in matches[:20]:
                self.assertAlmostEqual(self.exported_value(out, m["decks"][0], cards),
                                       analyse.deck_score(model, m["decks"][0], cards), delta=0.01, msg=kind)

    def test_simpler_models_export_no_composition_or_pairs(self):
        cards = fake_cards()
        matches = fake_matches(cards, 300, 13, lambda d: 0.0)
        simple = analyse.export_model(analyse.train(matches, cards, "cartes"), cards)
        self.assertEqual((simple["roles"], simple["pairs"], simple["cost"]), ({}, {}, [0.0, 0.0]))
        middle = analyse.export_model(analyse.train(matches, cards, "composition"), cards)
        self.assertTrue(middle["roles"])
        self.assertEqual(middle["pairs"], {})

    def test_models_are_written_as_json_files(self):
        cards = fake_cards()
        models = modele.learn(fake_matches(cards, 300, 14, lambda d: 0.0), cards, 200.0, ("cartes",))
        with tempfile.TemporaryDirectory() as tmp:
            paths = modele.write_models(models, cards, os.path.join(tmp, "m"))
            with open(paths["cartes"], encoding="utf-8") as f:
                self.assertEqual(len(json.load(f)["cards"]), len(cards))


class ComparisonTest(unittest.TestCase):
    @staticmethod
    def match(trial, new_team, winner, new="abcdefgh", old="abcdwxyz", again="abcdefgx"):
        return {"trial": trial, "new_team": new_team, "winner": winner, "new": list(new), "old": list(old),
                "again": list(again), "build_ms": 2.0, "owned": 20}

    def test_score_follows_the_side_of_the_new_method(self):
        self.assertEqual(comparer.new_score(self.match(0, 1, 1)), 1.0)
        self.assertEqual(comparer.new_score(self.match(0, 1, 0)), 0.0)
        self.assertEqual(comparer.new_score(self.match(0, 0, -1)), 0.5)

    def test_summary_counts_trials_not_matches(self):
        results = [self.match(0, 0, 0), self.match(0, 1, 1), self.match(1, 0, 1), self.match(1, 1, 1)]
        data = comparer.summary(results)
        self.assertEqual(data["trials"], 2)
        self.assertAlmostEqual(data["rate"], 75.0)
        self.assertAlmostEqual(data["margin"], 196.0 * math.sqrt(0.125 / 2))
        self.assertEqual((data["shared"], data["again"], data["identical"], data["different_cards"]), (4.0, 7.0, 0, 8))
        self.assertEqual(data["most_used"][0], ("a", 100.0))
        self.assertIn("la nouvelle méthode gagne 75,0 %", comparer.line(data))


if __name__ == "__main__":
    unittest.main()
