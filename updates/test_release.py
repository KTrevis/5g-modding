"""Offline publication and install tests. Run with the deployment dependencies."""

import argparse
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

import client
import native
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
        self.write("mods/kanto/a/1", b"ROM data")
        self.write("mods/kanto/deleted.lua", b"old")
        self.write("mods/kanto/eidos_mod.json", b"{}")
        self.write("game.exe", b"old")
        self.write("SDL3.dll", b"dll")
        self.write("tools/prepare.py", b"prepare")
        self.write("tools/update.py", b"update")
        self.write(client.STATE, self.manifest(1))
        self.raw = self.manifest(2)
        (self.public / "manifest.json").write_bytes(self.raw)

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
            "launcher": pkg({"tools/prepare.py": b"prepare", "tools/update.py": b"update"}),
            "kanto": pkg({"mods/kanto/eidos_mod.json": b"{}", f"mods/kanto/{script}.lua": b"old"}),
        }
        data = {
            "format": 1,
            "revision": rev,
            "platform": "windows-x64",
            "mods": ["kanto"],
            "packages": packages,
        }
        return client.encode(
            {"release": data, "signature": (key or self.key).sign(client.encode(data)).hex()}
        )

    def tearDown(self):
        self.assertEqual((self.root / "profile/saves/save.sav").read_bytes(), b"save")
        self.assertEqual((self.root / "extract/data/a/map").read_bytes(), b"map")
        self.assertEqual((self.root / "mods/kanto/a/1").read_bytes(), b"ROM data")

    def test_selective_install_and_no_downgrade(self):
        with patch.object(client, "download", wraps=client.download) as get:
            self.assertEqual(client.update(self.root)["revision"], 2)
            self.assertEqual(get.call_count, 3)  # index, engine, kanto
            self.assertEqual((self.root / "game.exe").read_bytes(), b"new")
            self.assertFalse((self.root / "mods/kanto/deleted.lua").exists())
            (self.public / "manifest.json").write_bytes(self.manifest(1))
            self.assertEqual(client.update(self.root)["revision"], 2)
            self.assertEqual(get.call_count, 4)

    def test_offline_and_wrong_signer(self):
        manifest = self.public / "manifest.json"
        manifest.unlink()
        self.assertEqual(client.update(self.root)["revision"], 1)
        manifest.write_bytes(self.manifest(3, Ed25519PrivateKey.generate()))
        self.assertEqual(client.update(self.root)["revision"], 1)
        self.assertEqual((self.root / "game.exe").read_bytes(), b"old")

    def test_nested_engine_update(self):
        for name in client.ENGINE:
            (self.root / name).rename(self.root / "tools" / name)
        self.assertEqual(client.update(self.root)["revision"], 2)
        self.assertEqual((self.root / "tools/game.exe").read_bytes(), b"new")
        self.assertEqual((self.root / "tools/SDL3.dll").read_bytes(), b"dll")
        for name in client.ENGINE:
            self.assertFalse((self.root / name).exists())

    def test_corruption(self):
        pkg = json.loads(self.raw)["release"]["packages"]["kanto"]
        (self.public / (pkg["sha256"] + ".zip")).write_bytes(b"corrupt")
        self.assertEqual(client.update(self.root)["revision"], 1)
        self.assertEqual((self.root / "game.exe").read_bytes(), b"old")

    def test_interrupted_install_recovers_on_next_start(self):
        original = Path.replace

        def interrupt(path, target):
            if target == self.root / client.STATE:
                raise KeyboardInterrupt
            return original(path, target)

        with patch.object(Path, "replace", interrupt), self.assertRaises(KeyboardInterrupt):
            client.update(self.root)
        self.assertEqual((self.root / "game.exe").read_bytes(), b"new")
        (self.public / "manifest.json").unlink()
        self.assertEqual(client.update(self.root)["revision"], 1)
        self.assertEqual((self.root / "game.exe").read_bytes(), b"old")
        self.assertTrue((self.root / "mods/kanto/deleted.lua").is_file())
        self.assertFalse((self.root / "mods/kanto/new.lua").exists())

    def test_source_filter_and_determinism(self):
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
        deploy = runpy.run_path(str(release.ROOT / "deploy"))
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
        settings = runpy.run_path(str(release.ROOT / "deploy"))["server_settings"]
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
        publish = runpy.run_path(str(release.ROOT / "deploy"))["publish"]
        remote = self.root / ".kanto-updates/public"
        remote.mkdir(parents=True)
        for cmd in ("docker", "flock"):
            self.write(cmd, b"#!/bin/sh\nexit 0\n")
            (self.root / cmd).chmod(0o700)
        shell = ["env", f"HOME={self.root}", f"PATH={self.root}:{os.environ['PATH']}", "zsh", "-fc"]
        for count in (1, 0):
            data = release.build(None, self.public, self.key, ["masuda-ditto"])
            console = Mock()
            publish(shell, self.public, data, self.key, "0.0.0.0:8080", console)
            self.assertIn(f"{count} packages to upload", console.print.call_args_list[0].args[0])
            self.assertEqual(
                (remote / "manifest.json").read_bytes(), (self.public / "manifest.json").read_bytes()
            )
            self.assertEqual(len(list(remote.glob("*.zip"))), 1)
            self.assertFalse(list(remote.parent.glob(".stage-*")))

    def test_preferences(self):
        deploy = runpy.run_path(str(release.ROOT / "deploy"))
        save = deploy["save_settings"]
        read = deploy["saved_settings"]
        mods = ["masuda-ditto"]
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
        deploy = runpy.run_path(str(release.ROOT / "deploy"))
        release.build(None, self.public, self.key, ["masuda-ditto"])
        self.assertEqual(deploy["mod_preferences"](self.public.parent, {}, []), ["masuda-ditto"])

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
        deploy = runpy.run_path(str(release.ROOT / "deploy"))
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
        self.assertEqual((self.root / "game.exe").read_bytes(), b"old")
        self.assertEqual((self.root / "tools/update.py").read_bytes(), b"update")
        self.assertTrue((self.root / "mods/kanto/main.lua").exists())

    def test_shared_install_never_downloads_windows_packages(self):
        self.write("eidos.exe", b"fixture")
        data = release.build(self.root, self.public, self.key)
        for component in ("engine", "launcher"):
            (self.public / (data["packages"][component]["sha256"] + ".zip")).unlink()
        for platform in ("macos", "android", "ios"):
            root = self.root / platform
            self.write(platform + "/tools/channel.json", (self.root / "tools/channel.json").read_bytes())
            installed = client.update(root, platform)
            self.assertEqual(set(installed["packages"]), set(release.DEFAULT_MODS))
            self.assertTrue((root / "mods/kanto/main.lua").exists())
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

    def test_all_mods(self):
        mods = list(release.mod_catalog())
        data = release.build(None, self.public, self.key, mods)
        self.assertEqual(set(data["packages"]), set(mods))
        self.assertEqual(client.update(self.root)["mods"], mods)
        module = "mods/better-shinies/mod.wasm"
        self.assertEqual((self.root / module).read_bytes(), (release.ROOT / module).read_bytes())
        self.assertFalse((self.root / "mods/better-shinies/palettes.json").exists())

    def test_windows_local_build_skips_previous_zip_and_ssh(self):
        main = runpy.run_path(str(release.ROOT / "deploy"))["main"]
        home = self.root / "settings"
        dest = self.root / "new.zip"
        self.write("settings/vps.json", client.encode({"base": "/missing/old.zip", "mods": ["masuda-ditto"]}))
        self.write("host/eidos.exe", b"built engine")
        self.write("host/SDL3.dll", b"sdl")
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

    def test_native_build_is_self_contained(self):
        main = runpy.run_path(str(release.ROOT / "deploy"))["main"]
        home = self.root / "settings"
        self.write("settings/vps.json", client.encode({"mods": ["masuda-ditto"]}))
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
        self.assertEqual(baseline["mods"], ["masuda-ditto"])
        self.assertEqual(baseline["platform"], "all")
        self.assertEqual(baseline, json.loads((home / "public/manifest.json").read_bytes())["release"])

    def test_windows_sources_without_previous_zip(self):
        self.write("eidos.exe", b"built engine")
        self.write("bootstrap.exe", b"built bootstrap")
        data = release.build(self.root, self.public, self.key, ["masuda-ditto"])
        dest = self.root / "client.zip"
        with (
            patch("release.windows_tools", return_value=self.root / "bootstrap.exe"),
            patch("windows.write_runtime") as runtime,
        ):
            release.client_zip(self.root, dest, self.public, self.key, "https://example.test", self.root)
            self.assertEqual(runtime.call_args.args[3], data["mods"])
        with zipfile.ZipFile(dest) as archive:
            self.assertEqual(archive.read("Kanto/tools/game.exe"), b"built engine")
            self.assertEqual(archive.read("Kanto/tools/SDL3.dll"), b"dll")
            self.assertEqual([p for p in archive.namelist() if p.count("/") == 1], ["Kanto/eidos.exe"])
            self.assertEqual(archive.read("Kanto/eidos.exe"), b"built bootstrap")
            self.assertIn("Kanto/mods/masuda-ditto/main.lua", archive.namelist())
            self.assertNotIn("Kanto/mods/kanto/main.lua", archive.namelist())

    def test_windows_excludes_both_rom_manifests(self):
        files = {name for _, name in native.resources(["kanto"])}
        files.update(release.sources(release.ROOT / "mods/kanto"))
        for manifest in (
            "eidos/launcher/src-tauri/src/heartgold.sha256",
            "scenario/heartgold/packs.sha256",
        ):
            outputs = {
                "mods/kanto/" + line.split("  ", 1)[1]
                for line in (release.ROOT / manifest).read_text().splitlines()
            }
            self.assertFalse(files & outputs)
        self.assertIn("mods/kanto/wb_sound_data.sdat/party-restored.sbnk", files)
        self.assertIn("mods/kanto/kanto.dex", files)
        self.assertFalse(list(native.resources(["masuda-ditto"])))

    def test_maps_are_signed_beside_the_mods(self):
        data = release.build(None, self.public, self.key)
        files = set(data["maps"]["files"])
        self.assertIn("mods/kanto/kanto.dex", files)
        self.assertTrue(any(name.startswith("mods/kanto/a/0/0/8/") for name in files))
        self.assertFalse(files & native.imported_files())
        self.assertFalse(any("wb_sound_data" in name or name.endswith(".ini") for name in files))
        raw = (self.public / "manifest.json").read_bytes()
        self.assertEqual(client.verify(raw, self.key.public_key(), "macos")["maps"], data["maps"])
        # Clients without map support still install the mods.
        self.assertEqual(client.update(self.root)["revision"], data["revision"])
        self.assertTrue((self.root / "mods/kanto/main.lua").is_file())
        self.assertNotIn("maps", release.build(None, self.public, self.key, ["masuda-ditto"]))
        for name in ("mods/kanto/a/" + "x" * 80 + " copy", "mods/kanto/MAIN.lua"):
            with (
                patch("release.maps", return_value=[(self.root / "game.exe", name)]),
                self.assertRaisesRegex(ValueError, "Invalid map file name"),
            ):
                release.build(None, self.public, self.key)

    def test_publish_uploads_maps_once(self):
        publish = runpy.run_path(str(release.ROOT / "deploy"))["publish"]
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

    def test_real_mod_set(self):
        self.write("eidos.exe", b"fixture")
        data = release.build(self.root, self.public, self.key, release.DEFAULT_MODS + ["masuda-ditto"])
        self.assertIn("mods/masuda-ditto/main.lua", data["packages"]["masuda-ditto"]["files"])
        self.assertIn("mods/scenario-kit/quest.lua", data["packages"]["scenario-kit"]["files"])


if __name__ == "__main__":
    unittest.main()
