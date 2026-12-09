# START → installer → reboot: O63 research notes

Target: Xiaomi Watch S4 41 mm, M2502W1 / O63. The user's reported Mi Fitness "device version" is 3.2.76; this is not yet a verified internal firmware build identifier.

## Executive finding

There are two distinct m0tral mechanisms, and they must not be conflated:

1. **Emoji Fix for S4 / S4 41 mm:** the public release instructions explicitly say to install a model-specific watchface, tap START, wait a few seconds, and the watch automatically reboots. The fix remains after the watchface is removed, and needs to be reapplied after a firmware update. The public post does not disclose the implementation, patch format, or exact command path. This is strong evidence for the desired watchface-carried installer UX, but not a reproducible source-code implementation.
2. **Native Calculator / dynamically loaded app:** m0tral's later public note says the Watch S3 calculator is installed through a watchface and registered in the launcher, but disappears after reboot and must be installed again. The native-app README independently says its modules are manually loaded with NuttX `insmod` and are lost after reboot. This proves that launcher registration during a session is not equivalent to persistent installation.

These are different persistence classes:
- Emoji Fix behaves like a persistent system modification.
- The public native-app example behaves like a volatile, manually loaded module.

TERMINAL needs both a watchface-triggered installer and a verified post-reboot mechanism for a standalone app. The public examples do not yet provide that complete chain for O63.

## Source findings

### A. Lua watchface can invoke shell commands in m0tral's examples

The public `m0tral/MiWatchLuaWatchfaces` repository includes Lua examples that call `os.execute()` and read command output from a temporary file. Examples found:
- `MiBand9/TempControl/app/lua/memory.lua`
- `MiBand9/TempControl/app/lua/watchVersion.lua`

The second example reads `getprop product.model` and `getprop ro.build.version`. The repository README lists S4 among supported Lua-watchface targets, but the inspected `os.execute` examples are under MiBand9, not an O63-specific S4 41 mm sample. Therefore:
- Evidence: the Lua environment in this project family can execute shell commands on at least some supported devices.
- Not established: availability/semantics of `os.execute` on this exact M2502W1/O63 firmware.
- Not established: whether the command environment is identical across S3, classic S4, S4 41 mm, and other devices.

Do not infer that a command tested on another model is safe or available on O63.

### B. Native app registration and notifications exist, but the public donor is not O63

The m0tral native-app sample demonstrates:
- NuttX relocatable ELF modules loaded manually;
- Xiaomi Package Manager installation;
- launcher registration/refresh;
- LVGL page lifecycle;
- system notifications;
- deferring UI calls to the LVGL thread.

The upstream README explicitly says manually loaded modules are lost after reboot. Its Watch S3 source also warns that calling Xiaomi UI functions from the shell thread can corrupt UI state and reboot the device; UI registration is deferred to an LVGL timer.

No O63-specific module loader, ELF ABI, Package Manager descriptors, launcher helpers, notification ABI, or startup hook has been verified. Watch S3 and MB10 Pro addresses/layouts must not be copied to O63.

### C. Reboot support

Xiaomi's official S4 41 mm FAQ documents user-initiated reboot through the power-button menu or Settings → System → Reboot, and a forced restart by holding the power button. It does not document a third-party Lua API for programmatic reboot.

The Emoji Fix post confirms that its own installer causes an automatic reboot, but does not say how. Do not invent a reboot command based on NuttX commands from another watch.

### D. The key distinction

The Emoji Fix's persistence is evidence that a watchface-delivered modification can survive removal of the carrier watchface and a reboot. It does **not** prove that an arbitrary native application can be registered persistently in the same way. The Calculator example is an explicit counterexample: its native module and launcher registration do not survive reboot.

For TERMINAL, the desired post-reboot app must be supplied by a persistent installation/registration mechanism, not merely by a volatile `insmod` session.

## Safe development sequence

1. Preserve the existing working Lua face and its current reversible installation path.
2. Keep the existing START touch handler unchanged until an O63-compatible command bridge is verified.
3. Continue source-only analysis of the Emoji Fix carrier format and the m0tral Lua command examples. No firmware patching or boot-script changes.
4. Identify an exact O63 firmware fingerprint from a trustworthy firmware/device report. The Mi Fitness label "3.2.76" alone is insufficient.
5. Establish the O63 Lua API and shell-command capability using documentation or a harmless, read-only diagnostic reviewed for this exact firmware. Do not use RAM-write tools, raw memory access, filesystem remounts, or guessed reboot commands.
6. Establish the O63 native-module ABI and safe LVGL/UI-thread dispatch before compiling a target module.
7. Test a reversible diagnostic module without rebooting or modifying boot behavior.
8. Verify app registration, launcher visibility, and system notification while the module is loaded.
9. Separately prove a supported post-boot persistence/registration route on O63.
10. Only after all previous gates pass, integrate the START installer and a single controlled reboot. Keep a documented rollback path and do not remove the working watchface as part of installation.

## Current implementation state

- The current Lua watchface only draws the existing UI and shows a fixed bitmap confirmation when START is tapped. It does not execute shell commands, install a native module, post a system notification, or reboot.
- The Vela Quick App prototype is separate and is not the intended START installer.
- The portable C registration state machine is host-tested only; it is not an O63 binary.
- No reboot code, boot script, persistent startup hook, or O63 ABI binding has been added.

## Go / no-go criteria

**GO** for a target-side test only when the exact O63 firmware/API behavior is evidenced and the test is reversible.

**NO-GO** for:
- copying Watch S3 / MB10 Pro addresses or structs into O63;
- running undocumented memory-write commands;
- changing boot scripts or startup partitions;
- automatic reboot from an unverified Lua callback;
- claiming persistence based only on Package Manager registration in a live session.

## References

- m0tral Emoji Fix release instructions: https://t.me/s/mi_watch_news/269
- m0tral Native Calculator / reboot persistence note: https://t.me/s/mi_watch_news/315
- m0tral Lua watchface source: https://github.com/m0tral/MiWatchLuaWatchfaces
- m0tral native app source and limitations: https://github.com/m0tral/MiWatchNativeApps
- m0tral native app implementation article: https://habr.com/ru/articles/1079066/
- Xiaomi S4 41 mm official reboot FAQ: https://www.mi.com/global/support/faq/details/KA-608032/
