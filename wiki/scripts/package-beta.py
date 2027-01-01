"""Stage the browser client from the native release allowlist and import recipes."""
import gzip
from hashlib import sha256
import json
from pathlib import Path
import shutil
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "updates"))
from native import DEFAULT_MODS, deploy_home, mod_catalog, resources, theme, validate_mods, web_mounts
from release import add_navdex, sources

site = ROOT / "wiki/dist-beta"
play = site / "play"
build = ROOT / "build-web"
installer = build / "import"
manifest = json.loads((installer / "manifest.json").read_bytes())
validation = validate_mods(DEFAULT_MODS, mod_catalog())
if validation is not True:
    sys.exit(validation)

for page in ("download", "play"):
    if not (site / page / "index.html").is_file():
        sys.exit(f"Missing {page} page")
for path in site.rglob("*"):
    if path.is_symlink() or path.suffix.lower() in {".sav", ".nds", ".wasm", ".followers", ".appimage"}:
        sys.exit(f"Unexpected file in beta site: {path}")

generated = {"mods/kanto/" + name for name in manifest["files"]}
mounts = web_mounts(manifest)
generated.update(mounts.get(job["output"], "mods/kanto/" + job["output"]) for job in manifest["jobs"])
installed = json.loads((ROOT / "extract/installed.json").read_bytes())
missing = {name for name in installed if name.startswith("mods/")} - generated
if missing:
    sys.exit(f"Missing browser recipes for {sorted(missing)}")

files = {}
for mod in DEFAULT_MODS:
    files.update(sources(ROOT / "mods" / mod))
for source, name in resources(DEFAULT_MODS):
    files[name] = source.read_bytes()
# The native updater includes a legacy diploma placeholder. The browser builds the real file.
for name in generated:
    files.pop(name, None)
if "navdex" in DEFAULT_MODS:
    add_navdex(files, ROOT)
index = {}
with gzip.open(play / "mods.bin", "wb", compresslevel=3) as bundle:
    for name, data in files.items():
        if Path(name).suffix.lower() in {".nds", ".sav", ".followers"}:
            sys.exit(f"Unexpected mod file: {name}")
        for parent in Path(name).parents:
            if parent != Path("."):
                index[str(parent)] = -1
        index[name] = len(data)
        bundle.write(data)
mods = ["/mods/" + mod for mod in DEFAULT_MODS]
(play / "files.json").write_text(json.dumps([index, list(files), mods, manifest["version"], mounts]))

for name in ("player.js", "worker.js", "gl.js", "library.js", "import.js"):
    shutil.copyfile(ROOT / "eidos/web" / name, play / name)
for source, name in theme(deploy_home()):
    if name in ("tools/ui/setup.png", "tools/ui/buttons.png"):
        (play / name).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, play / name)
(play / "import").mkdir()
for name, digest in manifest["resources"].items():
    source = installer / name
    if source.resolve().parent != installer or sha256(source.read_bytes()).hexdigest() != digest:
        sys.exit(f"Invalid installer resource: {name}")
    shutil.copyfile(source, play / "import" / name)
shutil.copyfile(installer / "manifest.json", play / "import/manifest.json")
# Keep the offsets of diagnostic strings while removing the build user's home path.
home = (str(Path.home()) + "/").encode()
module = (build / "game.wasm").read_bytes()
(play / "game.wasm").write_bytes(module.replace(home, b"/" * len(home)))
shutil.copyfile(Path(__file__).with_name("launch.mjs"), site / "_worker.js")
shutil.copyfile(Path(__file__).with_name("_routes.json"), site / "_routes.json")
