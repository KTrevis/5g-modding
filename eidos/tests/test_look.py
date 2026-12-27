#!/usr/bin/env python3
"""The numbers of a look are listed twice, in engine/g3d/look.h and in the
visual-effects mod's look.lua, which packs them: same names, sizes, order."""
import re
from pathlib import Path

EIDOS = Path(__file__).resolve().parents[1]


def c_params():
    text = (EIDOS / "engine/g3d/look.h").read_text(encoding="utf-8")
    body = text.split("#define LOOK_PARAMS(X)", 1)[1].split("typedef struct LookParams", 1)[0]
    return [(name, int(n)) for name, n in re.findall(r"\bX\((\w+), (\d)\)", body)]


def lua_params():
    text = (EIDOS.parent / "mods/visual-effects/look.lua").read_text(encoding="utf-8")
    body = text.split("local order = {", 1)[1].split("\n}\n", 1)[0]
    return [(name, int(n)) for name, n in re.findall(r'\{"(\w+)", (\d),', body)]


if __name__ == "__main__":
    c, lua = c_params(), lua_params()
    assert len(c) > 30, "look.h: LOOK_PARAMS not found"
    assert c == lua, [pair for pair in zip(c, lua) if pair[0] != pair[1]][:1] or (len(c), len(lua))
    print(f"{len(c)} numbers, {sum(n for _, n in c)} floats: look.h and look.lua agree")
