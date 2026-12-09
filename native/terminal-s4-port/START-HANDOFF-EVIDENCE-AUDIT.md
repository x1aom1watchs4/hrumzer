# START handoff evidence audit — Xiaomi Watch S4 41 mm / O63

## Scope

The required user flow remains:

1. Tap START on the installed Lua watchface.
2. Install/register the standalone TERMINAL application.
3. Show a system confirmation.
4. Reboot the watch.
5. After boot, TERMINAL remains in the system app list and can be launched.

The watchface is the installer/carrier only. It is not the TERMINAL application.

## Evidence found

### m0tral S4 Emoji Fix proves a START-triggered operation exists

m0tral publicly documented an S4 and S4 41 mm Emoji Fix distributed as a watchface. The published user flow is: install the face, tap START, wait for the watch to reboot automatically, then remove the face while the fix remains. This establishes that an S4 watchface-triggered operation with a persistent result and reboot has been demonstrated in the wild.

Source:
- https://t.me/s/mi_watch_news/269

Important limitation: the post documents user-visible behavior, not the implementation. It does not disclose the Lua callback, command, native entry point, transport, patch format, or exact reboot API. The mechanism cannot be reconstructed safely from the post alone.

### Public m0tral Lua source does not expose a verified S4 START/reboot implementation

The public MiWatchLuaWatchfaces repository README lists S4 and S4 41 mm among supported watchface families. Searching the repository for `os.execute` returns examples under MiBand9 only; searches for reboot/system-reboot/syscmd/watchface-manager references did not reveal an S4 41 mm implementation.

Source:
- https://github.com/m0tral/MiWatchLuaWatchfaces

This is a bounded negative finding about the inspected public source, not proof that no private implementation exists.

### Native S3 modules are not an O63 Lua bridge

The public MiWatchNativeApps project documents native modules for Watch S3 and Smart Band 10 Pro. Its S3 app registration path is native C code using Xiaomi package-manager and launcher APIs; it does not document a supported Lua watchface-to-native-module invocation API for O63.

Source:
- https://github.com/m0tral/MiWatchNativeApps

Do not copy S3 addresses, descriptors, or ABI layouts to O63.

### O63 third-party-app BLE installation remains phone-side

The OronBox audit in [THIRDPARTY-APP-PROTOCOL-AUDIT.md](THIRDPARTY-APP-PROTOCOL-AUDIT.md) confirms a phone-to-watch BLE package installation and launch protocol for the exact M2502W1/O63 catalog entry. It does not establish that Lua on the watchface can send those BLE packets or call a phone companion.

## Engineering decision

No watchface START implementation should be committed until a supported O63 handoff mechanism is evidenced. In particular, do not add:
- shell execution commands or guessed command names;
- raw memory writes or firmware patching;
- guessed Lua exports or native function addresses;
- S3/MB10 ABI structures copied into O63;
- boot scripts or startup modifications.

These would be guesses, not a verified port, and could destabilize the watch.

## Next acceptance gates

1. Obtain source-level or documented evidence for the S4 41 mm START callback used by the known Emoji Fix, without inferring hidden implementation details from its behavior.
2. Identify which part of that flow is available to an ordinary Lua watchface and which part is specific to the Mi Fitness Mod installer environment.
3. Verify an O63-supported, reversible handoff to the standalone TERMINAL package.
4. Only then connect the existing START touch handler to installation, confirmation, and reboot.
5. Verify persistence after reboot and after removing the carrier face.

Until those gates pass, the existing working watchface stays unchanged and the native registration state machine remains host-tested portable logic only.
