# TERMINAL Vela Quick App prototype

This is the first standalone-app route being evaluated for Xiaomi Watch S4 41 mm (M2502W1 / O63). It is separate from the existing working watchface.

## Why this route

The Vela JS Quick App framework packages apps as RPK files. Xiaomi's official Vela FAQ documents RPK packaging and a Mi Fitness debug workflow for installing a local RPK. The FAQ also says real-device app development is coordinated through Xiaomi's business group.

Important limitation: the official FAQ does not explicitly certify M2502W1 / O63 or every O63 firmware channel. Public examples for the wider S4 family are useful references, but they do not prove this exact package runs on the 41 mm watch.

This route is a safer first standalone-app prototype than assuming the Watch S3 native ELF ABI matches O63.

## Current prototype

- App package: `com.terminal.watch.terminal`
- Display name: `TERMINAL`
- Target layout: round 466×466 screen, Vela design width 233
- Black background, top label, centered START button, bottom label
- Tapping START changes the button to OK and displays a local confirmation
- No reboot, autostart, system notification, network access, boot changes, or native ELF calls

## Build status

The GitHub Actions workflow **TERMINAL Vela Quick App build** completed successfully on 2026-12-09.

- Workflow run: https://github.com/x1aom1watchs4/hrumzer/actions/runs/48321676667
- Artifact: `terminal-quickapp-rpk`
- Packaged RPK: `dist/com.terminal.watch.terminal.debug.0.1.1.rpk`
- The artifact was downloaded and inspected: the RPK contains app manifests, compiled app/page JavaScript, the launcher icon, and build certificate metadata.

The CI build proves that the project can be packaged. It does **not** prove that the package installs or runs on M2502W1 / O63.

## Device test status

Not installed or tested on the owner's watch. Do not treat this RPK as a verified device build yet.

For any eventual device test, use only a documented installation route supported by the exact device and firmware. First confirm that the app opens and can be uninstalled. Keep the existing watchface unchanged. Do not add reboot, notification, persistence, or system integration until the basic app is verified on-device.

## Build locally

Requires Node.js and the Xiaomi Vela AIoT toolchain:

```sh
cd native/terminal-quickapp
npm install
npm run build
```

## Research references

- Xiaomi Vela JS Quick App FAQ: https://iot.mi.com/vela/quickapp/en/guide/other/faq.html
- Vela JS Quick App development guide and CLI: https://github.com/oryonatan/xiaomi-band-development
- O63 firmware archive: https://vacuum.mindsolo.net/en/models/miwear.watch.o63
- Xiaomi Watch S4 41 mm official specifications: https://www.mi.com/global/product/xiaomi-watch-s4-41mm/specs/
