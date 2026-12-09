# START handoff evidence audit — Xiaomi Watch S4 41 mm / O63

## Required product flow

1. User taps START on the installed Lua watchface.
2. The standalone TERMINAL app is installed and registered.
3. The system announces that TERMINAL was installed.
4. The watch reboots automatically.
5. After boot, TERMINAL remains in the system app list and can be launched.

The watchface is the installer/carrier, not the TERMINAL app.

## New source inspection (2026-12-09)

### 1. m0tral's Lua repository lists S4, but the inspected code does not expose an S4 installer bridge

The current README lists Mi Watch S4/S4 41 mm among the families for which Lua watchfaces are supported. The actual repository tree inspected contains examples for MiWatchS3, MiBand9/10Pro, MiBand8Pro, and Redmi Watch 4; it does not contain a dedicated S4 41 mm START installer sample.

GitHub code search for `os.execute` in this repository returned two matches, both under `MiBand9/TempControl/app/lua/` (`memory.lua` and `watchVersion.lua`). A search for `reboot` returned no matches. This does not prove that S4 cannot expose such a capability; it means the public source inspected does not document a reusable S4 method.

Sources:
- https://github.com/m0tral/MiWatchLuaWatchfaces
- https://github.com/m0tral/MiWatchLuaWatchfaces/blob/5af6e14ea92830a394c88dc04f76ceef697a6ded/MiBand9/TempControl/app/lua/memory.lua
- https://github.com/m0tral/MiWatchLuaWatchfaces/blob/5af6e14ea92830a394c88dc04f76ceef697a6ded/MiBand9/TempControl/app/lua/watchVersion.lua

### 2. m0tral's native app project confirms the architecture boundary

The native-app README describes NuttX + LVGL native ELF modules, while Lua is used by watchfaces and AiotJS/QuickJS by Xiaomi third-party apps. The project lists Watch S3 and Smart Band 10 Pro as implemented hardware targets; it does not list O63/S4 41 mm as a supported native target.

The S3 app schedules Xiaomi UI work through an LVGL timer. That is a native-module/UI-thread technique, not evidence that a Lua watchface can invoke the same APIs. Native source also contains code that deletes the current carrier watchface; that behavior is explicitly excluded from this project.

Sources:
- https://github.com/m0tral/MiWatchNativeApps
- https://github.com/m0tral/MiWatchNativeApps/blob/7d04483df61849128c0512b89af45fa597c3d398/WatchS3/watchs3_app.c

### 3. m0tral's S4 Emoji Fix proves the user-visible START/reboot/persistence behavior, not its implementation

The public post documents an S4 41 mm watchface flow in which the user taps START, the watch reboots, and the change remains after removing the face. The post does not reveal the Lua callback, native bridge, patch mechanism, reboot function, or installer handoff. No implementation detail should be inferred from the observed result alone.

Source:
- https://t.me/s/mi_watch_news/269

### 4. Phone-side O63 app installation is a separate route

The OronBox audit confirms a third-party-app BLE installation protocol for the exact M2502W1/O63 device entry. It is initiated from the phone and does not establish a watchface-to-phone command channel. It cannot be silently substituted for the required watchface-only START flow.

See [THIRDPARTY-APP-PROTOCOL-AUDIT.md](THIRDPARTY-APP-PROTOCOL-AUDIT.md).

## Engineering decision

No S4/O63 START-to-installer adapter can be honestly implemented from the currently inspected public evidence. Do not fill the gap with guessed APIs, copied S3 addresses, raw memory writes, shell commands, boot scripts, or firmware patching. These are not verified O63 interfaces and could destabilize the watch.

The existing START face remains unchanged. The portable registration state machine remains host-tested orchestration only; it is not a watch-loadable O63 installer.

## Acceptance gates before implementation

1. Obtain implementation-level evidence for the S4 41 mm Emoji Fix handoff, or an independently documented O63 Lua-to-system interface.
2. Determine whether the capability belongs to the Lua runtime, Mi Fitness Mod installer environment, or a separate native component.
3. Verify a reversible handoff that can deliver the signed TERMINAL package to the O63 package manager.
4. Connect START to install/register, system confirmation, and reboot only after the above is established.
5. Verify that TERMINAL survives reboot and removal of the carrier face.

Until then, do not ask the user to install diagnostic watchfaces or claim that START installation is ready.
