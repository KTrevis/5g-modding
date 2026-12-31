"""Loopback-only test harness. No writes, uploads or directory traversal."""
import json
import mimetypes
import shutil
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WIKI = "--wiki" in sys.argv
ADDRESS = ("127.0.0.1", 8766 if WIKI else 8765)
sys.path.insert(0, str(ROOT / "updates"))
from native import DEFAULT_MODS, deploy_home, mod_catalog, theme, validate_mods, web_mounts

files = {}
index = {}
installer = ROOT / "build-web/import"
excluded = set()
mounts = {}
version = None
if WIKI:
    manifest = json.loads((installer / "manifest.json").read_bytes())
    version = manifest["version"]
    excluded.update("mods/kanto/" + name for name in manifest["files"])
    mounts = web_mounts(manifest)
    excluded.update(mounts.get(job["output"], "mods/kanto/" + job["output"]) for job in manifest["jobs"])
    installed = json.loads((ROOT / "extract/installed.json").read_bytes())
    unknown = {name for name in installed if name.startswith("mods/")} - excluded
    if unknown:
        sys.exit(f"Missing browser recipes for {sorted(unknown)}")


def mount(prefix, folder):
    folder = folder.resolve(strict=True)
    index[prefix] = -1
    for path in folder.rglob("*"):
        if (any(part.startswith(".") for part in path.relative_to(folder).parts)
                or path.is_symlink() or not path.resolve().is_relative_to(folder)):
            continue
        name = prefix + "/" + path.relative_to(folder).as_posix()
        if name in excluded:
            continue
        if path.is_dir():
            index[name] = -1
        elif path.is_file() and path.suffix.lower() not in (".nds", ".sav"):
            index[name] = path.stat().st_size
            files[str(len(files))] = path


if not WIKI:
    mount("extract", ROOT / "extract/black/raw/..")
validation = validate_mods(DEFAULT_MODS, mod_catalog())
if validation is not True:
    sys.exit(validation)
mods = []
for name in DEFAULT_MODS:
    prefix = "mods/" + name
    mount(prefix, ROOT / prefix)
    mods.append("/" + prefix)
payload = json.dumps([index, [k for k, v in index.items() if v >= 0], mods, version, mounts]).encode()
routes = {"/": (HERE / "index.html", "text/html"),
          "/player.js": (HERE / "player.js", "text/javascript"),
          "/worker.js": (HERE / "worker.js", "text/javascript"),
          "/gl.js": (HERE / "gl.js", "text/javascript"),
          "/game.wasm": (ROOT / "build-web/game.wasm", "application/wasm")}


if WIKI:
    for image, name in theme(deploy_home()):
        if name in ("tools/ui/setup.png", "tools/ui/buttons.png"):
            routes["/" + name] = (image, "image/png")
    for name in ("library.js", "import.js"):
        routes["/" + name] = (HERE / name, "text/javascript")
    for name in ["manifest.json", *manifest["resources"]]:
        routes["/import/" + name] = (installer / name, "application/octet-stream")
    site = ROOT / "build-web/wiki-local"
    if not (site / "play/index.html").is_file():
        sys.exit("Build the local wiki with npm run play in wiki/ first.")
    # Only serve files present in the static build. Never join a request path
    # to the checkout or allow the site to replace engine endpoints.
    del routes["/"]
    for asset in site.rglob("*"):
        if not asset.is_file() or asset.is_symlink() or not asset.resolve().is_relative_to(site):
            continue
        url = "/" + asset.relative_to(site).as_posix()
        entry = (asset, mimetypes.guess_type(asset)[0] or "application/octet-stream")
        routes.setdefault(url, entry)
        if asset.name == "index.html":
            routes[url.removesuffix("index.html")] = entry


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.headers.get("Host") != "%s:%s" % ADDRESS:
            return self.send_error(403)
        if self.path != "/" and self.headers.get("Sec-Fetch-Site") not in ("same-origin", "none"):
            return self.send_error(403)
        key = urlsplit(self.path).path
        path, mime = routes.get(key, (None, "application/octet-stream"))
        if key.startswith("/file/"):
            path = files.get(key[6:])
        if key != "/index" and (not path or not path.is_file()):
            return self.send_error(404)
        self.send_response(200)
        self.send_header("Content-Type", mime)
        self.send_header("Content-Length", str(path.stat().st_size if path else len(payload)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("Cross-Origin-Resource-Policy", "same-origin")
        self.send_header("Content-Security-Policy", "default-src 'self'; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline' 'wasm-unsafe-eval'; frame-ancestors 'none'")
        self.end_headers()
        if path:
            with path.open("rb") as src:
                shutil.copyfileobj(src, self.wfile)
        else:
            self.wfile.write(payload)


print("http://%s:%d/" % ADDRESS, flush=True)
ThreadingHTTPServer(ADDRESS, Handler).serve_forever()
