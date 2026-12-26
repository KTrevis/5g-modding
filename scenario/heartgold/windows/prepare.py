"""Import local ROM data for the portable Windows version of Kanto."""
import hashlib
from pathlib import Path
import subprocess
import sys
import tempfile
import traceback

tools = Path(__file__).resolve().parent
root = tools.parent
hg = tools / "scenario/heartgold"
sys.path.insert(0, str(hg))
data = root / "extract"
kanto = root / "mods/kanto"


# Exit codes shared with eidos/host/kanto_win.c.
BLACK, HEARTGOLD, WRONG_BLACK, WRONG_HEARTGOLD = 10, 11, 12, 13


def check(folder):
    for manifest in (tools / "heartgold.sha256", hg / "packs.sha256"):
        for line in manifest.read_text().splitlines():
            expected, name = line.split("  ")
            path = folder / name
            if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != expected:
                return name
    return None


def prepare(kind="", path=None):
    if not (data / "eidos_manifest.json").is_file() or not (data / "data/a").is_dir():
        if kind == "heartgold":
            import source
            if path.stat().st_size != 134217728 or hashlib.sha256(path.read_bytes()).hexdigest() != source.IPKJ:
                return WRONG_HEARTGOLD
            return BLACK  # Keep the verified path until Noir is imported.
        if kind != "black":
            return BLACK
        with path.open("rb") as stream:
            if stream.read(16)[12:] != b"IRBO":
                return WRONG_BLACK
        subprocess.run([tools / "eidos_extract.exe", path, data], check=True,
                       creationflags=subprocess.CREATE_NO_WINDOW)
    if check(kanto):
        if kind != "heartgold":
            return HEARTGOLD
        import player
        with tempfile.TemporaryDirectory(dir=root) as tmp:
            stage = Path(tmp)
            try:
                player.extract(path, stage, data / "data", tools / "kenon-map.exe")
            except SystemExit as exc:
                if exc.code == 2:
                    return WRONG_HEARTGOLD
                raise
            bad = check(stage)
            if bad:
                raise RuntimeError("Invalid HeartGold file " + bad)
            for item in stage.rglob("*"):
                if item.is_file():
                    dest = kanto / item.relative_to(stage)
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    item.replace(dest)
    (root / "profile/saves").mkdir(parents=True, exist_ok=True)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(prepare(sys.argv[1], Path(sys.argv[2])) if len(sys.argv) == 3 else prepare())
    except Exception:
        with (root / "profile/import.log").open("a", encoding="utf-8") as log:
            traceback.print_exc(file=log)
        sys.exit(1)
