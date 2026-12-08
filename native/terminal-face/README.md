# TERMINAL WATCH OS — S4 41 mm Lua face prototype

This folder contains the first source-level UI prototype for the standard Xiaomi Watch S4 41 mm (not S4 Sport).

## Included

- Black terminal-style screen with green accents.
- Time display attempts to use Lua's standard `os.date`; if the runtime does not expose it, it displays `--:--`.
- Battery is explicitly marked unavailable rather than fabricated.
- START is a real LVGL clickable label. It only changes the on-screen status to confirm the touch event.

## Compatibility status

The upstream m0tral Lua watchface README lists S4 among supported Lua targets, and EasyFace lists S4 among Gen2 models. However, the public Lua examples do not include an S4-specific project file. The S3 sample's `DeviceType=11` and 336x480 dimensions are not copied here because they are not verified for S4 41 mm.

Sources:
- https://github.com/m0tral/MiWatchLuaWatchfaces
- https://github.com/m0tral/EasyFace
- https://github.com/m0tral/MiWatchEmulator

## Build/install status

**Source prototype only — not yet a verified installable watchface.**

Before creating an EasyFace project/package, confirm the S4 41 mm DeviceType, compiler profile, and exact 466x466 layout expectations from an S4-compatible project or device metadata. Do not guess these values.

## Safety and scope

START does not reboot the watch, execute shell commands, modify firmware, or launch another app. Reboot and post-boot autostart have no verified S4 41 mm API in this project. Existing main-branch Vela and Android files remain untouched.
