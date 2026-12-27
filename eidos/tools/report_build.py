"""Stamp the host and keep matching private symbols outside packaging trees."""
import hashlib
import os
import re
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]


def revision(*paths):
    def git(*args):
        return subprocess.check_output(["git", *args], cwd=ROOT, stderr=subprocess.DEVNULL)
    try:
        commit = git("rev-parse", "HEAD").decode().strip()
        if not isinstance(commit, str) or not re.fullmatch(r"[a-f0-9]{40}", commit):
            return "unknown"
        dirty = git("status", "--porcelain", "--untracked-files=normal", "--", *paths)
        return commit + ("-dirty" if dirty else "")
    except (OSError, subprocess.CalledProcessError):
        return "unknown"


def stamp(folder, seed):
    folder.mkdir(exist_ok=True)
    source = revision("eidos", "updates")
    mods = revision("mods")
    # Keep no-op builds cheap. A source change or new configuration rotates the ID.
    h = hashlib.sha256((seed + source + mods).encode())
    if source.endswith("-dirty"):
        changed = subprocess.check_output(
            ["git", "ls-files", "-moz", "--exclude-standard", "--", "eidos", "updates"], cwd=ROOT)
        for name in sorted(set(changed.split(b"\0")) - {b""}):
            file = ROOT / os.fsdecode(name)
            h.update(name)
            if file.is_file():
                h.update(file.read_bytes())
        h.update(subprocess.check_output(["git", "diff", "--cached", "--raw", "--", "eidos", "updates"], cwd=ROOT))
    identity = h.hexdigest()[:24]
    data = f'#define KANTO_BUILD_ID "{identity}"\n#define KANTO_GIT "{source}"\n#define KANTO_LOCAL_MODS "{mods}"\n'
    header = folder / "report_build.h"
    if not header.exists() or header.read_text() != data:
        header.write_text(data)


def archive(folder, path):
    build = (folder / "report_build.h").read_text().split('"')[1]
    home = Path(os.environ.get("KANTO_DEPLOY_HOME", "~/.config/kanto-deploy")).expanduser()
    root = Path(os.environ.get("KANTO_SYMBOLS", home / "symbols")).expanduser().resolve()
    root.mkdir(parents=True, exist_ok=True, mode=0o700)
    for dest in {folder / "symbols", root}:
        dest.mkdir(exist_ok=True)
        if path.is_dir():
            shutil.copytree(path, dest / build, dirs_exist_ok=True)
        else:
            shutil.copyfile(path, dest / (build + ".map"))
            dwarf = Path(str(path) + ".dSYM/Contents/Resources/DWARF")
            if dwarf.is_dir():
                shutil.copyfile(next(dwarf.iterdir()), dest / (build + ".dwarf"))
        shutil.copyfile(folder / "report_build.h", dest / (build + ".h"))


if __name__ == "__main__":
    action, base, arg = sys.argv[1:]
    if action == "stamp":
        stamp(Path(base), arg)
    else:
        archive(Path(base), Path(arg))
