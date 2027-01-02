"""Exercise the same restricted SSH protocol with a disposable local public directory."""
import base64
import hashlib
import io
import os
from pathlib import Path
import runpy
import subprocess
import sys
import tarfile
import tempfile
import unittest
from unittest.mock import Mock, patch
import zipfile

from cryptography.exceptions import InvalidTag

import ci_artifacts
import ci_inputs
import ci_release
import release

SCRIPTS = release.ROOT / "scripts/release"


class HostedRelease(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.key = release.signing_key(self.root)
        self.server = self.root / ".kanto-updates/public"
        self.server.mkdir(parents=True)
        self.public = self.root / "packages"
        self.remote = ["env", f"HOME={self.root}", "sh", "-c",
                       'export SSH_ORIGINAL_COMMAND="$3"; exec "$1" -I "$2"', "receive",
                       sys.executable, str(SCRIPTS / "receive")]

    def test_android_verification_uses_requested_build_tools(self):
        for version in ("35.0.0", "37.0.0"):
            folder = self.root / "build-tools" / version
            folder.mkdir(parents=True)
            for tool in ("aapt", "apksigner"):
                (folder / tool).touch()
        apk = self.root / "eidos/android/app/build/outputs/apk/release/app-release.apk"
        apk.parent.mkdir(parents=True)
        apk.touch()
        android = {"android_sdk": lambda: self.root, "java_home": lambda: self.root}
        identity = ("package: name='org.projectholon.k5' versionCode='1' versionName='1'\n"
                    "application-label:'K5'\nandroid.permission.REQUEST_INSTALL_PACKAGES")
        signer = "Signer #1 certificate SHA-256 digest: " + "a" * 64 + "\n"
        with patch.object(release, "ROOT", self.root), patch("runpy.run_path", return_value=android), \
                patch("subprocess.check_output", side_effect=[identity, signer * 2]) as output:
            with self.assertRaisesRegex(ValueError, "Expected one APK signer"):
                release.android_package(None, 1, False, build_tools="35.0.0")
            self.assertEqual(output.call_args.args[0][0], self.root / "build-tools/35.0.0/apksigner")
            with self.assertRaisesRegex(ValueError, "Install Android SDK"):
                release.android_package(None, 1, False, build_tools="34.0.0")

    @patch.dict(os.environ, GITHUB_REPOSITORY="owner/game", GITHUB_RUN_ID="42", GITHUB_SHA="tested",
                KANTO_BUILD_KEY=base64.b64encode(bytes(32)).decode())
    def test_module_is_bound_to_run_and_revision(self):
        path = self.root / "build/eidos/module/eidos_boot.wasm"
        path.parent.mkdir(parents=True)
        wasm = bytes.fromhex("0061736d01000000") + b"fixture"
        path.write_bytes(wasm)
        ci_artifacts.intermediate(self.root, "module", restore=False)
        path.unlink()
        for name in ("GITHUB_RUN_ID", "GITHUB_SHA", "GITHUB_REPOSITORY"):
            with patch.dict(os.environ, {name: "other"}), self.assertRaises(InvalidTag):
                ci_artifacts.intermediate(self.root, "module", restore=True)
        self.assertFalse(path.exists())
        ci_artifacts.intermediate(self.root, "module", restore=True)
        self.assertEqual(path.read_bytes(), wasm)
        bundle = self.root / "build/onboarding.zip"
        with zipfile.ZipFile(bundle, "w") as archive:
            archive.writestr("manifest.json", b"fixture")
        before = bundle.read_bytes()
        ci_artifacts.intermediate(self.root, "baseline", restore=False)
        bundle.unlink()
        ci_artifacts.intermediate(self.root, "baseline", restore=True)
        self.assertEqual(bundle.read_bytes(), before)

    @patch.dict(os.environ, GITHUB_REPOSITORY="owner/game", GITHUB_RUN_ID="42", KANTO_BUILD_KEY=base64.b64encode(bytes(32)).decode())
    def test_compiler_cache_excludes_configuration_and_rejects_tampering(self):
        src, dest, blob = self.root / "src", self.root / "dest", self.root / "objects.bin"
        (src / "a/b").mkdir(parents=True)
        result = "a/b/" + "a" * 38
        manifest = "a/b/" + "v" * 29 + "M"
        parser = "parser/parse-ovlink-scan-ovlink.py.pickle"
        (src / "parser").mkdir()
        (src / result).write_bytes(b"object")
        (src / manifest).write_bytes(b"manifest")
        (src / parser).write_bytes(b"parse result")
        (src / "parser/local.pickle").touch()
        (src / "ccache.conf").write_bytes(b"private")
        ci_artifacts.save_cache(src, blob, "web")
        for scope, run in [("windows", "42"), ("web", "41")]:
            with self.assertRaises(InvalidTag):
                ci_artifacts.restore_cache(dest, blob, scope, run)
        ci_artifacts.restore_cache(dest, blob, "web", "42")
        for name in (result, manifest, parser):
            self.assertEqual((dest / name).read_bytes(), (src / name).read_bytes())
        self.assertFalse((dest / "parser/local.pickle").exists())
        self.assertFalse((dest / "ccache.conf").exists())
        blob.write_bytes(blob.read_bytes()[:-1])
        with self.assertRaises(InvalidTag):
            ci_artifacts.restore_cache(dest, blob, "web", "42")

    def test_shared_module_skips_stage_one_for_every_native_target(self):
        import native
        module = self.root / "eidos/module/eidos_boot.wasm"
        module.parent.mkdir(parents=True)
        with patch.object(sys, "platform", "darwin"), patch("subprocess.run") as run:
            with self.assertRaisesRegex(ValueError, "Missing shared"):
                native.clients({"windows"}, "channel", self.root, prebuilt=True)
            module.touch()
            native.clients({"windows", "linux", "macos", "ios", "android"}, "channel", self.root, prebuilt=True)
            commands = [c.args[0] for c in run.call_args_list]
            self.assertEqual(len(commands), 4)
            self.assertIn("--host-only", commands[0])
            for args in commands[1:]:
                self.assertEqual(args[args.index("--module") + 1], module)
            native.build64("channel", self.root)
            self.assertIn("--module-only", run.call_args.args[0])

    def test_windows_reuses_authenticated_content(self):
        data = release.build(None, self.server, self.key, ["navdex"])
        bundle = self.root / "onboarding.zip"
        digest = data["packages"]["navdex"]["sha256"]
        for damaged in (False, True):
            with zipfile.ZipFile(bundle, "w") as archive:
                archive.write(self.server / "manifest.json", "manifest.json")
                for path in self.server.glob("*.zip"):
                    archive.writestr(path.name, b"bad" if damaged else path.read_bytes())
            with patch.dict(os.environ, GITHUB_SHA="wrong"), self.assertRaisesRegex(ValueError, "revision"):
                ci_release.windows_baseline(bundle, self.public, self.key)
            with patch.dict(os.environ, GITHUB_SHA=data["mods_git"]):
                if damaged:
                    with self.assertRaisesRegex(ValueError, "Damaged"):
                        ci_release.windows_baseline(bundle, self.public, self.key)
                else:
                    restored = ci_release.windows_baseline(bundle, self.public, self.key)
                    self.assertEqual(restored, data)
                    self.assertEqual(hashlib.sha256((self.public / (digest + ".zip")).read_bytes()).hexdigest(), digest)

    def test_content_policy(self):
        new = dict(mods=["kanto", "navdex"], min_engine=6,
                   packages={"kanto": {"files": ["mods/kanto/main.lua"]},
                             "navdex": {"files": ["mods/navdex/eidos_mod.json", "mods/navdex/main.lua"]}},
                   maps={"files": ["mods/kanto/a/0/2/4/676"]})
        old = dict(new, mods=["kanto"], packages=dict(new["packages"], engine={"engine_version": 6}),
                   android=True, windows_bootstrap=True, windows_assets=True, windows_ui=True,
                   desktop={"linux-x86_64": {}, "linux-aarch64": {}, "macos-arm64": {}})
        allowed = ["mods/kanto/tests/firered/collect.lua", "updates/mods.txt", "mods/navdex/eidos_mod.json", "mods/navdex/main.lua",
                   "mods/navdex/a/0/2/4/676", "mods/kanto/main.lua", "wiki/src/content/docs/navdex.md"]
        with patch.object(ci_release.native, "resources", return_value=[]):
            self.assertEqual(ci_release.affected(old, new, allowed), set())
            legacy = dict(old, desktop={"linux-x86_64": {}, "macos-arm64": {}})
            self.assertTrue(ci_release.affected(legacy, new, allowed))
            for path in ["eidos/main.c", "updates/core/src/lib.rs", "updates/engine.json",
                         "mods/kanto/profile-defaults.ini", "mods/navdex/a/0/2/4/677", "unknown"]:
                self.assertTrue(ci_release.affected(old, new, allowed + [path]), path)
            self.assertTrue(ci_release.affected(old, dict(new, min_engine=7), allowed))
            self.assertTrue(ci_release.affected(dict(old, desktop={}), new, allowed))
        with patch.object(ci_release.native, "resources", return_value=[(None, "mods/navdex/profile-defaults.ini")]):
            self.assertTrue(ci_release.affected(old, new, allowed))

    @patch.dict(os.environ, GITHUB_REPOSITORY="owner/game", GITHUB_RUN_ID="42", GITHUB_SHA="b"*40,
                KANTO_BUILD_KEY=base64.b64encode(bytes(32)).decode())
    def test_module_reuse_checks_prior_run_and_rebinds_to_current_run(self):
        base = "a"*40
        wasm = bytes.fromhex("0061736d01000000") + b"fixture"
        blob = ci_artifacts.transfer(wasm, f"module/41/{base}")

        def download(args, **kwargs):
            (Path(args[-1]) / "module.bin").write_bytes(blob)

        with patch("subprocess.run", side_effect=download), patch("subprocess.check_output", return_value="41") as runs:
            ci_artifacts.reuse_module(self.root, "module", base)
            self.assertIn("head_sha=" + base, runs.call_args.args[0][2])
            ci_artifacts.intermediate(self.root, "module", restore=False)
            path = self.root / "build/eidos/module/eidos_boot.wasm"
            path.unlink()
            ci_artifacts.intermediate(self.root, "module", restore=True)
            self.assertEqual(path.read_bytes(), wasm)
            runs.return_value = "40"
            with self.assertRaises(InvalidTag):
                ci_artifacts.reuse_module(self.root, "module", base)
            runs.return_value = ""
            with self.assertRaisesRegex(ValueError, "No matching"):
                ci_artifacts.reuse_module(self.root, "module", base)

    def test_matrix_and_reuse_are_complementary(self):
        import json
        out = self.root / "output"
        base = "a" * 40
        with (patch.dict(os.environ, GITHUB_OUTPUT=str(out), GITHUB_STEP_SUMMARY=str(self.root / "summary")),
              patch.object(ci_release, "signing_key"), patch.object(release, "build"),
              patch.object(ci_release.native, "bundle"), patch.object(ci_release, "plan") as plan):
            for builds in (set(), {"windows-zip"}, {"ios", "android"}, {"linux", "windows-zip"}, ci_release.FULL):
                out.write_text("")
                plan.return_value = builds, base, "b" * 64
                ci_release.baseline({"relay_port": 443})
                fields = dict(line.split("=", 1) for line in out.read_text().splitlines())
                platforms = json.loads(fields["platforms"])
                self.assertEqual(set(platforms), builds.intersection(ci_release.PLATFORMS))
                self.assertEqual(fields["repack"], str(int("windows-zip" in builds)))
                self.assertEqual(fields["web"], str(int("web" in builds)))
                self.assertEqual(set(json.loads(fields["reuse"])), {
                    name for target, name in ci_release.PLATFORMS.items() if target not in builds})
                self.assertEqual(fields["base"], "" if builds == ci_release.FULL else base)

    def test_platform_selection(self):
        new = dict(mods=[], min_engine=6, packages={})
        old = dict(new, mods_git="a" * 40, packages={"engine": {"engine_version": 6}},
                   android=True, windows_bootstrap=True, windows_assets=True, windows_ui=True,
                   desktop=dict.fromkeys(ci_release.DESKTOP.values()))
        for paths, expected in [
            (["eidos/android/app/build.gradle"], {"android"}),
            (["eidos/ios/build.py", "eidos/host/ios_view.m"], {"ios"}),
            (["eidos/host/pick_mobile.c"], {"android", "ios"}),
            (["eidos/host/switch2_apple.m"], {"macos", "ios"}),
            (["eidos/install/picker_mac.m"], {"macos"}),
            (["eidos/host/nintendo/src/usb.rs"], {"windows", "linux", "linux-aarch64"}),
            (["eidos/linux/build.py"], {"linux", "linux-aarch64"}),
            (["updates/core/src/desktop.rs"], {"linux", "linux-aarch64", "macos"}),
            (["updates/bootstrap.c", "eidos/ios/Info.plist.in"], {"windows", "ios"}),
            (["eidos/web/save.c"], {"web"}),
            (["eidos/web/player.js", "wiki/package.json"], set()),
            (["updates/core/src/lib.rs"], set(ci_release.PLATFORMS)),
            (["eidos/engine/shared.c"], ci_release.FULL),
            (["unknown", "eidos/host/kanto_win.c"], ci_release.FULL),
        ]:
            with self.subTest(paths=paths):
                self.assertEqual(ci_release.affected(old, new, paths), expected)
        with patch.object(ci_release, "script_targets", return_value={"windows-zip"}):
            paths = ["updates/windows.py", "updates/native.py", "updates/release.py",
                     "mods/navdex/tools/item.py"]
            self.assertEqual(ci_release.affected(old, new, paths), {"windows-zip"})
            self.assertEqual(ci_release.affected(old, new, paths + ["updates/bootstrap.c"]), {"windows"})
            self.assertEqual(ci_release.affected(old, new, paths + ["eidos/ios/build.py"]), {"windows-zip", "ios"})

    def test_runtime_changes_are_distinct_from_compiler_changes(self):
        path = self.root / "updates/windows.py"
        path.parent.mkdir()
        before = b"def engine(): return 1\ndef write_runtime(): return 2\n"
        with patch.object(ci_release, "ROOT", self.root), patch("subprocess.check_output", return_value=before):
            path.write_bytes(before.replace(b"return 2", b"return 3"))
            functions = {"write_runtime": {"windows-zip"}}
            self.assertEqual(ci_release.script_targets("old", "updates/windows.py", functions), {"windows-zip"})
            path.write_bytes(before.replace(b"return 1", b"return 3"))
            self.assertEqual(ci_release.script_targets("old", "updates/windows.py", functions), {"windows"})

    def test_repack_uses_signed_binaries_without_building(self):
        for name in ["eidos.exe", "SDL3.dll", "launcher.dll"]:
            (self.root / name).write_bytes(b"fixture")
        old = release.build(self.root, self.server, self.key, ["navdex"])
        old["windows_bootstrap"] = release.package(self.server, {"eidos.exe": b"MZfixture"})
        old["windows_assets"] = release.package(self.server, {"mods/kanto/profile-defaults.ini": b"data"})
        release.write_manifest(self.server, self.key, old)
        expected = hashlib.sha256((self.server / "manifest.json").read_bytes()).hexdigest()
        data = release.build(None, self.public, self.key, ["navdex"])
        installer = self.root / "windows.zip"
        with zipfile.ZipFile(installer, "w") as archive:
            for name in ("Yoga", "Lua.html", "SDL3.txt"):
                archive.writestr("K5/licenses/" + name, b"license")
            archive.writestr("K5/tools/game.exe", b"stale")
        with (patch.multiple(ci_release, PUBLIC=self.public, FILES=self.root),
              patch("release.windows_tools", side_effect=AssertionError),
              patch("windows.engine", side_effect=AssertionError),
              patch.dict(os.environ, EXPECTED_MANIFEST="0" * 64)):
            with self.assertRaisesRegex(ValueError, "Production changed"):
                ci_release.repack_windows(self.key, data, self.server.as_uri())
            os.environ["EXPECTED_MANIFEST"] = expected
            ci_release.repack_windows(self.key, data, self.server.as_uri())
            with zipfile.ZipFile(installer) as z:
                self.assertEqual(z.read("K5/tools/game.exe"), b"fixture")
                self.assertEqual(z.read("K5/eidos.exe"), b"MZfixture")
                self.assertEqual(z.read("K5/tools/ui/launcher.dll"), b"fixture")
                self.assertEqual(release.verify(z.read("K5/tools/installed.json"), self.key.public_key()), data)
            (self.server / (old["windows_ui"]["sha256"] + ".zip")).write_bytes(b"damaged")
            with self.assertRaisesRegex(ValueError, "Damaged"):
                ci_release.repack_windows(self.key, data, self.server.as_uri())

    def test_partial_release_keeps_omitted_platforms(self):
        import json
        for name in ["eidos.exe", "SDL3.dll", "launcher.dll"]:
            (self.root / name).write_bytes(b"fixture")
        old = release.build(self.root, self.server, self.key, ["navdex"])
        old["android"] = dict(release.package(self.server, {"Kanto.apk": b"old"}), version=500, certificate="ab"*32)
        old["desktop"] = {"linux-aarch64": dict(release.package(self.server, {"Kanto.AppImage": b"arm"}),
                                                revision=old["revision"])}
        release.write_manifest(self.server, self.key, old)
        digest = hashlib.sha256((self.server / "manifest.json").read_bytes()).hexdigest()
        data = release.build(None, self.public, self.key, ["navdex"])
        with zipfile.ZipFile(self.root / "onboarding.zip", "w") as archive:
            for path in self.public.iterdir():
                archive.write(path, path.name)
        image = dict(release.package(self.public, {"Kanto.AppImage": b"x86"}), revision=data["revision"])
        (self.root / "linux.json").write_text(json.dumps({"linux-x86_64": image}))
        with (patch.dict(os.environ, GITHUB_SHA=data["mods_git"]),
              patch.multiple(ci_release, PUBLIC=self.public, OUT=self.root, STAGE=self.root)):
            ci_release.assemble(self.key, ["linux"])
        partial = release.verify((self.public / "manifest.json").read_bytes(), self.key.public_key())
        self.assertEqual(partial["desktop"], {"linux-x86_64": image})
        publish = runpy.run_path(str(SCRIPTS / "deploy"))["publish"]
        publish(self.remote, self.public, partial, self.key, None, Mock(), restricted=True, expected_manifest=digest)
        live = release.verify((self.server / "manifest.json").read_bytes(), self.key.public_key())
        self.assertEqual(live["desktop"], {**old["desktop"], "linux-x86_64": image})
        self.assertEqual(live["android"], old["android"])
        self.assertEqual(live["packages"]["engine"], old["packages"]["engine"])

    def test_plan_uses_signed_production_revision(self):
        event = self.root / "event.json"
        event.write_text('{"release":{"body":null}}')
        old = release.build(None, self.server, self.key, ["navdex"])
        old["mods_git"] = "a" * 40
        release.write_manifest(self.server, self.key, old)
        new = dict(old, mods_git="b" * 40)
        config = {"channel": {"url": self.server.as_uri()}}
        with patch.dict(os.environ, GITHUB_EVENT_PATH=str(event), FORCE_FULL_REBUILD="", GITHUB_SHA=new["mods_git"]), \
                patch("subprocess.run") as ancestor, patch("subprocess.check_output", return_value=b"mods/navdex/main.lua\0"), \
                patch.object(ci_release, "affected", return_value=set()) as policy:
            builds, _, digest = ci_release.plan(config, new, self.key)
            self.assertEqual(builds, set())
            self.assertEqual(digest, hashlib.sha256((self.server / "manifest.json").read_bytes()).hexdigest())
            self.assertIn(old["mods_git"], ancestor.call_args.args[0])
            policy.assert_called_once_with(old, new, ["mods/navdex/main.lua"])
            ancestor.side_effect = subprocess.CalledProcessError(1, "git")
            self.assertEqual(ci_release.plan(config, new, self.key)[0], ci_release.FULL)

    def test_manual_override_and_missing_baseline(self):
        event = self.root / "event.json"
        config = {"channel": {"url": "https://example.invalid"}}
        with patch.dict(os.environ, GITHUB_EVENT_PATH=str(event), FORCE_FULL_REBUILD=""), \
                patch.object(ci_release, "urlopen", side_effect=OSError) as request:
            event.write_text('{"release":{"body":"[force_full_rebuild]"}}')
            self.assertEqual(ci_release.plan(config, {}, self.key)[0], ci_release.FULL)
            request.assert_not_called()
            event.write_text('{"release":{"body":null}}')
            self.assertEqual(ci_release.plan(config, {}, self.key)[0], ci_release.FULL)
            request.assert_called_once()

    def test_navdex_resources(self):
        files = {}
        for bank in (53, 54, 279, 280):
            name = f"mods/kanto/a/0/0/2/{bank}.msg"
            files[name] = (release.ROOT / name).read_bytes()
        original = files.copy()
        release.add_navdex(files, release.ROOT)
        for name, prefix in original.items():
            self.assertEqual(files[name], prefix + (release.ROOT / name.replace("/kanto/", "/navdex/")).read_bytes())
        for member in ("2/4/676", "2/5/1011", "2/5/1012"):
            self.assertEqual(files["mods/kanto/a/0/" + member],
                             (release.ROOT / "mods/navdex/a/0" / member).read_bytes())
        with self.assertRaisesRegex(ValueError, "Conflicting"):
            release.add_navdex(files, release.ROOT)

    def test_content_assembly_and_stale_plan(self):
        data = release.build(None, self.server, self.key, ["navdex"])
        with zipfile.ZipFile(self.root / "onboarding.zip", "w") as archive:
            for path in self.server.iterdir():
                archive.write(path, path.name)
        with patch.dict(os.environ, GITHUB_SHA=data["mods_git"]), \
                patch.multiple(ci_release, PUBLIC=self.public, OUT=self.root):
            ci_release.assemble(self.key, [])
        self.assertEqual(release.verify((self.public / "manifest.json").read_bytes(), self.key.public_key()), data)
        publish = runpy.run_path(str(SCRIPTS / "deploy"))["publish"]
        with self.assertRaisesRegex(ValueError, "Production changed"):
            publish(self.remote, self.public, data, self.key, None, Mock(), restricted=True,
                    expected_manifest="0" * 64)

    def test_reuse_checks_downloaded_installers(self):
        import contextlib
        reuse = runpy.run_path(str(SCRIPTS / "upload"))["reuse"]
        files = ci_release.NAMES + ["SHA256SUMS"]
        assets = [dict(name=name, digest="sha256:" + hashlib.sha256(name.encode()).hexdigest(),
                       state="uploaded", size=len(name)) for name in files]
        previous = dict(tag_name="v1.0", assets=assets, draft=False, prerelease=False, sha="a"*40)
        with contextlib.chdir(self.root), patch.dict(reuse.__globals__, api=lambda _: previous), \
                patch("subprocess.run") as download:
            folder = Path("build-release/stage/installers")
            folder.mkdir(parents=True)
            for name in files:
                (folder / name).write_bytes(name.encode())
            reuse()
            (folder / "ios.ipa").write_bytes(b"changed")
            reuse(["windows.zip"])
            with self.assertRaisesRegex(ValueError, "production commit"):
                reuse(["windows.zip"], "b" * 40)
            self.assertNotIn("ios.ipa", download.call_args.args[0])
            with self.assertRaisesRegex(ValueError, "differ"):
                reuse()

    def test_roundtrip(self):
        release.build(None, self.server, self.key, ["navdex"])
        data = release.build(None, self.public, self.key, ["navdex"])
        publish = runpy.run_path(str(SCRIPTS / "deploy"))["publish"]
        publish(self.remote, self.public, data, self.key, None, Mock(), restricted=True)
        current = subprocess.check_output(self.remote + ["manifest"])
        self.assertEqual(release.verify(current, self.key.public_key()), data)
        self.assertEqual(sorted(p.suffix for p in self.server.iterdir()), [".json", ".zip"])
        self.assertFalse((self.server.parent / "compose.yaml").exists())

    def test_reject_stale_or_unsafe_transfer(self):
        release.build(None, self.server, self.key, ["navdex"])
        original = (self.server / "manifest.json").read_bytes()
        digest = hashlib.sha256(original).hexdigest()
        buf = io.BytesIO()
        with tarfile.open(fileobj=buf, mode="w:gz") as tar:
            tar.addfile(tarfile.TarInfo("../outside"))
        for command, expected in [("publish " + "0" * 64, b"remote release changed"),
                                  ("publish " + digest, b"Rejected release file"), ("sh", b"Unknown release command")]:
            result = subprocess.run(self.remote + [command], input=buf.getvalue(), capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(expected, result.stderr)
        self.assertEqual((self.server / "manifest.json").read_bytes(), original)
        self.assertFalse((self.server.parent / "outside").exists())

    def test_wrong_signer_and_stale_inputs(self):
        with patch.dict(os.environ, KANTO_SIGNING_KEY="A" * 43 + "="):
            with self.assertRaisesRegex(ValueError, "Wrong signing key"):
                ci_release.signing_key({"channel": {"key": "0" * 64}})
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, "w") as z:
            z.writestr("fingerprint", "old")
        with self.assertRaisesRegex(ValueError, "Refresh"):
            ci_inputs.restore(buf.getvalue(), self.root)

    def test_staged_inputs_are_selected_by_recipe_and_never_merged(self):
        def archive(recipe, files):
            buf = io.BytesIO()
            with zipfile.ZipFile(buf, "w") as z:
                z.writestr("fingerprint", recipe)
                for name, value in files.items():
                    z.writestr(name, value)
            return buf.getvalue()

        old, new = "a" * 64, "b" * 64
        member = f"inputs-{new}.zip"
        current = archive(old, {"old": b"old", member: archive(new, {"new": b"new"})})
        for recipe, name in ((old, "old"), (new, "new")):
            dest = self.root / name
            with patch.object(ci_inputs, "fingerprint", return_value=recipe):
                ci_inputs.restore(current, dest)
            self.assertEqual({f.name: f.read_text() for f in dest.iterdir()},
                             {"fingerprint": recipe, name: name})
        for nested, reason in ((archive(old, {}), "Refresh"),
                               (archive(new, {"../escape": b""}), "Invalid input path")):
            with patch.object(ci_inputs, "fingerprint", return_value=new):
                with self.assertRaisesRegex(ValueError, reason):
                    ci_inputs.restore(archive(old, {member: nested}), self.root / "bad")
            self.assertFalse((self.root / "escape").exists())

    @patch.dict(os.environ, GITHUB_REF_NAME="v1.0", GITHUB_SHA="tested", GITHUB_REPOSITORY="owner/game")
    def test_release_upload_resumes_and_rejects_replacement(self):
        import contextlib
        import json
        upload = runpy.run_path(str(SCRIPTS / "upload"))["upload"]
        event = self.root / "event.json"
        event.write_text(json.dumps({"release": {"id": 19, "tag_name": "v1.0"}}))
        notes = "Maintainer notes\n\n[Previous source](https://github.com/owner/game/archive/older.zip)\n"
        url = "https://github.com/owner/game/archive/tested.zip"
        target = dict(id=19, tag_name="v1.0", draft=False, prerelease=False, body=notes)
        commit = {"sha": "tested"}
        edits = []
        with contextlib.chdir(self.root), patch.dict(os.environ, GITHUB_EVENT_PATH=str(event)):
            for name in ci_release.NAMES:
                Path(name).write_bytes(name.encode())
            assets = {}

            def api(path, *args):
                if path == "commits/v1.0":
                    return commit
                self.assertEqual(path, "releases/19")
                if args:
                    self.assertEqual(args[:3], ("-X", "PATCH", "-f"))
                    self.assertEqual(len(args), 4)
                    self.assertTrue(args[3].startswith("body="))
                    target["body"] = args[3][5:]
                    edits.append(target["body"])
                return dict(target, assets=[dict(name=k, digest=v) for k, v in assets.items()])

            def send(command, **kwargs):
                self.assertIn(url, target["body"])
                for name in command[4:]:
                    assets[name] = "sha256:" + hashlib.sha256(Path(name).read_bytes()).hexdigest()

            with patch.dict(upload.__globals__, api=api), patch("subprocess.run", side_effect=send) as run:
                for obj, change in [(target, dict(id=20)), (target, dict(tag_name="v2.0")),
                                    (target, dict(draft=True)), (target, dict(prerelease=True)),
                                    (commit, dict(sha="moved"))]:
                    with patch.dict(obj, change), self.assertRaises(ValueError):
                        upload()
                run.assert_not_called()
                self.assertEqual(edits, [])
                upload()
                self.assertEqual(set(assets), set(ci_release.NAMES + ["SHA256SUMS"]))
                self.assertTrue(target["body"].startswith(notes))
                self.assertEqual(target["body"].count(url), 1)
                upload()
                self.assertEqual(run.call_count, 1)
                self.assertEqual(len(edits), 1)
                target["body"] = None
                upload()
                self.assertIn(url, target["body"])
                self.assertEqual(run.call_count, 1)
                self.assertEqual(len(edits), 2)
                del assets["ios.ipa"]
                target["body"] = f"[Custom label]({url})"
                def retag(command, **kwargs):
                    send(command, **kwargs)
                    commit["sha"] = "moved"

                with patch.dict(commit), patch.object(run, "side_effect", retag):
                    with self.assertRaisesRegex(ValueError, "tag"):
                        upload()
                upload()
                self.assertEqual(run.call_args.args[0][4:], ["ios.ipa"])
                self.assertEqual(len(edits), 2)
                target["body"] = notes
                Path("macos.zip").write_bytes(b"changed")
                with self.assertRaisesRegex(ValueError, "different content"):
                    upload()
                self.assertEqual(len(edits), 2)

    @patch.dict(os.environ, GITHUB_REF_NAME="v1.0.1", GITHUB_SHA="tested", GITHUB_REPOSITORY="owner/game")
    def test_latest_switch_requires_unchanged_complete_upload(self):
        script = runpy.run_path(str(SCRIPTS / "upload"))
        latest = script["latest"]
        files = [dict(name=name, digest="sha256:" + "a" * 64, state="uploaded", size=42)
                 for name in ci_release.NAMES + ["SHA256SUMS"]]
        old = dict(id=1, tag_name="v1.0.0", published_at="2027-01-01", assets=files,
                   draft=False, prerelease=False)
        new = dict(old, id=2, tag_name="v1.0.1", published_at="2027-01-02", assets=[])
        current = new
        commit = {"sha": "tested"}

        def api(path, *args):
            nonlocal current
            if path == "commits/v1.0.1":
                return commit
            if path == "releases/latest":
                return current
            if path == "releases?per_page=100":
                return [new, dict(old, id=3, prerelease=True), old]
            item = {"releases/1": old, "releases/2": new}[path]
            if args:
                self.assertEqual(args, ("-X", "PATCH", "-f", "make_latest=true"))
                current = item
            return item

        with patch.dict(latest.__globals__, api=api):
            old["assets"] = [f for f in files if f["name"] != "linux-aarch64.AppImage"]
            self.assertIsNone(script["fingerprint"](old))
            latest(new)
            self.assertIs(current, old)
            old["assets"] = files
            expected = script["fingerprint"](old)
            for items in ([], files[:-1], files[1:], [dict(files[0], digest="changed"), *files[1:]]):
                new["assets"] = items
                with self.assertRaisesRegex(ValueError, "differ"):
                    latest(new, expected)
                self.assertIs(current, old)
            new["assets"] = files
            with self.assertRaisesRegex(ValueError, "source"):
                latest(new, expected)
            self.assertIs(current, old)
            new["body"] = "[Source](https://github.com/owner/game/archive/tested.zip)"
            with patch.dict(commit, sha="moved"), self.assertRaisesRegex(ValueError, "tag"):
                latest(new, expected)
            self.assertIs(current, old)
            latest(new, expected)
            latest(new, expected)
            self.assertIs(current, new)
            with self.assertRaisesRegex(ValueError, "newer"):
                latest(old, expected)

    @patch.dict(os.environ, GITHUB_RUN_NUMBER="500")
    @patch("native.clients")
    def test_linux_installers_match_the_signed_targets(self, clients):
        import json
        with zipfile.ZipFile(self.root / "onboarding.zip", "w") as bundle:
            bundle.writestr("manifest.json", json.dumps({"release": {"revision": 42}}))
        with patch.multiple(ci_release, OUT=self.root, FILES=self.root, STAGE=self.root, PUBLIC=self.public):
            for platform, arch, machine in [("linux", "x86_64", 62), ("linux-aarch64", "aarch64", 183)]:
                app = self.root / platform / f"Kanto-Linux-{arch}.AppImage"
                app.parent.mkdir()
                image = b"\x7fELF\x02\x01\x01\0AI\x02" + bytes(7) + machine.to_bytes(2, "little")
                app.write_bytes(image)
                ci_release.package(platform, dict(host="test.invalid", dsn="", offset=0))
                self.assertEqual(clients.call_args.args[0], {platform})
                self.assertEqual((self.root / (platform + ".AppImage")).read_bytes(), image)
                metadata = json.loads((self.root / (platform + ".json")).read_bytes())
                pkg = metadata["linux-" + arch]
                self.assertEqual(pkg["revision"], 42)
                with zipfile.ZipFile(self.public / (pkg["sha256"] + ".zip")) as archive:
                    self.assertEqual(archive.read("Kanto.AppImage"), image)

    def test_windows_installer_matches_signed_maps(self):
        record = "mods/kanto/a/0/2/4/676"
        bank = "mods/kanto/a/0/0/2/54.msg"
        files = {record: b"item", bank: b"627 = Parcel\n676 = NavDex\n"}
        self.public.mkdir()
        maps = release.package(self.public, files)
        package = self.public / (maps["sha256"] + ".zip")
        installer = self.root / "windows.zip"
        for contents in ({bank: files[bank]}, {record: files[record], bank: b"627 = Parcel\n"}, files):
            with zipfile.ZipFile(installer, "w") as archive:
                for name, blob in contents.items():
                    archive.writestr("K5/." + name, blob)
            if contents == files:
                ci_release.check_windows_maps(installer, package, maps)
            else:
                with self.assertRaisesRegex(ValueError, "differs from signed maps"):
                    ci_release.check_windows_maps(installer, package, maps)

    def test_assemble_all_targets(self):
        import json
        for name in ["eidos.exe", "SDL3.dll", "launcher.dll"]:
            (self.root / name).write_bytes(b"fixture")
        data = release.build(self.root, self.public, self.key, ["navdex"])
        for name in ci_release.NAMES:
            (self.root / name).write_bytes(b"fixture")
        android = release.package(self.public, {"Kanto.apk": b"fixture"})
        android.update(certificate="ab" * 32, version=1001)
        (self.root / "android.json").write_text(json.dumps(android))
        for kind, target, files in [
            ("linux", "linux-x86_64", ["Kanto.AppImage"]),
            ("linux-aarch64", "linux-aarch64", ["Kanto.AppImage"]),
            ("macos", "macos-arm64", ["Eidos.app/Contents/MacOS/eidos", "Eidos.app/Contents/Info.plist"]),
        ]:
            pkg = release.package(self.public, {name: b"fixture" for name in files})
            pkg["revision"] = data["revision"] - 1
            (self.root / (kind + ".json")).write_text(json.dumps({target: pkg}))
        with patch.multiple(ci_release, PUBLIC=self.public, FILES=self.root, STAGE=self.root), \
                patch.dict(os.environ, GITHUB_SHA=data["mods_git"]):
            ci_release.assemble(self.key, list(ci_release.PLATFORMS))
            signed = release.verify((self.public / "manifest.json").read_bytes(), self.key.public_key())
            self.assertEqual(signed["android"], android)
            self.assertEqual(set(signed["desktop"]), {"macos-arm64", "linux-x86_64", "linux-aarch64"})
            (self.public / (android["sha256"] + ".zip")).write_bytes(b"invalid")
            with self.assertRaisesRegex(ValueError, "Damaged"):
                ci_release.assemble(self.key, list(ci_release.PLATFORMS))

    def test_environment_scope(self):
        import json
        production = runpy.run_path(str(SCRIPTS / "configure"))["production"]
        repo = json.dumps({"id": 1513780543, "private": False, "permissions": {"admin": True}})
        env = json.dumps({"deployment_branch_policy": {"custom_branch_policies": True}})
        protected = json.dumps({"environments": [{"name": "production"}]})
        broad = json.dumps({"branch_policies": [{"type": "branch", "name": "*"}]})
        with self.assertRaisesRegex(SystemExit, "Unexpected deployment"):
            production(Mock(side_effect=[repo, protected, env, broad]))
        gh = Mock(side_effect=[repo, '{"environments":[]}', "", env, '{"branch_policies":[]}', "", ""])
        production(gh)
        self.assertEqual({call.args[3] for call in gh.call_args_list[-2:]}, {"name=main", "name=v*"})

    @patch.dict(os.environ, GITHUB_SHA="tested", GITHUB_REPOSITORY="owner/game")
    def test_first_release_publishes_only_verified_draft(self):
        import json
        first = runpy.run_path(str(SCRIPTS / "upload"))["first_release"]
        draft = dict(id=19, tag_name="v1.0.0", target_commitish="tested", draft=True,
                     body="[Source](https://github.com/owner/game/archive/tested.zip)",
                     prerelease=False, assets=[dict(name="ios.ipa", digest="sha256:abc")])
        history = [{"commit": {"sha": "tested"}}, [], [], [draft], [], {"draft": False},
                   {"object": {"sha": "tested"}}]
        with patch("subprocess.check_output", side_effect=list(map(json.dumps, history))) as api, \
                patch("subprocess.run") as create:
            first({"ios.ipa": "abc"})
            self.assertIn("--draft", create.call_args.args[0])
            self.assertIn("https://github.com/owner/game/archive/tested.zip",
                          create.call_args.args[0][create.call_args.args[0].index("--notes") + 1])
            self.assertIn("draft=false", api.call_args_list[-2].args[0])
        for replies in [[{"commit": {"sha": "changed"}}], history[:2] + [[{"ref": "existing"}]],
                        [history[0], [draft]]]:
            with patch("subprocess.check_output", side_effect=list(map(json.dumps, replies))) as api, \
                    patch("subprocess.run") as create:
                with self.assertRaises(ValueError):
                    first({"ios.ipa": "different"})
                create.assert_not_called()
                self.assertTrue(all("PATCH" not in call.args[0] for call in api.call_args_list))

    @patch.dict(os.environ, GITHUB_SHA="tested", GITHUB_REPOSITORY="owner/game")
    def test_first_release_resume_keeps_notes_and_checks_source_before_publish(self):
        first = runpy.run_path(str(SCRIPTS / "upload"))["first_release"]
        draft = dict(id=19, tag_name="v1.0.0", target_commitish="tested", draft=True, body="My notes  \n",
                     prerelease=False, assets=[dict(name="ios.ipa", digest="sha256:abc")])
        url = "https://github.com/owner/game/archive/tested.zip"
        prefix = [{"commit": {"sha": "tested"}}, [draft], []]
        with patch("subprocess.run") as create, patch.dict(first.__globals__, api=Mock(side_effect=prefix + [draft])):
            with self.assertRaisesRegex(ValueError, "source"):
                first({"ios.ipa": "abc"})
            create.assert_not_called()
        linked = dict(draft, body=draft["body"] + f"\n\n[Source]({url})")
        api = Mock(side_effect=prefix + [linked, dict(linked, draft=False), {"object": {"sha": "tested"}}])
        with patch("subprocess.run") as create, patch.dict(first.__globals__, api=api):
            first({"ios.ipa": "abc"})
            create.assert_not_called()
            edit = api.call_args_list[3].args
            self.assertEqual(edit[:-1], ("releases/19", "-X", "PATCH", "-f"))
            self.assertTrue(edit[-1].startswith("body=" + draft["body"]))
            self.assertIn(url, edit[-1])
            self.assertIn("draft=false", api.call_args_list[4].args)

        published = dict(draft, draft=False)
        prefix = [prefix[0], [published]]
        api = Mock(side_effect=prefix + [{"object": {"sha": "moved"}}])
        with patch.dict(first.__globals__, api=api), self.assertRaisesRegex(ValueError, "tag target"):
            first({"ios.ipa": "abc"})
        self.assertFalse(any("PATCH" in call.args for call in api.call_args_list))
        api = Mock(side_effect=prefix + [{"object": {"sha": "tested"}}, dict(linked, draft=False)])
        with patch.dict(first.__globals__, api=api):
            first({"ios.ipa": "abc"})
            self.assertEqual(api.call_args.args[:-1], ("releases/19", "-X", "PATCH", "-f"))
            self.assertIn(url, api.call_args.args[-1])
