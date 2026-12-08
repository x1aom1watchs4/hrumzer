# TERMINAL WATCH OS — S4 41 mm Lua face prototype

This folder contains a source-level UI and data-binding prototype for the standard Xiaomi Watch S4 41 mm (model family M2502W1; not S4 Sport).

## Included

- Black terminal-style LVGL screen with green accents.
- Real time, date (day/month), and battery subscriptions through the documented `dataman.subscribe(key, object, callback)` interface.
- Q24.8 values are decoded by dividing by 256; the documented invalid sentinel is treated as unavailable.
- The START label handles an LVGL click and reports the touch event. It does not reboot or launch an app.
- If the dataman module or individual keys are unavailable, the UI leaves values as placeholders rather than fabricating data.

## Data keys used

- `timeHour`
- `timeMinute`
- `dateDay`
- `dateMonth`
- `systemStatusBattery`

The community API documentation lists these keys and marks Xiaomi Watch S4 41 mm as supported for the dataman module. Actual delivery of each key still needs to be tested on the physical watch and exact firmware.

## Compatibility status

The upstream m0tral Lua watchface README lists S4 among supported Lua targets, and EasyFace lists S4 among Gen2 models. However, the public Lua examples do not include an S4 41 mm-specific project file. The S3 sample's `DeviceType=11` and 336x480 dimensions are not copied here because they are not verified for S4 41 mm.

Sources:
- https://github.com/m0tral/MiWatchLuaWatchfaces
- https://github.com/m0tral/EasyFace
- https://docs.b4qaq.cn/docs/vela/LUA/capabilities/dataman/
- https://docs.b4qaq.cn/docs/vela/LUA/guides/miwear-native/

## Build/install status

**Source prototype only — not yet a verified installable watchface.**

Before creating an EasyFace project/package, confirm the S4 41 mm DeviceType, compiler profile, and exact 466x466 layout expectations from an S4 41 mm project or physical device metadata. Do not guess these values.

EasyFace currently documents S4 as a Gen2 target. Its emulator README describes an S3-sized emulator as compatible with S1/S2/S4, which is useful for an initial visual syntax check but does not prove S4 41 mm firmware compatibility.

## Safety and scope

START does not reboot the watch, execute shell commands, modify firmware, or launch another app. Reboot and post-boot autostart have no verified S4 41 mm API in this project. Existing main-branch Vela and Android files remain untouched.
