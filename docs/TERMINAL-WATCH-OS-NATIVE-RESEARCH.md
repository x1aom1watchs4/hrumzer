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

### Exact S4 41 mm profile and face format

A newer community device database was inspected: https://github.com/sohamashodiya/miband-dev

It distinguishes:
- `watchs4`: Xiaomi Watch S4 47 mm / S4 Sport, 466 x 466, face DeviceType 462.
- `watchs4-41`: Xiaomi Watch S4 41 mm, also 466 x 466, but its face DeviceType is explicitly **unknown**.

The dedicated `watchs4-41/device.json` marks the profile `verified: false`, the face status `experimental`, and `device_type: null`. It says the 41 mm screen specification is based on Xiaomi's product specs and AstroBox device listings, but has not yet been checked on a physical device. Therefore, do **not** copy DeviceType 462 from the 47 mm S4 into this project.

AstroBox's current `devices_v2.json` maps the exact product code `M2502W1` to device id `xmws441`, name Xiaomi Watch S4 41mm, chip family `bes`, and `fetch: true`. Its older `devices.json5` maps the same product code to the legacy codename `o62`. This is useful evidence for identifying the device in the Vela/AstroBox ecosystem, but it is **not** a watch-face DeviceType and must not be substituted for the unknown face identifier.

The same database notes that its face packer produces experimental packages for devices other than its specifically verified targets until a first calibration face (F1) has been installed and photographed on the actual device. Its face-calibration kit supports 466 x 466 round layouts, but explicitly treats unphotographed models as experimental.

A separate community project, https://github.com/hassan-xsf/band-face-pack, also lists a Watch S4 package at 466 x 466 as beta and says it has not been tested on a real watch. It uses DeviceType 462 for its generic `watchs4` target; that does not establish that the 41 mm variant accepts it.

### Native NuttX/LVGL applications

Upstream: https://github.com/m0tral/MiWatchNativeApps

The README describes native applications as dynamically loaded relocatable ELF modules on NuttX + LVGL. It demonstrates application registration through Xiaomi's package manager and adding an app to the launcher.

The documented supported targets are:
- Xiaomi Watch S3 Global, firmware 2.6.0
- Mi Band 10 Pro variants

The README explicitly says the module is loaded manually using `insmod` and is lost after reboot. It describes automatic loading after boot as a possible future firmware modification, not a feature already delivered.

The inspected platform bindings contain Watch S3 and MB10 Pro targets, but no Watch S4 binding. Therefore the native-app source is a reference architecture only; it cannot safely be compiled for S4 by changing a model define.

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
- https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/data/KNOWN_DEVICES.md
- https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/data/profiles/watchs4-41/device.json
- https://github.com/AstralSightStudios/AstroBox-Repo/blob/main/devices_v2.json
- https://github.com/AstralSightStudios/AstroBox-Repo/blob/main/devices.json5
- https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/tools/face-calib/README.md
- https://www.mi.com/global/support/faq/details/KA-608032/


## Newly verified Lua data-binding interface

A community Vela API reference was inspected at https://docs.b4qaq.cn/docs/vela/LUA/capabilities/dataman/ and https://docs.b4qaq.cn/docs/vela/LUA/guides/miwear-native/.

The documented host-injected modules include `dataman` and `topic`; the module availability table explicitly marks `dataman` and `topic` available on Xiaomi Watch S4 41 mm. The dataman API is:

```lua
local dataman = require("dataman")
local token = dataman.subscribe("timeHour", labelObject, function(obj, value)
    local hour = value // 256
    obj:set { text = tostring(hour) }
end)
```

The callback receives `(object, value)`. Most numeric values use Q24.8 fixed-point encoding and must be divided by 256; `2147483647` is documented as an invalid sentinel. The primary known-key table includes `timeHour`, `timeMinute`, `dateDay`, `dateMonth`, and `systemStatusBattery`. The expanded community key list includes `dateYear`, but that year key is supplemental rather than part of the primary confirmed-key table, so the first prototype deliberately uses only day/month.

A source-only implementation was added to `native/terminal-face/app/lua/main.lua`: it subscribes to hour, minute, day, month, and battery; leaves placeholders if a key does not produce valid data; and retains subscription tokens. This code has **not** been run on the physical watch or compiled into an installable face. The API documentation is community-maintained, so physical verification remains required.

### Updated EasyFace/emulator finding

The current EasyFace repository README lists Watch S4 among Gen2 models that require replacing compiler files from a release archive. The official GitHub Releases API confirms v4.51 is a published release (published 2026-11-24), with the Gen2 compiler archive attached. Its release notes mention Redmi Watch 6 improvements and generic fixes, not a new S4 41 mm profile or DeviceType. The release confirms the current compiler package exists, but does not resolve 41 mm-specific metadata. The MiWatchEmulator README says its S3 environment is compatible with S1/S2/S4, but that is not proof of exact 41 mm firmware behavior.

References:
- https://docs.b4qaq.cn/docs/vela/LUA/capabilities/dataman/
- https://docs.b4qaq.cn/docs/vela/LUA/guides/miwear-native/
- https://github.com/m0tral/EasyFace/releases
- https://github.com/m0tral/MiWatchEmulator


## Dataman API verification and prototype correction

The detailed dataman page was opened and checked directly: https://docs.b4qaq.cn/docs/vela/LUA/capabilities/dataman/ . It documents:
- `dataman.subscribe(key, obj, callback)` with callback signature `function(obj, value)`.
- Q24.8 numeric values: decode with integer division by 256.
- `2147483647` as the invalid-value sentinel.
- Primary key list includes `timeHour`, `timeMinute`, `dateDay`, `dateMonth`, and `systemStatusBattery`.
- `dataman.pause(token)` and `dataman.resume(token)` are available, but page lifecycle hook names were not established for this Lua face entrypoint; this prototype does not invent lifecycle hooks.

The module guide separately marks `dataman` available on Xiaomi Watch S4 41 mm: https://docs.b4qaq.cn/docs/vela/LUA/guides/miwear-native/ .

The Lua prototype was corrected so each key is subscribed against its corresponding LVGL label. It now distinguishes successful subscription registration from actual valid data delivery: the status line counts distinct keys that have invoked a callback with a valid value. It reports API registration errors rather than displaying a misleading generic "SUBSCRIBED" state.

### EasyFace release evidence

The official GitHub Releases API now confirms v4.51 as a published release dated 2026-11-24, with `EasyFace_Gen2_CompilerV451.zip` attached. The release notes list Redmi Watch 6 improvements and generic fixes; they do not announce a new S4 41 mm profile. The release history's v4.18 notes say S4 support was added as a draft at that time. The README lists Watch S4 among Gen2 targets, but neither source distinguishes 41 mm from 47 mm. This confirms the Gen2 packaging path only, not the 41 mm DeviceType.

The EasyFace README lists Watch S4 in the group requiring Gen2 compiler files, but it does not distinguish 41 mm from 47 mm. This confirms the generation-level packaging path only, not the 41 mm DeviceType.

References:
- https://docs.b4qaq.cn/docs/vela/LUA/capabilities/dataman/
- https://docs.b4qaq.cn/docs/vela/LUA/guides/miwear-native/
- https://github.com/m0tral/EasyFace/releases
- https://github.com/m0tral/EasyFace

 
## Lua project-template investigation

The community LuaDevTemplate provides a useful Vela/AIoT IDE workflow and a project skeleton with:
- `watchface/fprj/<project>.fprj`
- `watchface/fprj/app/lua/main.lua`
- `watchface.config.json`
- a `.face` output under `bin/`

Its sample `.fprj` uses `DeviceType="362"` with a 466×466 Lua widget. This is generic template metadata and is **not** evidence that 362 is the S4 41 mm DeviceType. The template's sample watchface ID is also not to be reused; its README says to generate a fresh ID with its task. Because the S4 41 mm profile still reports `device_type: null`, no guessed .fprj was added to this branch.

Template source: https://github.com/FangAiden/LuaDevTemplate

A branch-scoped Lua 5.4 syntax workflow was added at `.github/workflows/terminal-lua-check.yml`. It performs syntax parsing and checks the expected dataman keys; it cannot validate LVGL runtime behavior or generate an installable S4 face. The workflow has now completed successfully on commit `2afd967c3d6b6fd25a4d30bb4158df384267049a` (run 48171404514). This confirms Lua 5.4 syntax parsing and the configured source checks only; it does not validate LVGL runtime behavior or generate an installable S4 face.

The manual validation sequence is documented in [TERMINAL-WATCH-OS-TEST-PLAN.md](TERMINAL-WATCH-OS-TEST-PLAN.md).


## Verification update — 2026-12-09

### Official EasyFace release check

The official GitHub Releases API confirms that EasyFace v4.51 is published (2026-11-24) and includes the asset `EasyFace_Gen2_CompilerV451.zip`. Its release notes mention Redmi Watch 6 improvements and generic fixes, not a new S4 41 mm target. The EasyFace README lists S4 in the Gen2 family, and the release history says S4 support was initially added as a draft in v4.18. Neither establishes the 41 mm face DeviceType.

Official release: https://github.com/m0tral/EasyFace/releases/tag/v4.51

### Exact 41 mm profile re-check

The current `watchs4-41` directory in miband-dev contains only `device.json`. Its current contents still set `verified: false`, `face.device_type: null`, and `face.status: experimental`; there is no separate calibration result in that directory. The profile explicitly says its screen dimensions are sourced from product specifications and AstroBox, and that the face identifier remains unknown. No DeviceType has been inferred or copied from the 47 mm model.

Profile: https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/data/profiles/watchs4-41/device.json

### Repository CI status

The branch-scoped Lua syntax workflow passed on commit `2afd967c3d6b6fd25a4d30bb4158df384267049a` (run 48171404514). This is a source syntax/check result, not a watch emulator test, .face build, or physical installation result.

Run: https://github.com/x1aom1watchs4/hrumzer/actions/runs/48171404514


## Global 41 mm target confirmation and revised calibration route

The user confirmed the physical watch is the **Global** Xiaomi Watch S4 41 mm, and reports firmware **3.2.76**. Treat that firmware string as user-reported and incomplete until the full About-device build string is recorded; do not infer ABI or face compatibility from the short version alone.

The maker's Global product page identifies the 41 mm display as 466 × 466, 1.32 inches, 352 PPI:
https://www.mi.com/global/product/xiaomi-watch-s4-41mm/

AstroBox's current `devices_v2.json` maps model code `M2502W1` to `xmws441`, name Xiaomi Watch S4 41mm, chip family `bes`, `fetch: true`. This is a useful exact model-family match for the Global 41 mm target. It does not expose a watch-face DeviceType or prove firmware-specific face compatibility:
https://github.com/AstralSightStudios/AstroBox-Repo/blob/main/devices_v2.json

### Important correction: DeviceType is not necessarily a blocker for a calibration binary

The `miband-dev` face-calibration kit provides a separate experimental route for non-Band10 canvases:
https://github.com/sohamashodiya/miband-dev/tree/main/plugins/miband-dev/tools/face-calib

Its `pack.mts` calls the toolkit's native packer, but its source comments explain that the packed binary has no resolution or device field; the `wfDef.json` `deviceType` value is not serialized into the binary. The kit therefore marks non-verified devices experimental and requires F1 to be installed and photographed on the actual device. Its documentation explicitly says round 466 px S3/S4/S5 layouts are supported by the calibration layout, but not yet verified on every round device.

For `watchs4-41`, the spec has `builder: pack.mts`, `id_digit: null`, and `device_type: null`. The kit's `new-device.mjs watchs4-41` onboarding step assigns a unique face-ID digit; it does not discover the unknown DeviceType. This creates a possible first-test path without inventing a DeviceType:
1. Generate only the F1 geometry calibration face for the 41 mm spec.
2. Pack it with the calibration kit's `pack.mts` path into its experimental binary.
3. Attempt only the normal, reversible custom-face installation path; if rejected, stop.
4. Photograph the installed F1 face and compare the rulers/barcode/round boundary. Do not proceed to the full Lua terminal face until F1 is accepted and measured.

This is a calibration binary (.bin) from a community packer, not an EasyFace .face package and not proof of full S4 Global support. It may still be rejected by the watch. No firmware patch, shell command, or privileged system change is part of this route.

The official Xiaomi 41 mm FAQ says standard watchface widgets are currently decorative/non-interactive. That does not disprove Lua event callbacks, but it means the START touch path remains an unverified Lua-layer capability and must be tested separately:
https://www.mi.com/global/support/faq/details/KA-608032/

### EasyFace official release status

The official GitHub Releases API confirms EasyFace v4.51 is published (2026-11-24) and includes `EasyFace_Gen2_CompilerV451.zip`. Its notes list Redmi Watch 6 improvements and generic fixes, not a 41 mm-specific profile. The EasyFace README lists Watch S4 as a Gen2 model, but does not distinguish 41 mm from 47 mm:
https://github.com/m0tral/EasyFace/releases/tag/v4.51
https://github.com/m0tral/EasyFace


## F1 calibration packer source audit (2026-12-09)

The upstream calibration kit was inspected beyond its README. In pack.mts, the generated wfDef.json contains the literal deviceType: 'xiaomi_band_10', but the same source comments that the native packed binary does not serialize the resolution or wfDef.deviceType; it uses fixed device flags. Treat that field as a toolkit placeholder, not a model mapping. This does not establish S4 compatibility: the upstream README explicitly says non-verified devices remain experimental until F1 is installed and photographed on the physical watch.

The S4 41 mm spec still has face.id_digit: null. The upstream onboarding flow is tools/vela-calib/new-device.mjs watchs4-41; this assigns the unique face-ID digit before gen.py / build.sh. The kit is intended to be copied into a writable workspace before generation/build. Our repository has not run that onboarding/build flow and contains no generated F1 .bin artifact.

Decision: keep F1 as a one-face, reversible experiment only. Do not claim a supported S4 Global profile, do not hand-edit the ID digit, and do not install if the standard custom-face manager rejects the package. A successful build alone is not a compatibility result.

Source audit:
- https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/tools/face-calib/pack.mts
- https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/tools/face-calib/README.md
- https://github.com/sohamashodiya/miband-dev/blob/main/plugins/miband-dev/data/profiles/watchs4-41/device.json


## Owner-provided firmware screen (2026-12-09)

The owner supplied a photo of the watch's Settings > Information screen. It visibly reports operating system Xiaomi HyperOS and system version 3.2.76. The owner separately confirmed the watch region is Global and the target model is Xiaomi Watch S4 41 mm. The photo does not show a complete firmware build identifier; the serial-number area is cropped and is not needed. Record firmware.version as 3.2.76 for the owner's device, but do not infer an internal build/ABI mapping from this short version string.

## Onboarding detail

The upstream new-device.mjs source was inspected. When run against the existing shipped watchs4-41 spec, it detects face.id_digit=null and automatically assigns the next free digit (3-8) in the workspace spec. Therefore the user does not need to guess or manually edit the digit. It also generates calibration kit layouts/pages; generated files are written to the workspace copy, not the plugin's read-only copy. The kit copy must be writable and its shipped defaults must be available under tools/plugin-defaults.

Upstream script inspected at pinned repository revision 4dfb09e5b99180f2d7dc6e870ed5da2c884db758:
- https://github.com/sohamashodiya/miband-dev/blob/4dfb09e5b99180f2d7dc6e870ed5da2c884db758/plugins/miband-dev/tools/vela-calib/new-device.mjs
- https://github.com/sohamashodiya/miband-dev/blob/4dfb09e5b99180f2d7dc6e870ed5da2c884db758/plugins/miband-dev/skills/new-project/copy-kit.sh
- https://github.com/sohamashodiya/miband-dev/blob/4dfb09e5b99180f2d7dc6e870ed5da2c884db758/plugins/miband-dev/skills/new-project/setup-toolkit.sh
