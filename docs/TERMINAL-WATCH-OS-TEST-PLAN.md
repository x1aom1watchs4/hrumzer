# TERMINAL WATCH OS — validation plan for Xiaomi Watch S4 41 mm

## Current artifact

- Source: `native/terminal-face/app/lua/main.lua`
- Target: standard Xiaomi Watch S4 41 mm, 466×466, model family M2502W1
- UI: terminal-style LVGL screen with START touch feedback
- Data: `dataman` subscriptions for timeHour, timeMinute, dateDay, dateMonth, systemStatusBattery
- Status line: counts distinct keys that actually deliver a valid callback value; it does not count subscription registration as proof of data availability

## Confirmed documentation

The Vela Lua dataman API reference documents `dataman.subscribe(key, obj, callback)`, callback arguments `(obj, value)`, Q24.8 decoding by `value // 256`, invalid sentinel `2147483647`, and the five data keys used by this prototype:
https://github.com/FangAiden/Vela_Application_Documentation/blob/main/docs-lua/dataman/overview.md

The vendor-module guide explicitly lists dataman as available on Xiaomi Watch S4 41 mm:
https://docs.b4qaq.cn/docs/vela/LUA/guides/miwear-native/

These are documentation-level claims, not a physical-device test of firmware 3.2.76.

## Automated check

The branch contains `.github/workflows/terminal-lua-check.yml`. It installs Lua 5.4 and runs `luac5.4 -p` on the source, then checks that the expected dataman keys and subscription call remain present.

This workflow passed on commit `2afd967c3d6b6fd25a4d30bb4158df384267049a` (run 48171404514). It validates Lua syntax and configured source checks only. It does not emulate LVGL, validate Xiaomi's injected modules, compile a .face package, or prove S4 41 mm installability. Run: https://github.com/x1aom1watchs4/hrumzer/actions/runs/48171404514

## Emulator validation

Use the LuaDevTemplate workflow as a reference for the AIoT IDE development loop:
https://github.com/FangAiden/LuaDevTemplate

Its project file contains `DeviceType="362"` and 466×466 layout. That value is template metadata, not verified evidence for S4 41 mm. Do not copy it into this project. The template's config also includes a sample watchface ID; generate a new ID with the template task rather than reusing it.

Before any build, identify the exact 41 mm DeviceType from a known-good 41 mm project or physical watch metadata. The miband-dev `watchs4-41` profile currently has `device_type: null`, so this remains unresolved:
https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/data/profiles/watchs4-41/device.json

## Physical watch test checklist

Only after a package has a verified 41 mm profile and has been built successfully:

1. Install through the normal, reversible watchface installation path; keep the existing face available as rollback.
2. Confirm the face renders on the round 466×466 screen without clipped labels.
3. Confirm time changes at the minute boundary.
4. Confirm date day/month matches the watch's system date.
5. Compare battery percentage with the system battery indicator.
6. Tap START and confirm the status line reports touch. No reboot is expected from this prototype.
7. Record which of the five keys delivered data and the exact firmware/build string.

## Explicit non-goals until separately proven

- No reboot call.
- No shell execution or privileged commands.
- No native ELF module loading.
- No persistent autostart after reboot.
- No phone companion or Android bridge.
- No guessed DeviceType, copied 47 mm profile, or firmware patching.

## Exit criteria for the next milestone

The first milestone is complete only when the Lua source passes the syntax workflow, an S4 41 mm-specific package profile is identified from reliable evidence, and the face is physically installed and tested on the exact watch.


## Latest profile/release check (2026-12-09)

- Official EasyFace v4.51 is published and has a Gen2 compiler archive, but its release notes do not identify a 41 mm-specific face target: https://github.com/m0tral/EasyFace/releases/tag/v4.51
- The current `watchs4-41/device.json` still marks the profile unverified, the face experimental, and `device_type: null`: https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/data/profiles/watchs4-41/device.json
- The profile directory currently contains only `device.json`; no calibrated DeviceType or physical F1 result is available there.
- Do not produce or install a guessed .face package. The missing 41 mm DeviceType remains the build blocker.


## Global S4 41 mm — next hardware-validation path

Target confirmed by user: Global Xiaomi Watch S4 41 mm; firmware reported as 3.2.76 (full build string not yet recorded). AstroBox maps model code M2502W1 to `xmws441` on the BES chip family. Xiaomi's Global product page confirms 466 × 466, 1.32-inch, 352 PPI:
- https://github.com/AstralSightStudios/AstroBox-Repo/blob/main/devices_v2.json
- https://www.mi.com/global/product/xiaomi-watch-s4-41mm/

### F1 calibration can be tested without guessing DeviceType

The miband-dev profile for `watchs4-41` specifies `builder: pack.mts`, with unknown DeviceType and unassigned face-ID digit. Its onboarding script assigns the unique ID digit. The calibration kit's `pack.mts` source says the packed binary contains no resolution/device field, so it can produce an experimental round-screen F1 even while DeviceType is unknown. This does **not** make it verified: the kit explicitly requires F1 to be installed and photographed on the exact watch.

Upstream kit and instructions:
https://github.com/sohamashodiya/miband-dev/tree/main/plugins/miband-dev/tools/face-calib

Safe order:
1. Generate F1 only for `watchs4-41` and assign its face-ID digit using the kit's onboarding script.
2. Build the experimental calibration binary using `pack.mts`.
3. Attempt one normal/reversible custom-face install. If the watch rejects it, stop; do not try other model IDs or alter firmware.
4. If it displays, photograph F1 straight-on with the ruler and barcode fully visible. Use that result to validate the 466 px round geometry.
5. Only after F1 is accepted should we build and test Lua-layer calibration (F6), then adapt the terminal UI.

This artifact is a community calibration `.bin`, not an EasyFace `.face` file and not the final OS. Runtime remains on-watch; a temporary install/validation path may involve an external face manager.

### Remaining checks

- Record the complete Global firmware/build string from About device; the short user-reported `3.2.76` is not enough to identify ABI or native module compatibility.
- Verify F1 installation and geometry on the physical 41 mm watch.
- Verify Lua execution, dataman delivery, and touch callbacks independently.
- No reboot, native ELF, or post-boot autostart until a documented S4 Global API and recovery path are established.


## Correction: what the F1 packer does and does not prove (2026-12-09)

A source inspection of upstream `pack.mts` found an important distinction:

- It creates a `wfDef.json` with `deviceType: 'xiaomi_band_10'` as a toolkit-internal placeholder.
- Its own source comment states that the packed binary does not serialize the resolution or device type from `wfDef`; the packer uses fixed device flags (`0x800`). Therefore this placeholder is not evidence that the S4 is being identified as a Band 10, and it is not an S4 DeviceType.
- The upstream calibration README still classifies every non-verified target as experimental and requires installing F1 alone and photographing it on the actual device. A successful build is not proof of acceptance or correct rendering.
- The `watchs4-41` profile has `face.id_digit: null`; the kit requires onboarding with `tools/vela-calib/new-device.mjs watchs4-41` to assign a unique digit before generation. The kit is designed to be copied into a writable workspace; its source checkout is read-only in the plugin workflow.

Accordingly, the F1 route is a *controlled experimental test*, not a confirmed Global S4 installation path. Do not manually edit the ID digit, substitute the 47 mm profile, or change firmware. Build F1 only from the onboarded `watchs4-41` spec, attempt one normal install, and stop if rejected. No F1 binary has been built or tested by this repository yet.

Upstream source inspected:
- https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/tools/face-calib/pack.mts
- https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/tools/face-calib/README.md
- https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/data/profiles/watchs4-41/device.json


## Owner device configuration confirmed (2026-12-09)

- Region: Global (owner-confirmed).
- Model: Xiaomi Watch S4 41 mm.
- Settings screen: Xiaomi HyperOS, system version 3.2.76 (photo-confirmed).
- Full firmware build / native ABI: not visible in the supplied screen; do not infer it from 3.2.76.
- Serial number: not required; do not request it.

Onboarding uses the upstream new-device.mjs command with the existing watchs4-41 spec. It assigns the next available face ID digit automatically; no manual digit selection is needed. The generated calibration pages and F1 binary still need a writable workspace copy of the upstream kits and the pinned band10-toolkit dependency. No installable artifact has been produced or tested on the physical watch yet.


CI note (2026-12-09): First executed F1 workflow run reached dependency/toolchain setup and failed because git apply resolved the patch path relative to the nested toolkit repository. Workflow corrected to use GITHUB_WORKSPACE absolute path; awaiting a run against the corrected commit. No F1 package produced yet.


## F1 CI build completed (2026-12-09)

- Workflow run: https://github.com/x1aom1watchs4/hrumzer/actions/runs/48173765640
- Result: success; all steps completed including onboarding, face generation, F1 packaging, and artifact upload.
- Generated file: calib-watchs4-41-f1-geometry.bin
- Compiler log: 466x466, 15.6 KiB, 1 element.
- Generated profile: watchs4-41; generator reports 8 experimental faces and 10 pages, IDs 830000101 through 830000108.
- Artifact: terminal-watch-os-s4-41-global-f1-experimental (ID 16224340525), expires 2026-12-22; ZIP SHA-256 2d7cdb9deeedd8c95795f3345f82eeed837f14bec7452c0b9d0c06eb0b8dbf39.
- The owner supplied a photograph showing the F1 Geometry calibration face displayed on the physical watch. This is evidence that this test face was accepted/displayed, but not that geometry is calibrated or that other face types/Lua work.
- Next calibration procedure per upstream kit: capture the F1 screen; then continue through the remaining calibration faces in batches, photograph them, and run measure_face.py for watchs4-41. Only after measurements and documentation should the profile be marked verified.
- No system firmware changes were made. Do not treat F1 as the final TERMINAL face.


## Generic EasyFace S4 port audit (2026-12-09)

A second public Lua watchface project, `hassan-xsf/band-face-pack`, contains a Windows EasyFace build script and a generic `watchs4` port for 466×466 round screens. Its README explicitly labels the S4 port Beta and says it has not been tried on that watch. Its `port/port.py` maps generic `watchs4` to DeviceType 462. This does not distinguish S4 41 mm (O63) from the larger S4 model and is not evidence that 462 works on M2502W1. Do not copy it into the 41 mm profile or install the generic package as if verified.

Sources:
- https://github.com/hassan-xsf/band-face-pack#which-watches
- https://github.com/hassan-xsf/band-face-pack/blob/main/port/port.py
- https://github.com/hassan-xsf/band-face-pack/blob/main/src/wf_lua_stride/module.fprj
- https://github.com/m0tral/EasyFace/releases/tag/v4.51

The EasyFace v4.51 release contains a Gen2 compiler archive, but release notes do not mention O63/41 mm. The compiler release does not resolve the missing device profile. Full audit: [TERMINAL-S4-41-EASYFACE-PORT-AUDIT.md](TERMINAL-S4-41-EASYFACE-PORT-AUDIT.md).

Decision: keep `watchs4-41.face.device_type` unresolved. TERMINAL Lua source remains syntax-checked; the old F6 artifact is calibration-only and does not contain the latest polished UI. No generic 462 package is being generated for this target.


- 2026-12-09: F6 experimental packaging now injects `native/terminal-face/app/lua/main.lua` into the generated F6 project, removes the calibration overlay widgets, and builds a minimal black face preview with a prominent START control. This remains an experimental S4 41 mm package; START is touch-test only and no reboot/app launch is implemented.
