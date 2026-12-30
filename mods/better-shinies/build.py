"""Compile the palette catalog into a standalone Eidos code mod."""
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
QOL = ROOT.parent / "quality-of-life"
EIDOS = ROOT.parents[1] / "eidos"


def unique_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate key {key!r}")
        result[key] = value
    return result


def species_id(value):
    if type(value) is not int or not 1 <= value <= 649:
        raise ValueError(f"expected species 1..649, got {value!r}")
    return value


def catalog(text):
    rules = json.loads(text, object_pairs_hook=unique_keys)
    if not isinstance(rules, list) or not rules:
        raise ValueError("expected a nonempty list of palette rules")
    targets = set()
    reads = {}
    edits = []
    for rule in rules:
        if not isinstance(rule, dict) or set(rule) != {"species", "name", "colors"}:
            raise ValueError(f"expected species, name and colors in {rule!r}")
        target = species_id(rule["species"])
        if target in targets:
            raise ValueError(f"duplicate species {target}")
        targets.add(target)
        dest = reads.setdefault(target, len(reads))
        colors = rule["colors"]
        if not isinstance(colors, dict) or not colors:
            raise ValueError(f"species {target} needs a color map")
        for slot, value in colors.items():
            if not re.fullmatch(r"[1-9]|1[0-5]", slot):
                raise ValueError(f"species {target}: invalid color index {slot}")
            if isinstance(value, str) and re.fullmatch(r"#[0-9a-fA-F]{6}", value):
                r, g, b = bytes.fromhex(value[1:])
                color = (r >> 3) | ((g >> 3) << 5) | ((b >> 3) << 10)
            elif (isinstance(value, list) and len(value) == 2
                  and type(value[1]) is int and 1 <= value[1] <= 15):
                source = reads.setdefault(species_id(value[0]), len(reads))
                color = f"original[{source}].colors[{value[1]}]"
            else:
                raise ValueError(f"species {target}, color {slot}: invalid value {value!r}")
            edits.append(f"    result[{dest}].colors[{slot}] = {color};")
    return "\n".join([
        "static const uint16_t species[] = {" + ", ".join(map(str, reads)) + "};",
        "static const uint16_t targets[] = {" +
        ", ".join(str(reads[t]) for t in sorted(targets)) + "};",
        "static Palette original[COUNT(species)], result[COUNT(species)];",
        "static void recolor(void) {", *edits, "}", "",
    ])


def build(text, output):
    header = catalog(text)
    sdk = os.getenv("WASI_SDK_PREFIX")
    if not sdk:
        paths = subprocess.check_output(
            ["python3", EIDOS / "tools/fetch_wasm.py", "--locate"], text=True)
        sdk = dict(line.split("=", 1) for line in paths.splitlines())["WASI_SDK_PREFIX"]
    with tempfile.TemporaryDirectory(dir=output.parent) as folder:
        tmp = Path(folder)
        (tmp / "catalog.h").write_text(header)
        subprocess.run([
            Path(sdk) / "bin/clang", "--target=wasm32", "-nostdlib", "-Oz",
            "-Wall", "-Wextra", "-Werror", "-I", EIDOS / "sdk/api/v7", "-I", tmp,
            "-Wl,--no-entry,--export-table,--strip-all", ROOT / "mod.c",
            "-o", tmp / "mod.wasm",
        ], check=True)
        (tmp / "mod.wasm").replace(output)


if __name__ == "__main__":
    try:
        build((ROOT / "palettes.json").read_text(), QOL / "mod.wasm")
    except ValueError as error:
        raise SystemExit(f"palettes.json: {error}")
