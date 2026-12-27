#!/usr/bin/env python3
"""wasm_weakcheck.py reads the objects the build makes, not those left behind."""

import os
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import wasm_weakcheck


class ObjectFiles(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.build = tmp.name
        self.top = os.path.join(tmp.name, "CMakeFiles")
        os.mkdir(self.top)
        for name in ("live.c.obj", "removed.c.obj", "notes.txt"):
            open(os.path.join(self.top, name), "w").close()

    def names(self):
        return sorted(os.path.basename(p) for p in wasm_weakcheck.object_files(self.top))

    @unittest.skipUnless(shutil.which("ninja"), "needs ninja")
    def test_ninja_leaves_out_removed_sources(self):
        with open(os.path.join(self.build, "build.ninja"), "w") as f:
            f.write("rule cc\n  command = true\nbuild CMakeFiles/live.c.obj: cc\n")
        self.assertEqual(self.names(), ["live.c.obj"])

    def test_other_generators_read_every_object(self):
        self.assertEqual(self.names(), ["live.c.obj", "removed.c.obj"])


if __name__ == "__main__":
    unittest.main()
