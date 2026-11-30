"""Tests de l'analyse des decks : python -m unittest discover -s outils/decks"""
import math
import os
import random
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import analyse  # noqa: E402


def troop(cost, hp=500, reach=8, targets="all", **extra):
    return dict({"type": "troop", "cost": cost, "hp": hp, "range": reach, "targets": targets}, **extra)


def fake_cards():
    """40 cartes : 20 troupes (les 5 premières à 2 élixirs), 10 sorts, 10 bâtiments."""
    cards = {"t%02d" % i: troop(2 if i < 5 else 4) for i in range(20)}
    cards.update({"s%02d" % i: {"type": "spell", "cost": 3, "area": 100, "blast_dmg": 100} for i in range(10)})
    cards.update({"b%02d" % i: {"type": "building", "cost": 3, "hp": 600, "range": 150, "targets": "all"} for i in range(10)})
    return cards


def fake_matches(cards, count, seed, power):
    """Matchs dont le vainqueur est tiré d'après `power(deck)`."""
    rng = random.Random(seed)
    ids = sorted(cards)
    out = []
    for n in range(count):
        picked = rng.sample(ids, 16)
        decks = [picked[:8], picked[8:]]
        p = analyse.sigmoid(power(decks[0]) - power(decks[1]))
        out.append({"decks": decks, "winner": 0 if rng.random() < p else 1, "block": n})
    return out


class RolesTest(unittest.TestCase):
    def test_roles_of_troops(self):
        self.assertEqual(analyse.roles_of(troop(5, hp=1100)), {"colosses", "cheres"})
        self.assertEqual(analyse.roles_of(troop(2, reach=150, splash=40)), {"tireurs", "zone", "pas_cheres"})
        self.assertEqual(analyse.roles_of(troop(4, reach=90, targets="towers")), {"fonceurs"})

    def test_roles_of_spells_and_buildings(self):
        self.assertEqual(analyse.roles_of({"type": "spell", "cost": 3, "area": 90, "blast_dmg": 100}), {"sorts", "zone"})
        self.assertEqual(analyse.roles_of({"type": "spell", "cost": 3, "area": 90, "zone_hps": 80}), {"sorts"})
        self.assertEqual(analyse.roles_of({"type": "building", "cost": 4, "hp": 2000, "range": 150}), {"batiments"})

    def test_every_real_card_has_a_role_or_is_a_plain_melee_troop(self):
        cards = analyse.load_cards()
        self.assertEqual(len(cards), 100)
        counts = {r: sum(r in analyse.roles_of(c) for c in cards.values()) for r in analyse.ROLES}
        for role, count in counts.items():
            self.assertGreater(count, 0, role)
        self.assertEqual(counts["sorts"], sum(c.get("type") == "spell" for c in cards.values()))

    def test_cost_groups(self):
        self.assertEqual([analyse.cost_group(v) for v in (2.5, 3.0, 3.49, 4.0, 5.2)], [0, 1, 1, 3, 4])
        self.assertEqual(analyse.cost_label(0), "moins de 3")
        self.assertEqual(analyse.cost_label(2), "de 3,5 à moins de 4")
        self.assertEqual(analyse.cost_label(4), "4,5 et plus")


class FeaturesTest(unittest.TestCase):
    def test_composition_counts_are_capped(self):
        cards = fake_cards()
        deck = ["s%02d" % i for i in range(8)]
        out = analyse.composition_features(deck, cards)
        self.assertEqual(out["sorts=4"], 1.0)
        self.assertEqual(out["batiments=0"], 1.0)
        self.assertAlmostEqual(out["coût moyen"], -0.5)

    def test_pairs_are_the_28_couples_of_a_deck(self):
        cards = fake_cards()
        deck = sorted(cards)[:8]
        out = analyse.deck_features(deck, cards, "paires")
        self.assertEqual(sum(k.startswith("paire:") for k in out), 28)
        self.assertEqual(analyse.deck_features(deck, cards, "paires"), analyse.deck_features(deck[::-1], cards, "paires"))

    def test_shape_alone_does_not_know_the_cards(self):
        cards = fake_cards()
        out = analyse.deck_features(sorted(cards)[:8], cards, "forme")
        self.assertTrue(out)
        self.assertFalse(any(k.startswith("carte:") for k in out))

    def test_rows_are_the_difference_between_decks(self):
        cards = fake_cards()
        match = {"decks": [sorted(cards)[:8], sorted(cards)[:8]], "winner": -1}
        ids, values, y = analyse.build_rows([match], cards, "composition", {})[0]
        self.assertEqual((ids, values, y), ([], [], 0.5))


class LearningTest(unittest.TestCase):
    def test_fit_finds_known_strengths(self):
        rng = random.Random(3)
        truth = [1.0, -0.5, 0.0]
        rows = []
        for _ in range(6000):
            values = [rng.choice([-1.0, 1.0]) for _ in truth]
            p = analyse.sigmoid(sum(a * b for a, b in zip(truth, values)))
            rows.append(([0, 1, 2], values, 1.0 if rng.random() < p else 0.0))
        found = analyse.fit(rows, [0.1] * 3)
        for expected, got in zip(truth + [0.0], found):
            self.assertAlmostEqual(got, expected, delta=0.1)

    def test_evaluate_a_coin_flip(self):
        loss, right = analyse.evaluate([0.0], [([], [], 1.0), ([], [], 0.0)])
        self.assertAlmostEqual(loss, math.log(2))
        self.assertAlmostEqual(right, 50.0)

    def test_composition_is_found_when_it_matters_and_checked_on_new_matches(self):
        cards = fake_cards()

        def power(deck):  # trop de sorts fait perdre, quelles que soient les cartes
            return -0.9 * max(0, analyse.role_counts(deck, cards)["sorts"] - 1)

        learning, checking = fake_matches(cards, 4000, 1, power), fake_matches(cards, 1500, 2, power)
        simple = analyse.train(learning, cards, "cartes")
        rich = analyse.train(learning, cards, "composition")
        self.assertLess(analyse.test(rich, checking, cards)[0], analyse.test(simple, checking, cards)[0])
        rate, count = analyse.favourite_rate(analyse.train(learning, cards, "forme"), checking, cards)
        self.assertGreater(rate, 70.0)
        self.assertEqual(count, 375)

    def test_gain_and_its_margin(self):
        mean, margin = analyse.gain([0.5, 0.7, 0.9], [0.4, 0.5, 0.6])
        self.assertAlmostEqual(mean, 0.2)
        self.assertAlmostEqual(margin, 1.96 * 0.1 / math.sqrt(3))

    def test_expected_rates_show_what_cards_alone_do_not_explain(self):
        cards = fake_cards()

        def power(deck):  # aucune carte spéciale : seul un deck sans sort est puni
            return -1.5 if analyse.role_counts(deck, cards)["sorts"] == 0 else 0.0

        matches = fake_matches(cards, 5000, 6, power)
        simple = analyse.train(matches, cards, "cartes")

        def group(deck, known):
            return min(analyse.role_counts(deck, known)["sorts"], 3)

        observed = analyse.rates_by_group(matches, cards, group)
        expected = analyse.expected_by_group(simple, matches, cards, group)
        self.assertLess(observed[0][1], expected[0] - 5.0)

    def test_margin_shrinks_with_more_decks(self):
        self.assertAlmostEqual(analyse.margin_of(10000), 0.98)
        self.assertGreater(analyse.margin_of(100), analyse.margin_of(1000))

    def test_checked_gap_is_bold_only_beyond_its_margin(self):
        self.assertEqual(analyse._checked_gap((10000, 53.0, 50.0)), "**+3,0 ± 1,0**")
        self.assertEqual(analyse._checked_gap((100, 53.0, 50.0)), "+3,0 ± 9,8")
        self.assertEqual(analyse._checked_gap(None), "—")

    def test_strength_by_type(self):
        cards = fake_cards()
        matches = fake_matches(cards, 3000, 8, lambda d: 0.5 * sum(c.startswith("b") for c in d))
        found = analyse.strength_by_type(analyse.train(matches, cards, "cartes"), cards)
        self.assertEqual(found["building"][0], 10)
        self.assertGreater(found["building"][1], found["troop"][1])

    def test_group_rates(self):
        cards = fake_cards()
        match = {"decks": [["s%02d" % i for i in range(8)], ["t%02d" % i for i in range(8)]], "winner": 1}
        out = analyse.rates_by_group([match], cards, lambda d, c: analyse.role_counts(d, c)["sorts"])
        self.assertEqual(out, {0: (1, 100.0), 8: (1, 0.0)})


class ReportTest(unittest.TestCase):
    def test_the_whole_analysis_writes_a_report(self):
        cards = fake_cards()
        power = lambda deck: 0.8 if "t00" in deck else 0.0
        data = analyse.analyse(fake_matches(cards, 600, 4, power), fake_matches(cards, 200, 5, power), cards)
        text = analyse.report(data)
        for part in ("# Ce qui fait un bon deck", "Rien (pile ou face)", "La composition seule", "marge à 95 %", "| Attendu |", "| Écart vérifié |", "## Force moyenne des cartes par type",
                     "### Coût moyen en élixir", "## Paires les plus marquées"):
            self.assertIn(part, text)
        self.assertIn(data["pair_ridge"], analyse.PAIR_RIDGES)


if __name__ == "__main__":
    unittest.main()
