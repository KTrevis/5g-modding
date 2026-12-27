"""Resolve the relative PCs from a Kanto report using a private build archive."""
import argparse
import re
import shutil
import subprocess
from pathlib import Path


def entries(lines):
    for line in lines:
        if line.startswith("# Dead Stripped Symbols"):
            break
        # Apple ld uses an image base of 4 GiB on 64-bit executables.
        match = re.match(r"^(0x\w+)\s+(0x\w+)\s+\[\s*\d+\]\s+(.+)", line)
        if match:
            start, size, name = match.groups()
            yield int(start, 16) - 0x100000000, int(size, 16), name
        # Android ld.lld prints VMA, LMA, Size, Align and Symbol.
        match = re.match(r"^\s*([\da-f]+)\s+[\da-f]+\s+([\da-f]+)\s+\d+\s+(\S.*)", line)
        if match:
            start, size, name = match.groups()
            if not name.startswith(".") and ":(" not in name:
                yield int(start, 16), int(size, 16), name


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help="symbols/<build>.map or symbols/<build>/")
    parser.add_argument("trace", nargs="+", help="extra.trace from Sentry")
    args = parser.parse_args()
    pcs = [int(s.removeprefix("exe+"), 16) for s in " ".join(args.trace).split()]
    if args.archive.is_dir():
        subprocess.run(["llvm-symbolizer", "--relative-address", "--obj=eidos.exe",
                        *map(hex, pcs)], cwd=args.archive, check=True)
        return
    for line in resolve_map(args.archive, pcs):
        print(line)


def resolve_map(archive, pcs):
    resolved = {}
    with archive.open(errors="replace") as source:
        for start, size, name in entries(source):
            for pc in pcs:
                if start <= pc < start + size:
                    resolved[pc] = f"{name}+{pc-start:#x}"
    lines = [f"{hex(pc)} {resolved.get(pc, '?')}" for pc in pcs]
    dwarf = archive.with_suffix(".dwarf")
    if dwarf.is_file() and shutil.which("atos"):
        base = 0x100000000
        result = subprocess.run(["atos", "-o", str(dwarf), "-l", hex(base),
                                 *(hex(base + pc) for pc in pcs)], text=True,
                                capture_output=True, timeout=30)
        for i, line in enumerate(result.stdout.splitlines()[:len(lines)]):
            if match := re.search(r"\(([^()/]+:\d+)\)$", line):
                lines[i] += " " + match[1]
    return lines


if __name__ == "__main__":
    main()
