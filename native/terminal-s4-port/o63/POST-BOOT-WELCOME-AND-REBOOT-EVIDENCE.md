# Post-boot welcome and reboot evidence — O63

Target: Xiaomi Watch S4 41 mm, M2502W1 / O63.

## What the public m0tral native source actually establishes

The pinned `m0tral/MiWatchNativeApps` source demonstrates:
- Native app registration through the Package Manager API on the supported reference targets.
- UI operations deferred onto the LVGL/UI loop using `lv_timer_create`; the source explicitly warns that calling UI APIs from the shell thread can corrupt UI state and reboot the device.
- A system-notification helper, `lvx_notification_insert_message`, on supported reference targets.

It does **not** provide a documented general-purpose reboot function in the inspected S3/MB10 Pro sources. A repository code search for `reboot` found only explanatory comments about reboot consequences, not an intentional reboot API or call. This is not proof no private API exists; it means the public source is not evidence for one.

References:
- https://github.com/m0tral/MiWatchNativeApps/blob/7d04483df61849128c0512b89af45fa597c3d398/README.md
- https://github.com/m0tral/MiWatchNativeApps/blob/7d04483df61849128c0512b89af45fa597c3d398/WatchS3/watchs3_app.c
- https://github.com/m0tral/MiWatchNativeApps/blob/7d04483df61849128c0512b89af45fa597c3d398/common/lvgl/timer.h

## What remains unverified on O63

| Capability | Status |
|---|---|
| O63-supported reboot entry point callable by the installer | UNKNOWN |
| Persistent one-shot marker surviving reboot | UNKNOWN |
| Supported startup hook or app-launch-on-boot mechanism | UNKNOWN |
| O63 full-screen UI creation API and UI-thread dispatch | UNKNOWN |
| O63 notification payload/signature | UNKNOWN |

The Android Mi Fitness Mod's `Device → About device → Reboot` menu item is a phone-app UI action. Its existence does not imply a public watchface/Lua API that can invoke the same operation.

The m0tral Emoji Fix post confirms that its own installation workflow reboots the S4 41 mm, but does not publish the implementation details. It is not safe to assume that the same call is available to a third-party Lua watchface or native app.

## Implemented portable contracts

- `terminal_registration.c` sequences app lookup, install, launcher refresh, install notification, arming the one-shot greeting, and finally a reboot callback.
- `terminal_boot_welcome.c` checks the pending marker at startup, asks the platform adapter to render a **full-screen view** with `Привет, TERMINAL!`, and clears the marker only after successful display.
- Host tests cover ordering, asynchronous UI dispatch, idempotency, display retry, and one-shot behavior.

These are platform-independent orchestration contracts. They do not call a real O63 reboot function, do not persist data on the watch, and do not render a real screen. No O63 adapter or installable native binary has been produced.

## Safe implementation gate

Do not wire guessed S3 addresses, shell commands, raw memory writes, boot scripts, or firmware patches into the O63 path. Before enabling automatic reboot or post-boot UI, obtain target-specific evidence for the reboot interface, persistent storage, startup entry point, and LVGL/UI API. Prefer a reversible manually launched test first.

Until then, the honest state is: **flow and tests implemented; hardware adapter blocked by missing O63 API evidence.**


## Latest automated verification

GitHub Actions run [48369676782](https://github.com/x1aom1watchs4/hrumzer/actions/runs/48369676782) completed successfully on the current port branch. The job passed both:
- Host-test portable TERMINAL registration flow.
- Host-test one-shot post-boot welcome flow.

This verifies the portable state machines only. It does not change the O63 hardware-adapter status above.
