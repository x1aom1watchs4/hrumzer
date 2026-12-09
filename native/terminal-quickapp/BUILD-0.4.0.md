# TERMINAL 0.4.0 — build scope and verification

Version: 0.4.0
Package: `com.terminal.watch.terminal`
Target: Xiaomi Watch S4 41 mm / M2502W1 / O63
Version code: 5

## Implemented in this revision

The Vela app now uses the documented `@system.device` API to read device information at runtime. The console provides:
- `INFO`: reads model/product, brand, OS name/version, Vela platform version, screen dimensions, device type, and app version.
- `STORAGE`: reads available storage through `device.getAvailableStorage()`.
- `HELP`: lists supported commands.
- `CLEAR`: clears the console output.

The package manifest declares `system.device` and `system.app`, as required by the imported APIs.

## Deliberate safety and scope boundary

This is a read-only Vela application. It does not expose a shell, execute arbitrary commands, modify firmware, register native services, post system-level install notifications, reboot, or install itself from the watchface. The existing watchface START face remains untouched.

## Verification

A GitHub Actions build is triggered by this commit. Its outcome and resulting RPK artifact must be recorded here after the run completes. A successful RPK build verifies packaging only. Physical O63 install, app launch, and actual API support still require a test on the target watch.
