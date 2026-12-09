# TERMINAL Vela Quick App prototype

This is the first standalone-app route for Xiaomi Watch S4 41 mm (M2502W1 / O63). It is separate from the existing watchface.

## Why this route

The Vela JS Quick App framework packages apps as RPK files. The public development guide by oryonatan lists Watch S3/S4 at 466x466 and provides a build/deployment toolchain. The independent WGPro documentation explicitly lists Xiaomi Watch S4 41 mm as supported and describes RPK installation through AstroBox. These are stronger product-family signals than assuming the Watch S3 native ELF ABI matches O63.

This does not yet prove that every API or every RPK build works on every O63 firmware channel. The first target test is deliberately limited to a standalone screen and local touch feedback.

## Current prototype

- App package: `com.terminal.watch.terminal`
- Display name: `TERMINAL`
- Target layout: round 466x466 screen, Vela design width 233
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

- Vela JS Quick App development guide and CLI: https://github.com/oryonatan/xiaomi-band-development
- Real-device deployment notes for international Mi Fitness: https://github.com/oryonatan/xiaomi-band-development/blob/develop/docs/deployment-real-device.md
- WGPro supported-device list and RPK installation guide: https://wgpro.typheye.cn/docs/
- BandBBS S3/S4 resource category: https://www.bandbbs.cn/forums/236/
- O63 firmware archive: https://vacuum.mindsolo.net/en/models/miwear.watch.o63
