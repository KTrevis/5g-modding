"""Run independent, seeded Kanto campaigns. Any failed run fails the batch."""

import argparse
import concurrent.futures
import os
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def stage(root):
    # eidosctl grants one session per launcher directory. Keep the controller,
    # session lock and disposable save private, sharing the prepared assets.
    (root / "scripts/game").mkdir(parents=True)
    for name in ("maps", "mods", "assets", "scripts/assets"):
        (root / name).symlink_to(ROOT / name)
    for name in ("play", "play-test"):
        shutil.copy2(ROOT / "scripts/game" / name, root / "scripts/game")
    tools = root / "eidos/tools"
    tools.mkdir(parents=True)
    for name in ("eidosctl", "play-mods.sh", "resolve_mods.py", "scenario.lua"):
        shutil.copy2(ROOT / "eidos/tools" / name, tools)
    shutil.copytree(ROOT / "eidos/tools/commands", tools / "commands")
    (root / "scripts/game/eidosctl").symlink_to("../../eidos/tools/eidosctl")
    tests = root / "eidos/tests"
    tests.mkdir()
    for path in (ROOT / "eidos/tests").glob("kanto_*.py"):
        shutil.copy2(path, tests)
    for name in ("kanto_badge.lua", "kanto_badge.txt"):
        shutil.copy2(ROOT / "eidos/tests" / name, tests)


def run(seed, output, game):
    log = output / f"seed-{seed}.log"
    with (
        tempfile.TemporaryDirectory(prefix="kanto-run-") as tmp,
        log.open("x") as stream,
    ):
        root = Path(tmp)
        stage(root)
        result = subprocess.run(
            [
                sys.executable,
                "-u",
                root / "eidos/tests/kanto_badge.py",
                "--seed",
                str(seed),
            ],
            check=False,
            env=dict(os.environ, GAME=game),
            cwd=root,
            stdout=stream,
            stderr=subprocess.STDOUT,
        )
    lines = log.read_text().splitlines()
    passed = result.returncode == 0 and "Hall of Fame saved" in lines
    summary = next((line for line in lines if line.startswith("Passed in ")), "FAILED")
    print(f"Seed {seed}  {summary}  {log}", flush=True)
    return passed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, default=1)
    parser.add_argument("--runs", type=int, default=10)
    parser.add_argument("--first-seed", type=int, default=1)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    if args.jobs < 1 or args.runs < 1:
        parser.error("--jobs and --runs must be positive")
    args.output.mkdir(parents=True, exist_ok=False)
    subprocess.run([ROOT / "scripts/assets/game-assets", "prepare"], cwd=ROOT, check=True)
    game = (
        os.getenv("GAME")
        or subprocess.check_output(
            [sys.executable, ROOT / "eidos/tools/play_build.py"], cwd=ROOT, text=True
        ).strip()
    )
    start = time.monotonic()
    seeds = range(args.first_seed, args.first_seed + args.runs)
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        results = list(pool.map(lambda seed: run(seed, args.output, game), seeds))
    print(f"{sum(results)}/{len(results)} passed in {time.monotonic() - start:.1f}s")
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
