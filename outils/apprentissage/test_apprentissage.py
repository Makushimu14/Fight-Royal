"""Tests de l'apprentissage : python -m unittest discover -s outils/apprentissage"""
import os
import random
import re
import unittest

import apprendre


def game_weights():
    """Les réglages par défaut écrits dans le jeu (ai_brain.gd)."""
    with open(os.path.join(apprendre.ROOT, "jeu", "scripts", "ai_brain.gd"), encoding="utf-8") as f:
        text = f.read()
    block = text[text.index("const WEIGHTS := {"):]
    block = block[:block.index("\n}")]
    return {name: float(value) for name, value in re.findall(r'"(\w+)": ([\d.]+),', block)}


class SpaceTest(unittest.TestCase):
    def test_learner_knows_every_weight_of_the_game_with_the_same_defaults(self):
        weights = game_weights()
        self.assertEqual(set(weights), set(apprendre.SPACE) - set(apprendre.TOP_LEVEL))
        for name, value in weights.items():
            self.assertAlmostEqual(apprendre.SPACE[name][0], value, msg=name)

    def test_every_default_is_inside_its_range(self):
        for name, (value, low, high) in apprendre.SPACE.items():
            self.assertTrue(low <= value <= high, name)

    def test_profile_round_trip_and_clamping(self):
        profile = apprendre.profile(apprendre.start_mean())
        self.assertAlmostEqual(profile["save"], 7.8, places=2)
        self.assertAlmostEqual(profile["weights"]["flip_bonus"], 4.0, places=2)
        self.assertNotIn("save", profile["weights"])
        self.assertEqual(profile["kind"], "tactical")
        self.assertEqual(apprendre.from_unit("save", 5.0), 9.8)
        self.assertEqual(apprendre.from_unit("save", -1.0), 4.0)


class GameProfileTest(unittest.TestCase):
    def test_the_game_difficile_profile_is_read_completely(self):
        values = apprendre.game_difficile()
        self.assertEqual(set(values), set(apprendre.SPACE))
        self.assertAlmostEqual(values["save"], 9.65)
        self.assertAlmostEqual(values["alert"], 2.83)
        self.assertAlmostEqual(values["hero_need"], 2.3)
        for name, (_, low, high) in apprendre.SPACE.items():
            self.assertTrue(low <= values[name] <= high, name)

    def test_restarting_from_the_game_profile_keeps_its_values(self):
        values = apprendre.game_difficile()
        profile = apprendre.profile(apprendre.units_of(values))
        self.assertAlmostEqual(profile["save"], values["save"], places=2)
        self.assertAlmostEqual(profile["weights"]["melee_ahead"], values["melee_ahead"], places=2)

    def test_forms_options_match_the_bench(self):
        self.assertIs(apprendre.FORMS["aucune"], False)
        self.assertIs(apprendre.FORMS["tout"], True)
        self.assertEqual(apprendre.FORMS["hero"], "hero")


class SearchTest(unittest.TestCase):
    def test_sample_keeps_the_mean_and_stays_in_range(self):
        mean = apprendre.start_mean()
        found = apprendre.sample(mean, {n: 0.5 for n in mean}, 20, random.Random(1))
        self.assertEqual(len(found), 20)
        self.assertEqual(found[0], mean)
        self.assertTrue(all(0.0 <= v <= 1.0 for c in found for v in c.values()))

    def test_update_moves_towards_the_best(self):
        mean, spread = {"a": 0.5}, {"a": 0.2}
        candidates = [{"a": 0.1}, {"a": 0.9}, {"a": 0.8}, {"a": 0.2}]
        new_mean, new_spread = apprendre.update(mean, spread, candidates, [10, 90, 80, 20], 2, 0.05)
        self.assertTrue(0.8 < new_mean["a"] <= 0.9, new_mean)
        self.assertGreaterEqual(new_spread["a"], 0.05)

    def test_spread_never_goes_below_its_floor(self):
        _, spread = apprendre.update({"a": 0.5}, {"a": 0.0}, [{"a": 0.5}] * 4, [1, 2, 3, 4], 2, 0.05)
        self.assertEqual(spread["a"], 0.05)

    def test_search_finds_a_known_optimum(self):
        rng = random.Random(3)
        target = {"a": 0.8, "b": 0.2, "c": 0.65}
        mean, spread = {n: 0.5 for n in target}, {n: 0.2 for n in target}
        for _ in range(30):
            candidates = apprendre.sample(mean, spread, 24, rng)
            scores = [-sum((c[n] - target[n]) ** 2 for n in target) + rng.gauss(0, 0.01) for c in candidates]
            mean, spread = apprendre.update(mean, spread, candidates, scores, 6, 0.03)
        for n in target:
            self.assertAlmostEqual(mean[n], target[n], delta=0.1, msg=n)


if __name__ == "__main__":
    unittest.main()
