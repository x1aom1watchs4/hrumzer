# TERMINAL Vela Quick App prototype

This is the first standalone-app route being evaluated for Xiaomi Watch S4 41 mm (M2502W1 / O63). It is separate from the existing working watchface.

## Build and package validation

The GitHub Actions workflow **TERMINAL Vela Quick App build** completed successfully on 2026-12-09:

- Workflow: https://github.com/x1aom1watchs4/hrumzer/actions/runs/48321676667
- Artifact: `terminal-quickapp-rpk`
- RPK path inside the artifact: `dist/com.terminal.watch.terminal.debug.0.1.1.rpk`

The downloaded RPK was inspected:
- ZIP integrity check passed.
- Required files are present: app entry, page JavaScript, icon, and `META-INF/CERT`.
- Both manifests identify package `com.terminal.watch.terminal`, display name `TERMINAL`, device type `watch`, minimum platform version `1000`, design width `233`.
- RPK size: 11,872 bytes.
- SHA-256: `ff28470ac48aad0a830c5f96f6b8316f48d76fed9b866e45ab1598c8cba4463c`.

This confirms the artifact is structurally packaged and contains the expected app files. It does **not** confirm that Xiaomi's O63 firmware accepts it, that the runtime APIs used by the app are available, or that it launches correctly on M2502W1.

## Compatibility findings

- Xiaomi's Vela FAQ documents local RPK installation through Mi Fitness > Me > About > Debug > Third-Party Apps > Install third app. The same FAQ says the Mi Fitness build for third-party app development is currently provided through Xiaomi's business-group coordination. It does not publish an explicit M2502W1/O63 compatibility guarantee.
- The package declares the generic device type `watch`; it does not contain a verified O63-specific platform target.
- Xiaomi's public product documentation confirms the S4 41 mm model and 466×466 display, but does not document third-party Quick App availability for every region/firmware.
- Notify for Xiaomi's own compatibility table lists **Watch S4/S4 41mm as Full**. Its VelaJS developer guide explicitly describes uploading a custom `.rpk` through Notify > Device > Third party app. This is the most promising user-facing installation route for this project.
- Notify's public documentation does not identify the user's exact O63 firmware build (the reported Mi Fitness "device version" 3.2.76 is not independently verified as the system build). So model-family support is documented, while this precise firmware combination remains untested.

**Practical installation path to test:** in Notify for Xiaomi, open Device > Third party app and choose the TERMINAL `.rpk` file. If that entry is available and the app accepts the package, proceed only with a basic install/open/uninstall test. If Notify reports unsupported device, unsupported package, or a signature/platform error, stop and capture the exact message; do not try to bypass it.

No hidden debug-page launch, signature bypass, boot modification, downgrade, or firmware patch is part of this project.

## Verified build artifact

GitHub Actions run 48342369691 completed successfully:
https://github.com/x1aom1watchs4/hrumzer/actions/runs/48342369691

- Artifact: `terminal-quickapp-rpk` (ID `16304670785`)
- RPK: `dist/com.terminal.watch.terminal.debug.0.2.0.rpk`
- RPK size: 12,439 bytes
- SHA-256: `b20da58163dfb23d16335688d8ecbcc4e1fc65d23e958af047e2e7e3a04c64a2`
- Package ZIP integrity and required files checked; both manifests report package `com.terminal.watch.terminal`, app name `TERMINAL`, version `0.2.0`, device type `watch`.

This is a verified build artifact, not yet a verified on-watch 0.2.0 runtime test.

## Current app build 0.2.0

The app page has been redesigned as an English-only standalone Vela UI so the watch does not need to render Cyrillic glyphs that appeared as squares on the first device test.

Current UI:
- TERMINAL title and O63 target label
- app/runtime/access status panel
- large START control
- local session state indicator
- explicit `SYSTEM BRIDGE: NOT CONNECTED` indicator

The START control currently changes only the app's local UI state. It does not execute system commands, install a native ELF module, register a system service, post a system notification, or reboot. This is intentional: those O63 interfaces are not yet verified.

The package version is now `0.2.0` / versionCode `3`. The GitHub Actions build must complete and the resulting RPK must pass package inspection before this revision is called a downloadable build. A successful package build alone does not establish that the watch accepts or fully supports it.

## Watchface-to-app handoff

The phone-side O63 third-party-app protocol can install and launch Vela packages, but no verified Lua watchface API has been found to call that protocol directly. The existing watchface START target remains unchanged until a supported handoff is established.

## Device test status

Not installed or tested on the owner's watch. Keep the existing working watchface unchanged. If Xiaomi's documented installer is available, the first test must be limited to installing, opening, and uninstalling this simple app. Do not add reboot, notification, persistence, or system integration until the basic app is verified on-device.

## Build locally

Requires Node.js and the Xiaomi Vela AIoT toolchain:

```sh
cd native/terminal-quickapp
npm install
npm run build
```

## Research references

- Notify VelaJS developer guide and RPK installation: https://www.mibandnotify.com/xiaomi-mi-band/notify-xms-app-instructions.php
- Notify device compatibility table (lists Watch S4/S4 41mm as Full): https://mibandnotify.com/xiaomi-mi-band/
- Xiaomi Vela JS Quick App FAQ: https://iot.mi.com/vela/quickapp/en/guide/other/faq.html
- Xiaomi Watch S4 41 mm specifications: https://www.mi.com/global/product/xiaomi-watch-s4-41mm/specs/
- Vela JS Quick App development guide and CLI: https://github.com/oryonatan/xiaomi-band-development
- O63 firmware archive: https://vacuum.mindsolo.net/en/models/miwear.watch.o63

## Build 0.3.0 — local console shell

The app UI is now a compact standalone console screen with three working local actions:
- `STATUS` displays the app's local sandbox status and target label.
- `HELP` lists the available local commands.
- `CLEAR` clears the output panel.

These actions are deliberately confined to the Quick App sandbox. They do not execute operating-system commands, change firmware, install native modules, send notifications, or reboot the watch.

Package metadata:
- package: `com.terminal.watch.terminal`
- display name: `TERMINAL`
- version: `0.3.0`
- versionCode: `4`

The build workflow now runs `scripts/validate_rpk.py` after compilation. It checks RPK ZIP integrity, package/name/version metadata, and the embedded `META-INF/CERT` entry, then prints the SHA-256 digest. This is package validation only, not a signature-bypass mechanism or proof of O63 runtime compatibility.


## Verified 0.3.0 CI build

GitHub Actions run 48346950783 completed successfully:
https://github.com/x1aom1watchs4/hrumzer/actions/runs/48346950783

- Artifact: `terminal-quickapp-rpk`
- Artifact ID: `16305681775`
- Artifact bundle size: 11,320 bytes
- CI result: build succeeded; RPK metadata/integrity validator passed; artifact uploaded.

The CI validator confirms the package container, required signature file, package identifier, app name, version and versionCode. This does not substitute for installing and launching it on the target watch. The 0.3.0 app has not yet been verified on the owner's physical O63 watch.
