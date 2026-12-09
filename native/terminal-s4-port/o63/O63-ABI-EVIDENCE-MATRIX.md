# O63 ABI evidence matrix

Target: Xiaomi Watch S4 41 mm, model M2502W1, codename O63.
This file separates product identification from executable ABI evidence. It is intentionally conservative: no firmware address, C structure layout, function prototype, CPU ABI, or startup hook is inferred from the model name.

## Confirmed identity

| Item | Finding | Evidence strength |
|---|---|---|
| Commercial model | Xiaomi Watch S4 41 mm | Product documentation |
| Model number | M2502W1 | Product manual and conformity records |
| Internal codename | O63 | Community device-model database; useful cross-reference, not an ABI source |
| Display | 466 × 466 | Product/device profile |
| Reported Mi Fitness device-version string | 3.2.76 | Owner-reported UI value; not independently identified as the system firmware build |

References:
- Xiaomi Watch S4 41 mm user manual: https://manuals.plus/xiaomi/s4-41mm-watch-manual
- M2502W1 / O63 model mapping: https://github.com/KHwang9883/MobileModels/blob/master/brands/xiaomi-wear.md
- EU conformity record identifies M2502W1 and a supplied HyperOS 2.0 software version: https://www.emvco.com/wp-content/uploads/loa/MTA_LOA_XICC_05599_05Nov25_SHORT.pdf

The conformity record's HyperOS 2.0 field is a dated product/certification record. It does not establish the currently installed build on an individual watch.

## ABI and native runtime status

| Requirement | Evidence currently available | Status |
|---|---|---|
| CPU architecture / ELF machine | No trustworthy O63 firmware or executable header inspected | UNKNOWN |
| ELF class, endianness, relocation model | No O63 native module inspected | UNKNOWN |
| NuttX version/configuration | No O63 build fingerprint or system report | UNKNOWN |
| LVGL version and ABI | Lua runtime exposes an `lvgl` module, but that does not prove the native LVGL ABI/version | UNKNOWN |
| Native Package Manager C interface | m0tral exposes examples for other platforms; no O63 native C binding found | UNKNOWN |
| App/page descriptor layout | No O63 header, symbol map, or verified descriptor sample | UNKNOWN |
| Launcher registration via native C API | No O63-specific implementation verified | UNKNOWN |
| Third-party package install over phone BLE | Exact O63 OronBox catalog entry advertises `thirdparty_app`; OronBox implements PREPARE_INSTALL_APP + MASS type 64 + REPORT_INSTALL_RESULT | COMMUNITY PROTOCOL EVIDENCE; target firmware acceptance still needs device-side confirmation |
| Third-party app list / launch over phone BLE | Protocol defines GET_INSTALLED_LIST and LAUNCH_APP; OronBox implements phone-side packet handling | COMMUNITY PROTOCOL EVIDENCE; not a Lua watchface API |
| System notification API | No O63-specific callable signature or payload verified | UNKNOWN |
| UI-thread dispatch | m0tral documents deferred UI work on supported platforms; O63 dispatch contract not verified | UNKNOWN |
| Post-boot persistence | No supported O63 startup extension point verified | UNKNOWN |

## Device-observed Lua exports

The owner-reported read-only inventory confirms that Lua modules named `activity`, `dataman`, `topic`, `animengine`, `navigator`, and `vibrator` expose some keys. This is useful runtime evidence, but exported Lua names are not equivalent to native C symbols or Package Manager function prototypes.

Do not infer parameter counts, pointer ownership, callback conventions, structure packing, or return codes from names alone. A Lua export inventory cannot safely generate a native ABI adapter.

## Adapter gate

The O63 firmware adapter must remain unimplemented until all of the following are supported by target-specific evidence:

1. Exact installed firmware build fingerprint, not just the Mi Fitness device-version label.
2. CPU/ELF architecture and relocation requirements from a trustworthy O63 executable or firmware report.
3. Exact Package Manager and app/page ABI definitions for that build.
4. Exact launcher refresh and notification interfaces, including threading and payload requirements.
5. A reversible, manually launched native test that does not modify startup configuration.

Only after these gates pass should the portable registration state machine in `terminal_registration.c` be connected to an O63 adapter.

## Safety boundary

This project does not guess firmware addresses, reuse Watch S3/MB10 Pro layouts, patch protected system partitions, alter boot scripts, or trigger a reboot as a test. If target-specific ABI evidence is unavailable, the correct implementation state is **blocked**, not a fabricated adapter.
