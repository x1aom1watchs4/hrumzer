# Donor platform selection: Xiaomi Watch S4 41 mm (O63)

## Decision

Use a **two-part reference strategy**:

1. **Classic Xiaomi Watch S4 Groq** is the strongest same-family *working-app precedent*. m0tral's public channel lists native Groq support for classic S4 Global firmware 5.4.2 and China firmware 3.201.79. This establishes that a native app has been delivered for those classic S4 builds, but does not expose its implementation source or prove compatibility with the 41 mm model.
2. **m0tral Watch S3** remains the primary *public source-code donor*. Its repository contains readable native app examples for package-manager installation, launcher refresh, page lifecycle, LVGL scheduling, and notifications. It is a pattern reference only; its ABI and addresses are not assumed to match O63.

Smart Band 10 Pro remains a secondary source reference for the alternate app/page ABI.

## Evidence matrix

| Property | S4 41 mm target | Classic S4 Groq precedent | Watch S3 source donor | Smart Band 10 Pro |
|---|---|---|---|---|
| Display | 466 × 466 round | S4 classic | 466 × 466 round | 336 × 480 |
| SoC family | BES family in device catalogue; exact part not established here | Not established by the Groq announcement | BES2700BP, Cortex-M55 dual-core per m0tral | BES2700iMP, Cortex-M33 per m0tral |
| Native app evidence | Target implementation not yet verified | Groq announced for Global 5.4.2 / China 3.201.79 | Published native app source | Published native app source |
| Public source implementation | None for O63 | Groq source not present in public MiWatchNativeApps tree | Yes: package manager, launcher, page lifecycle, notification examples | Yes: separate app/page ABI variant |
| Native app ABI | Unknown | Unknown from public announcement | WatchS3 v1 descriptors | MB10P v2 descriptors |
| Firmware match to target | Owner-reported 3.2.76; binary fingerprint not yet captured | No: different classic S4 model/builds | No: separate model and firmware | No: separate model and firmware |

## Why this split is necessary

- The Groq announcement is valuable because it proves a native app exists on classic S4 firmware. However, the public post is a release/support note, not a source-code publication.
- The public m0tral/MiWatchNativeApps repository currently exposes WatchS3, mb10pro, common, and platform source trees. Its README documents those native-module implementations; the Groq implementation is not present in that public tree.
- Watch S3 shares the round 466 × 466 display geometry and BES family at the catalogue level with the target. That makes it a useful source-level starting point, not proof of the same CPU, ELF ABI, memory map, or Package Manager structures.
- The MB10 Pro implementation targets a different screen class and uses a distinct app/page descriptor ABI (v2 rather than Watch S3 v1).

## Critical unknowns

The S4 41 mm catalogue entry only identifies the chip family as BES. It does **not** establish that O63 uses the exact BES2700BP part, Cortex-M55 core, identical memory map, identical ELF relocation rules, or the Watch S3 app/page ABI. The classic S4 Groq release notes do not resolve these unknowns for the 41 mm model.

Even within Watch S3, firmware address tables are version-specific. The upstream source explicitly separates firmware builds; some symbols are unresolved. Therefore no Watch S3 or classic S4 address, descriptor layout, notification layout, or launcher helper is copied into O63 as if verified.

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

- m0tral Groq native-app announcement and supported firmware list: https://t.me/s/mi_watch_news
- m0tral native-app source repository: https://github.com/m0tral/MiWatchNativeApps
- m0tral Lua watchfaces (lists S4 among supported face targets): https://github.com/m0tral/MiWatchLuaWatchfaces
- Xiaomi S4 41 mm official specs: https://www.mi.com/global/product/xiaomi-watch-s4-41mm/specs/
- AstroBox device catalogue maps M2502W1 to xmws441 and chip family BES: https://github.com/AstralSightStudios/AstroBox-Repo/blob/main/devices_v2.json
