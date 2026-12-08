# TERMINAL WATCH OS — S4 41 mm prototype

Target: standard Xiaomi Watch S4 41 mm (not S4 Sport), reported software version 3.2.76.

## Scope of this first prototype

- Black terminal-style face, green monospace-like accents.
- Clock and date.
- Battery/status area only when a documented on-watch data source is confirmed.
- Large START touch target.
- No phone companion, Android bridge, or XMS dependency.

## Upstream format findings

- m0tral's Lua watchface repository lists Mi Watch S4 and S4 Sport among Lua targets: https://github.com/m0tral/MiWatchLuaWatchfaces
- The public repository currently has examples for MiWatchS3 and RedmiWatch4, but no S4-specific sample directory.
- Its S3 sample uses a 336x480 project and DeviceType=11. Those values must NOT be copied to the 466x466 S4.
- The Redmi Watch 4 touch sample demonstrates LVGL input events, but that is not proof of identical event behavior on S4 41 mm.
- EasyFace's README explicitly includes Watch S4 in its newer-model support list and says to replace compiler files with the release archive: https://github.com/m0tral/EasyFace

## Current blockers (do not guess)

1. Exact S4 41 mm EasyFace DeviceType and project dimensions need to be confirmed from an S4-native project/package.
2. Actual S4 41 mm Lua runtime/API compatibility needs a harmless test on-device.
3. START can initially be a UI/touch test only. It must not pretend to reboot.
4. No verified S4 41 mm API for rebooting the watch or launching an app after boot has been found.
5. Native ELF app support in other m0tral projects does not establish an S4 41 mm ABI or persistent autostart.

## Acceptance checks

- Project opens and compiles in the S4-compatible EasyFace compiler.
- Face installs using a documented, reversible method.
- Clock renders correctly at 466x466.
- Touch on START is detected on the actual S4 41 mm.
- Device values are real, or visibly marked unavailable; never fabricated.
- No system modification, firmware patch, boot script, or unverified binary is used.

## Next implementation step

Obtain an S4 41 mm stock/custom face project (or its non-sensitive metadata) to establish the correct DeviceType and dimensions. Then create the first installable Lua face and test touch behavior before adding terminal functions.
