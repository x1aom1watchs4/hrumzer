#!/usr/bin/env python3
"""Validate the generated TERMINAL Vela RPK without installing it."""
from __future__ import annotations

import hashlib
import json
import sys
import zipfile
from pathlib import Path

EXPECTED_PACKAGE = "com.terminal.watch.terminal"
EXPECTED_NAME = "TERMINAL"
EXPECTED_VERSION = "0.4.0"
EXPECTED_VERSION_CODE = 5


def fail(message: str) -> None:
    print(f"::error::{message}")
    raise SystemExit(1)


def main() -> None:
    candidates = sorted(Path("build").rglob("*.rpk")) + sorted(Path("dist").rglob("*.rpk"))
    if not candidates:
        fail("No RPK found under build/ or dist/")

    for path in candidates:
        try:
            with zipfile.ZipFile(path) as archive:
                bad_member = archive.testzip()
                if bad_member:
                    fail(f"{path}: ZIP CRC failed for {bad_member}")

                names = set(archive.namelist())
                manifest_names = [n for n in names if n.endswith("manifest.json")]
                if not manifest_names:
                    fail(f"{path}: no manifest.json found")

                manifests = []
                for name in manifest_names:
                    try:
                        manifests.append((name, json.loads(archive.read(name))))
                    except (UnicodeDecodeError, json.JSONDecodeError):
                        continue

                matches = [
                    (name, data) for name, data in manifests
                    if data.get("package") == EXPECTED_PACKAGE
                ]
                if not matches:
                    fail(f"{path}: expected package {EXPECTED_PACKAGE} not found")

                for name, data in matches:
                    if data.get("name") != EXPECTED_NAME:
                        fail(f"{path}:{name}: unexpected app name {data.get('name')!r}")
                    if data.get("versionName") != EXPECTED_VERSION:
                        fail(f"{path}:{name}: expected version {EXPECTED_VERSION}")
                    if data.get("versionCode") != EXPECTED_VERSION_CODE:
                        fail(f"{path}:{name}: expected versionCode {EXPECTED_VERSION_CODE}")

                if not any(n.lower().endswith("meta-inf/cert") for n in names):
                    fail(f"{path}: META-INF/CERT signature file missing")

                digest = hashlib.sha256(path.read_bytes()).hexdigest()
                print(
                    f"RPK_OK path={path} bytes={path.stat().st_size} "
                    f"sha256={digest} manifests={len(matches)}"
                )
        except zipfile.BadZipFile:
            fail(f"{path}: invalid ZIP/RPK container")


if __name__ == "__main__":
    main()
