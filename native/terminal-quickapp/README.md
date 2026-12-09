# TERMINAL Vela Quick App prototype

This is the first standalone-app route being evaluated for Xiaomi Watch S4 41 mm (M2502W1 / O63). It is separate from the existing watchface.

## Why this route

The Vela JS Quick App framework packages apps as RPK files. Xiaomi's official Vela FAQ documents RPK packaging and a Mi Fitness debug workflow for installing a local RPK. The FAQ also says real-device app development is coordinated through Xiaomi's business group. It gives general guidance for adapting an app to a 466×466 screen.

Important limitation: the official FAQ does not explicitly certify M2502W1 / O63 or every O63 firmware channel. The public development guide by oryonatan documents a Vela toolchain and examples for Xiaomi wearable devices, but that is not proof that this exact build runs on the owner's watch. No verified WGPro claim is relied on here.

This route is still preferable as a first standalone-app prototype to assuming the Watch S3 native ELF ABI matches O63.

## Current prototype

- App package: `com.terminal.watch.terminal`
- Display name: `TERMINAL`
- Target layout: round 466×466 screen, Vela design width 233
- Black background, top label, centered START button, bottom label
- Tapping START changes the button to OK and displays a local confirmation
- No reboot, autostart, notification, network access, boot changes, or native ELF calls

## Build

Requires Node.js and the Xiaomi Vela AIoT toolchain:

```sh
cd native/terminal-quickapp
npm install
npm run build
```

The AIoT toolchain should emit an RPK under its build output directory. The precise output path depends on the installed toolchain version; inspect the build output rather than assuming a filename.

## Device test status

Not yet built or installed on the owner's watch. The source is a scaffold based on the public Vela Quick App example format. It must pass an AIoT build and emulator test before any device installation is attempted.

For an eventual device test, use only a package built from this repository and an installation path documented for the exact device/firmware. Keep the existing watchface unchanged. Confirm that the app can be opened and uninstalled before adding any system integration.

## Research references

- Xiaomi Vela JS Quick App FAQ: https://iot.mi.com/vela/quickapp/en/guide/other/faq.html
- Vela JS Quick App development guide and CLI: https://github.com/oryonatan/xiaomi-band-development
- O63 firmware archive: https://vacuum.mindsolo.net/en/models/miwear.watch.o63
- Xiaomi Watch S4 41 mm official specifications: https://www.mi.com/global/product/xiaomi-watch-s4-41mm/specs/
