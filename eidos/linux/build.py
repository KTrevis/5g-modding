#!/usr/bin/env python3
"""linux/build.py -- eidos for Linux x86_64 and aarch64: the program and its AppImage.

The game is the same wasm32 module as the desktop's (tools/build64.py builds
it). host/ and SDL3 are compiled in an Ubuntu 22.04 container (Dockerfile), so
the program runs on any distribution with glibc 2.35 or later. The container
sees the sources read-only and writes to the build folder. SDL3, the wasm
toolchain and Cargo's downloads stay in a Docker volume shared by every checkout.

    python3 linux/build.py --module <build64>/module/eidos_boot.wasm
                           [--build-dir build-linux] [--kanto-channel FILE]

Needs Docker. Use --arch aarch64 for ARM64. Other hosts need Docker emulation.
"""

import argparse
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PLATFORMS = {"x86_64": "linux/amd64", "aarch64": "linux/arm64"}


def run(args, **kw):
    print("+ " + " ".join(args), flush=True)
    subprocess.check_call(args, **kw)


def tool(script, *args):
    return [sys.executable, os.path.join(ROOT, "tools", script)] + list(args)


def container(a, argv):
    """Run this script again in the build image, with the same absolute paths."""
    image = "eidos-linux-build:" + a.arch
    cache = "eidos-linux-cache" + ("" if a.arch == "x86_64" else "-" + a.arch)
    here = os.path.dirname(os.path.abspath(__file__))
    try:
        run(["docker", "build", "--platform", PLATFORMS[a.arch], "-t", image, here])
    except FileNotFoundError:
        sys.exit("linux/build.py: Docker is not installed")
    build = os.path.abspath(a.build_dir)
    os.makedirs(build, exist_ok=True)
    mounts = [(os.path.dirname(ROOT), "ro"), (os.path.dirname(os.path.abspath(a.module)), "ro"), (build, "rw")]
    env = {"CARGO_TARGET_DIR": os.path.join(build, "cargo")}
    if os.getenv("GITHUB_ACTIONS") and os.getenv("CCACHE_DIR"):
        mounts.append((os.path.abspath(os.environ["CCACHE_DIR"]), "rw"))
        env.update(CCACHE_DIR=os.path.abspath(os.environ["CCACHE_DIR"]), CCACHE_MAXSIZE="180M",
                   CCACHE_COMPILERCHECK="content", CMAKE_C_COMPILER_LAUNCHER="ccache",
                   CMAKE_CXX_COMPILER_LAUNCHER="ccache")
    if a.kanto_channel:
        # the updater's embedded ROM recipe and signed mods (host/kanto.cmake)
        bundle = os.path.abspath(os.environ["KANTO_BUNDLE"])
        env["KANTO_BUNDLE"] = bundle
        mounts += [(os.path.abspath(a.kanto_channel), "ro"), (bundle, "ro")]
    args = ["docker", "run", "--rm", "--init", "--platform", PLATFORMS[a.arch],
            "--user", "%d:%d" % (os.getuid(), os.getgid()),
            "--mount", "type=volume,source=%s,target=/cache" % cache]
    if a.kanto_channel:
        # Docker inherits only these public ingestion endpoints. Keep their
        # values out of the command printed by run().
        for name in ("KANTO_GLITCHTIP_DSN", "KANTO_GLITCHTIP_HOST", "KANTO_SENTRY_DSN"):
            if name in os.environ:
                args += ["-e", name]
    for path, mode in mounts:
        args += ["--mount", "type=bind,source=%s,target=%s%s" % (path, path, ",readonly" if mode == "ro" else "")]
    for name, value in env.items():
        args += ["-e", "%s=%s" % (name, value)]
    run(args + [image, "python3", os.path.abspath(__file__), "--inside"] + argv)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--module", required=True, help="eidos_boot.wasm (tools/build64.py's module/)")
    ap.add_argument("--arch", choices=PLATFORMS, default="x86_64")
    ap.add_argument("--build-dir")
    ap.add_argument("--jobs", type=int, default=6, help="parallel compiles, up to 1 GB each")
    ap.add_argument("--kanto-channel", help="embed a public channel.json for Kanto updates")
    ap.add_argument("--inside", action="store_true", help=argparse.SUPPRESS)
    a = ap.parse_args()
    if not a.build_dir:
        a.build_dir = "build-linux" if a.arch == "x86_64" else "build-linux-" + a.arch
    build = os.path.abspath(a.build_dir)
    if not a.inside:
        argv = ["--arch", a.arch, "--module", os.path.abspath(a.module), "--build-dir", build, "--jobs", str(a.jobs)]
        if a.kanto_channel:
            sys.path.insert(0, os.path.join(ROOT, "..", "updates"))
            from client_config import deploy_home, glitchtip_dsn
            os.environ["KANTO_GLITCHTIP_DSN"] = glitchtip_dsn(deploy_home())
            argv += ["--kanto-channel", os.path.abspath(a.kanto_channel)]
        container(a, argv)
        return 0

    if os.uname().machine != a.arch:
        sys.exit("Unexpected container architecture: " + os.uname().machine)
    tag = "linux-x64-usb" if a.arch == "x86_64" else "linux-aarch64-usb"
    locate = tool("fetch_sdl.py", "--locate", "source", "--tag", tag)
    if subprocess.run(locate, capture_output=True).returncode:
        run(tool("fetch_sdl.py", "--flavor", "source", "--build", "--tag", tag, "--generator", "Ninja",
                 "--cmake-arg=-DSDL_TESTS=OFF", "--cmake-arg=-DSDL_TEST_LIBRARY=OFF",
                 "--cmake-arg=-DSDL_HIDAPI_LIBUSB=ON", "--cmake-arg=-DSDL_EXAMPLES=OFF"))
    sdl = subprocess.check_output(locate, text=True).strip()
    out = subprocess.check_output(tool("fetch_wasm.py", "--stage", "host"), text=True)
    t = dict(line.split("=", 1) for line in out.splitlines() if "=" in line)
    host = os.path.join(build, "host")
    run(["cmake", "-S", os.path.join(ROOT, "host"), "-B", host, "-G", "Ninja",
         "-DCMAKE_C_FLAGS=-O2", "-DCMAKE_CXX_FLAGS=-O2",
         # wasm2c's output in the size --fast uses: less memory for each file
         "-DEIDOS_HOST_PARTS=96",
         "-DEIDOS_WASM_MODULE=" + a.module,
         "-DWABT_ROOT=" + t["WABT_ROOT"], "-DWASM2C=" + t["WASM2C"], "-DWASM_OPT=" + t["WASM_OPT"],
         "-DEIDOS_KANTO_CHANNEL=" + (a.kanto_channel or ""),
         "-DSDL3_PREFIX=" + sdl])
    run(["cmake", "--build", host, "--parallel", str(a.jobs), "--target", "eidos"])

    if os.getenv("CCACHE_DIR"):
        run(["ccache", "--cleanup"])
        run(["ccache", "--show-stats"])
    if a.kanto_channel:
        sys.path.insert(0, os.path.join(ROOT, "..", "updates"))
        from client_config import verify_client, verify_linux_elf
        with open(os.path.join(host, "eidos"), "rb") as binary:
            contents = binary.read()
            verify_linux_elf(contents, a.arch)
            verify_client(contents, "linux", os.environ["KANTO_GLITCHTIP_DSN"])

    with open(os.path.join(ROOT, "CMakeLists.txt"), encoding="utf-8") as fh:
        version = re.search(r"project\(eidos VERSION ([0-9.]+)", fh.read())[1]
    dist = os.path.join(build, "dist")
    args = tool("package_release.py", "linux", "--build-dir", host, "--version", version,
                "--out", dist, "--linuxdeploy", "/usr/local/bin/linuxdeploy")
    licenses = {"SDL3.txt": os.path.join(os.path.dirname(sdl), os.path.basename(sdl).replace(tag, "src"),
                                         "LICENSE.txt")}
    if a.kanto_channel:
        args.append("--kanto")
        licenses["Yoga.txt"] = os.path.join(host, "_deps/yoga-src/LICENSE")
        licenses["Lua.html"] = os.path.join(host, "_deps/lua54-src/doc/readme.html")
    for name, path in licenses.items():
        args += ["--license", "%s=%s" % (name, path)]
    run(args)
    made = os.path.join(dist, "eidos-standalone-%s-linux-%s.AppImage" % (version, a.arch))
    app = os.path.join(build, ("Kanto-Linux-" if a.kanto_channel else "eidos-linux-") + a.arch + ".AppImage")
    if a.kanto_channel:
        with open(made, "rb") as image:
            verify_linux_elf(image.read(20), a.arch, appimage=True)
    os.replace(made, app)
    print("linux/build.py: %s" % app)
    return 0


if __name__ == "__main__":
    sys.exit(main())
