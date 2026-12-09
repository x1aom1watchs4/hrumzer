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

### 2. The documented Emoji Fix is distributed through the Android Mi Fitness Mod workflow

The S4 41 mm Emoji Fix instructions explicitly say: install the latest Mi Fitness Mod on Android, open its Modifications section, select the watchface for the watch model, install that face, then tap START. The post says the operation completes, the watch reboots, and the change persists after removing the face. A later post says an installation issue was fixed and users should reinstall the face.

This is useful evidence about the execution environment: START is part of a watchface delivered through a modified Android companion-app workflow. It does **not** establish whether the actual operation is executed by Lua on the watch, by the modded phone app during a watchface interaction, or by another component. The mod implementation/source for this specific operation has not been inspected.

Sources:
- https://t.me/s/mi_watch_news/269
- https://t.me/s/mi_watch_news?before=303

### 3. Emulator assessment: useful for UI, not yet proof of the S4 installer path

The public MiWatchEmulator README describes a Windows 10/11 emulator and says its S3-based system is compatible with S1, S2, and S4. It documents watchface deployment via EasyFace/ADB and screenshots through the virtual framebuffer. This could support a future visual/touch test of the existing START face.

However, the latest published v1.0 release asset explicitly lists only Xiaomi Watch S3, Redmi Watch 4, and Redmi Watch 5. The release ZIP is 733,139,307 bytes (about 699 MiB). The published release notes do not identify a distinct S4 41 mm / O63 firmware image. Thus README compatibility wording is not enough to claim that O63 installation, app-manager APIs, or reboot behavior are emulated faithfully.

No emulator instance was launched in this environment, and no START interaction was executed. This is a source/release assessment, not a passing emulator test. The next valid emulator experiment would be limited to rendering/touch behavior and read-only inspection; it cannot certify real O63 app registration.

Sources:
- https://github.com/m0tral/MiWatchEmulator
- https://github.com/m0tral/MiWatchEmulator/releases/tag/v1.0
- https://github.com/m0tral/EasyFace

### 4. m0tral's native app project confirms the architecture boundary

The native-app README describes NuttX + LVGL native ELF modules, while Lua is used by watchfaces and AiotJS/QuickJS by Xiaomi third-party apps. The project lists Watch S3 and Smart Band 10 Pro as implemented hardware targets; it does not list O63/S4 41 mm as a supported native target.

The S3 app schedules Xiaomi UI work through an LVGL timer. That is a native-module/UI-thread technique, not evidence that a Lua watchface can invoke the same APIs. Native source also contains code that deletes the current carrier watchface; that behavior is explicitly excluded from this project.

Sources:
- https://github.com/m0tral/MiWatchNativeApps
- https://github.com/m0tral/MiWatchNativeApps/blob/7d04483df61849128c0512b89af45fa597c3d398/WatchS3/watchs3_app.c

### 5. Phone-side O63 app installation is a separate route

The OronBox audit confirms a third-party-app BLE installation protocol for the exact M2502W1/O63 device entry. It is initiated from the phone and does not establish a watchface-to-phone command channel. It cannot be silently substituted for the required watchface-only START flow.

See [THIRDPARTY-APP-PROTOCOL-AUDIT.md](THIRDPARTY-APP-PROTOCOL-AUDIT.md).

### 6. Follow-up inspection of m0tral's Lua watchface source

The current public Lua repository README lists S4 and S4 41 mm among supported watch families. However, the inspected source tree still does not expose a dedicated S4 41 mm START installer sample. Targeted searches found:
- `topic.subscribe` examples listening to sensor topics on Mi Band 8 Pro, not a phone-command or companion-app channel.
- No `send_message` implementation in the inspected repository.
- The two public `os.execute` matches remain confined to Mi Band 9 TempControl examples; no S4 reboot call was found.
- The public Emoji Fix instructions explicitly require Android and a Mi Fitness Mod, then say START completes the install and reboots the watch. This is compatible with a phone-side mod workflow, but does not disclose the actual handoff or prove that a Lua face can call the reboot action.

Sources:
- https://github.com/m0tral/MiWatchLuaWatchfaces
- https://github.com/m0tral/MiWatchLuaWatchfaces/blob/5af6e14ea92830a394c88dc04f76ceef697a6ded/README.md
- https://t.me/s/mi_watch_news/269
- https://t.me/s/mi_watch_news?before=317

Engineering implication: do not connect the watchface's START tap directly to a guessed Lua command. The existing face's click handler is only a local UI action. The actual START-to-phone/mod handoff must be identified from an authorized implementation description or a verified device protocol before it can invoke installation or reboot.

## Engineering decision

No S4/O63 START-to-installer adapter can be honestly implemented from the currently inspected public evidence. Do not fill the gap with guessed APIs, copied S3 addresses, raw memory writes, shell commands, boot scripts, or firmware patching. These are not verified O63 interfaces and could destabilize the watch.

The existing START face remains unchanged. The portable registration state machine remains host-tested orchestration only; it is not a watch-loadable O63 installer.

## Acceptance gates before implementation

1. Obtain implementation-level evidence for the S4 41 mm Emoji Fix handoff, or an independently documented O63 Lua-to-system interface.
2. Inspect the Mi Fitness Mod's actual watchface START integration, if its source or an authorized technical description is available.
3. Determine whether the capability belongs to the Lua runtime, Mi Fitness Mod installer environment, or a separate native component.
4. Verify a reversible handoff that can deliver the signed TERMINAL package to the O63 package manager.
5. Connect START to install/register, system confirmation, and reboot only after the above is established.
6. Verify that TERMINAL survives reboot and removal of the carrier face.

Until then, do not ask the user to install diagnostic watchfaces or claim that START installation is ready.


## 7. New concrete lead: Lua watchfaces can invoke the NuttX shell on documented Xiaomi targets

A later m0tral Habr article, *Пишем нативное приложение на Mi Band 10 Pro*, explicitly states that a Lua watchface can call `os.execute("")` to invoke the OS shell. It describes the deployment pattern as:
- use a Lua watchface to deliver/deploy an ELF module to the watch;
- invoke the NuttX module loader from Lua to instantiate that module;
- the module then registers a native Xiaomi app with the Package Manager and adds it to the launcher.

The article's calculator example uses an `insmod` command for a file under `/data`. It also says the native module schedules Xiaomi UI calls onto the LVGL loop with a timer; direct UI calls from the shell thread can destabilize the UI and reboot the device. The article explicitly demonstrates this on MB10 Pro, and discusses Redmi Watch 4 as an earlier Lua/NuttX starting point. It does not show the same command tested on O63/S4 41 mm.

The Lua watchface repository README separately lists Watch S4 and S4 41 mm as supported watchface families. Combining these facts makes a Lua-to-NuttX-shell installer path a credible lead for O63, but not a verified O63 capability: support for Lua watchfaces does not by itself prove that O63 exposes the same `os.execute`, shell commands, filesystem paths, ELF loader, or app-manager ABI.

Important distinction: this is a watchface-to-local-shell path, not a phone-side START callback. It may explain how an installer face carries and starts a native module, but it does not yet explain the Emoji Fix's permanent modification or its reboot call.

Sources:
- https://habr.com/ru/articles/1079066/ (especially sections “Подготовка”, “Упаковка в циферблат”, and the module initialization example)
- https://github.com/m0tral/MiWatchLuaWatchfaces (README lists S4/S4 41 mm)
- https://github.com/m0tral/MiWatchNativeApps (public native examples are S3 and MB10 Pro, not O63)

### Updated engineering interpretation

The earlier conclusion that no public Lua-to-system bridge was visible needs this qualification: a general Lua `os.execute` → NuttX shell → `insmod` route is documented by m0tral for related Xiaomi watch targets. The remaining O63-specific questions are now narrower:
1. Does the S4 41 mm Lua runtime expose `os.execute`?
2. Does its shell expose the needed file-transfer and module-loader commands?
3. Is the O63 native ABI compatible with the S3/MB10 Pro package-manager pattern, or does it need its own adapter?
4. What supported O63 mechanism performs the requested reboot and makes the app survive reboot?

Do not put a guessed `os.execute` call or copied native ABI into the installed face yet. First establish O63 support from target-specific source, firmware symbols, or a reversible emulator/device test. Keep the current working face unchanged until then.
