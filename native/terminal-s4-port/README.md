# TERMINAL WATCH OS — native S4 41 mm port

This folder is reserved for the O63-specific port of m0tral's native Xiaomi-watch app framework.

The full upstream reference is pinned as a Git submodule at `../m0tral-nativeapps` (see `.gitmodules`). Do not copy its S3 or MB10 Pro address tables into this target.

The O63 implementation is intentionally not compiled yet: its firmware-specific NuttX, LVGL, Package Manager, launcher, notification, and app/page ABI bindings have not been verified. See [the port plan](../../docs/M0TRAL-NATIVEAPPS-PORT.md).

The first target is a harmless native hello module, followed by app registration + launcher icon + notification. Reboot and persistent autostart are separate later gates.
