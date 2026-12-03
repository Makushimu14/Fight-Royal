"""Tests du bilan des parties : python -m unittest discover -s outils/parties"""
import contextlib
import io
import json
import os
import tempfile
import unittest

import bilan


def match(result="win", mode="training", difficulty="normale", mine=("a",), theirs=("b",), **extra):
    entry = {"v": 1, "date": "2026-12-03 10:00:00", "mode": mode, "result": result, "reason": "Temps écoulé", "duration": 100.0,
             "decks": [{c: {} for c in mine}, {c: {} for c in theirs}], "played": [{c: 2 for c in mine}, {}]}
    if mode == "training":
        entry["difficulty"] = difficulty
    entry.update(extra)
    return entry


class LoadTest(unittest.TestCase):
    def test_broken_lines_are_counted_and_skipped(self):
        with tempfile.TemporaryDirectory() as folder:
            path = os.path.join(folder, "p.jsonl")
            with open(path, "w", encoding="utf-8") as f:
                f.write(json.dumps(match()) + "\n{coupé\n\n[1]\n" + json.dumps(match("loss")) + "\n")
            found, broken = bilan.load(path)
        self.assertEqual([m["result"] for m in found], ["win", "loss"])
        self.assertEqual(broken, 2)


class NumbersTest(unittest.TestCase):
    def test_a_draw_counts_for_half(self):
        self.assertAlmostEqual(bilan.score([match("win"), match("draw"), match("loss"), match("loss")]), 0.375)

    def test_the_margin_is_wide_with_few_games_and_narrows(self):
        low, high = bilan.interval(1.0, 3)
        self.assertLess(low, 0.5)
        self.assertEqual(high, 1.0)
        few, many = bilan.interval(0.5, 10), bilan.interval(0.5, 1000)
        self.assertGreater(few[1] - few[0], many[1] - many[0])
        self.assertEqual(bilan.interval(0.0, 0), (0.0, 1.0))

    def test_games_are_grouped_by_opponent(self):
        found = bilan.groups([match(), match(difficulty="difficile"), match(mode="ranked", elo=100)])
        self.assertEqual(sorted(found), ["Compétitif", "Entraînement difficile", "Entraînement normale"])

    def test_rare_cards_are_hidden_and_clear_gaps_marked(self):
        games = [match("loss", theirs=("fort",)) for _ in range(30)] + [match("win", theirs=("faible",)) for _ in range(30)]
        games.append(match(theirs=("rare",)))
        rows = bilan.card_rows(games, 1)
        self.assertEqual([r["card"] for r in rows], ["fort", "faible"])
        self.assertEqual([r["mark"] for r in rows], ["en dessous", "au-dessus"])

    def test_plays_per_game_are_averaged(self):
        rows = bilan.card_rows([match() for _ in range(10)], 0)
        self.assertEqual(rows[0]["played"], 2.0)
        self.assertEqual(rows[0]["mark"], "")


class ReportTest(unittest.TestCase):
    def test_few_games_are_announced_as_inconclusive(self):
        text = bilan.report([match()], names={})
        self.assertIn("trop peu pour juger", text)
        self.assertNotIn("trop peu pour juger", bilan.report([match() for _ in range(60)]))

    def test_cards_are_named_and_elo_is_shown(self):
        games = [match(mode="ranked", elo=100 + i, theirs=("b",)) for i in range(12)]
        text = bilan.report(games, 1, {"b": "Brute"})
        self.assertIn("| Brute |", text)
        self.assertIn("Meilleur : 111", text)
        self.assertIn("1 ligne(s) illisible(s)", text)

    def test_empty_and_missing_logs(self):
        self.assertIn("Aucune partie", bilan.report([]))
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            self.assertEqual(bilan.main(["--fichier", "absent.jsonl"]), 1)
        self.assertIn("Aucun journal", out.getvalue())

    def test_card_names_come_from_the_game(self):
        names = bilan.card_names()
        self.assertEqual(len(names), 100)
        self.assertEqual(names["soldat"], "Sentinelle")


if __name__ == "__main__":
    unittest.main()
