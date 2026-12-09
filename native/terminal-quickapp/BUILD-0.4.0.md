# TERMINAL 0.4.0 — build scope and verification

Version: 0.4.0  
Package: `com.terminal.watch.terminal`  
Target: Xiaomi Watch S4 41 mm / M2502W1 / O63  
Version code: 5

## Implemented in this revision

The Vela app uses the documented `@system.device` API to read device information at runtime. The console provides:
- `INFO`: reads model/product, brand, OS name/version, Vela platform version, screen dimensions, device type, and app version.
- `STORAGE`: reads available storage through `device.getAvailableStorage()`.
- `HELP`: lists supported commands.
- `CLEAR`: clears the console output.

The package manifest declares `system.device` and `system.app`, as required by the imported APIs.

## Verified CI build

GitHub Actions run 48350463994 completed the build, RPK validation, and artifact upload successfully:

https://github.com/x1aom1watchs4/hrumzer/actions/runs/48350463994

- Artifact: `terminal-quickapp-rpk`
- Artifact ID: `16306653500`
- Artifact bundle size: 11,915 bytes
- RPK path: `dist/com.terminal.watch.terminal.debug.0.4.0.rpk`
- RPK size: 12,975 bytes
- RPK SHA-256: `e8c51b036976ad9597daac116804d5684ea5f441d0ce9939100fe5bf607849bf`
- Artifact ZIP SHA-256: `6074e7febf5bcd7bd8b35c5e2fcab6d4ba6ef1bf2671179ae04545d0948d91eb`

The CI validator passed ZIP integrity, package identifier, app name, version, versionCode, and certificate-entry checks.

## Deliberate safety and scope boundary

This is a read-only Vela application. It does not expose a shell, execute arbitrary commands, modify firmware, register native services, post system-level install notifications, reboot, or install itself from the watchface. The existing watchface START face remains untouched.

## Device verification status

The artifact is a verified build, not a verified installation. Physical O63 install, app launch, and actual API support still require a test on the target watch. The full requested chain (watchface START → install → system notification → reboot → app remains in system apps list) is not yet implemented or verified.
