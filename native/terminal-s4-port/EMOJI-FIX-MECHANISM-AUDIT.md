# Public-source audit: how the Emoji Fix likely works

Updated: 2026-12-09

## What is directly confirmed

The m0tral channel's S4 GL / S4 41 mm Emoji Fix post says:
- a model-specific watchface is installed through the modified Mi Fitness app;
- the user taps START;
- installation completes within seconds;
- the watch reboots automatically;
- the watchface can then be removed while the emoji fix remains;
- a later watch firmware update requires reinstalling the fix.

Primary source: https://t.me/s/mi_watch_news/269

A later channel post says the S4 41 mm emoji installation had an issue, which m0tral fixed, and asks users to reinstall the watchface. This confirms that the carrier package itself can be updated to correct the installation flow, but does not expose its internals:
https://t.me/s/mi_watch_news?before=303

## Important additional evidence: watchface-launched shell scripts

In the same public channel, m0tral later describes a modified Redmi Watch 5 firmware with support for launching shell scripts from watchfaces. The post explicitly says this allows system control and tweaks through the NuttX shell; examples include changing notification sounds and launching services:
https://t.me/s/mi_watch_news?before=317

This is direct evidence that m0tral uses a watchface as a carrier/launcher for shell-level actions on at least that modified Redmi Watch 5 firmware.

However, this does **not** prove the S4 41 mm Emoji Fix uses the same shell-script mechanism. The announcement does not disclose whether its START action runs Lua shell commands, a bundled script, a native module, or a firmware-update/patch payload.

The public Lua watchface repository also contains `os.execute()` examples in MiBand9 code, including reading system properties. This shows a shell-command bridge exists in at least some Lua watchface environments, but those examples are not O63/S4 41 mm proof:
https://github.com/m0tral/MiWatchLuaWatchfaces

## Most likely technical class (inference, not confirmed implementation)

Because the fix survives both a reboot and removal of the carrier watchface, it must change or install something outside the transient watchface runtime. Plausible classes include:
- replacing or adding persistent system resource/data files;
- applying a small firmware/resource patch to the emoji rendering data or lookup tables;
- installing a persistent configuration or overlay consumed by the system after boot.

The post's wording "permanent" and "reinstall after firmware update" is consistent with a change to firmware-managed storage or resources. It is not enough to distinguish among those mechanisms.

**Do not treat this inference as a known patch layout or command sequence.** No public source, binary, file list, patch manifest, or START Lua implementation for the Emoji Fix was found in the inspected repositories/posts.

## What this tells us about TERMINAL

The desired UX can be modelled as:

`watchface START → installer/patcher → persistent storage change → reboot → system reads installed state`

But TERMINAL's goal is different from Emoji Fix:
- Emoji Fix changes system behavior/resources.
- TERMINAL must register a standalone app, make it visible in the launcher, and preserve that registration after reboot.

A volatile NuttX module that calls Package Manager `install()` during the current session is not sufficient. The m0tral NativeApps README explicitly states that its manually loaded modules disappear after reboot:
https://github.com/m0tral/MiWatchNativeApps

Therefore the missing piece is not merely "how to reboot". It is a verified O63-compatible persistent app-installation mechanism, or a supported startup integration that can safely re-register the app after boot.

## O63-specific conclusion

No public source inspected establishes:
- that M2502W1/O63 exposes the same shell-command API as the donor devices;
- that S4 41 mm Emoji Fix uses the same shell-script route as modified Redmi Watch 5;
- which exact persistent files/resources Emoji Fix changes;
- a supported O63 method for persistent native app registration;
- a programmatic reboot API for O63.

The user's Mi Fitness "device version" value 3.2.76 is not a verified firmware image/build fingerprint, so it cannot be used to select ABI bindings or firmware offsets.

## Next verifiable research targets

1. Obtain a public or author-provided source/package breakdown for the S4 41 mm Emoji Fix (Lua entrypoint, embedded scripts, payload file list, or manifest). Without it, the implementation remains opaque.
2. Find an O63-specific firmware image/build fingerprint and inspect only documented/read-only metadata first.
3. Establish whether O63 supports a watchface shell-command bridge, separately from the fact that m0tral has demonstrated one on other models.
4. Identify a documented persistent app registration/startup API for this exact firmware.
5. Keep reboot as the final stage, after reversible app registration and persistence tests.

No boot files, system resources, firmware partitions, or watch settings were modified by this research.

## Additional Lua-runtime evidence found during follow-up (2026-12-09)

A separate public Xiaomi Lua-watchface developer reference describes the modern NuttX/LVGL watchface runtime as having filesystem access and an `os.execute` bridge. It documents that `SCRIPT_PATH` is read/write, but that directory belongs to the watchface and its data is removed when the watchface is removed. This is important because it rules out treating ordinary watchface-local settings as the persistent storage needed by TERMINAL.

The same reference explicitly warns that `os.execute` is unsandboxed, blocks the Lua thread, and can trigger watchdog restarts; it also documents raw RAM-write and read/write system-mount examples as dangerous. Those operations are not part of this project and are not to be used as an installation recipe.

The pinned m0tral Lua source search independently finds `os.execute` examples only in MiBand9 TempControl files (`memory.lua` and `watchVersion.lua`). No S4 41 mm / O63 implementation was found in the searched source tree. Thus this adds evidence for a general Lua runtime capability on some Xiaomi devices, but does not establish exact O63 behavior or reveal the Emoji Fix payload.

Reference: https://github.com/paraflu/hermes-skill-xiaomi-lua-watchface (MIT-licensed community reference; its claims are treated as secondary documentation, not device-specific proof).

## Consequence for the TERMINAL design

- Face-local persistence is insufficient: removing the carrier face removes its private directory.
- A generic shell bridge is not a safe substitute for a supported installer API, especially when it is undocumented for O63.
- The Emoji Fix still appears to rely on a system-level persistent change, but its implementation remains opaque.
- TERMINAL's next engineering milestone is an O63-specific, documented persistence/registration contract. Until that exists, we can build and validate the app UI and packaging off-device, but we must not claim a watchface-triggered install or post-reboot app availability.
