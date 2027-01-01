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
from pathlib import Path
from unittest.mock import Mock, patch

import test_install_fixture as client
import client_config
import release
import windows


class DeploymentTests(unittest.TestCase):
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

    def test_one_vps_prompt_for_both_services_and_local_build(self):
        deploy = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))
        args = argparse.Namespace(
            action="relay", target=None, host=None, ssh_port=2222, port=5141, local_only=False, url=None
        )
        with patch("subprocess.check_output", return_value="hostname 192.0.2.18\n") as ssh:
            with self.assertRaisesRegex(ValueError, "WSS"):
                deploy["server_settings"](args, {}, lambda _: "user@vps")
            args.port = None
            config = deploy["server_settings"](args, {"relay_port": 4141}, lambda _: "user@vps")
            args.ssh_port = args.port = None
            for args.action in ("game", "build"):
                config = deploy["server_settings"](args, config, self.fail)
                self.assertEqual(
                    (config["host"], config["ssh_port"], config["relay_port"], config["game_port"]),
                    ("192.0.2.18", 2222, 443, 8080),
                )
            ssh.assert_called_once()
        args.port = 443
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

    @patch.dict(os.environ, KANTO_GLITCHTIP_HOST="glitchtip.example.org",
                KANTO_GLITCHTIP_DSN="https://abc123@glitchtip.example.org/1")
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

    @patch.dict(os.environ, KANTO_GLITCHTIP_HOST="glitchtip.example.org",
                KANTO_GLITCHTIP_DSN="https://abc123@glitchtip.example.org/1")
    def test_game_all_builds_android_and_desktop_and_keeps_shared_baseline(self):
        main = runpy.run_path(str(release.ROOT / "scripts/release/deploy"))["main"]
        home = self.root / "settings"
        self.write("settings/vps.json", client.encode({"mods": ["navdex"]}))
        for name in ("eidos.exe", "SDL3.dll", "launcher.dll"):
            self.write("host/" + name, b"MZ" + name.encode())
        def package(public, platform, path, revision):
            if platform in ("linux", "linux-aarch64"):
                target = "linux-x86_64" if platform == "linux" else platform
                pkg = release.package(public, {"Kanto.AppImage": target.encode()})
                return target, dict(pkg, revision=revision)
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
        self.assertEqual(clients.call_args.args[0], {"windows", "linux", "linux-aarch64", "macos", "android"})
        self.assertEqual(clients.call_args.kwargs, {"mobile_build": 302, "android_debug": True})
        baseline = bundle.call_args.args[-1]
        data = publish.call_args.args[2]
        self.assertIn("windows_ui", data)
        self.assertEqual(data["android"]["version"], 302)
        self.assertEqual(data["windows_bootstrap"]["files"], ["eidos.exe"])
        self.assertEqual(set(data["desktop"]), {"macos-arm64", "linux-x86_64", "linux-aarch64"})
        for app in data["desktop"].values():
            self.assertEqual(app["revision"], baseline["revision"])
            self.assertLess(app["revision"], data["revision"])

    @patch.dict(os.environ, KANTO_GLITCHTIP_HOST="glitchtip.example.org",
                KANTO_GLITCHTIP_DSN="https://abc123@glitchtip.example.org/1")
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
        self.write("settings/glitchtip.host", b"glitchtip.example.org\n")
        self.write("settings/glitchtip.env", b"KANTO_GLITCHTIP_DSN=https://abc@glitchtip.example.org/1")
        with (
            patch.dict(main.__globals__, HOME=home, dependencies=lambda: None, connection=self.fail),
            patch.dict(os.environ, {}, clear=True),
            patch.object(sys, "argv", ["deploy", "build", "--platform", "android"]),
            patch("subprocess.run"), patch("native.rom_tables"), patch("native.clients") as clients,
            patch("native.bundle") as bundle, patch("rich.console.Console.print"),
            patch("release.android_package", return_value={"version": 302, "certificate": "ab"*32}) as verify,
        ):
            main()
            self.assertEqual(os.environ["KANTO_GLITCHTIP_DSN"], "https://abc@glitchtip.example.org/1")
        self.assertEqual(clients.call_args.kwargs, {"android_version": 302, "android_debug": True})
        verify.assert_called_once_with(None, 302, True)
        self.assertTrue(bundle.call_args.args[-1]["reports"]["enabled"])
        client_config.check_channel(home / "channel.json")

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
        image.write_bytes(b"\x7fELF\x02\x01" + bytes(2) + b"AI\x02" + bytes(7) + b">\0")
        target, app = release.desktop_package(self.public, "linux", image, data["revision"])
        self.assertEqual(target, "linux-x86_64")
        with self.assertRaises(ValueError):
            release.desktop_package(self.public, "linux-aarch64", image, data["revision"])
        image.write_bytes(image.read_bytes()[:18] + b"\xb7\0")
        with self.assertRaises(ValueError):
            release.desktop_package(self.public, "linux", image, data["revision"])
        arm, other = release.desktop_package(self.public, "linux-aarch64", image, data["revision"])
        self.assertEqual(arm, "linux-aarch64")
        data["desktop"] = {target: app, arm: other}
        release.write_manifest(self.public, self.key, data)
        previous = (self.public / "manifest.json").read_bytes()
        new = release.build(None, self.public, self.key, ["navdex"])
        with patch("subprocess.check_output", side_effect=[previous, ""]), patch("subprocess.run") as run:
            publish(["ssh", "test"], self.public, new, self.key, "0.0.0.0:8080", Mock())
        with tarfile.open(fileobj=io.BytesIO(run.call_args.kwargs["input"])) as tar:
            shared = client.verify(tar.extractfile("manifest.json").read(), self.key.public_key())
            self.assertEqual(shared["desktop"], data["desktop"])
            self.assertIn(app["sha256"] + ".zip", tar.getnames())
            self.assertIn(other["sha256"] + ".zip", tar.getnames())
        app["files"] = ["../Kanto.AppImage"]
        with self.assertRaises(ValueError):
            release.write_manifest(self.public, self.key, data)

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


if __name__ == "__main__":
    unittest.main()
