"""Shared defaults for shipping Kanto clients. No deployment dependencies."""
import json
import os
import re
from pathlib import Path
from urllib.parse import urlsplit


def deploy_home():
    return Path(os.environ.get("KANTO_DEPLOY_HOME", "~/.config/kanto-deploy")).expanduser()


def glitchtip_dsn(home):
    """Read only the public build key. Never execute a shell configuration."""
    name = "KANTO_GLITCHTIP_DSN"
    value = os.environ.get(name)
    path = home / "glitchtip.env"
    if value is None and path.is_file():
        values = [line.strip().removeprefix(name + "=") for line in path.read_text().splitlines()
                  if line.strip().startswith(name + "=")]
        if len(values) == 1:
            value = values[0]
    host_path = home / "glitchtip.host"
    host = os.environ.get("KANTO_GLITCHTIP_HOST")
    if host is None and host_path.is_file():
        host = host_path.read_text().strip()
    if not re.fullmatch(r"[a-z0-9-]+(?:[.][a-z0-9-]+)+", host or ""):
        raise ValueError(f"Set KANTO_GLITCHTIP_HOST or put the approved hostname in {host_path}")
    if not re.fullmatch(rf"https://[a-fA-F0-9]+@{re.escape(host)}/1", value or ""):
        raise ValueError(f"Set {name} for the approved GlitchTip host and project 1 in the environment or {path}")
    return value


def check_channel(path):
    channel = json.loads(path.read_bytes())
    url = urlsplit(channel["url"])
    if (url.scheme not in ("http", "https") or not url.hostname or url.username is not None
            or url.query or url.fragment or not re.fullmatch("[a-f0-9]{64}", channel["key"])):
        raise ValueError("Invalid Kanto update channel")


def android_build(home, number, debug, local):
    """The deploy lock serializes version selection across checkouts."""
    file = home / "android-build.json"
    previous = json.loads(file.read_bytes()) if file.exists() else {}
    automatic = number is None
    if automatic:
        # 301 is the first distributed APK that can install signed updates.
        number = max(previous.get("version", 0), 301) + 1
    if not 1 <= number <= 2_100_000_000:
        raise ValueError("Invalid Android version code")
    if not debug and not os.environ.get("EIDOS_KEYSTORE"):
        if not local or not automatic or previous.get("debug") is False:
            raise ValueError("Set EIDOS_KEYSTORE or explicitly select --android-debug for playtest clients")
        debug = True
    return number, debug


def record_android_build(home, package, debug):
    file = home / "android-build.json"
    previous = json.loads(file.read_bytes()) if file.exists() else {}
    signer = "debug_certificate" if debug else "release_certificate"
    if signer in previous and previous[signer] != package["certificate"]:
        raise ValueError("The Android signing certificate changed. Restore the original keystore.")
    state = {**previous, "version": max(previous.get("version", 0), package["version"]),
             signer: package["certificate"], "debug": debug}
    draft = file.with_suffix(".tmp")
    draft.write_text(json.dumps(state))
    draft.replace(file)


def verify_linux_elf(header, arch, *, appimage=False):
    """Check the little-endian ELF64 machine before packaging or signing."""
    machine = {"x86_64": 62, "aarch64": 183}[arch]
    if (header[:6] != b"\x7fELF\x02\x01" or header[18:20] != machine.to_bytes(2, "little")
            or (appimage and header[8:11] != b"AI\x02")):
        kind = "AppImage" if appimage else "executable"
        raise ValueError(f"Expected a Linux {arch} {kind}")


def verify_client(binary, platform, dsn=None):
    """Catch the wrong build variant or an outdated native dependency before packaging."""
    if platform != "windows-game":
        if not dsn or dsn.encode() not in binary or b"/envelope/" not in binary:
            raise ValueError(f"{platform}: missing GlitchTip sender or incorrect project")
        marker = {"android": b"android-update.log", "windows": b"tools/bootstrap-next.zip",
                  "macos": b"desktop-update.log", "linux": b"desktop-update.log"}[platform]
        if b"manifest.json" not in binary or marker not in binary:
            raise ValueError(f"{platform}: missing automatic application updates")
    if platform != "windows" and (b"report-build" not in binary or b"writing.tmp" not in binary):
        raise ValueError(f"{platform}: missing crash collector")


if __name__ == "__main__":
    import sys
    try:
        check_channel(Path(sys.argv[1]))
        print(glitchtip_dsn(deploy_home()))
    except (ValueError, KeyError, OSError) as exc:
        sys.exit(str(exc))
