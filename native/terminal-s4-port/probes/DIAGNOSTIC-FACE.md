# O63 diagnostic face

This is a separate diagnostic watchface build. It does not replace or edit the working TERMINAL face.

## Purpose

When the face loads, its Lua script attempts `pcall(require, name)` for the documented O63/Vela modules:

- `activity`
- `dataman`
- `topic`
- `animengine`
- `navigator`
- `vibrator`
- `screen`

It displays **AVAILABLE** or **NOT FOUND** for each module. It does not call any exported module functions.

## Safety boundary

The script does not use `os.execute`, `io.open`, shell commands, filesystem writes, app registration, boot configuration, settings changes, or reboot. Its only checks are protected Lua module loads.

## Build

GitHub Actions workflow: `.github/workflows/o63-diagnostic-face.yml`

Artifact name: `o63-module-check-s4-41-diagnostic`

The workflow creates a separate S4 41 mm face package and preview. It does not modify the production face or Quick App. A successful CI build validates packaging only; it does not prove the package works on the watch.

## Device test

Install only the separately named diagnostic face using the same normal face-installation route you already use. Do not remove the working TERMINAL face. Open the diagnostic face and record which rows say AVAILABLE or NOT FOUND. If the face fails to install or crashes, stop and report the exact error; do not bypass signature or compatibility checks.

This result will establish Lua module availability on the actual device. It will not, by itself, establish native app installation, persistence, notification, or reboot capabilities.
