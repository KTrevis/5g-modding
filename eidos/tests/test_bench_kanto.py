#!/usr/bin/env python3
"""Verify presentation timing without a GPU, a ROM or a running game."""
import unittest

from bench_kanto import measure


class BenchTiming(unittest.TestCase):
    def test_intervals(self):
        # Two presentations per tick. The slow first quarter is warm-up.
        times = [90] * 40 + [6] * 113 + [12] * 7
        trace = "".join(f"eidos: frame_ns {t * 1000000} 500000\n" for t in times)
        log = f"eidos: frame_ns 99000000 0\nbench:begin-428\n{trace}bench:end-428\n{trace}"
        result = measure(log, 428)
        self.assertEqual(result["frames"], 120)
        self.assertEqual(result["intervals_ms"], times[40:])
        self.assertEqual(result["p95_ms"], 12)
        self.assertAlmostEqual(result["fps"], 120000 / sum(times[40:]))

    def test_older_host(self):
        log = "bench:begin-433\neidos: fps 30.0,\neidos: fps 60.0,\neidos: fps 120.0,\nbench:end-433"
        result = measure(log, 433)
        self.assertEqual(result["frames"], 240)
        self.assertAlmostEqual(result["fps"], 80)
        self.assertIsNone(result["p95_ms"])

    def test_missing_or_incomplete_sample(self):
        for log in ("", "bench:begin-4420\nbench:end-4420", "bench:begin-442\nbench:end-442",
                    "bench:begin-442\neidos: frame_ns 1000 0\nbench:end-442"):
            with self.assertRaisesRegex(ValueError, "442"):
                measure(log, 442)


if __name__ == "__main__":
    unittest.main()
