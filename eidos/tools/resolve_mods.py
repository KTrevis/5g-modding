"""Resolve mandatory local Lua libraries for the desktop launcher."""
import json
from pathlib import Path
import sys


def manifest(path):
    source = path / "eidos_mod.json"
    if not source.is_file():
        return {}
    data = json.loads(source.read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError(f"{source}: expected an object")
    return data


def resolve(paths, catalog):
    selected, info, providers = {}, {}, {}
    for path in paths:
        if path in info:
            continue
        data = info[path] = manifest(path)
        key = data.get("id")
        if key is not None:
            if not isinstance(key, str) or not key:
                raise ValueError(f"{path}: invalid mod ID")
            if key in selected:
                raise ValueError(f"duplicate mod ID: {key}")
            selected[key] = path

    # Only auto-select source libraries. Gameplay mods, native extensions and
    # optional features must be chosen by the caller.
    if catalog.is_dir():
        for path in sorted(catalog.iterdir()):
            if path.is_symlink() or not path.is_dir():
                continue
            try:
                data = manifest(path)
            except (OSError, ValueError):
                continue
            if (data.get("library") == "lua" and isinstance(data.get("id"), str)
                    and not {"lua", "ui_lua", "code", "overrides", "rules", "tables"}.intersection(data)):
                providers.setdefault(data["id"], []).append(path)

    ordered, visiting = {}, []

    def visit(path):
        if path in ordered:
            return
        if path in visiting:
            raise ValueError("dependency cycle: " + " -> ".join(p.name for p in visiting + [path]))
        visiting.append(path)
        data = info[path]
        deps = data.get("dependencies", [])
        if not isinstance(deps, list) or not all(isinstance(d, str) for d in deps):
            raise ValueError(f"{path}: invalid dependencies")
        for key in deps:
            if key not in selected:
                matches = providers.get(key, [])
                if len(matches) != 1:
                    issue = "ambiguous" if matches else "missing"
                    raise ValueError(f"{path.name}: {issue} dependency {key}")
                provider = selected[key] = matches[0]
                info[provider] = manifest(provider)
            provider = selected[key]
            visit(provider)
            # Eidos applies a stable numeric sort after reading the path list.
            if info[provider].get("order", 0) > data.get("order", 0):
                raise ValueError(f"{path.name}: dependency {key} has a later load order")
        visiting.pop()
        ordered[path] = None

    for path in paths:
        visit(path)
    return list(ordered)


if __name__ == "__main__":
    try:
        paths = [Path(p) for p in sys.argv[1].split(";") if p]
        roots = resolve(paths, Path(__file__).resolve().parents[2] / "mods")
        if any(";" in str(p) for p in roots):
            raise ValueError("invalid mod path")
        print(";".join(map(str, roots)))
    except (OSError, ValueError) as error:
        sys.exit(f"Mod selection failed: {error}")
