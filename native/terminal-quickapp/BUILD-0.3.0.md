# TERMINAL 0.3.0 build record

Date: 2026-12-09
Target: Xiaomi Watch S4 41 mm (M2502W1 / O63)
Package: `com.terminal.watch.terminal`
Display name: `TERMINAL`
Version: `0.3.0`
Version code: `4`

## CI result

- Workflow: [TERMINAL Vela Quick App build](https://github.com/x1aom1watchs4/hrumzer/actions/runs/48346950783)
- Commit: `de10077ae5effdee19da9aaeef975a79d4bf7a6e`
- Run conclusion: success
- Build, RPK validation, and artifact upload steps: all completed successfully
- Artifact: `terminal-quickapp-rpk`
- Artifact ID: `16305681775`
- Artifact bundle size: 11,320 bytes
- Artifact SHA-256: `660fe039a5c69c28e6731c67510fc050a6740eded9d0b3aa4a2c6444d23a9a95`
- Artifact expires: 2027-03-09

The digest above is for the GitHub Actions artifact ZIP bundle, not the inner RPK file.

## What is implemented

- Standalone Vela Quick App screen titled TERMINAL.
- Local STATUS, HELP, and CLEAR controls.
- Package metadata and embedded certificate presence checked by `scripts/validate_rpk.py`.
- Build output packaged and uploaded by CI.

## What CI does not prove

The validator checks package-container integrity and selected metadata. It does not cryptographically establish trust in Xiaomi's production signing chain, prove O63 firmware acceptance, or prove that the app launches on a physical watch.

The 0.3.0 app has not been confirmed installed and running on the owner's physical M2502W1 watch in this build record.

## Requested end-to-end features — status

| Feature | Status |
|---|---|
| Standalone TERMINAL package builds | CI verified |
| RPK accepted by target firmware | Not yet device-verified |
| TERMINAL appears in system app list | Not yet device-verified |
| Watchface START invokes installer | Not implemented |
| Install completion notification | Not implemented |
| Automatic reboot | Not implemented |
| TERMINAL remains available after reboot | Not implemented |

## Engineering constraint

The exact O63 phone-side third-party-app protocol is documented in [THIRDPARTY-APP-PROTOCOL-AUDIT.md](../terminal-s4-port/THIRDPARTY-APP-PROTOCOL-AUDIT.md). That protocol is a phone-to-watch BLE path; it is not callable from the current Lua watchface through any verified O63 API. The native Package Manager ABI and a persistent O63 startup mechanism also remain unknown.

Do not label the current package as the completed installer. The next valid milestone is a reversible, supported install-and-launch test of the standalone package on the target watch. The watchface handoff and persistence stages must remain separate until their interfaces are verified.
