#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["jsonschema>=4.18,<5"]
# ///
"""Validate trusted JSON Lua mods with the SDK, without starting the game."""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = Draft202012Validator(json.loads((ROOT / "docs/eidos_mod.schema.json").read_text()))


def unique_fields(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate JSON key {key!r}")
        result[key] = value
    return result


def stage(root, target, staged):
    manifest = root / "eidos_mod.json"
    if manifest.stat().st_size > 1024 * 1024:
        raise ValueError(f"{manifest} exceeds 1 MiB")
    try:
        data = json.loads(manifest.read_text(encoding="utf-8"), object_pairs_hook=unique_fields)
    except ValueError as exc:
        raise ValueError(f"{manifest}: {exc}") from exc
    for error in SCHEMA.iter_errors(data):
        raise ValueError(f"{manifest} {error.json_path}: {error.message}")
    entry = data.get("lua", data.get("ui_lua"))
    if not data.get("library") and (not entry or not (root / entry).is_file()):
        raise ValueError(f"{root}: missing Lua entry {entry!r}")
    if any(key in data for key in ("code", "overrides", "rules", "tables")):
        raise ValueError(f"{root}: only Lua-only mods are supported")
    header = (ROOT / "sdk/mod_api.h").read_text()
    low, high = (int(re.search(rf"^#define BW_MOD_API_{key}\s+(\d+)", header, re.M)[1])
                 for key in ("MIN", "VERSION"))
    if not low <= data.get("api", high) <= high:
        raise ValueError(f"{root}: expected API {low}..{high}")
    target.mkdir(parents=True)
    for path in root.rglob("*.lua"):
        if path.is_symlink() or not path.is_file() or not 0 < path.stat().st_size <= 65536:
            raise ValueError(f"{path}: expected a regular Lua file of 1..65536 bytes")
        dest = target / path.relative_to(root)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, dest)
    for path in root.rglob("*.png"):
        if path.is_symlink() or not path.is_file() or path.stat().st_size > 512 * 1024:
            continue
        dest = target / path.relative_to(root)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, dest)
    for path in root.glob("strings*.txt"):
        if path.is_file() and not path.is_symlink():
            shutil.copyfile(path, target / path.name)
    shutil.copyfile(manifest, target / manifest.name)
    # Give LuaLS the same mods.<manifest ID> namespace as the runtime.
    # Keep dependency copies outside the consumer's executable tree.
    libraries = [str(ROOT / "sdk/lua/types")]
    sources = target.parent / "dependencies"
    pending = list(data.get("dependencies", [])) + list(data.get("luaImports", {}))
    seen = set()
    while pending:
        dependency = pending.pop()
        if dependency in seen:
            continue
        seen.add(dependency)
        if dependency in staged:
            provider = json.loads((staged[dependency] / "eidos_mod.json").read_text())
            pending.extend(provider.get("dependencies", []))
            pending.extend(provider.get("luaImports", {}))
            dest = sources / "mods" / Path(*dependency.split("."))
            shutil.copytree(staged[dependency], dest, dirs_exist_ok=True,
                            ignore=shutil.ignore_patterns("tests", ".luarc.json", "*.json", "*.txt"))
    # Optional services have public types even when the provider is not
    # loaded. Expose its declarations to LuaLS without loading its scripts.
    for declarations in sorted((ROOT.parent / "mods").glob("*/types")):
        if declarations.parent != root and declarations.parent.name not in seen:
            libraries.append(str(declarations))
    if sources.exists():
        libraries.append(str(sources))
    config = {"runtime.version": "Lua 5.4", "workspace.ignoreDir": ["tests"], "workspace.library": libraries}
    (target / ".luarc.json").write_text(json.dumps(config))
    return data.get("id", data.get("state", root.name))


def check(mods, preview):
    if not preview.is_file():
        raise ValueError(f"Build lua_ui_preview first (missing {preview})")
    with tempfile.TemporaryDirectory(prefix="eidos-check-") as directory:
        temp = Path(directory)
        staged = {}
        for index, root in enumerate(mods):
            target = temp / str(index) / root.name
            name = stage(root, target, staged)
            if name in staged:
                raise ValueError(f"{root}: duplicate mod ID {name}")
            staged[name] = target
            print(f"LuaLS: {root}", flush=True)
            result = subprocess.run(["lua-language-server", "--check=.", "--checklevel=Warning",
                                     f"--logpath={target.parent / 'logs'}"], cwd=target)
            if result.returncode:
                raise ValueError(f"{root}: LuaLS failed")
        result = subprocess.run([preview.resolve(), "--check", *staged.values()], cwd=temp,
                                stderr=subprocess.PIPE, text=True, errors="replace")
        sys.stderr.write(result.stderr)
        # Errors from OnUnload are reported after the loader clears the slot.
        if result.returncode or "Lua error |" in result.stderr:
            raise ValueError("SDK validation failed. See the loader diagnostics above.")
        print("Lua SDK OK: " + ", ".join(staged))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mods", nargs="+", type=Path, help="Lua mod directories in load order")
    parser.add_argument("--preview", type=Path,
                        default=ROOT / "build-sdk/engine/lua_ui/lua_ui_preview")
    args = parser.parse_args()
    try:
        check([path.resolve() for path in args.mods], args.preview)
    except (OSError, ValueError) as error:
        print(error, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
