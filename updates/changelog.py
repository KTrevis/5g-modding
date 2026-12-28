"""Player-facing history embedded in each signed Kanto release."""
import argparse
import datetime
import json
from pathlib import Path

PATH = Path(__file__).with_suffix(".json")


def validate(history):
    if not isinstance(history, list) or len(history) > 5:
        raise ValueError("Expected up to five changelog entries")
    previous = datetime.date.max
    for entry in history:
        if not isinstance(entry, dict) or set(entry) != {"date", "changes"}:
            raise ValueError("Expected a date and changes")
        date = datetime.date.fromisoformat(str(entry["date"]))
        if date.isoformat() != entry["date"] or date > previous:
            raise ValueError("Use YYYY-MM-DD, newest first")
        previous = date
        lines = entry["changes"]
        if not isinstance(lines, list) or not 1 <= len(lines) <= 3:
            raise ValueError("Expected one to three changes per entry")
        for line in lines:
            if (not isinstance(line, str) or not 1 <= len(line) <= 56
                    or line.strip() != line or not line.isprintable()
                    or any(ord(c) > 255 and c not in "œŒ" for c in line)):
                raise ValueError(f"Use 1–56 printable characters supported by the launcher per change: {line!r}")
    return history


def read():
    return validate(json.loads(PATH.read_text(encoding="utf-8")))


def prepend(history, changes, date):
    entry = {"date": date, "changes": changes}
    return validate(([entry] + [item for item in history if item != entry])[:5])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("changes", nargs="*", help="One quoted English sentence per change")
    parser.add_argument("--date", default=datetime.date.today().isoformat())
    args = parser.parse_args()
    history = read()
    if args.changes:
        history = prepend(history, args.changes, args.date)
        PATH.write_text(json.dumps(history, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    for entry in history:
        print(entry["date"], *entry["changes"], sep="\n  • ")
