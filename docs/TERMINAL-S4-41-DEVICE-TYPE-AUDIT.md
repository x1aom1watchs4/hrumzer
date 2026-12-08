# TERMINAL WATCH OS — S4 41 mm Lua DeviceType audit

Date: 2026-12-09

Target device:
- Model family: Xiaomi Watch S4 41 mm
- Model code: M2502W1
- Canonical Xiaomi wearable product code: `miwear.watch.o63`
- Canonical codename: `o63`
- AstroBox V2 catalog ID: `xmws441`
- Region: Global
- User-reported firmware: HyperOS 3.2.76
- Display: 466 × 466, round

## Result

**The Lua watchface `DeviceType` for M2502W1 / O63 / S4 41 mm is not confirmed. Do not assign a numeric value yet.**

The current experimental face profile deliberately records `face.device_type: null`. It also records `verified: false` and `face.status: experimental`.

Source: [miband-dev S4 41 mm device profile](https://github.com/sohamashodiya/miband-dev/blob/4dfb09e5b99180f2d7dc6e870ed5da2c884db758/plugins/miband-dev/data/profiles/watchs4-41/device.json).

## Evidence checked

1. The miband-dev profile distinguishes `watchs4-41` from `watchs4` (47 mm / S4 Sport). The 41 mm profile has a 466 × 466 canvas but explicitly leaves `face.device_type` null. The generic 47 mm profile must not be used as a substitute.
2. [MobileModels' Xiaomi wearables table](https://github.com/KHwang9883/MobileModels/blob/master/brands/xiaomi-wear.md) maps M2502W1 to O63 / Xiaomi Watch S4 41mm.
3. [OronBox's Xiaomi device catalog](https://github.com/OronCanopy/OronBox/blob/main/lib/src/device/xiaomi/xiaomi_device_catalog.dart) lists model M2502W1, product `miwear.watch.o63`, ID `xmws441`, and codename `o63`. The older AstroBox legacy table aliases M2502W1 to `o62`; its newer V2 table uses `xmws441`. These are device-catalog identifiers, not a Lua watchface `DeviceType`.
4. The [public firmware archive device map](https://github.com/hrk666666/firmware-archives-public/blob/main/docs/devices-map.json) maps M2502W1 and `miwear.watch.o63` to O63. Its [firmware data](https://github.com/hrk666666/firmware-archives-public/blob/main/docs/data.json) contains an O63 package `miwear.watch.o63_v3.100.032_full_0d9cb699.bin`, with release notes welcoming the user to “Xiaomi Watch S4 41mm”. This archive entry does not prove that v3.100.032 is the owner's Global firmware or corresponds to the reported HyperOS 3.2.76.
5. m0tral's MiWatchLuaWatchfaces repository lists S4 among supported Lua watchface targets, but its public sample folders include S3 and Redmi Watch 4 examples; the S3 sample's `DeviceType="11"` is not an S4 value.
6. FangAiden's LuaDevTemplate has a 466 × 466 `.fprj` example with `DeviceType="362"`. It is a generic development template and does not identify that number as S4 41 mm. Screen dimensions alone are insufficient to establish model compatibility.
7. EasyFace's README lists Watch S4 in the newer-model family requiring files from the Gen2 release archive. It does not publish a 41 mm-specific `DeviceType` mapping.

See also: [O63 model and firmware identity audit](TERMINAL-S4-41-O63-FIRMWARE-AUDIT.md).

## Build pipeline finding

The current workflow `.github/workflows/terminal-lua-face-experimental.yml` generates the upstream miband-dev F6 calibration face and packages that generated directory. It does **not** copy or package `native/terminal-face/app/lua/main.lua`. Therefore its artifact must remain labelled as an F6 calibration/runtime experiment, not as the polished TERMINAL interface.

The current Lua source is a UI/data-binding prototype. It has not yet been compiled into a verified S4 41 mm face package or run on the physical watch.

## Next safe engineering steps

- Keep the numeric `DeviceType` unset until there is direct model-specific evidence.
- Continue investigating a compiler/project path that accepts the repository's own Lua source without guessing the target model.
- Add a dedicated build workflow only after its project metadata and output format are verified.
- Keep the existing F1 calibration result and the old F6 artifact clearly separated from any future TERMINAL UI package.

No firmware patching, boot modification, or unsupported reboot API is part of this work.

## Compiler path checked

The public LuaDevTemplate project describes the expected source layout (`watchface/fprj/<project>.fprj` plus `app/lua/main.lua`) and builds a `.face` file by invoking its bundled `watchface/tools/Compiler.exe` from a PowerShell script. Its sample `.fprj` contains `DeviceType="362"`, but neither the README nor the project metadata maps 362 to the S4 41 mm. The compiler is a Windows executable, so this is not yet a verified drop-in Linux/GitHub Actions build step.

This gives us a plausible source-layout/compiler route, but not a safe target-specific package. A Windows runner and an unverified DeviceType would still produce an unverified face, so no such artifact is published from this audit.

## Additional search pass

A further GitHub code search on 2026-12-09 used the terms:
- `S4 41mm DeviceType`
- `Watch S4 41 mm face DeviceType`
- `M2502W1 face compiler`
- `miwear.watch.o63`
- `O63 face`

No relevant public code matches for a numeric Lua face DeviceType were returned. This is not proof that the value does not exist privately or in an unindexed repository; it means the current public evidence still does not justify choosing a number.

## Release gate

A distributable TERMINAL Lua face must not be labelled compatible with M2502W1 until:
- a model-specific DeviceType is sourced from a reliable S4 41 mm project/firmware mapping, or
- a reversible test on the physical device establishes the correct project metadata;
- the compiler output is inspected to confirm that the repository's `native/terminal-face/app/lua/main.lua` was embedded;
- the resulting face is tested on-device.

The upstream F6 calibration artifact does not satisfy these gates.
