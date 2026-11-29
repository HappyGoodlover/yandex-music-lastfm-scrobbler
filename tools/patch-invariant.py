#!/usr/bin/env python3
"""Patch lastfm-scrobbler.exe to disable InvariantGlobalization.

The official self-contained build of lastfm-scrobbler v1.0.1 is published
with System.Globalization.Invariant=true. WinForms then crashes when the
keyboard input language changes (CultureNotFoundException, LCID 1033).

This script flips the embedded runtimeconfig value to false while keeping
the file size identical, so the single-file bundle stays valid.

Usage:
    python patch-invariant.py [path\\to\\lastfm-scrobbler.exe]
"""

import argparse
import datetime
import hashlib
import os
import shutil
import sys

OLD = b'"System.Globalization.Invariant": true'
NEW = b'"System.Globalization.Invariant":false'

DEFAULT_EXE = os.path.join(
    os.environ.get("LOCALAPPDATA", ""),
    "Programs", "LastfmScrobbler", "lastfm-scrobbler.exe",
)


def ensure_writable(path: str) -> bool:
    try:
        with open(path, "r+b"):
            pass
        return True
    except OSError as exc:
        print(f"ERROR: cannot open the file for writing: {path}")
        print("Close lastfm-scrobbler.exe (including the tray icon) and try again.")
        print(f"Details: {exc}")
        return False


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Disable InvariantGlobalization in lastfm-scrobbler.exe."
    )
    parser.add_argument("exe", nargs="?", default=DEFAULT_EXE,
                        help="Path to lastfm-scrobbler.exe")
    parser.add_argument("--backup-dir", default=None,
                        help='Backup directory (default: "backup" next to the exe)')
    args = parser.parse_args()

    exe = os.path.abspath(args.exe)
    if not os.path.isfile(exe):
        print(f"ERROR: file not found: {exe}")
        return 1

    if not ensure_writable(exe):
        return 1

    with open(exe, "rb") as f:
        data = f.read()

    old_count = data.count(OLD)
    new_count = data.count(NEW)

    print(f"File: {exe}")
    print(f"Size: {len(data)} bytes")

    if old_count == 0 and new_count == 1:
        print("Already patched: InvariantGlobalization is false. Nothing to do.")
        return 0

    if old_count != 1:
        print(f"ERROR: expected exactly one invariant=true occurrence, found {old_count}.")
        print("The app version may have changed; do not patch blindly.")
        return 1

    if len(OLD) != len(NEW):
        print("ERROR: internal pattern length mismatch.")
        return 1

    backup_dir = args.backup_dir or os.path.join(os.path.dirname(exe), "backup")
    os.makedirs(backup_dir, exist_ok=True)
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    backup = os.path.join(backup_dir, f"lastfm-scrobbler.exe.before-patch-{stamp}")
    shutil.copy2(exe, backup)
    print(f"Backup: {backup}")

    patched = data.replace(OLD, NEW)
    if len(patched) != len(data):
        print("ERROR: patched file length differs; aborting.")
        return 1

    tmp = exe + ".patched"
    with open(tmp, "wb") as f:
        f.write(patched)
    os.replace(tmp, exe)

    with open(exe, "rb") as f:
        verify = f.read()

    verify_old = verify.count(OLD)
    verify_new = verify.count(NEW)
    digest = hashlib.sha256(verify).hexdigest()

    print("Patched successfully.")
    print(f"Size: {len(verify)} bytes (unchanged: {len(verify) == len(data)})")
    print(f"invariant=true occurrences: {verify_old}")
    print(f"invariant=false occurrences: {verify_new}")
    print(f"SHA256: {digest}")

    if verify_old != 0 or verify_new != 1 or len(verify) != len(data):
        print(f"ERROR: verification failed. Restore from backup: {backup}")
        return 1

    return 0


if __name__ == "__main__":
    sys.exit(main())
