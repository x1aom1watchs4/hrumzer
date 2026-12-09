# O63 device facts and next native test

## Confirmed target facts

| Field | Value | Evidence |
|---|---|---|
| Commercial model | Xiaomi Watch S4 41 mm | Owner report; Xiaomi's official FAQ identifies the 41 mm model separately |
| Model code | M2502W1 | Owner report; official regulatory listing also uses M2502W1 |
| AstroBox device ID | xmws441 | AstroBox device catalogue maps M2502W1 to xmws441 |
| Device family/codename | O63 / miwear.watch.o63 | Public firmware archive and device catalog |
| Display | 466 × 466 | Xiaomi official product FAQ |
| Chip family | BES | AstroBox catalogue only |
| HyperOS version | 3.2.76 | Owner report; not independently fingerprinted |
| Mi Fitness region | Russia | Owner report; this does not establish the firmware's internal region/channel |
| Last update | 2026-06-01 | Owner report |

## What is not established

- Exact BES part number and CPU core.
- ARM architecture variant, endianness, float ABI, ELF machine/relocation support.
- Exact NuttX version/configuration and whether the target exposes a compatible module loader.
- LVGL major/minor version and safe UI-thread scheduling API.
- O63 Package Manager app/page descriptor layout and symbol addresses.
- O63 notification structure and delivery API.
- Whether any supported post-boot extension/autostart hook exists.

The public m0tral project documents NuttX + LVGL native modules for Watch S3 and Smart Band 10 Pro, not O63. Its own README says the modules are manually loaded and are lost after reboot. The AstroBox catalogue's `chip: bes` entry is a family-level clue, not enough to select a CPU target or ABI.

## First real-device test: gates

The first target artifact must be a harmless diagnostic module with no app registration, no notification, no persistent startup changes, and no reboot. It may be built only after all of the following are verified against the exact O63 firmware:

1. Firmware fingerprint matches the owner's 3.2.76 build.
2. CPU/ELF ABI is known from firmware metadata or a trustworthy device report.
3. Module loader and relocation format are verified for that build.
4. Imports are limited to symbols verified on O63.
5. The module has a reversible unload path and does not touch the watchface manager.

After the diagnostic module loads and unloads successfully, add app registration as a separate test. Notification comes after registration. Autostart is a later, independent investigation and is not part of the first test.

## Stop conditions

Do not produce or install an O63 ELF based only on the BES family label, display resolution, or Watch S3/MB10 Pro build flags. Do not copy donor firmware addresses, app/page structs, notification structs, or startup hooks. Do not replace startup scripts or alter boot configuration to accelerate the first demo.

## References

- AstroBox device catalogue: https://github.com/AstralSightStudios/AstroBox-Repo/blob/main/devices_v2.json
- m0tral native module source and documented target support: https://github.com/m0tral/MiWatchNativeApps
- Xiaomi Watch S4 41 mm official FAQ/specifications: https://www.mi.com/global/support/faq/details/KA-608032/
- Public O63 firmware archive: https://vacuum.mindsolo.net/en/models/miwear.watch.o63


## Firmware version cross-check (2026-12-09)

The public O63 firmware archives inspected during this port list the 3.100.x line (including 3.100.030 / 3.100.032) and later 4.106.x packages. They do not list a 3.2.76 package for `miwear.watch.o63`. This does not prove the owner's displayed 3.2.76 value is wrong: it may be a differently formatted component/version, a regional channel not represented in those archives, or a distinct firmware identifier. It does mean that "3.2.76" is not yet a sufficient binary fingerprint for selecting a native ABI.

Do not substitute a public 3.100.x or 4.106.x package for the owner's installed build. Before compiling any target module, obtain a non-secret version/build report from the watch's About screen or an official update package already downloaded by Mi Fitness, and match its metadata to the O63 target. No firmware flashing or downgrade is part of this port.

Sources checked:
- O63 firmware archive: https://vacuum.mindsolo.net/en/models/miwear.watch.o63
- Public firmware archive index: https://hrk666666.github.io/firmware-archives-public/
