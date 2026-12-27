"""Opt-in desktop integration test. Uses the development host and loopback only."""
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[1]


@unittest.skipUnless(os.environ.get("KANTO_REPORT_GAME_TEST"), "requires prepared Eidos assets")
class GameReports(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.game = os.environ.get("GAME") or subprocess.check_output(
            ["python3", "eidos/tools/play_build.py"], cwd=ROOT, text=True
        ).strip()

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.fixture = self.root / "fixture"
        self.fixture.mkdir()
        (self.fixture / "eidos_mod.json").write_text(
            '{"id":"fixture","name":"Reporter test","version":"1.0.0","api":7,"lua":"main.lua"}'
        )
        (self.fixture / "main.lua").write_text(
            'local function inner() error("PRIVATE /Users/Alice/pokeblack.sav") end\n'
            'local function outer() inner() end\n'
            'Mod.OnFrame(function(n)\n'
            '    if n < 20 then coroutine.resume(coroutine.create(outer)) else error("PRIVATE") end\n'
            'end)\n'
        )

    def launch(self, mode, crash="", campaign=False):
        profile = self.root / mode
        queue = profile / "reports"
        (profile / "saves").mkdir(parents=True)
        (profile / "settings.ini").write_text("[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n")
        common = subprocess.check_output(
            ["git", "rev-parse", "--path-format=absolute", "--git-common-dir"], cwd=ROOT, text=True
        ).strip()
        save = os.environ.get("SAVE") or Path(common).parent / "eidos/build-play/profile/saves/pokeblack.sav"
        shutil.copyfile(save, profile / "saves/pokeblack.sav")
        mods = ROOT / "mods/kanto" if campaign else self.fixture
        args = ["./play-test", "--mods", mods, "--window", "--layout", "one",
                "--profile-dir", profile, "--frames", "400" if campaign else "140"]
        env = dict(os.environ, TMPDIR=str(self.root), GAME=self.game, EIDOS_REPORT_TEST=mode, EIDOS_DEBUG_CRASH=crash)
        with (profile / "log").open("w") as log:
            process = subprocess.Popen(args, cwd=ROOT, env=env, stdout=log,
                                       stderr=subprocess.STDOUT, start_new_session=True)
            try:
                if crash.endswith(":hang"):
                    start = time.monotonic()
                    while time.monotonic() - start < 40 and process.poll() is None:
                        if any(b"\nfreeze\n" in f.read_bytes() for f in queue.glob("*.evt")):
                            self.assertGreaterEqual(time.monotonic() - start, 15)
                            break
                        time.sleep(0.25)
                else:
                    status = process.wait(timeout=90)
                    self.assertEqual(bool(status), bool(crash))
            finally:
                if process.poll() is None:
                    # The hung SDL thread cannot handle a quit event. Stop the
                    # entire isolated test group, including the launcher child.
                    os.killpg(process.pid, signal.SIGKILL)
                    process.wait(timeout=5)
        self.assertTrue((queue / "consent").exists())
        return queue

    def send(self, queue):
        subprocess.run(["cargo", "test", "--locked", "local_game_queue", "--", "--ignored"],
                       cwd=ROOT / "updates/core", env=dict(os.environ, EIDOS_REPORT_FIXTURE=str(queue)),
                       check=True, timeout=90)
        self.assertFalse(list(queue.glob("*.evt")))

    def test_errors(self):
        queue = self.launch("yes", "110:trap")
        events = [f.read_bytes() for f in queue.glob("*.evt")]
        self.assertEqual(len(events), 3)
        self.assertEqual(sum(b"\nlua\n" in e for e in events), 2)
        self.assertTrue(any(b"main.lua:1 main.lua:2" in e for e in events))
        self.assertTrue(any(b"\ntrap-" in e for e in events))
        for text in [b"PRIVATE", b"Alice", b".sav", b"/Users/"]:
            self.assertNotIn(text, b"".join(events))
        self.send(queue)
        declined = self.launch("no", "110:trap")
        self.assertEqual((declined / "consent").read_text(), "no")
        self.assertFalse(list(declined.glob("*.evt")))

    def test_context(self):
        manifest = self.fixture / "eidos_mod.json"
        manifest.write_text(manifest.read_text().replace('"api":7', '"state":"kanto-lab","api":7'))
        (self.fixture / "main.lua").write_text(
            'local function demo() end\n'
            'Mod.OnFrame(function(n)\n'
            '    Mod.ReportContext(391,5,0,5,"parcel",true,"Alice","intro",demo,"102")\n'
            '    Mod.ReportAction(1)\n'
            'end)\n'
        )
        queue = self.launch("yes", "110:trap")
        event, = queue.glob("*.evt")
        raw = event.read_text()
        self.assertNotIn("Alice", raw)
        fields = raw.splitlines()[6].split("|")
        self.assertEqual(fields[0], "391 5 0 5 parcel")
        self.assertEqual(fields[3:6], ["intro", "main.lua:1", "102"])
        trail = fields[-1].split(",")
        self.assertEqual(len(trail), 50)
        self.assertTrue(all(entry.endswith(":203:1") for entry in trail))
        self.send(queue)

    def test_freeze(self):
        queue = self.launch("yes", "110:hang")
        self.assertEqual(sum(b"\nfreeze\n" in f.read_bytes() for f in queue.glob("*.evt")), 1)
        self.send(queue)

    def test_feedback(self):
        queue = self.launch("form", campaign=True)
        self.assertTrue(any(b"\nLocal test\n\x89PNG" in f.read_bytes() for f in queue.glob("*.evt")))
        self.send(queue)


if __name__ == "__main__":
    unittest.main()
