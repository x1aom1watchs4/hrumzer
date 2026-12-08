# TERMINAL WATCH OS: native-platform research

## Goal

Explore a native Xiaomi-watch implementation for the Xiaomi Watch S4 41 mm (466 x 466), using the Lua/LVGL watchface path as the entry point and investigating whether a native NuttX/LVGL application module can be supported on this exact device and firmware.

This is a research/porting branch. It does not claim that S4 41 mm native ELF loading, app registration, system reboot, or post-boot autostart have been proven.

## Findings from upstream projects

### Lua watchfaces

Upstream: https://github.com/m0tral/MiWatchLuaWatchfaces

The upstream README explicitly lists Mi Watch S4 among models for which Lua watchface examples are provided, and identifies the stack as NuttX + LVGL. EasyFace is named as the packer.

Relevant source examples inspected:
- `MiWatchS3/DigitalTime/app/lua/main.lua`: creates an LVGL root object and obtains display dimensions from `lvgl.HOR_RES()` / `lvgl.VER_RES()`.
- `RedmiWatch4/TouchEvents/app/lua/main.lua`: demonstrates LVGL touch event handling using `lvgl.EVENT.PRESSED`, `PRESSING`, `GESTURE`, and `RELEASED`, and reads the active input device coordinates.

Important qualification: the public sample tree inspected contains S3 and Redmi Watch 4 sample folders, but not a dedicated S4 41 mm sample folder. The README's model list is useful evidence of intended compatibility, not proof that every example or touch behavior works on every S4 41 mm firmware.

### Native NuttX/LVGL applications

Upstream: https://github.com/m0tral/MiWatchNativeApps

The README describes native applications as dynamically loaded relocatable ELF modules on NuttX + LVGL. It demonstrates application registration through Xiaomi's package manager and adding an app to the launcher.

The documented supported targets are:
- Xiaomi Watch S3 Global, firmware 2.6.0
- Mi Band 10 Pro variants

The README explicitly says the module is loaded manually using `insmod` and is lost after reboot. It describes automatic loading after boot as a possible future firmware modification, not a feature already delivered.

The inspected platform bindings contain Watch S3 and MB10 Pro targets, but no Watch S4 binding. Therefore the native-app source is a reference architecture only; it cannot safely be compiled for S4 by changing a model define.

### S4 face package status

A separate community project, https://github.com/hassan-xsf/band-face-pack, lists a Watch S4 package at 466 x 466 but labels it beta and says it has not been tested on a real watch. It also documents an Android/Gadgetbridge-based installation path and says the official Mi Fitness app cannot install those custom faces. This is not a validated installation path for this repository and does not establish support for the 41 mm variant.

## Architecture decision

Keep two layers separate:

1. **Lua/LVGL watchface experiment** — the most defensible first target because m0tral's watchface repository explicitly lists S4. Start with a visual-only face and progressively validate supported widgets, touch handling, time/battery data, and package/install compatibility on the exact watch.
2. **Native NuttX/LVGL terminal application** — a separate research track. Port only after identifying the exact S4 41 mm chipset, firmware build, ABI/toolchain, exported symbols, LVGL version, and package-manager structures. Do not reuse S3 or MB10 Pro firmware addresses on S4.

The existing Vela Wrist Web application remains untouched in this phase. Vela RPK and EasyFace face packages are different formats and build pipelines; do not pretend one artifact is the other.

## Reboot and startup requirements

No verified S4 41 mm public API for a real system reboot was found in the inspected source material. Do not call guessed APIs or shell commands from a watchface.

No verified supported mechanism for a third-party face to launch a native application after boot was found. The NativeApps README says manually loaded modules disappear after reboot. A persistent autostart would require a separately researched, device-specific supported mechanism; do not patch firmware or boot scripts as an assumed first step.

## Safe validation sequence

1. Confirm the exact model identifier and firmware version of the physical watch.
2. Build a minimal Lua/LVGL face using upstream syntax without system modifications.
3. Validate its package metadata and preview in the matching emulator/viewer, then verify installation compatibility for the exact S4 41 mm firmware.
4. Test display, time, battery, and touch independently before adding a START action.
5. Research native ELF compatibility only from exact S4 firmware evidence; no copied S3/MB10 Pro address tables.
6. Keep all experimental code isolated from the existing Wrist Web app and preserve a known-good rollback path.
7. Do not implement reboot or autostart until a documented, device-matched API and recovery path are established.

## References

- https://github.com/m0tral/MiWatchLuaWatchfaces
- https://github.com/m0tral/EasyFace
- https://github.com/m0tral/MiWatchNativeApps
- https://github.com/hassan-xsf/band-face-pack
- https://www.mi.com/global/support/faq/details/KA-608032/
