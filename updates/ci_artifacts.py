"""Transfer the native module within a run and compiler objects between releases."""
import base64
import io
import os
from pathlib import Path
import re
import subprocess
import sys
import tarfile
import tempfile

from cryptography.hazmat.primitives.ciphers.aead import AESGCM


def transfer(data, purpose, *, decrypt=False):
    key = base64.b64decode(os.environ["KANTO_BUILD_KEY"], validate=True)
    cipher = AESGCM(key)
    context = f"kanto-v1/{os.environ['GITHUB_REPOSITORY']}/{purpose}".encode()
    if decrypt:
        return cipher.decrypt(data[:12], data[12:], context)
    nonce = os.urandom(12)
    return nonce + cipher.encrypt(nonce, data, context)


def intermediate(home, kind, *, restore):
    # Bind the two build inputs to this run. Never upload the raw build directory.
    filename, header = {
        "module": ("eidos/module/eidos_boot.wasm", bytes.fromhex("0061736d01000000")),
        "baseline": ("onboarding.zip", bytes.fromhex("504b0304")),
    }[kind]
    path = home / "build" / filename
    artifact = home / (kind + ".bin")
    purpose = f"{kind}/{os.environ['GITHUB_RUN_ID']}/{os.environ['GITHUB_SHA']}"
    if restore:
        raw = transfer(artifact.read_bytes(), purpose, decrypt=True)
        if not raw.startswith(header):
            raise ValueError(f"Invalid {kind} artifact")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    else:
        artifact.write_bytes(transfer(path.read_bytes(), purpose))


def reuse_module(home, kind, base):
    """Reuse a completed release at exactly the signed baseline commit."""
    if not re.fullmatch("[0-9a-f]{40}", base):
        raise ValueError("Invalid production commit")
    endpoint = ("repos/{owner}/{repo}/actions/workflows/release.yml/runs"
                f"?event=release&status=success&head_sha={base}&per_page=1")
    run = subprocess.check_output(["gh", "api", endpoint, "--jq", ".workflow_runs[0].id // empty"],
                                  text=True, timeout=20).strip()
    if not run.isdigit():
        raise ValueError("No matching successful release")
    with tempfile.TemporaryDirectory() as tmp:
        name = "shared-module" if kind == "module" else "site"
        subprocess.run(["gh", "run", "download", run, "--name", name, "--dir", tmp],
                       check=True, timeout=120)
        if kind == "module":
            raw = transfer((Path(tmp) / "module.bin").read_bytes(), f"module/{run}/{base}", decrypt=True)
            dest = home / "build/eidos/module/eidos_boot.wasm"
        else:
            raw = (Path(tmp) / "play/game.wasm").read_bytes()
            dest = Path("build-web/game.wasm")
        if not raw.startswith(bytes.fromhex("0061736d01000000")):
            raise ValueError("Invalid WASM artifact")
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(raw)
    print(f"Reused {kind} WASM from release run {run}")


def cache_entry(name, scope):
    # ParseCache keys each result by parser code and source text. The other
    # alcache files depend on checkout timestamps and must stay local.
    if scope in ("module", "web") and re.fullmatch(r"parser/parse-[a-z0-9_-]+[.]py[.]pickle", name):
        return True
    # Older ccache versions suffix results and manifests. Newer ones use plain hex digests.
    return re.fullmatch(r"(?:[a-f0-9]/){2,8}(?:[a-z0-9]{20,64}[MR]|[a-f0-9]{32,40})", name)


def save_cache(folder, dest, scope):
    # Never include the working tree, configuration, logs or credentials.
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w:gz", compresslevel=1) as archive:
        for path in folder.rglob("*"):
            if cache_entry(path.relative_to(folder).as_posix(), scope) and path.is_file() and not path.is_symlink():
                archive.add(path, arcname=path.relative_to(folder), recursive=False)
    if archive.members and buf.tell() <= 256 << 20:
        purpose = f"ccache/{scope}/{os.environ['GITHUB_RUN_ID']}"
        dest.write_bytes(transfer(buf.getvalue(), purpose))


def restore_cache(folder, src, scope, run):
    # Authenticate the entire archive and its producer before reading any entry.
    raw = transfer(src.read_bytes(), f"ccache/{scope}/{run}", decrypt=True)
    with tarfile.open(fileobj=io.BytesIO(raw), mode="r:gz") as archive:
        for item in archive:
            if not item.isfile() or not cache_entry(item.name, scope):
                raise ValueError("Unexpected compiler cache entry")
            archive.extract(item, folder, filter="data")


def previous_cache(folder, scope):
    # GitHub's regular caches are scoped to a tag. Read only the last successful release.
    endpoint = "repos/{owner}/{repo}/actions/workflows/release.yml/runs?event=release&status=success&per_page=1"
    run = subprocess.check_output(["gh", "api", endpoint, "--jq", ".workflow_runs[0].id // empty"],
                                  text=True, timeout=20).strip()
    if not run:
        print("No previous release cache")
        return
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(["gh", "run", "download", run, "--name", "ccache-" + scope, "--dir", tmp],
                       check=True, timeout=90)
        restore_cache(folder, Path(tmp) / "objects.bin", scope, run)
    print("Restored compiler cache from release run", run)


if __name__ == "__main__":
    home = Path(os.environ["KANTO_DEPLOY_HOME"])
    action = sys.argv[1]
    if action == "reuse" and sys.argv[2] in ("web", "module"):
        reuse_module(home, sys.argv[2], os.environ["BASE_SHA"])
    elif action == "pack":
        intermediate(home, sys.argv[2], restore=False)
    elif action == "unpack":
        for kind in sys.argv[2:] or ("baseline", "module"):
            intermediate(home, kind, restore=True)
    elif action == "restore":
        previous_cache(Path(os.environ["CCACHE_DIR"]), sys.argv[2])
    elif action == "save":
        save_cache(Path(os.environ["CCACHE_DIR"]), home / "objects.bin", sys.argv[2])
    else:
        sys.exit("Unknown artifact operation")
