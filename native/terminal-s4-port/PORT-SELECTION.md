# Donor platform selection: Xiaomi Watch S4 41 mm (O63)

## Decision

Use **m0tral Watch S3** as the primary source-level donor for the native-app port. Keep **m0tral Smart Band 10 Pro** as a secondary reference only. This is a donor choice for investigation, not a claim that Watch S3 firmware binaries or addresses run on O63.

## Evidence matrix

| Property | S4 41 mm target | Watch S3 donor | Smart Band 10 Pro |
|---|---|---|---|
| Display | 466 × 466 round | 466 × 466 round | 336 × 480 |
| SoC family | BES family in device catalogue; exact part not established here | BES2700BP, Cortex-M55 dual-core per m0tral | BES2700iMP, Cortex-M33 per m0tral |
| OS/runtime | HyperOS 3; NuttX/LVGL family supported by device tooling | NuttX + LVGL + Lua; native app code published | NuttX + LVGL + Lua; native app code published |
| m0tral native app implementation | No O63 implementation | Yes: package manager, launcher, page lifecycle, notification examples | Yes: separate app/page ABI variant |
| Native app ABI | Unknown | WatchS3 v1 descriptors | MB10P v2 descriptors |
| Exact firmware match | Owner-reported 3.2.76; binary fingerprint not yet captured | m0tral has bindings for specific S3 builds | m0tral has bindings for specific MB10P builds |

## Why Watch S3 is the closest donor

1. Same round 466 × 466 display geometry.
2. Same BES platform family at the catalogue level.
3. m0tral's native-app repository has a Watch S3 implementation with a package-manager registration path, launcher refresh, page descriptors, LVGL scheduling, and notification example.
4. The MB10 Pro implementation targets a different screen class and uses a distinct app/page descriptor ABI (v2 rather than Watch S3 v1). Its Cortex-M33 target is also not the same as the Watch S3 Cortex-M55 target.

## Critical unknowns

The S4 41 mm catalogue entry only identifies the chip family as BES. It does **not** establish that O63 uses the exact BES2700BP part, Cortex-M55 core, identical memory map, identical ELF relocation rules, or the Watch S3 app/page ABI.

Even within Watch S3, firmware address tables are version-specific. The upstream source explicitly separates firmware builds; some symbols are unresolved. Therefore no Watch S3 address, descriptor layout, notification layout, or launcher helper is copied into O63 as if verified.

## Upstream code findings that affect the port

- `common/miwear/app.h` defines two different layouts: v1 (default/Watch S3) and v2 (MB10 Pro). The upstream static assertions describe those donor layouts only.
- `WatchS3/watchs3_app.c` demonstrates package-manager install, launcher list refresh, and a notification after install.
- That same example also calls `watchface_manager_delete_watchface()` and `watchface_manager_reset_watchface()`. These calls are destructive to the currently installed face and are **explicitly excluded** from TERMINAL.
- UI registration is deferred to an LVGL timer because calling Xiaomi UI functions from the shell thread can corrupt UI state and reboot the device.
- The upstream project documents manual `insmod` loading. Its module is lost after reboot; it does not provide a verified persistent autostart implementation.

## Port plan

1. Capture the exact O63 firmware identity and extract the matching firmware image.
2. Establish the O63 CPU/ELF ABI and NuttX module-loader behavior.
3. Compare O63 symbols and code/data structures with the Watch S3 donor build using signatures and call sites, not guessed offsets.
4. Verify package-manager and app/page ABI independently.
5. Verify LVGL timer/thread behavior, launcher update, and notification API independently.
6. Build a harmless diagnostic module with only verified imports.
7. Add app registration and notification only after the diagnostic module works.
8. Investigate post-boot persistence as a separate, reversible feature after native app registration is stable.

## References

- m0tral native apps: https://github.com/m0tral/MiWatchNativeApps
- m0tral Lua watchfaces (lists S4 among supported face targets): https://github.com/m0tral/MiWatchLuaWatchfaces
- Xiaomi S4 41 mm official specs: https://www.mi.com/global/product/xiaomi-watch-s4-41mm/specs/
- AstroBox device catalogue maps M2502W1 to xmws441 and chip family BES: https://github.com/AstralSightStudios/AstroBox-Repo/blob/main/devices_v2.json
