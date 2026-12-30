"""Synchronize all map plans with one editable Kenon project."""
from contextlib import contextmanager
import fcntl
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time

if __package__:
    from .safari import grass_table
else:
    from safari import grass_table

ROOT = Path(__file__).resolve().parents[1]
KENON = ROOT / "kenon"
BIN = KENON / "target/debug"


def dev_command():
    # Only reuse a Vite server from this checkout.
    pids = subprocess.run(["lsof", "-t", "-iTCP:1420", "-sTCP:LISTEN"],
                          stdout=subprocess.PIPE, text=True).stdout.split()
    if not pids:
        return [ROOT / "scripts/maps/kenon.command", "--dev"]
    for pid in pids:
        cwd = subprocess.check_output(["lsof", "-a", "-p", pid, "-d", "cwd", "-Fn"], text=True)
        args = subprocess.check_output(["ps", "-p", pid, "-o", "command="], text=True)
        if f"n{KENON}" in cwd.splitlines() and "vite" in args:
            subprocess.run(["cargo", "build", "--locked", "-p", "kenon", "--no-default-features"],
                           cwd=KENON, check=True)
            return [BIN / "kenon"]
    sys.exit("Another application is using port 1420.")


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.exists() else None


def mod_dir(project):
    config = project / "mod-name"
    if not config.exists():
        return project / "mod"
    name = config.read_text().strip()
    if not name or Path(name).name != name or name == "..":
        raise ValueError(f"Invalid mod name in {config}")
    return project.parent / "mods" / name


# Only the compiler's optional resource packs can disappear on a live edit.
# Never delete a missing zone, or a pack edited independently in Kenon.
OPTIONAL_PACKS = {"mod/a/0/1/3", "mod/a/0/6/0/0", "mod/a/0/6/9/29"}
# Camera areas appended after the 282 native records, at most one per zone.
OPTIONAL_PACKS.update(f"mod/a/1/0/8/{i}" for i in range(282, 282 + 1024))
# Grass tables follow the 112 native records, at most one per zone.
OPTIONAL_PACKS.update(f"mod/a/1/2/6/{i}" for i in range(112, 112 + 1024))
for area in (282, 283, 284, 285):
    OPTIONAL_PACKS.add(f"mod/a/0/1/4/{area}")
    OPTIONAL_PACKS.update(f"mod/a/{arc}/{area - 210}" for arc in ("2/2/9", "1/7/6"))
# Old published projects may still own these packs. Remove only exact matches.
for area in (94, 130, 138):
    OPTIONAL_PACKS.update(f"mod/a/0/1/4/{area + season}" for season in range(4))
    OPTIONAL_PACKS.update(f"mod/a/{arc}/{(area - 2) // 4}" for arc in ("2/2/9", "1/7/6"))


def heartgold_packs(manifest, hashes):
    """Keep the converter's explicit file list and use the fresh compiler output.

    A pack extended by a WebAssembly generator keeps its distributed version.
    """
    recipes = manifest.parents[2] / "updates/generators/recipes.json"
    jobs = json.loads(recipes.read_text()).values() if recipes.exists() else []
    generated = {job["output"] for job in jobs}
    lines = []
    for line in manifest.read_text().splitlines():
        _, name = line.split("  ")
        key = "mod/" + name
        if key not in hashes:
            raise ValueError(f"Missing HeartGold pack: {name}")
        if name in generated:
            lines.append(line + "\n")
            continue
        lines.append(f"{hashes[key]}  {name}\n")
    return "".join(lines)


def publish(stage, project):
    """Update compiler-owned files only. A changed manifest signals Kenon."""
    # The ROM belongs to the local Kenon settings, not to the repository.
    (stage / "mod/kenon.json").write_text("{}\n")
    files = [Path("zones.json")] + sorted(
        p.relative_to(stage) for p in (stage / "mod").rglob("*") if p.is_file()
    )
    hashes = {str(f): digest(stage / f) for f in files}
    revision = hashlib.sha256(json.dumps(hashes, sort_keys=True).encode()).hexdigest()
    marker = Path("kenon-map.json")
    (stage / marker).write_text(json.dumps({"revision": revision, "files": hashes}, indent=2) + "\n")

    project = project.parent.resolve() / project.name
    if project.is_symlink():
        raise ValueError(f"Symbolic link in project: {project}")
    project.mkdir(exist_ok=True)
    mod = mod_dir(project)
    if mod.resolve() != mod:
        raise ValueError(f"Symbolic link in project: {mod}")
    mod.mkdir(parents=True, exist_ok=True)
    manifest = (mod if mod.parent != project else project) / marker
    packs = Path("assets/heartgold/packs.sha256")

    def destination(f):
        if f == marker:
            return manifest
        if f == packs:
            return project.parent / packs
        return mod / f.relative_to("mod") if f.parts[0] == "mod" else project / f

    with project_lock(mod):
        if manifest.is_symlink():
            raise ValueError(f"Symbolic link in project: {manifest}")
        old = json.loads(manifest.read_text())["files"] if manifest.exists() else {}
        removed = [name for name in old if name.startswith("mod/") and name not in hashes]
        changes = []
        for name in removed:
            if name not in OPTIONAL_PACKS:
                raise ValueError(f"Missing plan or changed zone. Publication canceled: {name}")
            f = Path(name)
            dest = destination(f)
            if dest.resolve() != dest or digest(dest) != old[name]:
                raise ValueError(f"Conflict with a Kenon edit: {dest}")
            changes.append(f)
        for f in files:
            dest = destination(f)
            if dest.resolve() != dest:
                raise ValueError(f"Symbolic link in project: {dest}")
            before, after = old.get(str(f)), hashes[str(f)]
            if before == after:
                continue  # preserve any independent edits made in Kenon
            current = digest(dest)
            if current == after:
                continue
            if current != before:
                raise ValueError(f"Conflict with a Kenon edit: {dest}")
            changes.append(f)
        if mod == ROOT / "mods/kanto":
            dest = destination(packs)
            if dest.resolve() != dest:
                raise ValueError(f"Symbolic link in project: {dest}")
            updated = heartgold_packs(dest, hashes)
            if updated != dest.read_text():
                (stage / packs).parent.mkdir(parents=True, exist_ok=True)
                (stage / packs).write_text(updated)
                changes.append(packs)
        if not changes and digest(manifest) == digest(stage / marker):
            return
        # Both directories are on the same filesystem. Replace whole files
        # and restore previous versions if a later replacement fails.
        backup = stage / "backup"
        done = []
        try:
            for f in changes + [marker]:
                dest = destination(f)
                dest.parent.mkdir(parents=True, exist_ok=True)
                if dest.exists():
                    (backup / f).parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(dest, backup / f)
                if str(f) in removed:
                    dest.unlink()
                else:
                    (stage / f).replace(dest)
                done.append(f)
        except OSError:
            for f in reversed(done):
                if (backup / f).exists():
                    (backup / f).replace(destination(f))
                else:
                    destination(f).unlink()
            raise
    print(f"Kenon · {mod} · {revision[:10]}", flush=True)


@contextmanager
def project_lock(project):
    fd = os.open(project, os.O_RDONLY)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX)
        yield
    finally:
        os.close(fd)


def snapshot(project):
    plans = {p.relative_to(project): p.read_bytes() for p in (project / "plans").glob("*.json")}
    if not plans:
        raise ValueError(f"No plans in {project / 'plans'}")
    plans.update({p.relative_to(project): p.read_bytes() for p in (project / "plans").glob("*.png")})
    baseline = project / "isolated.txt"
    if baseline.is_file():
        plans[baseline.relative_to(project)] = baseline.read_bytes()
    region = project / "region.json"
    if region.exists():
        plans[region.relative_to(project)] = region.read_bytes()
        config = json.loads(plans[region.relative_to(project)])
        key = config.get("id") if isinstance(config, dict) else None
        if not isinstance(key, str) or not key or not all(c in "abcdefghijklmnopqrstuvwxyz0123456789_-" for c in key):
            raise ValueError("Invalid region ID")
        terrain = project / f"{key}-terrain.rgba"
        plans[terrain.relative_to(project)] = terrain.read_bytes()
    return plans


def check_routes(baseline, diagnostics):
    """Compare component identities, not just totals across an entire zone."""
    known = set(baseline.splitlines())
    new = [line for line in diagnostics.splitlines() if line.startswith("Island · ") and line not in known]
    if new:
        raise ValueError("New unreachable areas. Check access before publishing.\n" + "\n".join(new))


def sync(project, plans):
    with tempfile.TemporaryDirectory(prefix=".kenon-", dir=project) as tmp:
        source = Path(tmp) / "plans"
        source.mkdir()
        for name, content in plans.items():
            (Path(tmp) / name).write_bytes(content)
        stage = Path(tmp) / "build"
        result = subprocess.run([BIN / "kenon-map", "compile", source, stage], text=True,
                                stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        if result.returncode:
            print(result.stderr, file=sys.stderr)
            result.check_returncode()
        if Path("isolated.txt") in plans:
            check_routes(plans[Path("isolated.txt")].decode(), result.stderr)
        else:
            print(result.stderr, end="", file=sys.stderr)
        if mod_dir(project).name == "kanto":
            (stage / "mod/safari_grass.lua").write_text(grass_table(source, stage / "zones.json"))
        if snapshot(project) != plans:
            raise ValueError("Plans changed during compilation.")
        publish(stage, project)


def run(mode, project):
    focus = None
    if mode == "dev" and project.is_file() and project.parent.name == "plans":
        focus = Path("plans") / project.name
        project = project.parent.parent
    command = dev_command() if mode == "dev" else None
    last = None
    app = None
    last_error = None
    try:
        while app is None or app.poll() is None:
            try:
                content = snapshot(project)
                version = (content, (BIN / "kenon-map").stat().st_mtime_ns)
                if version != last:
                    last = version
                    sync(project, content)
                    last_error = None
                    if mode == "sync":
                        return 0
                    if command and app is None:
                        env = dict(os.environ, KENON_LIVE=str(project))
                        if focus:
                            env["KENON_ZONE"] = str(json.loads(content[focus])["zone"])
                        app = subprocess.Popen(command, cwd=KENON, env=env)
            except (OSError, ValueError, subprocess.CalledProcessError) as error:
                if mode == "sync" or (command and app is None):
                    sys.exit(str(error))
                if str(error) != last_error:
                    print(error, file=sys.stderr)
                    last_error = str(error)
            time.sleep(0.25)
        return app.returncode
    finally:
        if app and app.poll() is None:
            app.terminate()
            app.wait()


if __name__ == "__main__":
    sys.exit(run(sys.argv[1], Path(sys.argv[2]).resolve()))
