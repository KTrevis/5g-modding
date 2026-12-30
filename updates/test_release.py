"""Offline publication and install tests. Run with the deployment dependencies."""

import argparse
from contextlib import nullcontext
import io
import json
import os
import runpy
import shutil
import sys
import tarfile
import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest.mock import Mock, patch

import test_install_fixture as client
import native
import client_config
import release
import windows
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
        query = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["published_notes"]
        self.write("channel.json", client.encode({
            "key": self.key.public_key().public_bytes_raw().hex(), "url": "https://example.test"
        }))
        with patch.dict(query.__globals__, urlopen=Mock(return_value=io.BytesIO(raw))):
            self.assertEqual(query(self.root)["changelog"], history)
        from cryptography.exceptions import InvalidSignature
        with self.assertRaises(InvalidSignature):
            release.verify(raw.replace(b"Release 7", b"Release 8"), self.key.public_key())

    def test_glitchtip_build_config(self):
        name = "KANTO_GLITCHTIP_DSN"
        dsn = "https://abc123@glitchtip.nikev.fr/1"
        path = self.root / "glitchtip.env"
        with patch.dict(os.environ, {}, clear=True):
            with self.assertRaises(ValueError):
                native.glitchtip_dsn(self.root)
            path.write_text(f"{name}={dsn}\n")
            self.assertEqual(native.glitchtip_dsn(self.root), dsn)
            for invalid in ("", dsn + "2", dsn.replace("nikev.fr", "example.org")):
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
        dsn = "https://abc@glitchtip.nikev.fr/1"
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

    def test_one_vps_prompt_for_both_services_and_local_build(self):
        deploy = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))
        args = argparse.Namespace(
            action="relay", target=None, host=None, ssh_port=2222, port=5141, local_only=False, url=None
        )
        with patch("subprocess.check_output", return_value="hostname 192.0.2.18\n") as ssh:
            config = deploy["server_settings"](args, {}, lambda _: "user@vps")
            args.ssh_port = args.port = None
            for args.action in ("game", "build"):
                config = deploy["server_settings"](args, config, self.fail)
                self.assertEqual(
                    (config["host"], config["ssh_port"], config["relay_port"], config["game_port"]),
                    ("192.0.2.18", 2222, 5141, 8080),
                )
            ssh.assert_called_once()
        args.port = 5141
        with self.assertRaises(ValueError):
            deploy["server_settings"](args, config, self.fail)

    def test_edit_ssh_without_password_prompt(self):
        settings = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["server_settings"]
        args = argparse.Namespace(
            action="game", target=None, host=None, ssh_port=None, port=None, local_only=False, url=None
        )
        saved = {"target": "player@vps", "ssh_port": 2222, "host": "public.example", "game_port": 8888}
        ask = Mock(side_effect=["admin@vps", "2200"])
        edited = settings(args, saved, ask, interactive=True)
        self.assertEqual([call.args[1] for call in ask.call_args_list], ["player@vps", "2222"])
        self.assertEqual((edited["target"], edited["ssh_port"]), ("admin@vps", 2200))
        self.assertEqual((edited["host"], edited["game_port"]), ("public.example", 8888))
        self.assertEqual(saved["target"], "player@vps")
        args.action = "relay"
        ask = Mock(side_effect=["other", ""])
        with patch("subprocess.check_output", return_value="hostname other.example\n"):
            changed = settings(args, edited, ask, interactive=True)
        self.assertEqual((changed["host"], changed["ssh_port"]), ("other.example", None))
        self.assertEqual([call.args[1] for call in ask.call_args_list], ["admin@vps", "2200"])
        args.action = "build"
        settings(args, saved, self.fail, interactive=True)

    @unittest.skipUnless(shutil.which("zsh") and shutil.which("sha256sum"), "requires zsh and sha256sum")
    def test_zsh_publish_empty_server_then_unchanged_packages(self):
        publish = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["publish"]
        remote = self.root / ".kanto-updates/public"
        remote.mkdir(parents=True)
        for cmd in ("docker", "flock"):
            self.write(cmd, b"#!/bin/sh\nexit 0\n")
            (self.root / cmd).chmod(0o700)
        shell = ["env", f"HOME={self.root}", f"PATH={self.root}:{os.environ['PATH']}", "zsh", "-fc"]
        for count in (1, 0):
            data = release.build(None, self.public, self.key, ["navdex"])
            console = Mock()
            publish(shell, self.public, data, self.key, "0.0.0.0:8080", console)
            self.assertIn(f"{count} packages to upload", console.print.call_args_list[0].args[0])
            self.assertEqual(
                (remote / "manifest.json").read_bytes(), (self.public / "manifest.json").read_bytes()
            )
            self.assertEqual(len(list(remote.glob("*.zip"))), 1)
            self.assertFalse(list(remote.parent.glob(".stage-*")))

    @unittest.skipUnless(shutil.which("zsh") and shutil.which("sha256sum"), "requires zsh and sha256sum")
    def test_reports_only_preserves_live_packages(self):
        publish = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["publish_reports"]
        remote = self.root / ".kanto-updates/public/manifest.json"
        self.write(".kanto-updates/public/manifest.json", self.raw)
        self.write("flock", b"#!/bin/sh\nexit 0\n")
        (self.root / "flock").chmod(0o700)
        shell = ["env", f"HOME={self.root}", f"PATH={self.root}:{os.environ['PATH']}", "zsh", "-fc"]
        raw = publish(shell, self.key)
        self.assertEqual(raw, remote.read_bytes())
        updated = release.verify(raw, self.key.public_key())
        self.assertEqual(updated.pop("reports"), json.loads((release.HERE / "reports.json").read_bytes()))
        self.assertGreater(updated["revision"], 2)
        updated["revision"] = 2
        self.assertEqual(updated, json.loads(self.raw)["release"])
        self.assertEqual(publish(shell, self.key), raw)

    def test_preferences(self):
        deploy = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))
        save = deploy["save_settings"]
        read = deploy["saved_settings"]
        mods = ["navdex"]
        server = {"target": "player@vps", "ssh_port": 2222, "host": "vps"}
        save(self.root, {}, server, False, mods)
        self.assertEqual(read(self.root), {**server, "mods": mods})
        self.assertEqual((self.root / "vps.json").stat().st_mode & 0o777, 0o600)
        save(self.root, read(self.root), {"host": "localhost"}, True, ["kanto"])
        self.assertEqual(read(self.root), {**server, "mods": ["kanto"]})
        save(self.root, read(self.root), read(self.root), False, None)
        self.assertEqual(deploy["mod_preferences"](self.root, read(self.root), []), ["kanto"])
        self.assertEqual(deploy["mod_preferences"](self.root, {"extra": mods}, ["kanto"]), ["kanto", *mods])

    def test_restore_signed_selection(self):
        deploy = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))
        release.build(None, self.public, self.key, ["navdex"])
        self.assertEqual(deploy["mod_preferences"](self.public.parent, {}, []), ["navdex"])

    @unittest.skipUnless(sys.platform == "darwin", "macOS Keychain")
    def test_ssh_prompt(self):
        from ssh_prompt import answer

        attempt = self.root / "attempt"
        store = Mock()
        store.get_password.return_value = "saved"
        with patch("getpass.getpass", return_value="replacement") as ask:
            prompt = "player@vps's password: "
            self.assertEqual(answer(prompt, "vps:2222", attempt, store), "saved")
            ask.assert_not_called()
            self.assertEqual(answer(prompt, "vps:2222", attempt, store), "replacement")
            answer("Verification code: ", "vps:2222", attempt, store)
            self.assertEqual(store.get_password.call_count, 1)
            self.assertEqual(store.set_password.call_count, 1)

    def test_legacy_config(self):
        deploy = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))
        self.write("relay.json", client.encode({"target": "vps", "port": 5141, "ssh_port": 2222}))
        self.write(
            "game.json", client.encode({"target": "vps", "port": 8181, "url": "http://192.0.2.18:8181"})
        )
        cfg = deploy["saved_settings"](self.root)
        self.assertEqual((cfg["relay_port"], cfg["game_port"], cfg["ssh_port"]), (5141, 8181, 2222))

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
        native.clients({"linux"}, self.root / "channel.json", self.root)
        module, linux = (call.args[0] for call in run.call_args_list)
        self.assertIn("--module-only", module)
        self.assertEqual(linux[1], native.EIDOS / "linux/build.py")
        self.assertEqual(linux[linux.index("--build-dir") + 1], self.root / "linux")

    def test_rom_tables_from_extracted_black(self):
        sys.path.insert(0, str(release.ROOT / "aletheia/tools"))
        import gendata

        extract = self.root / "black"
        self.write("black/arm9_dec.bin", bytes(0x80000))
        self.write("black/y9.bin", bytes(119 * 32 + 4) + (0x021E8000).to_bytes(4, "little"))
        self.write("black/overlays_dec/y9_0119.bin", bytes(0x190) + bytes([0, 16]) * 24)
        with patch.object(gendata, "OUT_DIR", str(self.root / "gen")):
            native.rom_tables(extract)
            native.rom_tables(self.root / "missing")  # Nothing left to write.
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
        module = "mods/quality-of-life/mod.wasm"
        self.assertEqual((self.root / ("." + module)).read_bytes(), (release.ROOT / module).read_bytes())
        self.assertFalse((self.root / ".mods/quality-of-life/palettes.json").exists())

    @patch.dict(os.environ, KANTO_GLITCHTIP_DSN="https://abc123@glitchtip.nikev.fr/1")
    def test_windows_local_build_skips_previous_zip_and_ssh(self):
        main = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["main"]
        home = self.root / "settings"
        dest = self.root / "new.zip"
        self.write("settings/vps.json", client.encode({"base": "/missing/old.zip", "mods": ["navdex"]}))
        self.write("host/eidos.exe", b"built engine")
        self.write("host/SDL3.dll", b"sdl")
        self.write("host/launcher.dll", b"new launcher")
        with (
            patch.dict(main.__globals__, HOME=home, dependencies=lambda: None, connection=self.fail),
            patch.object(sys, "argv", ["deploy", "build", "--platform", "windows", "--client", str(dest)]),
            patch("subprocess.run"),
            patch("native.rom_tables"),
            patch("native.clients") as clients,
            patch("windows.engine", return_value=self.root / "host"),
            patch("release.client_zip") as package,
            patch("rich.console.Console.print"),
        ):
            main()
        clients.assert_called_once_with({"windows"}, home / "channel.json", home / "build")
        self.assertEqual(package.call_args.args[:2], (self.root / "host", dest))
        self.assertNotIn("base", json.loads((home / "vps.json").read_bytes()))

    @patch.dict(os.environ, KANTO_GLITCHTIP_DSN="https://abc123@glitchtip.nikev.fr/1")
    def test_game_all_builds_android_and_desktop_and_keeps_shared_baseline(self):
        main = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["main"]
        home = self.root / "settings"
        self.write("settings/vps.json", client.encode({"mods": ["navdex"]}))
        for name in ("eidos.exe", "SDL3.dll", "launcher.dll"):
            self.write("host/" + name, b"MZ" + name.encode())
        def package(public, platform, path, revision):
            if platform == "linux":
                return "linux-x86_64", dict(release.package(public, {"Kanto.AppImage": b"linux"}), revision=revision)
            files = {"Eidos.app/Contents/MacOS/eidos": b"mac", "Eidos.app/Contents/Info.plist": b"info"}
            return "macos-arm64", dict(release.package(public, files), revision=revision)
        publish = Mock()
        def check(url, timeout):
            return (home / "public/manifest.json").open("rb")
        with (
            patch.dict(main.__globals__, HOME=home, dependencies=lambda: None,
                       connection=lambda *_: nullcontext([]), publish=publish, urlopen=check),
            patch.object(sys, "argv", ["deploy", "game", "user@test", "--host", "test", "--platform", "all",
                                        "--mobile-build", "302", "--android-debug"]),
            patch("release.android_package", return_value=dict(release.package(self.public, {"Kanto.apk": b"apk"}),
                                                                version=302, certificate="ab"*32)),
            patch("release.windows_tools", return_value=self.root / "host/eidos.exe"),
            patch("subprocess.run"), patch("native.rom_tables"), patch("native.clients") as clients,
            patch("native.bundle") as bundle, patch("native.mac_app"),
            patch("windows.engine", return_value=self.root / "host"),
            patch("release.desktop_package", side_effect=package), patch("rich.console.Console.print"),
        ):
            main()
        self.assertEqual(clients.call_args.args[0], {"windows", "linux", "macos", "android"})
        self.assertEqual(clients.call_args.kwargs, {"mobile_build": 302, "android_debug": True})
        baseline = bundle.call_args.args[-1]
        data = publish.call_args.args[2]
        self.assertIn("windows_ui", data)
        self.assertEqual(data["android"]["version"], 302)
        self.assertEqual(data["windows_bootstrap"]["files"], ["eidos.exe"])
        self.assertEqual(set(data["desktop"]), {"macos-arm64", "linux-x86_64"})
        for app in data["desktop"].values():
            self.assertEqual(app["revision"], baseline["revision"])
            self.assertLess(app["revision"], data["revision"])

    @patch.dict(os.environ, KANTO_GLITCHTIP_DSN="https://abc123@glitchtip.nikev.fr/1")
    def test_native_build_is_self_contained(self):
        main = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["main"]
        home = self.root / "settings"
        self.write("settings/vps.json", client.encode({"mods": ["navdex"]}))
        with (
            patch.dict(main.__globals__, HOME=home, dependencies=lambda: None, connection=self.fail),
            patch.object(sys, "argv", ["deploy", "build", "--platform", "macos", "--platform", "ios"]),
            patch("subprocess.run"),
            patch("native.rom_tables"),
            patch("native.clients") as clients,
            patch("native.bundle") as bundle,
            patch("native.mac_app") as app,
            patch("windows.engine", side_effect=self.fail),
            patch("rich.console.Console.print"),
        ):
            main()
        clients.assert_called_once_with({"macos", "ios"}, home / "channel.json", home / "build")
        app.assert_called_once_with(home / "build/eidos/host")
        baseline = bundle.call_args.args[-1]
        self.assertEqual(baseline["mods"], ["navdex"])
        self.assertEqual(baseline["platform"], "all")
        self.assertEqual(baseline, json.loads((home / "public/manifest.json").read_bytes())["release"])

    def test_local_android_needs_no_feature_flags(self):
        main = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["main"]
        home = self.root / "settings"
        self.write("settings/vps.json", client.encode({"mods": ["navdex"]}))
        self.write("settings/glitchtip.env", b"KANTO_GLITCHTIP_DSN=https://abc@glitchtip.nikev.fr/1")
        with (
            patch.dict(main.__globals__, HOME=home, dependencies=lambda: None, connection=self.fail),
            patch.dict(os.environ, {}, clear=True),
            patch.object(sys, "argv", ["deploy", "build", "--platform", "android"]),
            patch("subprocess.run"), patch("native.rom_tables"), patch("native.clients") as clients,
            patch("native.bundle") as bundle, patch("rich.console.Console.print"),
            patch("release.android_package", return_value={"version": 302, "certificate": "ab"*32}) as verify,
        ):
            main()
            self.assertEqual(os.environ["KANTO_GLITCHTIP_DSN"], "https://abc@glitchtip.nikev.fr/1")
        self.assertEqual(clients.call_args.kwargs, {"android_version": 302, "android_debug": True})
        verify.assert_called_once_with(None, 302, True)
        self.assertTrue(bundle.call_args.args[-1]["reports"]["enabled"])
        client_config.check_channel(home / "channel.json")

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
            self.assertEqual(runtime.call_args.args[3], data["mods"])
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

    def test_preserve_native_updates_and_reject_android_downgrades(self):
        publish = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["publish"]
        self.write("eidos.exe", b"MZengine")
        original = release.build(self.root, self.public, self.key, ["navdex"])
        original["android"] = dict(release.package(self.public, {"Kanto.apk": b"apk"}),
                                   version=301, certificate="ab" * 32)
        original["windows_bootstrap"] = release.package(self.public, {"eidos.exe": b"MZbootstrap"})
        original["windows_assets"] = release.package(self.public, {"mods/navdex/profile-defaults.ini": b"settings"})
        release.write_manifest(self.public, self.key, original)
        raw = (self.public / "manifest.json").read_bytes()
        new = release.build(None, self.public, self.key, ["navdex"])
        with patch("subprocess.check_output", side_effect=[raw, ""]), patch("subprocess.run") as run:
            publish(["ssh", "test"], self.public, new, self.key, "0.0.0.0:8080", Mock())
        with tarfile.open(fileobj=io.BytesIO(run.call_args.kwargs["input"])) as tar:
            shared = client.verify(tar.extractfile("manifest.json").read(), self.key.public_key())
            self.assertNotIn("K5.apk", tar.getnames())
            for name in ("android", "windows_bootstrap", "windows_assets"):
                self.assertEqual(shared[name], original[name])
                self.assertIn(original[name]["sha256"] + ".zip", tar.getnames())
        new["android"] = dict(original["android"], version=302)
        with patch("subprocess.check_output", side_effect=[raw, ""]), patch("subprocess.run") as run:
            publish(["ssh", "test"], self.public, new, self.key, "0.0.0.0:8080", Mock())
        with tarfile.open(fileobj=io.BytesIO(run.call_args.kwargs["input"])) as tar:
            self.assertEqual(tar.extractfile("K5.apk").read(), b"apk")
        for change in ({"version": 301}, {"version": 300}, {"version": 302, "certificate": "cd" * 32}):
            new["android"] = dict(original["android"], **change)
            with patch("subprocess.check_output", return_value=raw), self.assertRaises(ValueError):
                publish(["ssh", "test"], self.public, new, self.key, "0.0.0.0:8080", Mock())
        for name in ("android", "windows_bootstrap", "windows_assets"):
            invalid = dict(original)
            invalid[name] = dict(original[name], files=["../other"])
            with self.assertRaises(ValueError):
                release.write_manifest(self.public, self.key, invalid)

    def test_desktop_update_survives_content_release(self):
        publish = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["publish"]
        data = release.build(None, self.public, self.key, ["navdex"])
        image = self.root / "example.AppImage"
        image.write_bytes(b"bad")
        with self.assertRaises(ValueError):
            release.desktop_package(self.public, "linux", image, data["revision"])
        image.write_bytes(b"\x7fELF\x02" + bytes(3) + b"AI\x02" + bytes(7) + b">\0")
        target, app = release.desktop_package(self.public, "linux", image, data["revision"])
        data["desktop"] = {target: app}
        release.write_manifest(self.public, self.key, data)
        previous = (self.public / "manifest.json").read_bytes()
        new = release.build(None, self.public, self.key, ["navdex"])
        with patch("subprocess.check_output", side_effect=[previous, ""]), patch("subprocess.run") as run:
            publish(["ssh", "test"], self.public, new, self.key, "0.0.0.0:8080", Mock())
        with tarfile.open(fileobj=io.BytesIO(run.call_args.kwargs["input"])) as tar:
            shared = client.verify(tar.extractfile("manifest.json").read(), self.key.public_key())
            self.assertEqual(shared["desktop"], data["desktop"])
            self.assertIn(app["sha256"] + ".zip", tar.getnames())
        app["files"] = ["../Kanto.AppImage"]
        with self.assertRaises(ValueError):
            release.write_manifest(self.public, self.key, data)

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

    def test_windows_upgrade_before_third_rom(self):
        from cryptography.exceptions import InvalidSignature
        publish = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["publish"]
        key = self.key.public_key()
        old = client.verify(self.raw, key)
        old["min_engine"] = old["packages"]["engine"]["engine_version"] = 5
        old["maps"] = release.package(self.public, {"mods/kanto/a/0/1": b"old maps"})
        release.write_manifest(self.public, self.key, old)
        previous = (self.public / "manifest.json").read_bytes()
        new = client.verify(self.manifest(100), key)
        new["min_engine"] = new["packages"]["engine"]["engine_version"] = 6
        new["roms"] = json.loads((release.HERE / "roms.json").read_bytes())
        new["windows_ui"] = release.package(self.public, {name: b"ui" for name in client.WINDOWS_UI})
        with self.assertRaisesRegex(ValueError, "Rebuild the Windows launcher"):
            release.windows_transition(previous, self.key, new)
        new["windows_bootstrap"] = release.package(self.public, {"eidos.exe": b"MZnew"})
        for revision in (100, 300):
            new["revision"] = revision
            new["packages"]["kanto"] = release.package(
                self.public, {"mods/kanto/eidos_mod.json": str(revision).encode()})
            with patch("subprocess.check_output", side_effect=[previous, ""]), patch("subprocess.run") as run:
                publish(["ssh", "test"], self.public, new, self.key, "0.0.0.0:8080", Mock())
            with tarfile.open(fileobj=io.BytesIO(run.call_args.kwargs["input"])) as tar:
                previous = tar.extractfile("manifest.json").read()
                self.assertIn(old["maps"]["sha256"] + ".zip", tar.getnames())
            bridge = client.verify(previous, key, legacy=True)
            self.assertEqual(bridge["revision"], revision - 1)
            self.assertFalse(bridge.get("roms"))
            self.assertEqual(bridge["packages"]["kanto"], old["packages"]["kanto"])
            self.assertEqual(bridge["maps"], old["maps"])
            self.assertEqual(bridge["windows_ui"], new["windows_ui"])
            self.assertEqual(bridge["windows_bootstrap"], new["windows_bootstrap"])
            self.assertEqual(client.verify(previous, key), new)
            # Later content-only deployments must retain the Windows upgrade.
            if revision == 100:
                del new["packages"]["engine"], new["windows_ui"], new["windows_bootstrap"]
        envelope = json.loads(previous)
        envelope["engine6"]["release"]["roms"] = []
        with self.assertRaises(InvalidSignature):
            client.verify(client.encode(envelope), key)

    def test_signed_launcher_survives_content_releases(self):
        publish = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["publish"]
        self.write("eidos.exe", b"engine")
        windows = release.build(self.root, self.public, self.key, ["navdex"])
        raw = (self.public / "manifest.json").read_bytes()
        ui = windows["windows_ui"]
        self.assertEqual(ui["files"], client.WINDOWS_UI)
        self.assertNotIn("windows_ui", windows["packages"])
        self.assertIn("windows_ui", client.verify(raw, self.key.public_key()))
        name = ui["sha256"] + ".zip"
        for previous, data in [(b"", windows), (raw, None)]:
            if data is None:
                data = release.build(None, self.public, self.key, ["navdex"])
            with (
                patch("subprocess.check_output", side_effect=[previous, ""]),
                patch("subprocess.run") as run,
            ):
                publish(["ssh", "test"], self.public, data, self.key, "0.0.0.0:8080", Mock())
            with tarfile.open(fileobj=io.BytesIO(run.call_args.kwargs["input"])) as tar:
                uploaded = tar.extractfile("manifest.json").read()
                self.assertEqual(client.verify(uploaded, self.key.public_key())["windows_ui"], ui)
                self.assertIn(name.encode(), tar.extractfile("checksums").read())
                self.assertEqual(tar.extractfile(name).read(), (self.public / name).read_bytes())
        windows["windows_ui"]["files"][0] = "tools/SDL3.dll"
        with self.assertRaisesRegex(ValueError, "Invalid native Windows launcher"):
            release.write_manifest(self.public, self.key, windows)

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

    def test_publish_uploads_maps_once(self):
        publish = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["publish"]
        data = release.build(None, self.public, self.key)
        name = data["maps"]["sha256"] + ".zip"
        for inventory, expected in (("", True), (f"{data['maps']['sha256']}  {name}\n", False)):
            with (
                patch("subprocess.check_output", side_effect=[b"", inventory]),
                patch("subprocess.run") as run,
            ):
                publish(["ssh"], self.public, data, self.key, "0.0.0.0:8080", Mock())
            with tarfile.open(fileobj=io.BytesIO(run.call_args.kwargs["input"])) as tar:
                self.assertEqual(name in tar.getnames(), expected)
                self.assertIn(name.encode(), tar.extractfile("checksums").read())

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

    def test_real_mod_set(self):
        self.write("eidos.exe", b"fixture")
        data = release.build(self.root, self.public, self.key, release.DEFAULT_MODS + ["navdex"])
        self.assertIn("mods/navdex/main.lua", data["packages"]["navdex"]["files"])
        self.assertIn("mods/scenario-kit/quest.lua", data["packages"]["scenario-kit"]["files"])


if __name__ == "__main__":
    unittest.main()
