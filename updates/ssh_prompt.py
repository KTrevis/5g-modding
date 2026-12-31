#!/usr/bin/env python3
"""OpenSSH askpass for interactive macOS deployments."""

import getpass
import os
import re
import sys
from pathlib import Path

SERVICE = "Kanto Deploy SSH"


def answer(prompt, target, attempt, store):
    from keyring.errors import KeyringError

    # Never remember keyboard-interactive challenges, PINs or key passphrases.
    saved_only = os.environ.get("KANTO_SSH_SAVED_ONLY") == "1"
    if not re.fullmatch(r"[^\s@]+@[^\s]+'s password:", prompt.strip()):
        if saved_only:
            sys.exit("Unattended SSH requires a saved password or key")
        return getpass.getpass(prompt)
    account = f"{target} - {prompt.strip()}"
    if not attempt.exists():
        attempt.touch(mode=0o600)
        try:
            saved = store.get_password(SERVICE, account)
            if saved:
                return saved
        except KeyringError:
            print("Keychain unavailable. Enter the SSH password.", file=sys.stderr)
    if saved_only:
        sys.exit("No usable SSH password in Keychain")
    password = getpass.getpass(prompt)
    if password:
        try:
            store.set_password(SERVICE, account, password)
        except KeyringError:
            print("Could not save the SSH password in Keychain.", file=sys.stderr)
    return password


def main():
    prompt = sys.argv[1]
    kind = os.environ.get("SSH_ASKPASS_PROMPT")
    if kind == "none":
        print(prompt, file=sys.stderr)
        return
    if kind == "confirm" or "yes/no" in prompt:
        if os.environ.get("KANTO_SSH_SAVED_ONLY") == "1":
            sys.exit(1)
        with open("/dev/tty", "r") as tty:
            print(prompt, file=sys.stderr, end=" ", flush=True)
            response = tty.readline().strip()
        if response.lower() != "yes":
            sys.exit(1)
        print("yes")
        return
    sys.path.insert(0, os.environ["KANTO_PYTHON_LIB"])
    from keyring.backends.macOS import Keyring

    print(answer(prompt, os.environ["KANTO_SSH_TARGET"], Path(os.environ["KANTO_SSH_ATTEMPT"]), Keyring()))


if __name__ == "__main__":
    main()
