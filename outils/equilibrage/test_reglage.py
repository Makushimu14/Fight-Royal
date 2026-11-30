"""Tests de l'outil de correction des cartes : python -m unittest discover -s outils/equilibrage"""
import copy
import unittest

import reglage


class ScaleTest(unittest.TestCase):
    def test_original_is_not_modified(self):
        card = {"cost": 3, "hp": 600, "dmg": 80, "death_blast": {"radius": 50, "dmg": 100}}
        before = copy.deepcopy(card)
        reglage.scale(card, 0.5)
        self.assertEqual(card, before)

    def test_values_change_but_not_cost_range_or_speed(self):
        card = {"cost": 7, "hp": 4000, "dmg": 200, "range": 24, "speed": 40, "radius": 18, "hero": {"cost": 3, "dmg": 240}}
        out = reglage.scale(card, 0.8)
        self.assertEqual((out["hp"], out["dmg"]), (3200, 160))
        for key in ("cost", "range", "speed", "radius", "hero"):
            self.assertEqual(out[key], card[key])

    def test_evolution_and_nested_effects_and_tokens_follow(self):
        card = {"hp": 1000, "deploy_blast": {"radius": 110, "dmg": 200}, "death_token": {"hp": 100, "dmg": 40},
                "evolution": {"cycles": 1, "deploy_blast": {"radius": 150, "dmg": 300}, "shield": 400}}
        out = reglage.scale(card, 0.5)
        self.assertEqual(out["deploy_blast"], {"radius": 110, "dmg": 100})
        self.assertEqual(out["death_token"], {"hp": 50, "dmg": 20})
        self.assertEqual(out["evolution"], {"cycles": 1, "deploy_blast": {"radius": 150, "dmg": 150}, "shield": 200})

    def test_echo_share_is_capped(self):
        out = reglage.scale({"hp": 300, "echo_frac": 0.5, "evolution": {"echo_frac": 0.75}}, 1.8)
        self.assertEqual(out["echo_frac"], 0.9)
        self.assertEqual(out["evolution"]["echo_frac"], 0.95)

    def test_rage_scales_the_bonus_only(self):
        out = reglage.scale({"zone_rage": 1.4, "zone_haste": 1.4, "zone_time": 5.0}, 1.5)
        self.assertEqual((out["zone_rage"], out["zone_haste"], out["zone_time"]), (1.6, 1.6, 5.0))

    def test_pure_control_spell_changes_duration(self):
        out = reglage.scale({"zone_slow": 0.5, "zone_time": 4.0, "evolution": {"zone_time": 6.0}}, 1.25)
        self.assertEqual((out["zone_time"], out["evolution"]["zone_time"], out["zone_slow"]), (5.0, 7.5, 0.5))

    def test_readable_rounding(self):
        self.assertEqual(reglage.rounded(2523.0), 2520)
        self.assertEqual(reglage.rounded(133.0), 135)
        self.assertEqual(reglage.rounded(36.4), 36)
        self.assertEqual(reglage.rounded(0.2), 1)

    def test_healing_follows_but_not_its_radius(self):
        out = reglage.scale({"regen": 70.0, "regen_share": 110, "evolution": {"regen": 110.0}}, 0.5)
        self.assertEqual((out["regen"], out["regen_share"], out["evolution"]["regen"]), (35, 110, 55))

    def test_a_recipe_can_replace_the_hero_ability(self):
        card = {"hp": 100, "hero": {"ability": "snipe", "cost": 2, "dmg": 700}}
        out = reglage.correct(card, {"hero": {"ability": "snipe", "cost": 2, "dmg": 335}})
        self.assertEqual(out, {"hp": 100, "hero": {"ability": "snipe", "cost": 2, "dmg": 335}})
        self.assertEqual(card["hero"]["dmg"], 700)


class NextFactorTest(unittest.TestCase):
    def test_in_target_does_not_move(self):
        self.assertEqual(reglage.next_factor(0.8, 52.0), 0.8)

    def test_too_strong_goes_down_and_too_weak_goes_up(self):
        self.assertLess(reglage.next_factor(1.0, 80.0), 1.0)
        self.assertGreater(reglage.next_factor(1.0, 30.0), 1.0)

    def test_limits_and_damping(self):
        self.assertEqual(reglage.next_factor(0.55, 99.0), reglage.LIMITS[0])
        self.assertEqual(reglage.next_factor(1.7, 5.0), reglage.LIMITS[1])
        self.assertGreater(reglage.next_factor(1.0, 80.0, 0.5), reglage.next_factor(1.0, 80.0, 1.0))


class RecipeTest(unittest.TestCase):
    def test_hit_points_can_follow_their_own_factor(self):
        out = reglage.correct({"hp": 4000, "dmg": 200}, {"facteur": 0.4, "pv": 0.6})
        self.assertEqual((out["hp"], out["dmg"]), (2400, 80))

    def test_retouches_merge_into_sub_dictionaries(self):
        card = {"echo_frac": 0.5, "evolution": {"cycles": 1, "echo_frac": 0.75}}
        out = reglage.correct(card, {"retouches": {"echo_frac": 0.85, "evolution": {"echo_frac": 0.95}}})
        self.assertEqual(out, {"echo_frac": 0.85, "evolution": {"cycles": 1, "echo_frac": 0.95}})
        self.assertEqual(card["evolution"]["echo_frac"], 0.75)

    def test_an_evolution_block_can_replace_the_whole_one(self):
        card = {"hp": 100, "evolution": {"cycles": 1, "count": 4, "death_blast": {"dmg": 56}}}
        out = reglage.correct(card, {"evolution": {"cycles": 1, "count": 4}})
        self.assertEqual(out["evolution"], {"cycles": 1, "count": 4})
        self.assertIn("death_blast", card["evolution"])

if __name__ == "__main__":
    unittest.main()
