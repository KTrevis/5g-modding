"""Offline Discord release tests. Never contact either service."""
import json
from pathlib import Path
import runpy
import unittest
from unittest.mock import patch

script = runpy.run_path(str(Path(__file__).resolve().parents[1] / "scripts/release/announce"))
announce = script["announce"]
discord = script["discord"]
messages = script["messages"]
URL = "https://discord.com/api/webhooks/123/fake"
RELEASE = dict(id=33, tag_name="v1.2.3", draft=False, prerelease=False,
               body="## Changes\n- Hello @everyone", html_url="https://example.org/release")


class Announcement(unittest.TestCase):
    def test_skip_discord_at_publication_or_during_build(self):
        quiet = dict(RELEASE, body="Fixes\n\n<!-- [skip_discord] -->")
        normal = dict(RELEASE, body=None)
        for event, latest in ((quiet, normal), (normal, quiet), (quiet, quiet)):
            with self.subTest(event=event, latest=latest):
                api = unittest.mock.Mock(return_value=latest)
                send = unittest.mock.Mock()
                with patch.dict(announce.__globals__, api=api, discord=send):
                    announce(event, "sha", "")
                api.assert_called_once_with("releases/latest")
                send.assert_not_called()

    def test_long_changelog(self):
        body = "## Changes\n" + "- 🎉 New feature\n" * 250 + "🍬" * 2300
        parts = list(messages(dict(RELEASE, body=body + "\n[force_full_rebuild]")))
        self.assertEqual(len(parts), 2)
        text = ""
        for part in parts:
            self.check_limits(part)
            text += part.get("content", "") + "".join(e["description"] for e in part["embeds"])
        self.assertEqual(text.count("🎉"), 250)
        self.assertEqual(text.count("🍬"), 2300)
        self.assertNotIn("force_full_rebuild", text)
        self.assertIn("v1.2.3", parts[0]["content"])
        self.assertIn(RELEASE["html_url"], parts[0]["content"])
        reminder = "Already installed? Just restart the game to update."
        self.assertIn(reminder, parts[0]["content"])
        self.assertNotIn(reminder, parts[1].get("content", ""))

    def check_limits(self, part):
        size = script["units"]
        self.assertLessEqual(size(part.get("content", "")), 2000)
        lengths = [size(e["description"]) for e in part.get("embeds", [])]
        self.assertTrue(all(0 < n <= 4096 for n in lengths))
        self.assertLessEqual(sum(lengths), 6000)

    def test_single_post(self):
        for length in (0, 4096, 4097, 6000, 6001, 7800):
            body = "x" * length
            part, = messages(dict(RELEASE, body=body))
            self.check_limits(part)
            intro, = messages(dict(RELEASE, body=""))
            text = part["content"].removeprefix(intro["content"]).strip()
            self.assertEqual(text + "".join(e["description"] for e in part.get("embeds", [])), body)

    @patch("http.client.HTTPSConnection")
    def test_destination_mentions_and_rate_limit(self, connect):
        conn = connect.return_value
        response = conn.getresponse.return_value
        response.status = 200
        response.read.return_value = b'{"channel_id":"wrong"}'
        with self.assertRaises(ValueError):
            discord(URL)
        self.assertEqual(conn.request.call_args.args[0], "GET")
        with self.assertRaises(ValueError):
            discord(URL.replace("discord.com", "example.org"))
        response.read.return_value = json.dumps(dict(id="1", channel_id=script["CHANNEL"],
                                                      guild_id=script["GUILD"], type=1)).encode()
        self.assertEqual(discord(URL), "1")
        limited = unittest.mock.Mock(status=429)
        limited.read.return_value = b'{"retry_after":1.5}'
        conn.getresponse.side_effect = [limited, response]
        with patch("time.sleep") as wait:
            discord(URL, {"content": RELEASE["body"]})
            wait.assert_called_once_with(1.5)
        method, path, body, _ = conn.request.call_args.args
        self.assertEqual(method, "POST")
        self.assertTrue(path.endswith("?wait=true"))
        self.assertEqual(json.loads(body)["allowed_mentions"], {"parse": []})

    def test_resume_and_skip(self):
        release = dict(RELEASE, body="x" * 8100)
        history = []

        def api(path, *args):
            if path == "releases/latest":
                return release
            if path.startswith("commits/"):
                return [history]
            self.assertEqual(path, "statuses/sha")
            history.insert(0, dict(a.split("=", 1) for a in args if "=" in a))

        with patch.dict(announce.__globals__, api=api), patch("http.client.HTTPSConnection") as conn:
            response = conn.return_value.getresponse.return_value
            response.status = 200
            ok = json.dumps(dict(id="1", channel_id=script["CHANNEL"],
                                 guild_id=script["GUILD"], type=1)).encode()
            response.read.side_effect = [ok, ok, TimeoutError(), ok, ok]
            with self.assertRaises(TimeoutError):
                announce(RELEASE, "sha", URL)
            self.assertEqual(len(history), 1)
            announce(RELEASE, "sha", URL)
            self.assertEqual(len(history), 2)
            announce(RELEASE, "sha", URL)
            self.assertEqual(conn.call_count, 5)
            release["body"] = "changed"
            with self.assertRaises(ValueError):
                announce(RELEASE, "sha", URL)

    def test_unpublished_or_stale(self):
        for change in (dict(id=123), dict(draft=True), dict(prerelease=True)):
            with patch.dict(announce.__globals__, api=lambda path: dict(RELEASE, **change)):
                with self.assertRaises(ValueError):
                    announce(RELEASE, "sha", URL)
