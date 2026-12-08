# TERMINAL WATCH OS — O63 identity and firmware audit

Date: 2026-12-09
Target: Xiaomi Watch S4 41 mm, model M2502W1, Global region, owner-reported HyperOS 3.2.76.

## Confirmed device identity

The model-specific identity is:

- Retail model: Xiaomi Watch S4 41 mm
- Hardware model: M2502W1
- Xiaomi wearable product code: `miwear.watch.o63`
- Codename: `o63`
- AstroBox V2 catalog ID: `xmws441`
- Display: 466 × 466 px

Cross-checks:
- [MobileModels Xiaomi wearables table](https://github.com/KHwang9883/MobileModels/blob/master/brands/xiaomi-wear.md) maps M2502W1 to O63 / Xiaomi Watch S4 41mm.
- [OronBox Xiaomi device catalog](https://github.com/OronCanopy/OronBox/blob/main/lib/src/device/xiaomi/xiaomi_device_catalog.dart) lists model M2502W1, product `miwear.watch.o63`, ID `xmws441`, codename `o63`.
- [Firmware archive device map](https://github.com/hrk666666/firmware-archives-public/blob/main/docs/devices-map.json) maps M2502W1 and `miwear.watch.o63` to O63.
- [Firmware archive data](https://github.com/hrk666666/firmware-archives-public/blob/main/docs/data.json) contains an O63 package named `miwear.watch.o63_v3.100.032_full_0d9cb699.bin`; its release notes welcome the user to “Xiaomi Watch S4 41mm”.

Important alias warning: an older AstroBox legacy mapping assigns M2502W1 to `o62`, while its newer V2 catalog distinguishes the 41 mm model as `o63` / `xmws441`. Use the model-specific O63 mapping for identity; do not treat the legacy `o62` alias as a watchface type.

## Firmware-version caveat

The public firmware archive currently lists O63 firmware v3.100.032. This does not establish that it is the user's Global firmware or that it corresponds to the owner's reported HyperOS 3.2.76. Do not infer native ABI compatibility from those version strings. The full build identifier is still unknown.

## What this does not establish

The Xiaomi product code `miwear.watch.o63`, codename `o63`, and AstroBox ID `xmws441` are not the numeric `DeviceType` field used by Lua `.fprj` projects.

The pinned community profile [watchs4-41/device.json](https://github.com/sohamashodiya/miband-dev/blob/4dfb09e5b99180f2d7dc6e870ed5da2c884db758/plugins/miband-dev/data/profiles/watchs4-41/device.json) still explicitly has:
- `verified: false`
- `face.device_type: null`
- `face.status: experimental`

No public source found in this pass maps O63 / M2502W1 to a numeric Lua face DeviceType. Do not substitute values from S3, Redmi Watch 4, or S4 47 mm.

## Next engineering gate

The remaining target-specific fact must come from an O63-specific EasyFace/compiler profile, a known-good O63 `.face` project, or a reversible test that verifies project metadata on the actual device. Until then, the polished Lua source can be improved and statically checked, but must not be presented as a verified installable O63 face.

No firmware patching, boot modification, or unsupported reboot API is part of this work.
