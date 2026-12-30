"""Build the same Rust updater for the native Eidos host or the Windows bootstrap."""

import argparse
import os
import shlex
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def build(target, output, compiler=None, archiver=None, zig=None, deployment_target=None, bundle=None):
    env = os.environ.copy()
    if "windows" in target:
        sys.path.insert(0, str(HERE.parent))
        from client_config import deploy_home, glitchtip_dsn
        env["KANTO_GLITCHTIP_DSN"] = glitchtip_dsn(deploy_home())
    suffix = target.replace("-", "_")
    cache = Path(env.get("CARGO_TARGET_DIR", output.parent / "cargo")).resolve()
    cache.mkdir(parents=True, exist_ok=True)
    env["CARGO_TARGET_DIR"] = str(cache)
    if bundle:
        env["KANTO_BUNDLE"] = str(bundle.resolve(strict=True))
    if deployment_target:
        flag = {
            "ios": "-miphoneos-version-min",
            "sim": "-mios-simulator-version-min",
            "darwin": "-mmacosx-version-min",
        }[target.split("-")[-1]]
        flags = "CFLAGS_" + suffix
        env[flags] = f"{env.get(flags, '')} {flag}={deployment_target}".strip()
    if zig:
        # cc-rs passes LLVM's vendor component. Zig uses a three-part target.
        compiler = cache / "zig-cc"
        archiver = cache / "zig-ar"
        compiler.write_text(
            """#!/bin/bash
args=()
for arg in "$@"; do
    if [[ $arg != --target=* ]]; then args+=("$arg"); fi
done
exec """
            + shlex.quote(str(zig))
            + ' cc -target x86_64-windows-gnu "${args[@]}"\n'
        )
        archiver.write_text("#!/bin/sh\nexec " + shlex.quote(str(zig)) + ' ar "$@"\n')
        compiler.chmod(0o755)
        archiver.chmod(0o755)
    if compiler:
        env["CC_" + suffix] = str(compiler)
    if archiver:
        env["AR_" + suffix] = str(archiver)
    subprocess.run(
        [
            "cargo",
            "build",
            "--release",
            "--locked",
            *(["--features", "onboarding"] if bundle else []),
            "--manifest-path",
            HERE / "Cargo.toml",
            "--target",
            target,
        ],
        env=env,
        check=True,
    )
    output.parent.mkdir(exist_ok=True, parents=True)
    shutil.copyfile(cache / target / "release/libkanto_updater.a", output)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("target")
    ap.add_argument("output", type=Path)
    ap.add_argument("--deployment-target")
    ap.add_argument("--compiler")
    ap.add_argument("--archiver")
    ap.add_argument("--zig", type=Path)
    ap.add_argument("--bundle", type=Path)
    build(**vars(ap.parse_args()))
