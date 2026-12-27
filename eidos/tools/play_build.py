"""Prepare the local desktop game for play, reusing CMake's dependency graph."""
from contextlib import redirect_stdout
import fcntl
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

import apigen
import build64

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build-play/run"
LOG = BUILD / "build.log"


def configured(stage):
    cache = stage / "CMakeCache.txt"
    return (cache.is_file() and "EIDOS_LUA_BRIDGE:BOOL=ON" in cache.read_text()
            and any((stage / name).is_file() for name in ("build.ninja", "Makefile")))


def operation(description):
    if description.startswith("wasm-opt"):
        return "Optimizing WebAssembly", "wasm-opt"
    if description.startswith("wasm2c"):
        return "Converting WebAssembly to C", "wasm2c"
    if " object " in description and description.startswith("Building "):
        return "Compiling", Path(description).name.removesuffix(".o")
    if description.startswith("Linking "):
        return "Linking", Path(description.split()[-1]).name
    if description.startswith("Generating "):
        return "Generating", description[len("Generating "):]
    return description, ""


class Progress:
    """Keep one terminal line per operation, even for hundreds of source files."""
    def __init__(self):
        self.stage = None
        self.tty = sys.stderr.isatty()

    def finish(self):
        if self.stage:
            self.show(100, "Done")
            self.stage = None

    def start(self, stage):
        self.finish()
        self.stage = stage
        self.last = -1
        self.action = ""
        self.show(0, "Checking dependencies")

    def show(self, percent, action, detail=""):
        percent = max(self.last, percent)
        if self.action == action:
            if not self.tty and percent // 10 == self.last // 10:
                return
        elif self.tty and self.action:
            print(file=sys.stderr)
        self.action, self.last = action, percent
        message = f"Eidos {self.stage} {percent:3d}%  {action} {detail}".rstrip()
        if self.tty:
            width = max(1, shutil.get_terminal_size().columns - 1)
            message = "\r" + message[:width].ljust(width)
        print(message, end="" if self.tty and percent < 100 else "\n", file=sys.stderr, flush=True)

    def line(self, line):
        # build64 prints each command before running it during the first build.
        if line.startswith("+ ") and "wasm_weakcheck.py" in line:
            self.finish()
            print("Checking WebAssembly symbols…", file=sys.stderr)
        elif line.startswith("+ cmake -S "):
            target = "module" if "-DEIDOS_BOOT=ON" in line else "host"
            print(f"Configuring Eidos {target}…", file=sys.stderr)
        elif line.startswith("+ cmake --build "):
            self.start("1/2 module" if "--target eidos_boot" in line else "2/2 host")
        if not self.stage:
            return
        if line.startswith("ninja: no work to do"):
            self.show(self.last, "Up to date")
        match = re.match(r"\[\s*(\d+)(?:/(\d+)|%)\]\s*(.*)", line)
        if match:
            done, total, description = match.groups()
            # Ninja counts build-file regeneration separately from the real build.
            if description.startswith(("Re-running CMake", "Re-checking globbed directories")):
                self.show(self.last, description.strip())
                return
            action, detail = operation(description.strip())
            if total:
                detail = f"{done}/{total}  {detail}"
            # Make can announce the last task before it actually succeeds.
            percent = min(99, 100 * int(done) // max(1, int(total or 100)))
            self.show(percent, action, detail)


def stream(args, log, progress):
    with subprocess.Popen(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          encoding="utf-8", errors="replace") as process:
        for line in process.stdout:
            log.write(line)
            progress.line(line)
        if process.wait():
            raise subprocess.CalledProcessError(process.returncode, args)


def build():
    BUILD.mkdir(parents=True, exist_ok=True)
    with (BUILD / "play.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        module, host = BUILD / "module", BUILD / "host"
        bootstrap = not (configured(module) and configured(host))
        print("Building Eidos with Lua for the first time…" if bootstrap else "Checking Eidos…",
              file=sys.stderr)
        progress = Progress()
        with LOG.open("w", buffering=1) as log, redirect_stdout(log):
            # CMake tracks the C includes. Only rewrite them when the Lua changed.
            print("Preparing Lua scripts…", file=sys.stderr)
            apigen.write_files(apigen.embedded_lua())
            prefix = build64.mac_usb_sdl()
            if prefix and not bootstrap:
                bootstrap = f"SDL3_PREFIX:PATH={prefix}\n" not in (host / "CMakeCache.txt").read_text()
            if bootstrap:
                print("Preparing build tools and dependencies…", file=sys.stderr)
                data = os.environ.get("DATA") or Path.home() / "Library/Application Support/eidos/extract/data"
                stream([sys.executable, "-u", ROOT / "tools/build64.py", "--build-dir", BUILD,
                        *(["--sdl3-prefix", prefix] if prefix else []),
                        "--fast", "--lua-ui", "--fetch", "--data-root", Path(data).resolve()],
                       log, progress)
            else:
                progress.start("1/2 module")
                build64.run_module_build(["cmake", "--build", str(module), "--target", "eidos_boot"],
                                         on_line=progress.line)
                progress.start("2/2 host")
                stream(["cmake", "--build", host, "--target", "eidos", "--parallel", "8"],
                       log, progress)
            progress.finish()
        return host / "eidos"


if __name__ == "__main__":
    try:
        print(build())
    except subprocess.CalledProcessError:
        sys.exit(f"Eidos build failed. See {LOG}")
    except OSError as error:
        sys.exit(f"Cannot build Eidos. {error}")
