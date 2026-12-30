"""Recompile only the published Kanto outputs which consume HGSS inputs."""
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROOT = HERE if getattr(sys, "frozen", False) else HERE.parents[1]


def generated_outputs():
    """Map files the players' WebAssembly generators build after the import."""
    jobs = json.loads((ROOT / "updates/generators/recipes.json").read_text())
    return {job["output"]: job["sha256"] for job in jobs.values() if job["output"].startswith("a/")
            and job["module"] != "snorlax" and not any(src.startswith("rom/") for src in job.get("inputs", []))}


def compile_maps(work, dest, compiler, black, raw=None, generated=None):
    # The input directory is private. Never load plans from an installed mod.
    with TemporaryDirectory() as tmp:
        output = Path(tmp) / "compiled"
        plans = Path(tmp) / "plans"
        plans.mkdir()
        for plan in (ROOT / "maps/plans").glob("*.json"):
            shutil.copyfile(plan, plans / plan.name)
        for sheet in (work / "maps/plans").glob("*.png"):
            shutil.copyfile(sheet, plans / sheet.name)
        env = dict(os.environ, DATA=str(black), KENON_ROM_ASSETS=str(work))
        if raw is not None:
            env["KENON_HGSS_RAW"] = str(raw)
        proc = subprocess.run([compiler, "rom-compile", plans, output],
                              env=env,
                              creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
                              stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        if proc.returncode:
            raise RuntimeError(proc.stderr.decode(errors="replace")[-1500:])
        for line in (HERE / "packs.sha256").read_text().splitlines():
            expected, name = line.split("  ")
            data = (output / "mod" / name).read_bytes()
            if sha256(data).hexdigest() != expected:
                raise ValueError(f"Kenon output mismatch: {name}")
            path = dest / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
        # For local play. The players' import stops at the distributed packs.
        for name, expected in (generated or {}).items():
            source = output / "generated" / name
            if not source.exists():
                source = output / "mod" / name
            data = source.read_bytes()
            if sha256(data).hexdigest() != expected:
                raise ValueError(f"Kenon and the generator recipe differ: {name}")
            path = work / "generated" / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
