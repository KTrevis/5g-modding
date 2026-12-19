"""Prepare the local desktop game for play, reusing CMake's dependency graph."""
from contextlib import redirect_stdout
import fcntl
import os
from pathlib import Path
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


def build():
    BUILD.mkdir(parents=True, exist_ok=True)
    with (BUILD / "play.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        module, host = BUILD / "module", BUILD / "host"
        bootstrap = not (configured(module) and configured(host))
        print("Première compilation d’Eidos avec Lua…" if bootstrap else "Vérification d’Eidos…",
              file=sys.stderr)
        with LOG.open("w") as log, redirect_stdout(log):
            # CMake tracks the C includes. Only rewrite them when the Lua changed.
            apigen.write_files(apigen.embedded_lua())
            if bootstrap:
                data = os.environ.get("DATA") or Path.home() / "Library/Application Support/eidos/extract/data"
                subprocess.run([sys.executable, ROOT / "tools/build64.py", "--build-dir", BUILD,
                                "--fast", "--lua-ui", "--fetch", "--data-root", Path(data).resolve()],
                               stdout=log, stderr=subprocess.STDOUT, check=True)
            else:
                build64.run_module_build(["cmake", "--build", str(module), "--target", "eidos_boot"])
                log.flush()
                subprocess.run(["cmake", "--build", host, "--target", "eidos", "--parallel", "8"],
                               stdout=log, stderr=subprocess.STDOUT, check=True)
        return host / "eidos"


if __name__ == "__main__":
    try:
        print(build())
    except subprocess.CalledProcessError:
        sys.exit(f"Échec de la compilation d’Eidos. Voir {LOG}")
    except OSError as error:
        sys.exit(f"Impossible de compiler Eidos. {error}")
