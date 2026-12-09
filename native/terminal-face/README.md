# TERMINAL WATCH OS — S4 41 mm Lua face prototype

This folder contains a source-level UI and data-binding prototype for the standard Xiaomi Watch S4 41 mm (model family M2502W1; not S4 Sport).

## Included

- Black terminal-style LVGL screen with green accents.
- Time, date (day/month), and battery subscriptions through `dataman.subscribe(key, object, callback)`.
- Each subscription is bound to its own LVGL label, matching the documented API.
- Q24.8 values are decoded by dividing by 256; the documented invalid sentinel is treated as unavailable.
- The status line counts distinct keys that have actually delivered valid data. A successful subscribe call alone is not treated as proof that a data source works.
- START handles an LVGL click and reports the touch event. It does not reboot or launch an app.
- If the dataman module, a key, or a data value is unavailable, the UI leaves that value as a placeholder rather than fabricating data.

## Data keys used

- `timeHour`
- `timeMinute`
- `dateDay`
- `dateMonth`
- `systemStatusBattery`

The community API documentation lists these keys and marks Xiaomi Watch S4 41 mm as supported for the dataman module. The key list and Q24.8 encoding are documented, but actual delivery still needs testing on the physical watch and exact firmware.

## Compatibility status

The upstream m0tral Lua watchface README lists S4 among supported Lua targets, and EasyFace lists S4 among Gen2 models. However, the public Lua examples do not include an S4 41 mm-specific project file. The S3 sample's `DeviceType=11` and 336x480 dimensions are not copied here because they are not verified for S4 41 mm.

Sources:
- https://github.com/m0tral/MiWatchLuaWatchfaces
- https://github.com/m0tral/EasyFace
- https://docs.b4qaq.cn/docs/vela/LUA/capabilities/dataman/
- https://docs.b4qaq.cn/docs/vela/LUA/guides/miwear-native/

## Build/install status

**Source prototype only — not yet a verified installable watchface.**

EasyFace's official release page currently shows v4.23, while the repository's latest metadata may indicate newer activity; verify the release archive and Gen2 compiler files before installing. The EasyFace README lists Watch S4 as a Gen2 target. That does not establish a correct S4 41 mm DeviceType or guarantee compatibility with firmware 3.2.76.

Before creating an installable package, confirm the S4 41 mm DeviceType and compiler profile from an S4 41 mm project or physical device metadata. Do not guess these values.

## Safety and scope

START does not reboot the watch, execute shell commands, modify firmware, or launch another app. Reboot and post-boot autostart have no verified S4 41 mm API in this project. Existing main-branch Vela and Android files remain untouched.

## Validation plan

See [the S4 41 mm validation plan](../../docs/TERMINAL-WATCH-OS-TEST-PLAN.md). A branch-scoped GitHub Actions workflow was added at `.github/workflows/terminal-lua-check.yml` to parse the source with Lua 5.4 and check the documented data keys. This is a syntax/static check only; it is not a watchface build or a physical-device test.


## Visual refresh (2026-12-09)

The circular 466x466 layout has been refined: compact terminal header, large centered clock, date row, power label and battery bar, outlined START touch target, and a small data-status footer. Palette uses near-black, restrained green accents, and soft green-white text. The battery fill is driven by the live dataman value and clamped to 0-100. Missing data remains visibly unavailable rather than fabricated.

The START control still only confirms that the LVGL click event arrived; it does not launch a terminal app or reboot the watch. This is a source/UI refinement, not a verified installable S4 41 mm face. Lua syntax CI and an actual device package/runtime test are still required.
