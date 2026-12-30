"""Offline tests for native symbol parsing."""
import unittest

import symbolize


class SymbolizeTests(unittest.TestCase):
    def test_android_map(self):
        self.assertEqual(list(symbolize.entries(["  100  100  20  4  host_stop"])), [(256,32,"host_stop")])


if __name__ == "__main__":
    unittest.main()
