#!/usr/bin/env python3
"""Build a standalone Kanto editor and prepare translation projects."""
import argparse
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
KANTO = HERE.parent / "mods/kanto"
sys.path.insert(0, str(KANTO / "tools"))
import localize

NAMES = localize.languages(KANTO)
NAMES.pop("en")  # Kanto uses English source text for translation projects.


def select(catalogs):
    import curses

    options = [*NAMES, "all", "html"]

    def menu(screen):
        curses.curs_set(0)
        index = 0
        while True:
            screen.erase()
            height, width = screen.getmaxyx()
            if height < len(options) + 8 or width < 42:
                raise ValueError("Enlarge the terminal or use --lang.")
            screen.addstr(1, 2, "KANTO  /  Translation toolkit", curses.A_BOLD)
            screen.addstr(3, 2, "Build offline HTML +", curses.A_DIM)
            for i, code in enumerate(options):
                if code in NAMES:
                    count = sum(bool(t) for t in catalogs[code].values())
                    detail = f"{count:,} translated" if count else "Not started"
                    label = f"{code.upper()}  {NAMES[code]:12.12} {detail}"
                else:
                    label = "All languages" if code == "all" else "HTML only"
                prefix = "> " if index == i else "  "
                screen.addstr(i + 4, 2, prefix + label.ljust(35),
                              curses.A_REVERSE if index == i else 0)
            screen.addstr(len(options) + 5, 2, "Up/Down   Enter to build   Q to quit", curses.A_DIM)
            key = screen.getch()
            if key in (ord("q"), 27):
                return None
            if key in (10, 13, curses.KEY_ENTER):
                return options[index]
            if key in (curses.KEY_UP, ord("k")):
                index = (index - 1) % len(options)
            if key in (curses.KEY_DOWN, ord("j")):
                index = (index + 1) % len(options)

    return curses.wrapper(menu)


def project(base, lang, translations, previous=None):
    old = {}
    if previous is not None:
        if (not isinstance(previous, dict) or previous.get("version") != 1
                or previous.get("language") != lang or not isinstance(previous.get("entries"), dict)):
            raise ValueError(f"Expected a version 1 {lang} project")
        old = previous["entries"]
    entries = {}
    for key, source in base.items():
        row = old.get(key, {"source": source, "translation": translations.get(key, "")})
        if not isinstance(row, dict) or not all(isinstance(row.get(k), str)
                                                 for k in ("source", "translation")):
            raise ValueError(f"Invalid entry: {key}")
        entries[key] = row if row["translation"].strip() else {"source": source, "translation": ""}
    return {"version": 1, "language": lang, "entries": entries}


def build_html(base):
    template = (HERE / "template.html").read_text(encoding="utf-8")
    data = json.dumps({"english": base, "languages": NAMES}, ensure_ascii=False).replace("<", r"\u003c")
    return (template.replace("/* STYLE */", (HERE / "style.css").read_text(encoding="utf-8"))
            .replace("/* SCRIPT */", (HERE / "editor.js").read_text(encoding="utf-8"))
            .replace("/* DATA */", data))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lang", choices=[*NAMES, "all", "html"], help="skip the keyboard menu")
    parser.add_argument("--previous", type=Path, help="carry forward an existing project and its review history")
    parser.add_argument("--out", type=Path, default=HERE / "dist")
    parser.add_argument("--force", action="store_true", help="replace generated JSON files")
    args = parser.parse_args()
    base = localize.check(KANTO)
    catalogs = {}
    for code in NAMES:
        path = KANTO / f"strings.{code}.txt"
        catalogs[code] = localize.read(path) if path.exists() else {}
        unknown = catalogs[code].keys() - base.keys()
        if unknown:
            raise ValueError(f"{path}: unknown key {min(unknown)}")
    if not args.lang and not sys.stdin.isatty():
        parser.error("Use --lang in a non-interactive terminal")
    choice = args.lang or select(catalogs)
    if not choice:
        return
    if args.previous and choice not in NAMES:
        parser.error("--previous requires a single language")
    previous = json.loads(args.previous.read_text(encoding="utf-8-sig")) if args.previous else None
    outputs = {args.out / "index.html": build_html(base)}
    for lang in NAMES:
        if choice not in (lang, "all"):
            continue
        path = args.out / f"{lang}.json"
        if path.exists() and not args.force:
            if args.lang:
                parser.error(f"{path} exists. Choose another --out or use --force to replace it.")
            if input(f"Replace {path}? [y/N] ").strip().lower() != "y":
                print("Cancelled. No files written.")
                return
        data = project(base, lang, catalogs[lang], previous)
        outputs[path] = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
    args.out.mkdir(parents=True, exist_ok=True)
    for path, content in outputs.items():
        path.write_text(content, encoding="utf-8")
        print(f"  ✓  {path}")
    print(f"\n  {len(base):,} English entries  ·  Open index.html offline")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError) as exc:
        sys.exit(f"Error: {exc}")
