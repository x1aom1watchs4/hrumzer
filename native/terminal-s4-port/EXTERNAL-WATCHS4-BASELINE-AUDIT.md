# External S4 baseline audit

Date: 2026-12-09

## Finding

A public open-source project, `hassan-xsf/band-face-pack`, now lists Xiaomi Watch S4 among its Lua watchface targets. Its own README labels the S4 port **Beta**: the faces were checked in a browser viewer, but not tested on a physical S4. This is evidence that the Lua face format can be authored for the S4 screen class; it is not evidence of a working standalone native app on the S4.

The same project documents its real native-app installer only for **Mi Band 10 Pro**:
- the installer is itself a watchface;
- tapping Install copies an app into that device's app list;
- the app is enabled through that device's Manage apps screen;
- the project explicitly says these native apps disappear after reboot;
- the tested firmware is Mi Band 10 Pro Global 3.201.026. Other listed firmware variants are marked built but not tested.

These details are not portable proof for Xiaomi Watch S4 41 mm / O63. The project lists S4 in the watchface matrix, but does not list S4 in its native-app support matrix.

## Cross-check against m0tral's public native-app source

The public `m0tral/MiWatchNativeApps` repository documents native-module examples for Watch S3 and Mi Band 10 Pro. Its README says modules are loaded manually and are lost after reboot. It does not publish an O63 / S4 41 mm implementation or a verified persistent-startup mechanism.

## Consequence for TERMINAL WATCH OS

Do not copy the Mi Band 10 Pro installer or native-app binary into the O63 build. Do not mark the S4 native app as supported based on the presence of S4 Lua watchfaces.

The existing TERMINAL Quick App RPK build is a package-build result only. It does not prove:
- acceptance by the O63 firmware;
- installation from the existing watchface START button;
- system launcher registration;
- a system install notification;
- persistence after reboot.

The intended flow remains:

1. User taps START on the existing carrier watchface.
2. The standalone TERMINAL package is installed.
3. The watch reports the installation through a system notification.
4. The watch reboots.
5. TERMINAL remains visible in the system apps list after boot.

The unresolved engineering bridge is still the exact, supported O63 mechanism that lets the watchface START action initiate installation. The known OronBox third-party-app protocol is phone-to-watch BLE; it does not by itself provide a Lua watchface-to-phone handoff. No guessed shell command, boot script, memory write, or firmware-specific ABI is added as a substitute.

## Sources

- Band Face Pack README and device/native-app support matrix: https://github.com/hassan-xsf/band-face-pack
- Band Face Pack install guide: https://github.com/hassan-xsf/band-face-pack/blob/main/INSTALL.md
- m0tral native-app source and supported platforms: https://github.com/m0tral/MiWatchNativeApps
- m0tral S4 41 mm Emoji Fix START/reboot precedent: https://t.me/s/mi_watch_news/269

This audit records the limits of the external precedent; it does not claim that the requested O63 installation flow is complete.
