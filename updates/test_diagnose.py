"""Offline diagnostic tests. No VPS, DSN or personal profile required."""
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import diagnose
import symbolize


class Diagnostics(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.row = dict(issue=3, event="a"*32, kind="trap-5", time="2026-12-27T13:22:28Z",
                        tags={"build":"b"*24, "platform":"macOS"},
                        extra={"trace":"0x12 0x31", "map":391, "game":{"turn":3},
                               "history":[{"message":"map.enter", "data":{"frame":7,"value":391}}]})

    def test_packet(self):
        archive = self.root / ("b"*24 + ".map")
        archive.write_text("0x100000010 0x10 [  7] _host_trap\n# Dead Stripped Symbols\n"
                           "0x100000030 0x10 [  8] _unlinked\n")
        report = diagnose.packet(diagnose.clean(self.row), [self.root], self.root)
        self.assertIn("_host_trap+0x2", report.read_text())
        self.assertIn("0x31 ?", report.read_text())
        self.assertIn("map.enter  391", report.read_text())
        self.assertNotIn("_unlinked", report.read_text())
        self.assertEqual(report.parent.stat().st_mode & 0o777, 0o700)

    def test_no_report_paths_or_comments(self):
        self.row["tags"].update(build="../Alice", engine_git="--help")
        self.row["extra"].update(comment="Alice", trace="/Users/Alice/file.lua:8 0x12", name="Alice")
        data = diagnose.clean(self.row)
        self.assertNotIn("Alice", json.dumps(data))
        self.assertIn("Missing", diagnose.resolve(data, [self.root])[1])
        self.assertIn("unavailable", diagnose.sources(data, [])[0])

    def test_lua_and_missing_metadata(self):
        self.row["extra"] = {"trace":"quest.lua:80"}
        data = diagnose.clean(self.row)
        self.assertEqual(diagnose.resolve(data, [self.root])[0], ["quest.lua:80"])
        self.assertFalse(data["history"])

    def test_ssh_settings(self):
        with (
            patch.object(diagnose, "HOME", self.root),
            patch.object(diagnose, "triage", return_value=[]) as triage,
            patch("sys.argv", ["diagnose.py", "--list"]),
            patch("sys.stdout", new_callable=io.StringIO),
            patch("sys.stderr", new_callable=io.StringIO) as stderr,
        ):
            with self.assertRaises(SystemExit) as error:
                diagnose.main()
            self.assertEqual(error.exception.code, 2)
            self.assertIn("--server user@host", stderr.getvalue())
            triage.assert_not_called()
            (self.root / "vps.json").write_text(json.dumps({"target": "local-alias", "ssh_port": 2222}))
            diagnose.main()
            self.assertEqual(triage.call_args.args, ("local-alias", 2222))
            with patch("sys.argv", ["diagnose.py", "--list", "--server", "another-alias"]):
                diagnose.main()
            self.assertEqual(triage.call_args.args, ("another-alias", None))

    def test_read_only(self):
        with patch("subprocess.check_output", return_value=json.dumps(self.row)) as call:
            diagnose.fetch(3, self.row["event"], "player@server", 2222)
            query = call.call_args.kwargs["input"]
            self.assertIn("BEGIN READ ONLY", query)
            self.assertIn("project_id=1", query)
            self.assertIn("e.event_id =", query)
            self.assertIn("LIMIT 1", query)
            with self.assertRaises(ValueError):
                diagnose.fetch(3, None, "-oProxyCommand=bad", None)
            self.assertEqual(call.call_count, 1)

    def test_triage_scope(self):
        with patch("subprocess.check_output", return_value="") as call:
            self.assertEqual(diagnose.triage("server", None, hours=24, limit=3, crashes=True), [])
            query = call.call_args.kwargs["input"]
            for term in ("BEGIN READ ONLY", "project_id=1", "ix.status=0", "24 hours", "playtest",
                         "trap|fault", "count(DISTINCT event_id)", "LIMIT 3"):
                self.assertIn(term, query)
            for invalid in (dict(limit=0), dict(hours=-1), dict(compare=["a", "a"]),
                            dict(compare=["a", "bad'query"])):
                with self.assertRaises(ValueError):
                    diagnose.triage("server", None, **invalid)
            self.assertEqual(call.call_count, 1)

    def test_compare_releases(self):
        row = dict(issue=3, baseline=1, candidate=3, release="kanto@local+1", kind="trap-5")
        with patch("subprocess.check_output", return_value=json.dumps(row)) as call:
            result = diagnose.triage("server", None, compare=["kanto@smoke+1", "kanto@local+1"],
                                     include_tests=True)
            self.assertEqual(result[0]["delta"], 2)
            query = call.call_args.kwargs["input"]
            self.assertIn("candidate_event", query)
            self.assertIn("baseline_event", query)
            self.assertNotIn("playtest", query)

    def test_android_map(self):
        self.assertEqual(list(symbolize.entries(["  100  100  20  4  host_stop"])), [(256,32,"host_stop")])


if __name__ == "__main__":
    unittest.main()
