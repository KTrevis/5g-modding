"""Offline package and installation tests."""

import io
import json
import os
import shutil
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest.mock import Mock, patch

import test_install_fixture as client
import native
import client_config
import release
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey


class UpdateTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        home = Path(tmp.name).resolve()
        self.key = release.signing_key(home)
        self.root = home / "game"
        self.public = home / "public"
        self.public.mkdir()
        self.write(
            "tools/channel.json",
            client.encode(
                {"key": self.key.public_key().public_bytes_raw().hex(), "url": self.public.as_uri()}
            ),
        )
        self.write("profile/saves/save.sav", b"save")
        self.write("extract/data/a/map", b"map")
        self.write(".mods/kanto/a/1", b"ROM data")
        self.write(".mods/kanto/deleted.lua", b"old")
        self.write(".mods/kanto/eidos_mod.json", b"{}")
        self.write("game.exe", b"old")
        self.write("SDL3.dll", b"dll")
        self.write("launcher.dll", b"native launcher")
        self.write("tools/game.exe", b"old")
        self.write("tools/SDL3.dll", b"dll")
        self.write(client.STATE, self.manifest(1))
        self.raw = self.manifest(2)
        (self.public / "manifest.json").write_bytes(self.raw)

    def test_public_version_uses_release_tag_and_keeps_revision(self):
        data = {}
        with patch.dict(os.environ, GITHUB_REF_TYPE="tag", GITHUB_REF_NAME="v1.0.6"), \
                patch.object(release.time, "time_ns", side_effect=[100, 101]):
            release.stamp(data)
            self.assertEqual(data, {"version": "v1.0.6", "revision": 100})
            release.stamp(data)
            self.assertEqual(data, {"version": "v1.0.6", "revision": 101})

    def test_untagged_build_keeps_utc_stamp(self):
        for kind, name in (("branch", "v1.0.6"), ("tag", "v1.0.6-beta")):
            with patch.dict(os.environ, GITHUB_REF_TYPE=kind, GITHUB_REF_NAME=name), \
                    patch.object(release.time, "time_ns", return_value=123):
                data = {}
                release.stamp(data)
                self.assertEqual(data["version"], "19700101-000000.000000123Z")

    def test_campaign_catalog_names(self):
        data = json.loads(self.raw)["release"]
        data["mods"] = ["sample"]
        pkg = data["packages"]["sample"] = data["packages"].pop("kanto")

        def verify(filename):
            pkg["files"] = ["mods/sample/eidos_mod.json", f"mods/sample/{filename}"]
            raw = client.encode({"release": data, "signature": self.key.sign(client.encode(data)).hex()})
            return release.verify(raw, self.key.public_key())

        self.assertEqual(verify("strings.pt.txt")["mods"], ["sample"])
        for name in ("strings.portuguese.txt", "strings.pt.lua", "other.pt.txt", "../strings.pt.txt"):
            with self.subTest(name=name), self.assertRaisesRegex(ValueError, "Unsafe file name"):
                verify(name)

    def test_previous_mods_only_channel(self):
        data = release.build(None, self.public, self.key, ["navdex"])
        legacy = {k: data[k] for k in ("api", "mods", "packages", "platform", "relay_port", "revision", "version")}
        legacy["format"] = 2
        def sign():
            return client.encode({"release": legacy, "signature": self.key.sign(client.encode(legacy)).hex()})
        with self.assertRaises(ValueError):
            release.verify(sign(), self.key.public_key())
        self.assertEqual(release.verify(sign(), self.key.public_key(), previous=True)["mods"], ["navdex"])
        legacy["android"] = {}
        with self.assertRaises(ValueError):
            release.verify(sign(), self.key.public_key(), previous=True)

    def test_launcher_changelog(self):
        import changelog
        with patch.object(changelog, "read", return_value=[]):
            release.build(None, self.public, self.key, ["navdex"])
        empty = (self.public / "manifest.json").read_bytes()
        self.assertEqual(release.verify(empty, self.key.public_key())["changelog"], [])
        history = []
        for day in range(1, 8):
            history = changelog.prepend(history, [f"Release {day}"], f"2026-12-0{day}")
        self.assertEqual(len(history), 5)
        self.assertEqual(changelog.prepend(history, ["Release 7"], "2026-12-07"), history)
        for lines in ([], ["a"] * 4, ["x" * 57], ["a\nb"], ["🔥"], [""]):
            with self.assertRaises(ValueError):
                changelog.prepend(history, lines, "2026-12-08")
        with patch.object(changelog, "read", return_value=history):
            release.build(None, self.public, self.key, ["navdex"])
        raw = (self.public / "manifest.json").read_bytes()
        self.assertEqual(release.verify(raw, self.key.public_key())["changelog"], history)
        from cryptography.exceptions import InvalidSignature
        with self.assertRaises(InvalidSignature):
            release.verify(raw.replace(b"Release 7", b"Release 8"), self.key.public_key())

    def test_glitchtip_build_config(self):
        name = "KANTO_GLITCHTIP_DSN"
        dsn = "https://abc123@glitchtip.example.org/1"
        path = self.root / "glitchtip.env"
        with patch.dict(os.environ, {}, clear=True):
            with self.assertRaises(ValueError):
                native.glitchtip_dsn(self.root)
            path.write_text(f"{name}={dsn}\n")
            with self.assertRaises(ValueError):
                native.glitchtip_dsn(self.root)
            (self.root / "glitchtip.host").write_text("glitchtip.example.org\n")
            self.assertEqual(native.glitchtip_dsn(self.root), dsn)
            for invalid in ("", dsn + "2", dsn.replace("example.org", "other.example.org")):
                os.environ[name] = invalid
                with self.assertRaises(ValueError):
                    native.glitchtip_dsn(self.root)

    def test_android_defaults_remember_versions_and_signing_identity(self):
        with patch.dict(os.environ, {}, clear=True):
            self.assertEqual(client_config.android_build(self.root, None, False, True), (302, True))
            with self.assertRaises(ValueError):
                client_config.android_build(self.root, None, False, False)
            debug = {"version": 310, "certificate": "ab" * 32}
            client_config.record_android_build(self.root, debug, True)
            self.assertEqual(client_config.android_build(self.root, None, True, False), (311, True))
            client_config.record_android_build(self.root, dict(debug, version=309), True)
            self.assertEqual(client_config.android_build(self.root, None, False, True), (311, True))
            os.environ["EIDOS_KEYSTORE"] = "/test"
            self.assertEqual(client_config.android_build(self.root, None, False, False), (311, False))
            release_apk = {"version": 311, "certificate": "cd" * 32}
            client_config.record_android_build(self.root, release_apk, False)
            with self.assertRaises(ValueError):
                client_config.record_android_build(self.root, release_apk, True)
            del os.environ["EIDOS_KEYSTORE"]
            with self.assertRaises(ValueError):
                client_config.android_build(self.root, None, False, True)

    def test_required_native_features(self):
        dsn = "https://abc@glitchtip.example.org/1"
        sender = dsn.encode() + b"/envelope/ manifest.json"
        game = b"report-build writing.tmp"
        for target, marker in (("android", b"android-update.log"), ("linux", b"desktop-update.log"),
                               ("macos", b"desktop-update.log"), ("windows", b"tools/bootstrap-next.zip")):
            client_config.verify_client(game + sender + marker, target, dsn)
            with self.assertRaises(ValueError):
                client_config.verify_client(game + sender, target, dsn)
            with self.assertRaises(ValueError):
                client_config.verify_client(game + marker, target, dsn)
        client_config.verify_client(game, "windows-game")
        with self.assertRaises(ValueError):
            client_config.verify_client(sender, "windows-game")

    def test_client_channel(self):
        path = self.root / "channel.json"
        channel = {"key": "ab" * 32, "url": "https://example.test"}
        path.write_bytes(client.encode(channel))
        client_config.check_channel(path)
        for change in ({"key": "abcd"}, {"url": "file:///tmp"}, {"url": "http://"}):
            path.write_bytes(client.encode(dict(channel, **change)))
            with self.assertRaises(ValueError):
                client_config.check_channel(path)

    def test_signed_report_settings(self):
        data = json.loads(self.raw)["release"]
        policy = json.loads((release.HERE / "reports.json").read_bytes())
        for change in ({"history": 51}, {"enabled": 1}, {"dsn": "other"}):
            data["reports"] = dict(policy, **change)
            with self.assertRaises(ValueError):
                release.write_manifest(self.public, self.key, data)
        data["reports"] = dict(policy, enabled=False)
        release.write_manifest(self.public, self.key, data)
        raw = (self.public / "manifest.json").read_bytes()
        self.assertFalse(release.verify(raw, self.key.public_key())["reports"]["enabled"])

    def write(self, name, data):
        file = self.root / name
        file.parent.mkdir(exist_ok=True, parents=True)
        file.write_bytes(data)

    def manifest(self, rev, key=None):
        def pkg(files):
            return release.package(self.public, files)

        script = "deleted" if rev == 1 else "new"
        packages = {
            "engine": pkg({"game.exe": b"old" if rev == 1 else b"new", "SDL3.dll": b"dll"}),

            "kanto": pkg({"mods/kanto/eidos_mod.json": b"{}", f"mods/kanto/{script}.lua": b"old"}),
        }
        packages["engine"]["engine_version"] = 1
        data = {
            "format": 3, "min_engine": 1, "api": 7,
            "revision": rev,
            "platform": "all",
            "mods": ["kanto"],
            "packages": packages,
        }
        return client.encode(
            {"release": data, "signature": (key or self.key).sign(client.encode(data)).hex()}
        )

    def tearDown(self):
        self.assertEqual((self.root / "profile/saves/save.sav").read_bytes(), b"save")
        self.assertEqual((self.root / "extract/data/a/map").read_bytes(), b"map")
        self.assertEqual((self.root / ".mods/kanto/a/1").read_bytes(), b"ROM data")

    def test_selective_install_and_no_downgrade(self):
        with patch.object(client, "download", wraps=client.download) as get:
            self.assertEqual(client.update(self.root)["revision"], 2)
            self.assertEqual(get.call_count, 3)  # index, engine, kanto
            self.assertEqual((self.root / "tools/game.exe").read_bytes(), b"new")
            self.assertFalse((self.root / ".mods/kanto/deleted.lua").exists())
            (self.public / "manifest.json").write_bytes(self.manifest(1))
            self.assertEqual(client.update(self.root)["revision"], 2)
            self.assertEqual(get.call_count, 4)

    def test_offline_and_wrong_signer(self):
        manifest = self.public / "manifest.json"
        manifest.unlink()
        self.assertEqual(client.update(self.root)["revision"], 1)
        manifest.write_bytes(self.manifest(3, Ed25519PrivateKey.generate()))
        self.assertEqual(client.update(self.root)["revision"], 1)
        self.assertEqual((self.root / "tools/game.exe").read_bytes(), b"old")

    def test_nested_engine_update(self):
        for name in client.ENGINE:
            (self.root / name).unlink()
        self.assertEqual(client.update(self.root)["revision"], 2)
        self.assertEqual((self.root / "tools/game.exe").read_bytes(), b"new")
        self.assertEqual((self.root / "tools/SDL3.dll").read_bytes(), b"dll")
        for name in client.ENGINE:
            self.assertFalse((self.root / name).exists())

    def test_corruption(self):
        pkg = json.loads(self.raw)["release"]["packages"]["kanto"]
        (self.public / (pkg["sha256"] + ".zip")).write_bytes(b"corrupt")
        self.assertEqual(client.update(self.root)["revision"], 1)
        self.assertEqual((self.root / "tools/game.exe").read_bytes(), b"old")

    def test_interrupted_install_recovers_on_next_start(self):
        original = Path.replace

        def interrupt(path, target):
            if target == self.root / client.STATE:
                raise KeyboardInterrupt
            return original(path, target)

        with patch.object(Path, "replace", interrupt), self.assertRaises(KeyboardInterrupt):
            client.update(self.root)
        self.assertEqual((self.root / "tools/game.exe").read_bytes(), b"new")
        (self.public / "manifest.json").unlink()
        self.assertEqual(client.update(self.root)["revision"], 1)
        self.assertEqual((self.root / "tools/game.exe").read_bytes(), b"old")
        self.assertTrue((self.root / ".mods/kanto/deleted.lua").is_file())
        self.assertFalse((self.root / ".mods/kanto/new.lua").exists())

    def test_source_filter_and_determinism(self):
        self.write("mods/kanto/eidos_mod.json", b"{}")
        self.write("mods/kanto/deleted.lua", b"old")
        self.write("mods/kanto/debug.nds", b"ROM")
        self.write("mods/kanto/wb_sound_data.sdat/sdat.txt", b"private")
        self.write("mods/kanto/tests/run.lua", b"test")
        files = release.sources(self.root / "mods/kanto")
        self.assertEqual(set(files), {"mods/kanto/deleted.lua", "mods/kanto/eidos_mod.json"})
        self.assertEqual(release.package(self.public, files), release.package(self.public, files))

    def test_shared_host_and_existing_profile(self):
        self.write("tools/channel.json", client.encode({"url": "https://game.example.org:8443/kanto"}))
        settings = self.root / "profile/settings.ini"
        settings.write_bytes(
            b"[network]\r\nname = Alice\r\nrelay = old\r\nrelay_port = 4000\r\n[video]\r\nv = 1\r\n"
        )
        for _ in range(2):
            client.configure_relay(self.root, {"relay_port": 5141})
        self.assertEqual(
            settings.read_bytes(),
            b"[network]\r\nname = Alice\r\nrelay = game.example.org\r\n"
            b"relay_port = 5141\r\n[video]\r\nv = 1\r\n",
        )

    def test_shared_release_without_windows_base(self):
        with patch("release.time.time_ns", return_value=1_704_067_200_123_456_789):
            data = release.build(None, self.public, self.key)
        self.assertEqual(set(data["packages"]), set(release.DEFAULT_MODS))
        self.assertEqual(data["platform"], "all")
        installed = client.update(self.root)
        self.assertEqual(installed["version"], "20240101-000000.123456789Z")
        self.assertEqual((self.root / "tools/game.exe").read_bytes(), b"old")
        self.assertTrue((self.root / ".mods/kanto/main.lua").exists())

    def test_shared_install_never_downloads_windows_packages(self):
        self.write("eidos.exe", b"fixture")
        data = release.build(self.root, self.public, self.key)
        (self.public / (data["packages"]["engine"]["sha256"] + ".zip")).unlink()
        for platform in ("macos", "android", "ios"):
            root = self.root / platform
            self.write(platform + "/tools/channel.json", (self.root / "tools/channel.json").read_bytes())
            installed = client.update(root, platform)
            self.assertEqual(set(installed["packages"]), set(release.DEFAULT_MODS))
            self.assertTrue((root / ".mods/kanto/main.lua").exists())
            self.assertFalse((root / "game.exe").exists())
            self.assertFalse((root / "tools/update.py").exists())

    @patch("native.sys.platform", "darwin")
    @patch("native.subprocess.run")
    def test_one_module_and_channel(self, run):
        channel = self.root / "channel.json"
        native.clients({"macos", "linux", "ios", "android"}, channel, self.root)
        self.assertEqual(run.call_count, 4)
        commands = [call.args[0] for call in run.call_args_list]
        for cmd in commands:
            self.assertEqual(cmd[cmd.index("--kanto-channel") + 1], str(channel))
        self.assertNotIn("--module-only", commands[0])
        for cmd in commands[1:]:
            self.assertEqual(cmd[cmd.index("--module") + 1], self.root / "eidos/module/eidos_boot.wasm")

    @patch("native.sys.platform", "darwin")
    @patch("native.subprocess.run")
    def test_mobile_release(self, run):
        native.clients({"ios", "android"}, self.root / "channel.json", self.root, mobile_build=301)
        module, android, ios = run.call_args_list
        self.assertIn("--release", android.args[0])
        self.assertIn("--device", ios.args[0])
        for call in (android, ios):
            self.assertEqual(call.kwargs["env"]["KANTO_MOBILE_BUILD"], "301")

    @patch("native.sys.platform", "darwin")
    @patch("native.subprocess.run")
    def test_automatic_android_version_is_platform_specific(self, run):
        native.clients({"ios", "android"}, self.root / "channel.json", self.root,
                       android_version=303, android_debug=True)
        module, android, ios = run.call_args_list
        self.assertNotIn("--release", android.args[0])
        self.assertEqual(android.kwargs["env"]["KANTO_MOBILE_BUILD"], "303")
        self.assertEqual(ios.kwargs["env"], module.kwargs["env"])

    @patch("native.subprocess.run")
    def test_linux_uses_the_shared_module(self, run):
        native.clients({"linux", "linux-aarch64"}, self.root / "channel.json", self.root)
        module, linux, arm = (call.args[0] for call in run.call_args_list)
        self.assertIn("--module-only", module)
        self.assertEqual(linux[1], native.EIDOS / "linux/build.py")
        self.assertEqual(arm[1], linux[1])
        self.assertEqual(arm[arm.index("--arch") + 1], "aarch64")
        self.assertEqual(linux[linux.index("--arch") + 1], "x86_64")
        self.assertEqual(arm[arm.index("--build-dir") + 1], self.root / "linux-aarch64")
        self.assertEqual(linux[linux.index("--build-dir") + 1], self.root / "linux")

    def test_rom_tables_from_extracted_black(self):
        sys.path.insert(0, str(release.ROOT / "aletheia/tools"))
        import gendata

        extract = self.root / "black"
        self.write("black/arm9_dec.bin", bytes(0xB0000))
        self.write("black/y9.bin", bytes(119 * 32 + 4) + (0x021E8000).to_bytes(4, "little"))
        self.write("black/overlays_dec/y9_0119.bin", bytes(0x190) + bytes([0, 16]) * 24)
        with patch.object(gendata, "OUT_DIR", str(self.root / "gen")):
            native.rom_tables(extract)
            native.rom_tables(self.root / "missing")  # Nothing left to write.
        self.assertEqual((self.root / "gen/itcm_01FF8328.inc").read_text(), gendata.render(bytes(64)))
        table = (self.root / "gen/h16_ov119_021E8190.inc").read_text()
        self.assertEqual(table.split(), ["0x1000,"] * 24)

    def test_offline_bundle(self):
        data = release.build(None, self.public, self.key)
        out = self.root / "build"
        def compile_recipe(command, check):
            self.assertTrue(check)
            Path(command[-1]).write_bytes(b"recipe")
        with patch("native.subprocess.run", side_effect=compile_recipe), patch("native.resources", return_value=[]):
            with patch.dict(sys.modules, {"cache": Mock()}):
                native.bundle(self.root / "tools/channel.json", out, self.public, data)
        with zipfile.ZipFile(out / "onboarding.zip") as archive:
            self.assertEqual(archive.read("recipe.zip"), b"recipe")
            self.assertEqual(archive.read("hgss.zip"), b"recipe")
            self.assertEqual(archive.read("manifest.json"), (self.public / "manifest.json").read_bytes())
            for pkg in data["packages"].values():
                name = pkg["sha256"] + ".zip"
                self.assertEqual(archive.read(name), (self.public / name).read_bytes())
            maps = data["maps"]["sha256"] + ".zip"
            self.assertEqual(archive.read(maps), (self.public / maps).read_bytes())
            for name in ("setup", "home", "buttons"):
                self.assertIn(f"tools/ui/{name}.png", archive.namelist())
            self.assertFalse(any(name.endswith((".nds", ".key", ".exe")) for name in archive.namelist()))

    def test_catalog_and_custom_selection(self):
        catalog = release.mod_catalog()
        self.assertEqual(list(catalog)[: len(release.DEFAULT_MODS)], release.DEFAULT_MODS)
        self.assertEqual(
            set(catalog), {p.parent.name for p in (release.ROOT / "mods").glob("*/eidos_mod.json")}
        )
        with self.assertRaisesRegex(ValueError, "at least one"):
            release.build(None, self.public, self.key, [])
        with self.assertRaisesRegex(ValueError, "kanto requires .*actors"):
            release.build(None, self.public, self.key, ["kanto"])
        mods = [name for name in release.DEFAULT_MODS if name != "cinematics"]
        data = release.build(None, self.public, self.key, mods)
        self.assertEqual(data["mods"], mods)
        self.assertNotIn("cinematics", data["packages"])

    def test_follower_install_and_removal(self):
        self.assertIn("followers", release.DEFAULT_MODS)
        signed = release.build(None, self.public, self.key, ["followers", "quality-of-life"])
        self.assertGreaterEqual(signed["min_engine"], 2)
        installed = client.update(self.root)
        self.assertEqual(installed["revision"], signed["revision"])
        folder = self.root / ".mods/followers"
        table = (folder / "eidos/tables/overworld.txt").read_text().splitlines()
        self.assertEqual(sum(row.split()[2] == "kanto.followers" for row in table), 2 * 493)
        self.assertFalse((folder / "kanto.followers").exists())
        expected = {f"sprites/{i:04}-{v}.png" for i in range(494, 650) for v in ("normal", "shiny")}
        self.assertEqual(expected, {p.relative_to(folder).as_posix() for p in (folder / "sprites").iterdir()})
        for name in expected | {"credits.tsv", "license_history/LICENSE.PMDCollab_1.md"}:
            self.assertEqual((folder / name).read_bytes(), (release.ROOT / "mods/followers" / name).read_bytes())
        colours = self.root / ".mods/quality-of-life/eidos/tables/overworld-hgss-slots.txt"
        self.assertEqual(len(colours.read_text().splitlines()), 350)
        self.assertFalse((folder / "import_sprites.py").exists())
        release.build(None, self.public, self.key, ["quality-of-life"])
        self.assertEqual(client.update(self.root)["mods"], ["quality-of-life"])
        self.assertFalse(any((folder / "sprites").iterdir()))
        self.assertTrue(colours.exists())

    def test_follower_pack_name_follows_recipe(self):
        recipe = {"module": "followers", "output": "custom.bin"}
        self.assertEqual(native.web_mounts({"jobs": [recipe]}), {"custom.bin": "mods/followers/custom.bin"})
        folder = self.root / "mods/followers"
        self.write("recipes.json", json.dumps({"followers": recipe}).encode())
        table = b"0x3801 = custom.bin like 180 follower 1 normal hgss"
        with patch.object(release.generators, "HERE", self.root):
            self.assertEqual(dict(release.follower_assets(folder, table)), {})
            with self.assertRaisesRegex(ValueError, "Invalid follower sprite"):
                dict(release.follower_assets(folder, table.replace(b"custom.bin", b"other.bin")))

    def test_follower_assets_reject_invalid_sources(self):
        folder = self.root / "mods/followers"
        table = b"0x3801 = sprites/0001-normal.png like 180 follower 1 normal"
        with self.assertRaisesRegex(ValueError, "Invalid follower sprite"):
            dict(release.follower_assets(folder, table.replace(b"sprites/", b"../")))
        with self.assertRaisesRegex(ValueError, "Missing follower"):
            dict(release.follower_assets(folder, table))
        self.write("mods/followers/sprites/0001-normal.png", b"not an image")
        with self.assertRaisesRegex(ValueError, "Invalid follower PNG"):
            dict(release.follower_assets(folder, table))

    def test_all_mods(self):
        mods = list(release.mod_catalog())
        data = release.build(None, self.public, self.key, mods)
        self.assertEqual(set(data["packages"]), set(mods))
        self.assertEqual(client.update(self.root)["mods"], mods)
        translation = "mods/kanto/strings.it.txt"
        self.assertEqual((self.root / ("." + translation)).read_bytes(), (release.ROOT / translation).read_bytes())
        module = "mods/quality-of-life/mod.wasm"
        self.assertEqual((self.root / ("." + module)).read_bytes(), (release.ROOT / module).read_bytes())
        self.assertFalse((self.root / ".mods/quality-of-life/palettes.json").exists())

    def test_windows_sources_without_previous_zip(self):
        self.write("eidos.exe", b"built engine")
        self.write("bootstrap.exe", b"built bootstrap")
        private = self.public.parent / "ui"
        private.mkdir()
        (private / "home.png").write_bytes(b"custom home")
        (private / "setup.png").write_bytes(b"custom setup")
        data = release.build(self.root, self.public, self.key, ["navdex"])
        (private / "home.png").write_bytes(b"changed after signing")
        dest = self.root / "client.zip"
        with (
            patch("release.windows_tools", return_value=self.root / "bootstrap.exe"),
            patch("windows.write_runtime") as runtime,
        ):
            release.client_zip(self.root, dest, self.public, self.key, "https://example.test", self.root)
            self.assertEqual(runtime.call_args.args[2], data)
        with zipfile.ZipFile(dest) as archive:
            self.assertFalse(any(p.endswith((".py", ".pyd", "kenon-map.exe", "python.exe")) for p in archive.namelist()))
            self.assertEqual(archive.read("K5/tools/game.exe"), b"built engine")
            self.assertEqual(archive.read("K5/tools/SDL3.dll"), b"dll")
            self.assertEqual(archive.read("K5/tools/ui/launcher.dll"), b"native launcher")
            self.assertEqual(archive.read("K5/tools/ui/SDL3.dll"), b"dll")
            self.assertEqual(archive.read("K5/tools/ui/home.png"), b"custom home")
            self.assertEqual(archive.read("K5/tools/ui/setup.png"), (release.HERE / "ui/setup.png").read_bytes())
            self.assertEqual(archive.read("K5/tools/ui/buttons.png"), (release.HERE / "ui/buttons.png").read_bytes())
            self.assertEqual([p for p in archive.namelist() if p.count("/") == 1], ["K5/eidos.exe"])
            self.assertEqual(archive.read("K5/eidos.exe"), b"built bootstrap")
            self.assertIn("K5/.mods/navdex/main.lua", archive.namelist())
            self.assertFalse(any(n.startswith("K5/mods/") for n in archive.namelist()))
            self.assertEqual(archive.read("K5/tools/private-mods-v1"), b"1")
            self.assertNotIn("K5/.mods/kanto/main.lua", archive.namelist())

    def test_one_manifest_and_minimum_engine(self):
        self.write("eidos.exe", b"engine")
        data = release.build(self.root, self.public, self.key, ["navdex"])
        raw = (self.public / "manifest.json").read_bytes()
        self.assertEqual(set(json.loads(raw)), {"release", "signature"})
        self.assertEqual(client.verify(raw, self.key.public_key()), data)
        self.assertNotIn("launcher", data["packages"])
        data["min_engine"] = data["packages"]["engine"]["engine_version"] + 1
        with self.assertRaisesRegex(ValueError, "Rebuild Windows"):
            release.write_manifest(self.public, self.key, data)
        self.assertEqual((self.public / "manifest.json").read_bytes(), raw)

    def test_windows_excludes_both_rom_manifests(self):
        files = {name for _, name in native.resources(["kanto"])}
        files.update(release.sources(release.ROOT / "mods/kanto"))
        for manifest in (
            "eidos/launcher/src-tauri/src/heartgold.sha256",
            "assets/heartgold/packs.sha256",
        ):
            outputs = {
                "mods/kanto/" + line.split("  ", 1)[1]
                for line in (release.ROOT / manifest).read_text().splitlines()
            }
            self.assertFalse(files & outputs)
        self.assertNotIn("mods/kanto/a/0/0/8/1471", files)
        self.assertNotIn("mods/kanto/a/0/0/8/1560", files)  # Built by a generator.
        self.assertIn("mods/kanto/wb_sound_data.sdat/party-restored.sbnk", files)
        self.assertIn("mods/kanto/kanto.dex", files)
        self.assertFalse(list(native.resources(["navdex"])))

    def test_model_patch_shares_signed_maps_archive(self):
        import hashlib
        import model_patches

        payload = b"fixture"
        name = "mods/kanto/hgss-patches/a/2/2/9/34." + hashlib.sha256(payload).hexdigest()
        with patch.object(model_patches, "package_files", return_value=[(name, payload)]):
            self.write("eidos.exe", b"built engine")
            data = release.build(self.root, self.public, self.key)
        pkg = data["maps"]
        self.assertIn(name, pkg["files"])
        self.assertIn("mods/kanto/kanto.dex", pkg["files"])
        self.assertIn("mods/kanto/sprites/flight-wings.png", pkg["files"])
        self.assertIn("mods/kanto/sprites/burrow.png", pkg["files"])
        self.assertIn("mods/kanto/sprites/pond-splash.png", pkg["files"])
        with zipfile.ZipFile(self.public / (pkg["sha256"] + ".zip")) as archive:
            self.assertEqual(archive.read(name), payload)
        raw = (self.public / "manifest.json").read_bytes()
        self.assertEqual(client.verify(raw, self.key.public_key())["maps"], pkg)
        self.write("bootstrap.exe", b"built bootstrap")
        dest = self.root / "client.zip"
        with (
            patch("release.windows_tools", return_value=self.root / "bootstrap.exe"),
            patch("windows.write_runtime"),
        ):
            release.client_zip(self.root, dest, self.public, self.key, "https://example.test", self.root)
        with zipfile.ZipFile(dest) as archive:
            self.assertEqual(archive.read("K5/." + name), payload)

    def test_audio_settings_only_in_signed_maps(self):
        import hashlib
        import model_patches
        cfg = self.root / "mods/kanto" / model_patches.AUDIO
        cfg.parent.mkdir(parents=True, exist_ok=True)
        cfg.write_bytes(b"# test")
        name = model_patches.PREFIX + model_patches.AUDIO + "." + hashlib.sha256(cfg.read_bytes()).hexdigest()
        self.assertEqual(list(model_patches.package_files(self.root)), [(name, cfg.read_bytes())])
        cfg.write_bytes(b"invalid\x00")
        with self.assertRaises(ValueError):
            list(model_patches.package_files(self.root))
        cfg.unlink()
        self.assertFalse(list(model_patches.package_files(self.root)))

    def test_required_rom_descriptor_and_release(self):
        import hashlib
        import roms
        import struct
        import subprocess

        data = bytearray(1024)
        data[12:16] = b"TEST"
        struct.pack_into("<II", data, 72, 512, 8)
        struct.pack_into("<II", data, 512, 700, 705)
        data[700:705] = b"local"
        path = self.root / "demo.nds"
        path.write_bytes(data)
        script = self.root / "roms.py"
        shutil.copyfile(roms.__file__, script)
        config = self.root / "roms.json"
        config.write_text("[]")
        subprocess.run([sys.executable, script, path, "demo", "Demo", "--add"], check=True, capture_output=True)
        record, = json.loads(config.read_bytes())
        self.assertEqual(record["sha256"], hashlib.sha256(data).hexdigest())
        self.assertEqual(record["cache_sha256"], hashlib.sha256(struct.pack("<II",1,5)+b"local").hexdigest())
        with patch.object(roms, "CONFIG", config):
            signed = release.build(None, self.public, self.key, ["actors"])
            self.assertEqual(signed["min_engine"], 4)
            self.assertEqual(signed["roms"], [record])
            self.assertNotIn(str(path), str(signed))
            self.assertFalse(any(name.endswith(".nds") for name in signed["packages"]["actors"]["files"]))
        for invalid in ([record, record], [dict(record, optional=True)], [dict(record, id="../profile")]):
            with self.assertRaises(ValueError):
                roms.validate(invalid)
        struct.pack_into("<I", data, 516, 2000)
        path.write_bytes(data)
        with self.assertRaises(ValueError):
            roms.describe(path, "demo", "Demo")

    def test_signed_generators_ship_code_and_art_only(self):
        import hashlib
        import generators

        data = release.build(None, self.public, self.key)
        self.assertGreaterEqual(data["min_engine"], 5)
        pkg = data["maps"]
        with zipfile.ZipFile(self.public / (pkg["sha256"] + ".zip")) as maps:
            name, = [n for n in maps.namelist() if n.startswith(generators.PREFIX)]
            raw = maps.read(name)
            self.assertEqual(name, generators.PREFIX + hashlib.sha256(raw).hexdigest())
            self.assertNotIn("mods/kanto/kanto.badges", maps.namelist())
            self.assertNotIn("mods/kanto/kanto.badgecase", maps.namelist())
        with zipfile.ZipFile(io.BytesIO(raw)) as archive:
            jobs = json.loads(archive.read("recipes.json"))
            alert, = [job for job in jobs if job["module"] == "alert"]
            self.assertEqual(alert["inputs"], ["raw/a/1/0/3"])
            self.assertEqual(alert["output"], "hgss/overworld/65534.png")
            for package in (pkg, data["packages"]["kanto"]):
                self.assertNotIn("mods/kanto/" + alert["output"], package["files"])
            groups = json.loads(archive.read("groups.json"))
            self.assertEqual(len(groups), 9)
            modules = set(groups.values()) | {job["module"] for job in jobs}
            for module in modules:
                self.assertEqual(archive.read(module + ".wasm")[:4], b"\0asm")
            self.assertEqual(set(archive.namelist()),
                             {"groups.json", "outputs.json", "recipes.json"}
                             | {module + ".wasm" for module in modules}
                             | {name + ext for name in generators.BADGES for ext in (".png", ".glb")})
        mod = data["packages"]["kanto"]
        with zipfile.ZipFile(self.public / (mod["sha256"] + ".zip")) as archive:
            self.assertEqual(archive.read("mods/kanto/diploma_art.lua"), b"return {}\n")
            for name in ("slot_panel", "slot_tiles", "slot_painter"):
                self.assertNotIn(f"mods/kanto/{name}.lua", archive.namelist())
                fallback = archive.read(f"mods/kanto/generated/{name}.lua")
                self.assertLess(len(fallback), 200)
                self.assertIn(f'return require("{name}")'.encode(), fallback)

    def test_maps_are_signed_beside_the_mods(self):
        data = release.build(None, self.public, self.key)
        files = set(data["maps"]["files"])
        self.assertIn("mods/kanto/kanto.dex", files)
        self.assertTrue(any(name.startswith("mods/kanto/a/0/0/8/") for name in files))
        self.assertFalse(files & native.imported_files())
        self.assertFalse(any(name.endswith((".sseq", ".swar", ".sbnk", ".ini")) for name in files))
        raw = (self.public / "manifest.json").read_bytes()
        self.assertEqual(client.verify(raw, self.key.public_key())["maps"], data["maps"])
        # Clients without map support still install the mods.
        self.assertEqual(client.update(self.root)["revision"], data["revision"])
        self.assertTrue((self.root / ".mods/kanto/main.lua").is_file())
        self.assertNotIn("maps", release.build(None, self.public, self.key, ["navdex"]))
        for name in ("mods/kanto/a/" + "x" * 80 + " copy", "mods/kanto/MAIN.lua"):
            with (
                patch("release.maps", return_value=[(self.root / "tools/game.exe", name)]),
                self.assertRaisesRegex(ValueError, "Invalid map file name"),
            ):
                release.build(None, self.public, self.key)

    def test_build_cache_separates_checkouts(self):
        self.assertEqual(native.build_directory(self.root), self.root / "build")
        self.write("build/eidos/module/CMakeCache.txt", b"CMAKE_HOME_DIRECTORY:INTERNAL=/another/eidos")
        self.assertNotEqual(native.build_directory(self.root), self.root / "build")

    def test_qol_candy(self):
        files = {name for _, name in native.resources(["quality-of-life"])}
        self.assertIn("mods/quality-of-life/a/0/2/4/677", files)
        self.assertNotIn("mods/quality-of-life/a/0/2/4/50", files)
        for bank in (53, 54, 279, 280):
            self.assertIn(f"mods/quality-of-life/a/0/0/2/{bank}.msg", files)
        source = release.sources(release.ROOT / "mods/quality-of-life")
        self.assertIn("mods/quality-of-life/eidos/tables/reusable_items.txt", source)
        self.assertIn("quality-of-life", release.DEFAULT_MODS)
        release.build(None, self.public, self.key, ["quality-of-life"])
        client.update(self.root)
        for name in ("main.lua", "eidos_mod.json", "unsellable_items.txt"):
            installed = self.root / ".mods/quality-of-life" / name
            self.assertEqual(installed.read_bytes(), source[f"mods/quality-of-life/{name}"])
        meta = json.loads(source["mods/quality-of-life/eidos_mod.json"])
        self.assertIn("unsellable_items unsellable_items.txt", meta["tables"])
        rows = source["mods/quality-of-life/unsellable_items.txt"].decode().splitlines()
        self.assertEqual([r for r in rows if r and not r.startswith("#")], ["677 = 1"])

    def test_real_mod_set(self):
        self.write("eidos.exe", b"fixture")
        data = release.build(self.root, self.public, self.key, release.DEFAULT_MODS)
        self.write("bootstrap.exe", b"bootstrap")
        self.write("_deps/yoga-src/LICENSE", b"Yoga")
        self.write("_deps/lua54-src/doc/readme.html", b"Lua")
        self.write("CMakeCache.txt", f"SDL3_PREFIX:PATH={self.root}/sdl\n".encode())
        self.write("LICENSE.txt", b"SDL")
        dest = self.root / "windows.zip"
        release.client_zip(self.root, dest, self.public, self.key, "https://example.test", self.root,
                           bootstrap=self.root / "bootstrap.exe")
        with (
            zipfile.ZipFile(self.public / (data["maps"]["sha256"] + ".zip")) as archive,
            zipfile.ZipFile(dest) as client_zip,
        ):
            # A fresh Windows install marks this revision as installed before its first update.
            self.assertEqual(len(client_zip.namelist()), len(set(client_zip.namelist())))
            for name in data["maps"]["files"]:
                self.assertEqual(client_zip.read("K5/." + name), archive.read(name), name)
            for path in (release.ROOT / "mods/navdex/a").rglob("*"):
                if path.is_file():
                    name = "mods/kanto/" + path.relative_to(release.ROOT / "mods/navdex").as_posix()
                    prefix = (release.ROOT / name).read_bytes() if path.suffix == ".msg" else b""
                    self.assertEqual(archive.read(name), prefix + path.read_bytes())
        kanto = data["packages"]["kanto"]["files"]
        self.assertIn("mods/kanto/eidos/tables/battle_spots.txt", kanto)
        self.assertIn("mods/kanto/field_margins.txt", kanto)
        self.assertIn("mods/kanto/languages.txt", kanto)
        self.assertIn("mods/kanto/campaign/services.lua", kanto)
        self.assertIn("mods/navdex/main.lua", data["packages"]["navdex"]["files"])
        self.assertIn("mods/scenario-kit/quest.lua", data["packages"]["scenario-kit"]["files"])
        self.assertIn("mods/scenario-kit/services.lua", data["packages"]["scenario-kit"]["files"])


if __name__ == "__main__":
    unittest.main()
