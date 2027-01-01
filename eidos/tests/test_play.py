"""Launcher regression checks using a small two-stage CMake project."""
import os
from pathlib import Path
import shlex
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[2]


class GameIncludesTest(unittest.TestCase):
    def test_clean_nitro_build_without_twl(self):
        with tempfile.TemporaryDirectory() as work:
            root = Path(work)
            (root / "layout").mkdir()
            (root / "layout/layout.json").write_text("{}")
            tools = root / "tools"
            tools.mkdir()
            shutil.copy2(ROOT / "aletheia/tools/gendata.py", tools)
            # Use the actual include list with synthetic DS regions and no ROM.
            (tools / "match.py").write_text("""
_REGION_CACHE = {}
def load_regions(layout, extract, overlays):
    return {"arm9", "arm9_autoload0_ITCM", "ov119"}
def target_bytes(addr, size, region):
    if region not in _REGION_CACHE["regions"]:
        raise SystemExit(f"no region named {region!r}")
    return region, bytes(size)
""")
            subprocess.run([sys.executable, ROOT / "eidos/tools/aletheiagen.py",
                            root, root / "extract"], check=True, stdout=subprocess.DEVNULL)
            generated = root / "build/gen"
            self.assertTrue((generated / "itcm_01FF8328.inc").is_file())
            self.assertTrue((generated / "words_sha1_02081E6C.inc").is_file())
            self.assertTrue((generated / "h16_ov119_021E8190.inc").is_file())
            self.assertFalse((generated / "twl_0272EB9C.inc").exists())


class PlayTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix="play test ")
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.build = self.root / "eidos/build-play/run"
        (self.root / "mods/demo").mkdir(parents=True)
        for name in ("scripts/game/play", "scripts/game/play-test", "maps/region-limits.json", "eidos/tools/play-mods.sh", "eidos/tools/play_build.py",
                     "eidos/tools/build64.py", "eidos/tools/resolve_mods.py", "eidos/tools/apigen.py"):
            target = self.root / name
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / name, target)
        self.lua = self.root / "eidos/sdk/lua"
        self.lua.mkdir(parents=True)
        (self.lua / "objects.lua").write_text("return 1\n")
        self.game = self.root / "game stub"
        self.game.write_text('#!/bin/sh\nprintf "%s\\n" "$@" > launched\n')
        self.game.chmod(0o755)
        self.env = os.environ.copy()
        for key in ("SAVE", "GAME", "EIDOS_DEV_FD"):
            self.env.pop(key, None)

    def test_channel_play_opens_game_window(self):
        # The packaged launcher adds --mod, which makes the engine default
        # to a headless 600-frame run. Exercise Play without an actual UI.
        if not shutil.which("cc") or not shutil.which("pkg-config") or subprocess.call(
                ["pkg-config", "--exists", "sdl3"]):
            self.skipTest("The desktop launcher test needs SDL3 and a C compiler")
        flags = subprocess.check_output(["pkg-config", "--cflags", "--libs", "sdl3"], text=True)
        (self.root / "kanto_channel.h").write_text('static const char kanto_channel[] = "{}";\n')
        binary = self.root / "launcher"
        subprocess.run(["cc", "-I", self.root, "-I", ROOT / "updates/core", "-I", ROOT / "eidos/host",
                        ROOT / "eidos/host/kanto_channel.c", ROOT / "eidos/tests/channel_play.c",
                        *shlex.split(flags), "-o", binary], check=True)
        env = dict(self.env, EIDOS_KANTO_DIR=str(self.root))
        env.pop("EIDOS_WINDOW_HIDDEN", None)
        for options in ([], ["--fullscreen"]):
            args = subprocess.check_output([binary, *options], env=env, text=True).splitlines()
            self.assertIn("--window", args)
            self.assertIn("--mod", args)
            self.assertNotIn("--windowed", args)
            self.assertEqual(args[:len(options)], options)

    def launch(self, success=True, command=("./scripts/game/play", "--no-dev")):
        marker = self.root / "launched"
        marker.unlink(missing_ok=True)
        result = subprocess.run([*command, "--frames", "10"], cwd=self.root,
                                env=self.env, capture_output=True, text=True)
        log = self.build / "build.log"
        self.assertEqual(result.returncode == 0, success, result.stdout + result.stderr
                         + (log.read_text() if log.exists() else ""))
        self.assertEqual(marker.exists(), success)
        if success:
            self.assertIn("--frames\n10\n", marker.read_text())

        return result.stderr

    def test_background_launch(self):
        self.game.write_text(self.game.read_text() +
                             'echo "${EIDOS_WINDOW_HIDDEN-unset} ${SDL_MAC_BACKGROUND_APP-unset}" > visibility\n')
        self.env["GAME"] = str(self.game)
        for key in ("EIDOS_WINDOW_HIDDEN", "SDL_MAC_BACKGROUND_APP"):
            self.env.pop(key, None)
        save = self.root / "demo.sav"
        save.write_bytes(b"demo")
        self.env.update(SAVE=str(save), TERM_PROGRAM="t3code", T3CODE_THREAD_ID="test",
                        CODEX_THREAD_ID="test", EIDOS_UI_SCRIPT="capture")
        for command, expected in [
            (("./scripts/game/play", "--no-dev"), "unset unset"),
            (("./scripts/game/play-test",), "1 1"),
            (("./scripts/game/play-test", "--mods", "mods/demo"), "1 1"),
        ]:
            with self.subTest(command=command):
                self.launch(command=command)
                self.assertEqual((self.root / "visibility").read_text().strip(), expected)

    def test_development_only_library(self):
        library = self.root / "mods/diagnostics"
        library.mkdir()
        (library / ".dev-only").touch()
        self.env["GAME"] = str(self.game)
        self.launch()
        self.assertNotIn("diagnostics", (self.root / "launched").read_text())
        self.env["EIDOS_DEV_FD"] = "9"
        self.launch(command=("./scripts/game/play",))
        self.assertIn("diagnostics", (self.root / "launched").read_text())

    def test_explicit_game_skips_build(self):
        self.env["GAME"] = str(self.game)
        self.launch()
        self.assertFalse(self.build.exists())

    def test_first_launch(self):
        # Replace the expensive toolchain with a stand-in that verifies its inputs.
        (self.root / "eidos/tools/build64.py").write_text("""
def mac_usb_sdl():
    return "sdl with usb"

if __name__ == "__main__":
    import shutil
    import sys
    from pathlib import Path
    assert {"--fetch", "--fast", "--lua-ui"} <= set(sys.argv)
    assert Path(sys.argv[sys.argv.index("--data-root") + 1]) == Path.cwd() / "data path"
    assert sys.argv[sys.argv.index("--sdl3-prefix") + 1] == mac_usb_sdl()
    game = Path(sys.argv[sys.argv.index("--build-dir") + 1]) / "host/eidos"
    game.parent.mkdir()
    shutil.copy2("game stub", game)
    print("+ cmake --build module --target eidos_boot")
    print("[1/1] Re-running CMake...")
    print("[1/4] Building C object CMakeFiles/boot.dir/main.c.o")
    print("[4/4] Linking C executable eidos_boot.wasm")
    print("+ python tools/wasm_weakcheck.py")
    print("+ cmake -S host -B build")
    print("+ cmake --build host --parallel 8")
    print("[  1%] wasm-opt --fpcast-emu -O2")
    print("[  2%] wasm2c")
    print("[ 55%] Building C object CMakeFiles/eidos.dir/game_31.c.o")
    print("[100%] Linking C executable eidos")
    print("build output")
""")
        self.env["DATA"] = "data path"
        status = self.launch()
        self.assertIn("1/2 module  25%", status)
        self.assertIn("2/2 host  55%", status)
        self.assertIn("2/2 host 100%", status)
        for detail in ("Resolving mod dependencies", "Preparing Lua scripts", "Compiling 1/4  main.c",
                       "Linking 4/4  eidos_boot.wasm", "Checking WebAssembly symbols",
                       "Configuring Eidos host", "Optimizing WebAssembly", "Converting WebAssembly to C",
                       "Compiling game_31.c", "Linking eidos", "Preparing game profile", "Launching Eidos"):
            self.assertIn(detail, status)
        self.assertNotIn("Building C object", status)
        self.assertIn("build output", (self.build / "build.log").read_text())

    def stage(self, name, target, output, source, depends):
        project = self.root / name
        project.mkdir()
        (project / "CMakeLists.txt").write_text(f"""
cmake_minimum_required(VERSION 3.20)
project({name} NONE)
option(EIDOS_LUA_BRIDGE "Lua" ON)
add_custom_command(OUTPUT built.stamp
    COMMAND "${{CMAKE_COMMAND}}" -E copy "{source}" "{output}"
    COMMAND "${{CMAKE_COMMAND}}" -E touch built.stamp
    DEPENDS "{depends}" VERBATIM)
add_custom_target({target} DEPENDS built.stamp)
""")
        subprocess.run(["cmake", "-S", project, "-B", self.build / name], check=True,
                       stdout=subprocess.DEVNULL)

    def test_incremental_and_failed_build(self):
        # Keep the machine's libusb and SDL cache out of the test.
        with (self.root / "eidos/tools/build64.py").open("r+") as f:
            source = f.read()
            main = 'if __name__ == "__main__":'
            self.assertIn(main, source)
            f.seek(0)
            f.write(source.replace(main, "def mac_usb_sdl():\n    return None\n\n\n" + main))
        module = self.build / "module/game.wasm"
        game = self.build / "host/eidos"
        self.stage("module", "eidos_boot", module, self.game, self.game)
        self.stage("host", "eidos", game, module, f"{module};{self.lua}/objects.inc")
        self.launch()
        # Give Make a whole-second gap without waiting for the wall clock.
        past = int(time.time()) - 10
        for offset, path in enumerate((self.game, self.lua / "objects.inc", module,
                                       self.build / "module/built.stamp", game,
                                       self.build / "host/built.stamp")):
            os.utime(path, (past + offset, past + offset))
        mtimes = module.stat().st_mtime_ns, game.stat().st_mtime_ns
        self.launch()
        self.assertEqual(mtimes, (module.stat().st_mtime_ns, game.stat().st_mtime_ns))
        (self.lua / "objects.lua").write_text("return 2\n")
        status = self.launch()
        self.assertIn("1/2 module 100%", status)
        self.assertIn("2/2 host 100%", status)
        self.assertEqual(module.stat().st_mtime_ns, mtimes[0])
        self.assertGreater(game.stat().st_mtime_ns, mtimes[1])
        self.game.unlink()
        self.assertNotIn("1/2 module 100%", self.launch(success=False))


if __name__ == "__main__":
    unittest.main()
