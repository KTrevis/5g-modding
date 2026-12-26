"""Build the native sidecar for this host before Tauri packages the launcher."""
from pathlib import Path
import os
import subprocess
import shutil
import venv

launcher = Path(__file__).resolve().parent
root = launcher.parents[1]
src = root / "scenario/heartgold"
target = launcher / "src-tauri/target/heartgold"
python = target / ("Scripts/python.exe" if os.name == "nt" else "bin/python")
if not python.exists():
    venv.create(target, with_pip=True)
subprocess.run([python, "-m", "pip", "install", "pyinstaller==6.22.3", "ndspy==4.2.0", "Pillow", "bsdiff4==1.4.4",
                "numpy==2.5.5; python_version >= '3.12'", "numpy==2.2.6; python_version < '3.12'"], check=True)
host = subprocess.check_output(["rustc", "-vV"], text=True).split("host: ")[1].splitlines()[0]
# Build Kenon independently of the launcher's Cargo target and lockfile.
bin_dir = launcher / "src-tauri/binaries"
bin_dir.mkdir(exist_ok=True)
kenon = root / "kenon"
suffix = ".exe" if os.name == "nt" else ""
subprocess.run(["cargo", "build", "--locked", "--release", "--target-dir", kenon / "target",
                "-p", "kenon-core", "--bin", "kenon-map"], cwd=kenon, check=True)
shutil.copy2(kenon / f"target/release/kenon-map{suffix}", bin_dir / f"kenon-map-{host}{suffix}")
room = "kenon/core/src/bin/kenon-map/hgss/room"
data = []
for path in ["portraits.tsv", "sprites.tsv", "models.tsv", "patches", "streets", "packs.sha256"]:
    data.extend(["--add-data", f"{src / path}:{path if (src / path).is_dir() else '.'}"])
subprocess.run([
    python, "-m", "PyInstaller", "--onefile", "--noconfirm", "--name", "heartgold-" + host,
    "--distpath", launcher / "src-tauri/binaries", "--paths", root / "aletheia/tools/assets",
    "--paths", root / "maps", "--paths", root / "scenario/casino", "--paths", root / "scenario/music",
    "--paths", root / "scenario/models/hgss/cycling", *data,
    "--add-data", f"{root / room / 'extract.py'}:{room}",
    "--add-data", f"{root / 'maps/plans/*.json'}:maps/plans", src / "player.py",
], cwd=target, check=True)
