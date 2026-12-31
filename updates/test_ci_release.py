"""Exercise the same restricted SSH protocol with a disposable local public directory."""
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

    def test_release_upload_resumes_and_rejects_replacement(self):
        import contextlib
        upload = runpy.run_path(str(SCRIPTS / "upload"))["upload"]
        with contextlib.chdir(self.root), patch.dict(os.environ, GITHUB_REF_NAME="v1.0"):
            for name in ci_release.NAMES:
                Path(name).write_bytes(name.encode())
            assets = {}

            def send(command, **kwargs):
                for name in command[4:]:
                    assets[name] = "sha256:" + hashlib.sha256(Path(name).read_bytes()).hexdigest()

            with patch.dict(upload.__globals__, assets=lambda: assets), patch("subprocess.run", side_effect=send) as run:
                upload()
                self.assertEqual(set(assets), set(ci_release.NAMES + ["SHA256SUMS"]))
                upload()
                self.assertEqual(run.call_count, 1)
                del assets["ios.ipa"]
                upload()
                self.assertEqual(run.call_args.args[0][4:], ["ios.ipa"])
                Path("macos.zip").write_bytes(b"changed")
                with self.assertRaisesRegex(ValueError, "different content"):
                    upload()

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
            ("macos", "macos-arm64", ["Eidos.app/Contents/MacOS/eidos", "Eidos.app/Contents/Info.plist"]),
        ]:
            pkg = release.package(self.public, {name: b"fixture" for name in files})
            pkg["revision"] = data["revision"] - 1
            (self.root / (kind + ".json")).write_text(json.dumps({target: pkg}))
        with patch.multiple(ci_release, PUBLIC=self.public, FILES=self.root, STAGE=self.root), \
                patch.dict(os.environ, GITHUB_SHA=data["mods_git"]):
            ci_release.assemble(self.key, True)
            signed = release.verify((self.public / "manifest.json").read_bytes(), self.key.public_key())
            self.assertEqual(signed["android"], android)
            self.assertEqual(set(signed["desktop"]), {"macos-arm64", "linux-x86_64"})
            (self.public / (android["sha256"] + ".zip")).write_bytes(b"invalid")
            with self.assertRaisesRegex(ValueError, "Damaged"):
                ci_release.assemble(self.key, True)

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
                     prerelease=False, assets=[dict(name="ios.ipa", digest="sha256:abc")])
        history = [{"commit": {"sha": "tested"}}, [], [], [draft], [], {"draft": False},
                   {"object": {"sha": "tested"}}]
        with patch("subprocess.check_output", side_effect=list(map(json.dumps, history))) as api, \
                patch("subprocess.run") as create:
            first({"ios.ipa": "abc"})
            self.assertIn("--draft", create.call_args.args[0])
            self.assertIn("draft=false", api.call_args_list[-2].args[0])
        for replies in [[{"commit": {"sha": "changed"}}], history[:2] + [[{"ref": "existing"}]],
                        [history[0], [draft]]]:
            with patch("subprocess.check_output", side_effect=list(map(json.dumps, replies))) as api, \
                    patch("subprocess.run") as create:
                with self.assertRaises(ValueError):
                    first({"ios.ipa": "different"})
                create.assert_not_called()
                self.assertTrue(all("PATCH" not in call.args[0] for call in api.call_args_list))
