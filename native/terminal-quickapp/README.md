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

## Current prototype

- Black background, top label, centered START button, bottom label
- Tapping START changes the button to OK and displays a local confirmation
- No reboot, autostart, system notification, network access, boot changes, or native ELF calls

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
